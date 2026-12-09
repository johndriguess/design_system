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
import { fileURLToPath } from "node:url";

const BASE = process.argv[2] ?? "http://localhost:5173";
const OUT = new URL("../audit-out/", import.meta.url);
mkdirSync(OUT, { recursive: true });
const shot = (name) => fileURLToPath(new URL(name, OUT));

// Mantenha em sincronia com `routes` em src/app.tsx.
const ROUTES = ["/", "/acoes", "/formularios", "/feedback", "/sobreposicoes", "/navegacao", "/dados", "/auditoria", "/inicio", "/faturas", "/faturas/1237", "/faturas/nova"];
const slug = (r) => (r === "/" ? "tokens" : r.slice(1).replaceAll("/", "-"));

const problems = [];
const fail = (where, msg) => { problems.push(`${where}: ${msg}`); console.log(`  ✗ [${where}] ${msg}`); };
const ok = (msg) => console.log(`  ✓ ${msg}`);

const url = (route, q = {}) => `${BASE}/?${new URLSearchParams(q)}#${route}`;

async function open(page, route, q) {
  // about:blank antes: um goto que só muda o hash não recarrega (sobreposições ficariam abertas)
  await page.goto("about:blank");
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
  page.on("console", (m) => {
    // erros e avisos (o React e o React Aria avisam em dev com console.warn)
    if (m.type() === "error" || m.type() === "warning") consoleErrors.push(`${m.type()} ${page.url()}: ${m.text()}`);
  });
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
  // tipografia em avaliação
  { width: 1280, theme: "light", brand: "padrao", extra: { font: "public", htrack: "0", band: "1" } },
  { width: 1280, theme: "dark", brand: "padrao", extra: { font: "plex" } },
  { width: 320, theme: "light", brand: "b", extra: { font: "atkinson", htrack: "0", band: "1" } },
];
for (const c of combos) {
  const tag = c.extra ? "-" + Object.entries(c.extra).map(([k, v]) => `${k}-${v}`).join("-") : "";
  console.log(`\n▶ ${c.width}px, tema ${c.theme}, marca ${c.brand}${tag}`);
  const page = await newPage({ viewport: { width: c.width, height: 900 } });
  for (const route of ROUTES) {
    const where = `${slug(route)} ${c.width} ${c.theme} ${c.brand}${tag}`;
    await open(page, route, { theme: c.theme, brand: c.brand, ...c.extra });
    await checkPage(page, where);
    if (route === "/auditoria") {
      await page.waitForFunction(() => window.__contrast?.length > 0);
      const contrast = await page.evaluate(() => window.__contrast);
      const bad = contrast.filter((r) => !r.pass);
      if (bad.length) bad.forEach((r) => fail(where, `contraste ${r.fg} sobre ${r.bg}: ${r.ratio}:1 < ${r.min}:1`));
      else ok(`contraste: ${contrast.length} pares passam`);
    }
    await page.screenshot({ path: shot(`${slug(route)}-${c.width}-${c.theme}-${c.brand}${tag}.png`), fullPage: true });
  }
  await page.context().close();
}

// 2. Densidade compacta, espaçamento de texto e cores forçadas
console.log("\n▶ densidade compacta");
{
  const page = await newPage({ viewport: { width: 1280, height: 900 } });
  await open(page, "/dados", { density: "compact" });
  await checkPage(page, "dados compacta");
  await page.screenshot({ path: shot("dados-compacta.png"), fullPage: true });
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
    if (width === 320) await page.screenshot({ path: shot(`${slug(route)}-espacamento-320.png`), fullPage: true });
  }
  await page.context().close();
}
console.log("\n▶ cores forçadas (forced-colors: active)");
{
  const page = await newPage({ viewport: { width: 1280, height: 900 }, forcedColors: "active" });
  for (const route of ["/acoes", "/formularios", "/feedback", "/dados"]) {
    await open(page, route);
    await page.screenshot({ path: shot(`${slug(route)}-forced.png`), fullPage: true });
  }
  ok("capturas em audit-out/*-forced.png. Atenção: a emulação do Chromium só liga a media query (as variantes forced-colors:), não troca as cores pelas do sistema. O teste real é no Windows com um tema de contraste.");
  await page.context().close();
}

