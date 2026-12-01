// Contratos de contraste do DESIGN_SYSTEM.md §3.3, em dados.
// Calculados no navegador com os valores reais do tema e da marca ativos.
// Ao mudar a tabela §3.3, mude esta lista junto.

export interface ContrastPair {
  fg: string;
  bg: string;
  min: number;
  /** Item da NBR 17225. */
  item: string;
}

const STATUS = ["info", "success", "warning", "danger"] as const;
const BASE = ["bg-canvas", "bg-surface", "bg-raised"];
const TEXT_BG = [...BASE, "bg-muted", "accent-subtle", ...STATUS.map((s) => `status-${s}-subtle`)];

const pairs: ContrastPair[] = [];
const add = (fgs: string[], bgs: string[], min: number, item: string) => {
  for (const fg of fgs) for (const bg of bgs) pairs.push({ fg, bg, min, item });
};

add(["text-primary"], TEXT_BG, 7, "5.11.2");
add(["text-secondary", "text-placeholder"], TEXT_BG, 4.5, "5.11.3");
add(["text-link", "accent-text"], [...BASE, "bg-muted"], 4.5, "5.11.3");
add(["accent-text"], ["accent-subtle"], 4.5, "5.11.3");
add(["accent", "border-strong"], ["accent-subtle"], 3, "5.11.4");
add(["focus-ring"], ["accent-subtle"], 3, "5.11.6");
add(["status-danger-text"], ["accent-subtle"], 4.5, "5.11.3");
add(["border-strong"], ["bg-canvas", "bg-surface"], 3, "5.11.4");
for (const s of STATUS) add([`status-${s}-text`], [...BASE, `status-${s}-subtle`], 4.5, "5.11.3");
add(["on-accent"], ["accent", "accent-hover", "accent-active"], 4.5, "5.11.3");
for (const s of STATUS) add([`on-status-${s}`], [`status-${s}`], 4.5, "5.11.3");
add(["on-status-danger"], ["status-danger-hover"], 4.5, "5.11.3");
add(["text-inverse"], ["bg-inverse"], 4.5, "5.11.3");
add(["border-control"], BASE, 3, "5.11.4");
add(["accent", ...STATUS.map((s) => `status-${s}`)], BASE, 3, "5.11.4");
add(Array.from({ length: 8 }, (_, i) => `chart-${i + 1}`), ["bg-surface"], 3, "5.11.5");
for (const s of STATUS) add([`status-${s}`], [`status-${s}-subtle`], 3, "5.11.5");
add(["accent"], ["bg-muted"], 3, "5.11.5");
add(["focus-ring"], [...BASE, "bg-muted"], 3, "5.11.6");
add(["focus-ring-inverse"], ["bg-inverse", "accent", ...STATUS.map((s) => `status-${s}`)], 3, "5.11.6");

export const CONTRAST_PAIRS = pairs;

/** Resolve um token (--nome) para sRGB 0–255 usando o próprio navegador. */
function resolver() {
  const probe = document.createElement("span");
  probe.style.display = "none";
  document.body.append(probe);
  const ctx = document.createElement("canvas").getContext("2d", { willReadFrequently: true })!;
  return {
    rgb(token: string): [number, number, number] {
      probe.style.color = `var(--${token})`;
      const css = getComputedStyle(probe).color;
      ctx.clearRect(0, 0, 1, 1);
      ctx.fillStyle = "#000";
      ctx.fillStyle = css;
      ctx.fillRect(0, 0, 1, 1);
      const [r, g, b] = ctx.getImageData(0, 0, 1, 1).data;
      return [r, g, b];
    },
    dispose: () => probe.remove(),
  };
}

const lin = (c: number) => { const s = c / 255; return s <= 0.04045 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4; };
const luminance = ([r, g, b]: [number, number, number]) => 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
const hex = (c: [number, number, number]) => `#${c.map((v) => v.toString(16).padStart(2, "0")).join("")}`;

export interface ContrastResult extends ContrastPair {
  ratio: number;
  pass: boolean;
  fgHex: string;
  bgHex: string;
}

export function measureContrast(): ContrastResult[] {
  const r = resolver();
  try {
    return CONTRAST_PAIRS.map((p) => {
      const f = r.rgb(p.fg);
      const b = r.rgb(p.bg);
      const [l1, l2] = [luminance(f), luminance(b)].sort((x, y) => y - x);
      const ratio = (l1 + 0.05) / (l2 + 0.05);
      // arredonda para baixo em 2 casas: 4.499 não passa como 4.5
      const shown = Math.floor(ratio * 100) / 100;
      return { ...p, ratio: shown, pass: shown >= p.min, fgHex: hex(f), bgHex: hex(b) };
    });
  } finally {
    r.dispose();
  }
}
