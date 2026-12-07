# Usage: test-verification.ps1 <install.ps1>
# Needs gpg and a provenance tool (gh signed in, or cosign): the genuine release installs with both checks
# passed; a hidden signature, a substituted archive and a modified SHA256SUMS are refused.
param([Parameter(Mandatory)][string]$script)
$ErrorActionPreference = 'Stop'

$script = (Resolve-Path $script).Path
$version = (Invoke-RestMethod https://packages.bonk-os.app/version.txt).Trim()
$release = "https://github.com/FantasmaGlad/Bonk/releases/download/v$version"
$mirror = "https://gitlab.com/api/v4/projects/89566133/packages/generic/bonk/$version"
$work = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $work | Out-Null

function Wait-Server($server) {
  for ($try = 0; $try -lt 150; $try++) {
    if ($server.HasExited) { throw 'the local release server stopped' }
    $client = [Net.Sockets.TcpClient]::new()
    try { $client.Connect('127.0.0.1', 8089); return }
    catch { Start-Sleep -Milliseconds 200 }
    finally { $client.Dispose() }
  }
  throw 'the local release server does not listen on port 8089'
}

function Invoke-Case([string]$overrides, [string[]]$missing = @(), [string]$insecure = '') {
  $server = Start-Process python -ArgumentList (@("$PSScriptRoot\local-release.py", '8089', $release, $overrides) + $missing) -PassThru -NoNewWindow
  try {
    Wait-Server $server
    $env:BONK_RELEASE_URL = 'http://127.0.0.1:8089'
    $env:BONK_INSECURE = $insecure
    $output = & pwsh -NoProfile -File $script *>&1 | Out-String
    [pscustomobject]@{ Code = $LASTEXITCODE; Output = $output }
  } finally {
    Remove-Item Env:BONK_RELEASE_URL
    Remove-Item Env:BONK_INSECURE -ErrorAction SilentlyContinue
    Stop-Process $server -Force
    $server.WaitForExit()
  }
}

function Assert-Output($case, [string]$expected, [string]$name) {
  if (-not $case.Output.Contains($expected)) { throw "`"$expected`" missing from the output of ${name}:`n$($case.Output)" }
}

try {
  # Releases whose signature GitHub lacks serve it from the GitLab mirror.
  $genuine = New-Item -ItemType Directory -Path (Join-Path $work 'genuine')
  Invoke-WebRequest "$release/SHA256SUMS" -OutFile "$genuine\SHA256SUMS" -UseBasicParsing
  foreach ($f in 'SHA256SUMS.asc', 'bonk-release-key.asc') {
    try { Invoke-WebRequest "$release/$f" -OutFile "$genuine\$f" -UseBasicParsing }
    catch { Invoke-WebRequest "$mirror/$f" -OutFile "$genuine\$f" -UseBasicParsing }
  }

  $case = Invoke-Case $genuine
  if ($case.Code -ne 0) { throw "the genuine release is refused:`n$($case.Output)" }
  Assert-Output $case 'signed by the Bonk release key' 'the genuine release'
  Assert-Output $case 'built by the release workflow' 'the genuine release'
  $archive = [regex]::Match($case.Output, '(bonk-cli-\S+\.zip) built by').Groups[1].Value
  Write-Output "OK genuine release: signature and provenance of $archive checked"

  $forged = New-Item -ItemType Directory -Path (Join-Path $work 'archive')
  Invoke-WebRequest "$release/$archive" -OutFile "$forged\$archive" -UseBasicParsing
  [IO.File]::AppendAllText("$forged\$archive", 'x')
  $sum = (Get-FileHash "$forged\$archive" -Algorithm SHA256).Hash.ToLower()
  [IO.File]::WriteAllText("$forged\SHA256SUMS", "$sum  $archive`n")
  $case = Invoke-Case $forged @('SHA256SUMS.asc')
  if ($case.Code -eq 0) { throw "release installed without its signature:`n$($case.Output)" }
  Assert-Output $case 'has no signature of SHA256SUMS. BONK_INSECURE=1' 'the hidden signature'
  Write-Output 'OK hidden signature: refused'

  $case = Invoke-Case $forged @('SHA256SUMS.asc') '1'
  if ($case.Code -eq 0) { throw "substituted archive installed:`n$($case.Output)" }
  Assert-Output $case 'has no provenance attestation' 'the substituted archive'
  Write-Output 'OK substituted archive, recomputed SHA256SUMS: refused'

  $sums = New-Item -ItemType Directory -Path (Join-Path $work 'sums')
  Copy-Item "$genuine\SHA256SUMS.asc", "$genuine\bonk-release-key.asc" $sums
  $text = [IO.File]::ReadAllText("$genuine\SHA256SUMS")
  $first = if ($text[0] -eq '0') { '1' } else { '0' }
  [IO.File]::WriteAllText("$sums\SHA256SUMS", $first + $text.Substring(1))
  $case = Invoke-Case $sums
  if ($case.Code -eq 0) { throw "modified SHA256SUMS accepted:`n$($case.Output)" }
  Assert-Output $case 'is not signed by the Bonk release key' 'the modified SHA256SUMS'
  Write-Output 'OK modified SHA256SUMS under a genuine signature: refused'
} finally {
  Remove-Item $work -Recurse -Force
}
# The last case leaves the refused install's exit code in LASTEXITCODE, which the runner would report.
exit 0
