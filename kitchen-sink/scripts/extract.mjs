// Extrai a implementação de referência de cada spec (docs/components/*.md)
// para src/ds/. As specs são a única fonte: corrija defeitos no .md e rode de novo.
// Regra: o PRIMEIRO bloco ```tsx de cada spec; o nome do arquivo vem do
// comentário da primeira linha (// nome.tsx). Falha alto se algo faltar.
import { readFileSync, writeFileSync, readdirSync, mkdirSync, rmSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const specs = join(root, "docs", "components");
const out = join(root, "kitchen-sink", "src", "ds");

rmSync(out, { recursive: true, force: true });
mkdirSync(out, { recursive: true });

const errors = [];
const written = new Map();
for (const file of readdirSync(specs).filter((f) => f.endsWith(".md") && !f.startsWith("_")).sort()) {
  const md = readFileSync(join(specs, file), "utf8").replace(/\r\n/g, "\n");
  const block = md.match(/```tsx\n([\s\S]*?)```/);
  if (!block) { errors.push(`${file}: nenhum bloco \`\`\`tsx`); continue; }
  const name = block[1].match(/^\/\/ (\S+\.tsx)/)?.[1];
  if (!name) { errors.push(`${file}: o primeiro bloco tsx não começa com "// nome.tsx"`); continue; }
  if (written.has(name)) { errors.push(`${file}: ${name} já veio de ${written.get(name)}`); continue; }
  writeFileSync(join(out, name), block[1]);
  written.set(name, file);
}
if (errors.length) { console.error(errors.join("\n")); process.exit(1); }
console.log(`extract: ${written.size} componentes → src/ds/`);
