const TERMS = /((?:--|~\/|%)[^\s,;:،؛，；：、]+|fetch -o -|curl -fsSL|BONK_INSECURE=1)/;

export function Prose({ text }: { text: string }) {
  return text.split(TERMS).map((part, index) => {
    const key = `${index}-${part}`;
    return TERMS.test(part) ? (
      <bdi key={key} dir="ltr">
        {part}
      </bdi>
    ) : (
      part
    );
  });
}
