// Captura as cores finais dos tokens no Chromium, para o teste de paridade do
// pacote Flutter (flutter/test/web_parity_test.dart).
//   npm run flutter-colors
import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { chromium } from "playwright";

const at = (p) => fileURLToPath(new URL(`../../${p}`, import.meta.url));
const css = ["tokens/primitives.css", "tokens/semantic.css", "kitchen-sink/src/brand-b.css"]
  .map((p) => readFileSync(at(p), "utf8"))
  .join("\n");
const names = [
  ...new Set(
    [...css.matchAll(/^\s*--([a-z0-9-]+):\s*(?:oklch|#|var\(--(?:neutral|brand|red|amber|green|blue))/gm)].map((m) => m[1]),
  ),
];

const browser = await chromium.launch().catch(() => chromium.launch({ channel: "chrome" }));
const page = await browser.newPage();
await page.setContent(`<!doctype html><style>${css}</style><body>`);

const out = {};
for (const brand of ["default", "b"]) {
  for (const theme of ["light", "dark"]) {
    out[`${brand}-${theme}`] = await page.evaluate(({ brand, theme, names }) => {
      const root = document.documentElement;
      root.dataset.theme = theme;
      if (brand === "b") root.dataset.brand = "b";
      else delete root.dataset.brand;
      const probe = document.body.appendChild(document.createElement("span"));
      const ctx = document.createElement("canvas").getContext("2d", { willReadFrequently: true });
      const colors = {};
      for (const name of names) {
        probe.style.color = `var(--${name})`;
        ctx.clearRect(0, 0, 1, 1);
        ctx.fillStyle = getComputedStyle(probe).color;
        ctx.fillRect(0, 0, 1, 1);
        colors[name] = "#" + [...ctx.getImageData(0, 0, 1, 1).data].map((v) => v.toString(16).padStart(2, "0")).join("");
      }
      probe.remove();
      return colors;
    }, { brand, theme, names });
  }
}
await browser.close();
writeFileSync(at("flutter/test/fixtures/web_colors.json"), JSON.stringify(out, null, 1) + "\n");
console.log(`${names.length} cores por tema capturadas.`);
