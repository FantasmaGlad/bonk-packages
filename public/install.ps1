# Usage: irm https://packages.bonk-os.app/install.ps1 | iex
$ErrorActionPreference = 'Stop'

$repo = 'FantasmaGlad/Bonk'
$releaseKey = '9F67B75803CE75260FB0D8952F20472E7865EDF1'
$issuer = 'https://token.actions.githubusercontent.com'

function Test-Tool([string]$name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

# Releases up to 0.1.7 carry the workflow name binaires.yml in their attestations.
function Get-ReleaseWorkflow([string]$version) {
  if ((ConvertTo-Release $version) -le [version]'0.1.7') { 'binaires.yml' } else { 'binaries.yml' }
}

function ConvertTo-Release([string]$version) { [version]($version -replace '-.*$', '') }

# version.txt is not signed: it could name an old release, genuine and signed, to bring a fixed flaw back.
function Confirm-NotOlder([string]$version, [string]$program) {
  if (-not (Test-Path $program)) { return }
  $installed = (Invoke-Tool $program @('--version')).Output | Where-Object { $_ -match '^bonk (\d+\.\d+\.\d+\S*)' } |
    ForEach-Object { $Matches[1] } | Select-Object -First 1
  if ($installed -and (ConvertTo-Release $version) -lt (ConvertTo-Release $installed)) {
    throw "Bonk $version is older than the installed Bonk $installed`: remove $program to install it."
  }
}

# A gpg built for MSYS (Git for Windows) reads paths as /c/x and says so on its Home line; Gpg4win reads C:/x.
function ConvertTo-GpgPath([string]$path, [bool]$msys) {
  $path = $path.Replace('\', '/')
  if ($msys -and $path -match '^([A-Za-z]):/(.*)$') { "/$($Matches[1].ToLower())/$($Matches[2])" } else { $path }
}

# Windows PowerShell turns the standard error of a native command into a terminating error under Stop.
function Invoke-Tool([string]$name, [string[]]$arguments) {
  $ErrorActionPreference = 'Continue'
  $output = & $name @arguments 2>&1 | ForEach-Object { "$_" }
  [pscustomobject]@{ Code = $LASTEXITCODE; Output = @($output) }
}

function Confirm-Signature([string]$work, [string]$base, [string]$version) {
  if (-not (Test-Tool gpg)) {
    Write-Warning "gpg is missing: the signature of SHA256SUMS by the Bonk release key $releaseKey was not checked."
    return
  }
  $signature = Join-Path $work 'SHA256SUMS.asc'
  $key = Join-Path $work 'key.asc'
  try {
    Invoke-WebRequest "$base/SHA256SUMS.asc" -OutFile $signature -UseBasicParsing
    Invoke-WebRequest "$base/bonk-release-key.asc" -OutFile $key -UseBasicParsing
  } catch {
    # A host that hides the signature would otherwise leave only a SHA-256 it serves itself.
    if ($env:BONK_INSECURE -ne '1') {
      throw "Bonk $version has no signature of SHA256SUMS. BONK_INSECURE=1 installs it without this check."
    }
    Write-Warning "Bonk $version has no signature of SHA256SUMS: the signature was not checked."
    return
  }
  $gnupg = Join-Path $work 'gnupg'
  New-Item -ItemType Directory -Path $gnupg | Out-Null
  $msys = [bool]((Invoke-Tool gpg @('--version')).Output | Where-Object { $_ -match '^Home: /' })
  $homedir = ConvertTo-GpgPath $gnupg $msys
  $import = Invoke-Tool gpg @('--homedir', $homedir, '--batch', '--import', (ConvertTo-GpgPath $key $msys))
  $status = Invoke-Tool gpg @('--homedir', $homedir, '--batch', '--status-fd', '1', '--verify',
    (ConvertTo-GpgPath $signature $msys), (ConvertTo-GpgPath (Join-Path $work 'SHA256SUMS') $msys))
  Invoke-Tool gpgconf @('--homedir', $homedir, '--kill', 'all') | Out-Null
  # VALIDSIG ends with the fingerprint of the primary key that made the signature.
  if (-not ($status.Output | Where-Object { $_ -match "^\[GNUPG:\] VALIDSIG .* $releaseKey$" })) {
    $gpg = ($import.Output + $status.Output) -join "`n"
    throw "SHA256SUMS of Bonk $version is not signed by the Bonk release key $releaseKey. gpg:`n$gpg"
  }
  Write-Output "SHA256SUMS signed by the Bonk release key $releaseKey."
}

function Test-CosignAttestation([string]$work, [string]$archive, [string]$version) {
  $hash = (Get-FileHash $archive -Algorithm SHA256).Hash.ToLower()
  # Without a token the API allows 60 requests an hour per address, shared behind a NAT.
  $headers = @{}
  if ($env:GITHUB_TOKEN) { $headers['Authorization'] = "Bearer $env:GITHUB_TOKEN" }
  try {
    $response = Invoke-RestMethod "https://api.github.com/repos/$repo/attestations/sha256:$hash" -Headers $headers
  } catch {
    # 404: GitHub holds no attestation for this content.
    if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 404) { return $false }
    throw "the attestations of $(Split-Path $archive -Leaf) could not be read from api.github.com: try again later, set GITHUB_TOKEN, or sign in with gh auth login. $($_.Exception.Message)"
  }
  $identity = "https://github.com/$repo/.github/workflows/$(Get-ReleaseWorkflow $version)@refs/tags/v$version"
  $bundle = Join-Path $work 'bundle.json'
  foreach ($attestation in $response.attestations) {
    [IO.File]::WriteAllText($bundle, ($attestation.bundle | ConvertTo-Json -Depth 100 -Compress))
    $result = Invoke-Tool cosign @('verify-blob-attestation', '--bundle', $bundle, '--new-bundle-format',
      '--certificate-identity', $identity, '--certificate-oidc-issuer', $issuer,
      '--type', 'https://slsa.dev/provenance/v1', $archive)
    if ($result.Code -eq 0) { return $true }
  }
  $false
}

function Get-ProvenanceTool {
  if ((Test-Tool gh) -and (Invoke-Tool gh @('auth', 'status')).Code -eq 0) { 'gh' } elseif (Test-Tool cosign) { 'cosign' }
}

# With neither check, only a SHA-256 served by the same host would vouch for the archive.
function Confirm-Check([string]$version) {
  if ((Test-Tool gpg) -or (Get-ProvenanceTool) -or $env:BONK_INSECURE -eq '1') { return }
  throw "nothing can authenticate Bonk $version`: install gpg, gh (then gh auth login) or cosign. BONK_INSECURE=1 installs it without these checks."
}

function Confirm-Provenance([string]$work, [string]$archive, [string]$version) {
  $name = Split-Path $archive -Leaf
  $refusal = "$name has no provenance attestation from the release workflow of Bonk $version."
  $tool = Get-ProvenanceTool
  if ($tool -eq 'gh') {
    $result = Invoke-Tool gh @('attestation', 'verify', $archive, '--repo', $repo,
      '--signer-workflow', "$repo/.github/workflows/$(Get-ReleaseWorkflow $version)", '--source-ref', "refs/tags/v$version")
    if ($result.Code -ne 0) { throw $refusal }
  } elseif ($tool -eq 'cosign') {
    if (-not (Test-CosignAttestation $work $archive $version)) { throw $refusal }
  } else {
    Write-Warning "neither gh signed in (gh auth login) nor cosign is installed: the provenance of $name was not checked, only its SHA-256. By hand: gh attestation verify $name --repo $repo"
    return
  }
  Write-Output "$name built by the release workflow of $repo at v$version."
}

$target = switch ($env:PROCESSOR_ARCHITECTURE) {
  'AMD64' { 'windows-x86_64' }
  'ARM64' { 'windows-aarch64' }
  'x86' { 'windows-i686' }
  default { throw "Unsupported system: $env:PROCESSOR_ARCHITECTURE" }
}
$version = (Invoke-RestMethod https://packages.bonk-os.app/version.txt).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+[0-9A-Za-z.-]*$') { throw 'version.txt does not hold a version.' }
$destination = Join-Path $env:LOCALAPPDATA 'Programs\Bonk'
Confirm-NotOlder $version (Join-Path $destination 'bonk.exe')
Confirm-Check $version
$folder = "bonk-cli-$version-$target"
# The release files, through a counted redirect to GitHub.
$base = if ($env:BONK_RELEASE_URL) { $env:BONK_RELEASE_URL } else { "https://packages.bonk-os.app/dl/script/v$version" }
$work = Join-Path ([IO.Path]::GetTempPath()) ([IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $work | Out-Null
try {
  # GitHub serves this file as binary: its direct answer would be bytes, never text.
  $sums = Join-Path $work 'SHA256SUMS'
  Invoke-WebRequest "$base/SHA256SUMS" -OutFile $sums -UseBasicParsing
  Confirm-Signature $work $base $version
  $line = Get-Content $sums | Where-Object { $_ -match "\s\*?$([regex]::Escape("$folder.zip"))\s*$" }
  if (-not $line) { throw "Bonk $version has no build for $target." }
  $expected = ($line -split '\s+')[0]
  $archive = Join-Path $work "$folder.zip"
  Invoke-WebRequest "$base/$folder.zip" -OutFile $archive -UseBasicParsing
  if ((Get-FileHash $archive -Algorithm SHA256).Hash -ne $expected.ToUpper()) { throw "$folder.zip does not match its SHA-256 in SHA256SUMS." }
  Confirm-Provenance $work $archive $version
  Expand-Archive $archive -DestinationPath $work
  New-Item -ItemType Directory -Force -Path $destination | Out-Null
  Copy-Item (Join-Path $work "$folder\bonk.exe") $destination -Force
} finally {
  Remove-Item $work -Recurse -Force
}
$paths = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($paths -split ';') -notcontains $destination) {
  $updated = if ($paths) { "$paths;$destination" } else { $destination }
  [Environment]::SetEnvironmentVariable('Path', $updated, 'User')
  Write-Output "$destination added to the user PATH; terminals opened before need restarting."
}
# Run through iex, the script shares the user's session: bonk works there at once.
if (($env:Path -split ';') -notcontains $destination) { $env:Path = "$env:Path;$destination" }
bonk --version
