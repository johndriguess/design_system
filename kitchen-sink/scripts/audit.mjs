// Auditoria automática do Kitchen Sink (Playwright + axe-core).
// Uso: com o servidor rodando (npm run dev), `npm run audit [-- http://localhost:5173]`.
// Percorre todas as páginas em cada combinação de tema, marca e largura e verifica:
//   axe (WCAG 2.2 A/AA), rolagem horizontal, ordem de títulos, erros de console,
//   contraste dos tokens (página Auditoria), texto cortado com espaçamento do usuário,
//   e roteiros de teclado (skip link, foco de rota, dialogs, aviso de sessão, resumo de erros, menu mobile).
// Gera capturas em audit-out/ e termina com código 1 se algo falhar.
import { chromium } from "playwright";
import AxeBuilder from "@axe-core/playwright";
import { mkdirSync, writeFileSync } from "node:fs";

const BASE = process.argv[2] ?? "http://localhost:5173";
const OUT = new URL("../audit-out/", import.meta.url);
mkdirSync(OUT, { recursive: true });

// Mantenha em sincronia com `routes` em src/app.tsx.
const ROUTES = ["/", "/acoes", "/formularios", "/feedback", "/sobreposicoes", "/navegacao", "/dados", "/auditoria"];
const slug = (r) => (r === "/" ? "tokens" : r.slice(1));

const problems = [];
const fail = (where, msg) => { problems.push(`${where}: ${msg}`); console.log(`  ✗ [${where}] ${msg}`); };
const ok = (msg) => console.log(`  ✓ ${msg}`);

const url = (route, q = {}) => `${BASE}/?${new URLSearchParams(q)}#${route}`;

async function open(page, route, q) {
  await page.goto(url(route, q));
  await page.locator("#conteudo h1").waitFor();
  await page.waitForTimeout(150);
}

/** Verificações de uma página já aberta. */
async function checkPage(page, where, { axe = true } = {}) {
  const overflow = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
  if (overflow > 0) fail(where, `rolagem horizontal de ${overflow}px`);

  const headings = await page.evaluate(() =>
    [...document.querySelectorAll("h1,h2,h3,h4,h5,h6")]
      .filter((h) => !h.closest("[hidden],[inert]"))
      .map((h) => ({ level: Number(h.tagName[1]), text: h.textContent.trim().slice(0, 40) })),
  );
  const h1s = headings.filter((h) => h.level === 1).length;
  if (h1s !== 1) fail(where, `${h1s} h1 na página`);
  for (let i = 1; i < headings.length; i++) {
    if (headings[i].level > headings[i - 1].level + 1) {
      fail(where, `título pula nível: h${headings[i - 1].level} "${headings[i - 1].text}" → h${headings[i].level} "${headings[i].text}"`);
    }
  }

  // escolha desmarcada não pode parecer marcada (ex.: radio de grupo vazio casa com :indeterminate)
  const fakeChecked = await page.evaluate(() => {
    const probe = document.createElement("span");
    probe.style.color = "var(--accent)";
    document.body.append(probe);
    const accent = getComputedStyle(probe).color;
    probe.remove();
    return [...document.querySelectorAll("input[type=radio], input[type=checkbox]:not([role=switch])")]
      .filter((i) => !i.checked && !i.indeterminate && getComputedStyle(i).backgroundColor === accent)
      .map((i) => i.closest("label")?.textContent?.trim().slice(0, 30) ?? i.name);
  });
  fakeChecked.forEach((l) => fail(where, `opção desmarcada com aparência de marcada: "${l}"`));

  if (axe) {
    const res = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa", "best-practice"]).analyze();
    for (const v of res.violations) {
      fail(where, `axe ${v.id} (${v.impact}): ${v.help} → ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(" | ")}`);
    }
  }
}