// 2b. Sobreposições ABERTAS: axe e captura de cada uma (as páginas acima só veem o estado fechado)
const overlays = [
  { name: "menu", route: "/acoes", open: async (p) => { await p.getByRole("button", { name: "Ações", exact: true }).focus(); await p.keyboard.press("Enter"); await p.getByRole("menu").waitFor(); await p.keyboard.press("ArrowDown"); } },
  { name: "popover", route: "/acoes", open: async (p) => { await p.getByRole("button", { name: "Renomear" }).click(); await p.getByRole("dialog").waitFor(); } },
  { name: "tooltip", route: "/acoes", open: async (p) => { await p.getByRole("button", { name: "Editar", exact: true }).focus(); await p.keyboard.press("Tab"); await p.getByRole("tooltip").waitFor(); } },
  { name: "ajustes", wideOnly: true, route: "/", open: async (p) => { await p.getByRole("button", { name: "Ajustes", exact: true }).click(); await p.getByRole("dialog", { name: "Ajustes de teste" }).waitFor(); } },
  { name: "combobox", route: "/formularios", open: async (p) => { const c = p.getByRole("combobox", { name: /Banco/ }); await c.focus(); await p.keyboard.type("ba"); await p.getByRole("listbox").waitFor(); await p.keyboard.press("ArrowDown"); } },
  { name: "calendario", route: "/formularios", open: async (p) => { await p.getByRole("button", { name: "Escolher data no calendário" }).click(); await p.getByRole("grid").waitFor(); } },
  { name: "dialog", route: "/sobreposicoes", open: async (p) => { await p.getByRole("button", { name: "Editar cliente" }).click(); await p.getByRole("dialog").waitFor(); } },
  { name: "alertdialog", route: "/sobreposicoes", open: async (p) => { await p.getByRole("button", { name: "Excluir projeto" }).click(); await p.getByRole("alertdialog").waitFor(); } },
  { name: "drawer", route: "/sobreposicoes", open: async (p) => { await p.getByRole("button", { name: "Filtros" }).click(); await p.getByRole("dialog", { name: "Filtros" }).waitFor(); } },
  { name: "sessao", route: "/sobreposicoes", open: async (p) => { await p.getByRole("button", { name: "Simular sessão expirando" }).click(); await p.getByRole("alertdialog").waitFor({ timeout: 6000 }); } },
];
for (const c of [{ width: 1280, theme: "light", brand: "padrao" }, { width: 1280, theme: "dark", brand: "b" }, { width: 320, theme: "dark", brand: "padrao" }]) {
  console.log(`\n▶ sobreposições abertas (${c.width}px, ${c.theme}, ${c.brand})`);
  const page = await newPage({ viewport: { width: c.width, height: 900 } });
  for (const o of overlays) {
    if (o.wideOnly && c.width < 640) continue; // < sm o "Ajustes" é um link (actionsCompact)
    const where = `${o.name} aberto ${c.width} ${c.theme} ${c.brand}`;
    await open(page, o.route, { theme: c.theme, brand: c.brand });
    try { await o.open(page); } catch (e) { fail(where, `não abriu: ${e.message.split("\n")[0]}`); continue; }
    await page.waitForTimeout(350);
    const res = await new AxeBuilder({ page }).withTags(["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa", "best-practice"]).analyze();
    // region: o conteúdo do top layer (toasts, popovers) fica fora de landmarks por definição
    // combobox: com a lista aberta o React Aria esconde o resto da página (aria-hidden) de propósito (combobox.md)
    const expected = o.name === "combobox" ? ["aria-hidden-focus", "page-has-heading-one"] : [];
    for (const v of res.violations.filter((v) => v.id !== "region" && !expected.includes(v.id))) {
      fail(where, `axe ${v.id} (${v.impact}): ${v.help} → ${v.nodes.slice(0, 3).map((n) => n.target.join(" ")).join(" | ")}`);
    }
    const overflow = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    if (overflow > 0) fail(where, `rolagem horizontal de ${overflow}px`);
    await page.screenshot({ path: shot(`aberto-${o.name}-${c.width}-${c.theme}-${c.brand}.png`) });
  }
  ok("sobreposições conferidas");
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
  await page.click("nav a[href='#/feedback']");
  await page.waitForTimeout(200);
  const routeFocus = await page.evaluate(() => document.activeElement?.tagName);
  routeFocus === "H1" ? ok("troca de rota foca o h1") : fail("rota", `foco em ${routeFocus}`);
  const title = await page.title();
  title.startsWith("Feedback") ? ok(`document.title = "${title}"`) : fail("rota", `document.title = "${title}"`);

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
  await page.screenshot({ path: shot("toasts-1280.png") });

  // Sidebar: submenu e modo recolhido
  await open(page, "/acoes");
  const parent = page.getByRole("button", { name: "Navegação e dados" });
  const exp0 = await parent.getAttribute("aria-expanded");
  await parent.click();
  const exp1 = await parent.getAttribute("aria-expanded");
  const child = page.getByRole("navigation", { name: "Navegação principal" }).getByRole("link", { name: "Dados" });
  exp0 === "false" && exp1 === "true" && (await child.isVisible()) ? ok("submenu da Sidebar abre (aria-expanded)") : fail("sidebar", `aria-expanded ${exp0} → ${exp1}`);
  await page.getByRole("button", { name: "Recolher" }).click();
  const width = await page.getByRole("navigation", { name: "Navegação principal" }).evaluate((n) => n.getBoundingClientRect().width);
  width <= 64 ? ok(`Sidebar recolhida (${width}px)`) : fail("sidebar", `largura recolhida ${width}px`);
  await page.screenshot({ path: shot("sidebar-recolhida.png") });
  await page.getByRole("button", { name: "Navegação e dados" }).click();
  const expanded = await page.getByRole("navigation", { name: "Navegação principal" }).evaluate((n) => n.getBoundingClientRect().width);
  expanded > 64 ? ok("item pai na Sidebar recolhida expande a navegação") : fail("sidebar", "item pai não expandiu a Sidebar recolhida");
  const issues = await new AxeBuilder({ page }).include("nav").analyze();
  issues.violations.forEach((v) => fail("sidebar", `axe ${v.id}: ${v.help}`));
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
  await page.screenshot({ path: shot("menu-320.png") });
  await nav.getByRole("link").first().focus();
  await page.keyboard.press("Escape");
  await page.waitForTimeout(100);
  const menuBack = await menu.evaluate((el) => el === document.activeElement);
  (!(await nav.isVisible()) && menuBack) ? ok("Esc fecha a navegação e devolve o foco ao Menu") : fail("menu mobile", `foco em ${await focused(page)}`);

  // busca no mobile (painel da Topbar)
  await open(page, "/acoes");
  await page.getByRole("button", { name: /Buscar/ }).first().click();
  await page.waitForTimeout(150);
  const searchFocus = await page.evaluate(() => document.activeElement?.id);
  searchFocus === "busca-global" ? ok("320px: botão de busca abre o painel e foca o campo") : fail("busca mobile", `foco em ${searchFocus}`);
  await page.screenshot({ path: shot("busca-320.png") });
  await page.keyboard.press("Escape");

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
  await page.screenshot({ path: shot("calendario-320.png") });
  await page.keyboard.press("Escape");

  // toasts a 320px com --sticky-bottom
  await open(page, "/feedback");
  for (const name of ["Atenção", "Erro"]) await page.getByRole("button", { name, exact: true }).click();
  await page.waitForTimeout(300);
  const sticky = await page.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue("--sticky-bottom"));
  sticky ? ok(`--sticky-bottom = ${sticky.trim()}`) : fail("toast", "--sticky-bottom não definido");
  await page.screenshot({ path: shot("toasts-320.png") });
  await page.context().close();
}

await browser.close();

if (consoleErrors.length) {
  console.log("\n▶ erros e avisos de console");
  [...new Set(consoleErrors)].forEach((e) => fail("console", e));
}
writeFileSync(new URL("report.json", OUT), JSON.stringify({ problems }, null, 2));
console.log(`\n${problems.length ? `✗ ${problems.length} problema(s)` : "✓ nenhum problema"} · capturas em audit-out/`);
process.exit(problems.length ? 1 : 0);