async function textClipping(page) {
  return page.evaluate(() => {
    const out = [];
    for (const el of document.querySelectorAll("#conteudo *, header *, nav *")) {
      if (!el.childNodes.length || !(el instanceof HTMLElement)) continue;
      const hasText = [...el.childNodes].some((n) => n.nodeType === 3 && n.textContent.trim());
      if (!hasText) continue;
      const cs = getComputedStyle(el);
      if (cs.position === "absolute" && cs.clip !== "auto") continue; // sr-only
      if (el.closest(".sr-only")) continue;
      const clipsX = ["hidden", "clip"].includes(cs.overflowX) && el.scrollWidth > el.clientWidth + 1;
      const clipsY = ["hidden", "clip"].includes(cs.overflowY) && el.scrollHeight > el.clientHeight + 1;
      if (clipsX || clipsY) out.push(`${el.tagName.toLowerCase()} "${el.textContent.trim().slice(0, 40)}"`);
    }
    return out;
  });
}

const focused = (page) => page.evaluate(() => {
  const a = document.activeElement;
  return a ? `${a.tagName.toLowerCase()}${a.id ? "#" + a.id : ""} "${(a.getAttribute("aria-label") || a.textContent || "").trim().slice(0, 40)}"` : "nada";
});

const browser = await chromium.launch();
const consoleErrors = [];
const newPage = async (opts) => {
  const ctx = await browser.newContext({ locale: "pt-BR", ...opts });
  const page = await ctx.newPage();
  page.on("console", (m) => { if (m.type() === "error") consoleErrors.push(`${page.url()}: ${m.text()}`); });
  page.on("pageerror", (e) => consoleErrors.push(`${page.url()}: ${e.message}`));
  return page;
};

// 1. Todas as páginas × tema × marca (1280) e 320px
const combos = [
  { width: 1280, theme: "light", brand: "padrao" },
  { width: 1280, theme: "dark", brand: "padrao" },
  { width: 1280, theme: "light", brand: "b" },
  { width: 1280, theme: "dark", brand: "b" },
  { width: 320, theme: "light", brand: "padrao" },
  { width: 320, theme: "dark", brand: "b" },
];
for (const c of combos) {
  console.log(`\n▶ ${c.width}px, tema ${c.theme}, marca ${c.brand}`);
  const page = await newPage({ viewport: { width: c.width, height: 900 } });
  for (const route of ROUTES) {
    const where = `${slug(route)} ${c.width} ${c.theme} ${c.brand}`;
    await open(page, route, { theme: c.theme, brand: c.brand });
    await checkPage(page, where);
    if (route === "/auditoria") {
      await page.waitForFunction(() => window.__contrast?.length > 0);
      const contrast = await page.evaluate(() => window.__contrast);
      const bad = contrast.filter((r) => !r.pass);
      if (bad.length) bad.forEach((r) => fail(where, `contraste ${r.fg} sobre ${r.bg}: ${r.ratio}:1 < ${r.min}:1`));
      else ok(`contraste: ${contrast.length} pares passam`);
    }
    await page.screenshot({ path: new URL(`${slug(route)}-${c.width}-${c.theme}-${c.brand}.png`, OUT).pathname.slice(1), fullPage: true });
  }
  await page.context().close();
}

// 2. Densidade compacta, espaçamento de texto e cores forçadas
console.log("\n▶ densidade compacta");
{
  const page = await newPage({ viewport: { width: 1280, height: 900 } });
  await open(page, "/dados", { density: "compact" });
  await checkPage(page, "dados compacta");
  await page.screenshot({ path: new URL("dados-compacta.png", OUT).pathname.slice(1), fullPage: true });
  await page.context().close();
}
for (const width of [1280, 320]) {
  console.log(`\n▶ espaçamento de texto do usuário (${width}px)`);
  const page = await newPage({ viewport: { width, height: 900 } });
  for (const route of ROUTES) {
    await open(page, route, { spacing: "1" });
    await checkPage(page, `${slug(route)} espaçamento ${width}`, { axe: false });
    const clipped = await textClipping(page);
    clipped.forEach((c) => fail(`${slug(route)} espaçamento ${width}`, `texto cortado: ${c}`));
    if (width === 320) await page.screenshot({ path: new URL(`${slug(route)}-espacamento-320.png`, OUT).pathname.slice(1), fullPage: true });
  }
  await page.context().close();
}
console.log("\n▶ cores forçadas (forced-colors: active)");
{
  const page = await newPage({ viewport: { width: 1280, height: 900 }, forcedColors: "active" });
  for (const route of ["/acoes", "/formularios", "/feedback", "/dados"]) {
    await open(page, route);
    await page.screenshot({ path: new URL(`${slug(route)}-forced.png`, OUT).pathname.slice(1), fullPage: true });
  }
  ok("capturas em audit-out/*-forced.png. Atenção: a emulação do Chromium só liga a media query (as variantes forced-colors:), não troca as cores pelas do sistema. O teste real é no Windows com um tema de contraste.");
  await page.context().close();
}

// 3. Roteiros de teclado
console.log("\n▶ roteiros de teclado");
{
  const page = await newPage({ viewport: { width: 1280, height: 900 } });

  // skip link
  await open(page, "/acoes");
  await page.keyboard.press("Tab");
  const skip = await focused(page);
  if (!skip.includes("Pular para o conteúdo")) fail("skip link", `primeiro Tab foca ${skip}`);
  await page.keyboard.press("Enter");
  const afterSkip = await page.evaluate(() => document.activeElement?.id);
  afterSkip === "conteudo" ? ok("skip link leva o foco ao main") : fail("skip link", `foco em ${afterSkip}`);

  // troca de rota foca o h1
  await page.click("nav a[href='#/dados']");
  await page.waitForTimeout(200);
  const routeFocus = await page.evaluate(() => document.activeElement?.tagName);
  routeFocus === "H1" ? ok("troca de rota foca o h1") : fail("rota", `foco em ${routeFocus}`);
  const title = await page.title();
  title.startsWith("Dados") ? ok(`document.title = "${title}"`) : fail("rota", `document.title = "${title}"`);

  // gatilhos de menu e popover (IconButton dentro de <Pressable> passa pelo Tooltip)
  await open(page, "/acoes");
  for (const [name, role] of [["Ações", "menu"], ["Mais ações, fatura 1234", "menu"], ["Renomear", "dialog"]]) {
    const btn = page.getByRole("button", { name, exact: true }).first();
    await btn.focus();
    await page.keyboard.press("Enter");
    const opened = await page.getByRole(role).first().waitFor({ timeout: 2000 }).then(() => true, () => false);
    opened ? ok(`"${name}" abre pelo teclado (${role})`) : fail("gatilho", `"${name}" não abre pelo teclado`);
    await page.keyboard.press("Escape");
    await page.waitForTimeout(150);
    const back = await btn.evaluate((el) => el === document.activeElement);
    if (opened) back ? ok(`Esc devolve o foco a "${name}"`) : fail("gatilho", `Esc não devolveu o foco a "${name}" (${await focused(page)})`);
    await btn.click();
    const clicked = await page.getByRole(role).first().waitFor({ timeout: 2000 }).then(() => true, () => false);
    clicked ? ok(`"${name}" abre com clique`) : fail("gatilho", `"${name}" não abre com clique`);
    await page.keyboard.press("Escape");
    await page.waitForTimeout(150);
  }
  // tooltip do IconButton aparece no foco e não duplica o nome
  // via Tab: o React Aria só mostra tooltip no foco por teclado, não no foco por clique
  await page.getByRole("button", { name: "Editar", exact: true }).focus();
  await page.keyboard.press("Tab");
  const tip = await page.getByRole("tooltip").waitFor({ timeout: 2000 }).then(() => true, () => false);
  tip ? ok("tooltip do IconButton aparece no foco") : fail("tooltip", "tooltip não apareceu no foco");
  const described = await page.getByRole("button", { name: "Copiar", exact: true }).getAttribute("aria-describedby");
  !described ? ok("IconButton sem aria-describedby redundante") : fail("tooltip", `aria-describedby="${described}" no IconButton`);
  await page.keyboard.press("Escape");

  // dialog: foco preso, Esc fecha, foco volta
  await open(page, "/sobreposicoes");
  const trigger = page.getByRole("button", { name: "Editar cliente" });
  await trigger.click();
  const dialog = page.getByRole("dialog", { name: "Editar cliente" });
  await dialog.waitFor();
  const desc = await dialog.getAttribute("aria-describedby");
  desc ? ok("Dialog tem aria-describedby") : fail("dialog", "sem aria-describedby");
  for (let i = 0; i < 12; i++) await page.keyboard.press("Tab");
  const inside = await page.evaluate(() => !!document.activeElement?.closest("[role=dialog]"));
  inside ? ok("Tab fica preso no dialog") : fail("dialog", "foco escapou do dialog");
  await page.keyboard.press("Escape");
  await dialog.waitFor({ state: "detached" });
  (await trigger.evaluate((el) => el === document.activeElement)) ? ok("Esc fecha e devolve o foco ao gatilho") : fail("dialog", `foco em ${await focused(page)}`);

  // AlertDialog: foco inicial em Cancelar
  await page.getByRole("button", { name: "Excluir projeto" }).click();
  await page.getByRole("alertdialog").waitFor();
  const alertFocus = await focused(page);
  alertFocus.includes("Cancelar") ? ok("AlertDialog foca Cancelar") : fail("alertdialog", `foco em ${alertFocus}`);
  await page.keyboard.press("Escape");

  // aviso de sessão sobre um dialog aberto
  await page.getByRole("button", { name: "Simular sobre um Dialog aberto" }).click();
  await page.getByRole("dialog", { name: "Nova fatura" }).waitFor();
  await page.getByLabel("Descrição do serviço").focus();
  const session = page.getByRole("alertdialog", { name: "Sua sessão vai terminar" });
  await session.waitFor({ timeout: 6000 });
  await page.waitForTimeout(200);
  const sFocus = await focused(page);
  sFocus.includes("Continuar conectado") ? ok("aviso de sessão abre sobre o dialog com foco em Continuar conectado") : fail("sessão", `foco em ${sFocus}`);
  const topmost = await page.evaluate(() => {
    const r = document.querySelector("[role=alertdialog]").getBoundingClientRect();
    const el = document.elementFromPoint(r.x + r.width / 2, r.y + 10);
    return !!el?.closest("[role=alertdialog]");
  });
  topmost ? ok("aviso de sessão fica por cima do dialog") : fail("sessão", "aviso está por baixo de outro elemento");
  await page.waitForTimeout(3500);
  const announced = await page.evaluate(() => [...document.querySelectorAll("[data-live-announcer]")].map((n) => n.textContent).join(" | "));
  announced.includes("60 segundos") ? ok("marco de 60s anunciado") : fail("sessão", `anúncios: "${announced}"`);
  await page.keyboard.press("Escape");
  await session.waitFor({ state: "detached" });
  await page.waitForTimeout(150);
  const back = await page.evaluate(() => !!document.activeElement?.closest("[role=dialog]"));
  back ? ok(`ao fechar o aviso, o foco volta ao dialog de baixo (${await focused(page)})`) : fail("sessão", `foco voltou para ${await focused(page)}`);
  await page.keyboard.press("Escape");

  // resumo de erros
  await open(page, "/formularios");
  await page.getByRole("button", { name: "Enviar cadastro" }).click();
  await page.waitForTimeout(150);
  const summaryFocus = await page.evaluate(() => document.activeElement?.textContent?.slice(0, 60));
  /corrija|erro/i.test(summaryFocus ?? "") ? ok("envio com erros foca o resumo") : fail("resumo de erros", `foco em ${summaryFocus}`);
  await page.keyboard.press("Tab");
  await page.keyboard.press("Enter");
  await page.waitForTimeout(100);
  const fieldFocus = await page.evaluate(() => document.activeElement?.id);
  fieldFocus === "cpf" ? ok("primeiro link do resumo foca o CPF") : fail("resumo de erros", `foco em ${fieldFocus}`);

  // toasts: no máximo 3
  await open(page, "/feedback");
  for (const name of ["Atenção", "Erro", "Com ação", "Atenção"]) await page.getByRole("button", { name, exact: true }).click();
  await page.waitForTimeout(300);
  const toasts = await page.locator("[data-toast-id]").count();
  toasts <= 3 ? ok(`pilha de toasts com ${toasts} itens (máx. 3)`) : fail("toast", `${toasts} toasts visíveis`);
  await page.screenshot({ path: new URL("toasts-1280.png", OUT).pathname.slice(1) });
  await page.context().close();
}
{
  const page = await newPage({ viewport: { width: 320, height: 720 } });
  // menu mobile
  await open(page, "/acoes");
  const menu = page.getByRole("button", { name: "Menu" });
  await menu.click();
  const nav = page.getByRole("navigation", { name: "Navegação principal" });
  (await nav.isVisible()) ? ok("320px: Menu abre a navegação") : fail("menu mobile", "navegação não abriu");
  await page.screenshot({ path: new URL("menu-320.png", OUT).pathname.slice(1) });
  await nav.getByRole("link").first().focus();
  await page.keyboard.press("Escape");
  await page.waitForTimeout(100);
  const menuBack = await menu.evaluate((el) => el === document.activeElement);
  (!(await nav.isVisible()) && menuBack) ? ok("Esc fecha a navegação e devolve o foco ao Menu") : fail("menu mobile", `foco em ${await focused(page)}`);

  // calendário a 320px
  await open(page, "/formularios");
  await page.getByRole("button", { name: /calendário/i }).first().click();
  await page.getByRole("grid").waitFor();
  await page.waitForTimeout(200);
  const cal = await page.evaluate(() => {
    const g = document.querySelector("[role=grid]").closest("[role=dialog]") ?? document.querySelector("[role=grid]");
    const r = g.getBoundingClientRect();
    return { left: r.left, right: r.right, width: r.width, vw: innerWidth };
  });
  cal.left >= 0 && cal.right <= cal.vw ? ok(`calendário cabe em 320px (${Math.round(cal.width)}px)`) : fail("calendário", `fora da tela: ${JSON.stringify(cal)}`);
  await page.screenshot({ path: new URL("calendario-320.png", OUT).pathname.slice(1) });
  await page.keyboard.press("Escape");

  // toasts a 320px com --sticky-bottom
  await open(page, "/feedback");
  for (const name of ["Atenção", "Erro"]) await page.getByRole("button", { name, exact: true }).click();
  await page.waitForTimeout(300);
  const sticky = await page.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue("--sticky-bottom"));
  sticky ? ok(`--sticky-bottom = ${sticky.trim()}`) : fail("toast", "--sticky-bottom não definido");
  await page.screenshot({ path: new URL("toasts-320.png", OUT).pathname.slice(1) });
  await page.context().close();
}

await browser.close();

if (consoleErrors.length) {
  console.log("\n▶ erros de console");
  [...new Set(consoleErrors)].forEach((e) => fail("console", e));
}
writeFileSync(new URL("report.json", OUT), JSON.stringify({ problems }, null, 2));
console.log(`\n${problems.length ? `✗ ${problems.length} problema(s)` : "✓ nenhum problema"} · capturas em audit-out/`);
process.exit(problems.length ? 1 : 0);
