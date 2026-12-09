// Tela de produto "Faturas" (listagem e detalhe): avalia o DS com conteúdo real,
// não componentes isolados. Dados fictícios e determinísticos; "hoje" é fixo.
import { useEffect, useMemo, useState, type ReactNode } from "react";
import { Copy, Download, Plus, Search } from "lucide-react";
import { PageHeader } from "../ds/page-header";
import { Breadcrumb } from "../ds/breadcrumb";
import { Section } from "../ds/heading";
import { Table, type Column, type SortState } from "../ds/table";
import { Badge, type BadgeTone } from "../ds/badge";
import { Button, ButtonLink } from "../ds/button";
import { DropdownMenu, MenuItem } from "../ds/dropdown-menu";
import { EmptyState } from "../ds/empty-state";
import { FormField } from "../ds/form-field";
import { Input } from "../ds/input";
import { Select } from "../ds/select";
import { Pagination } from "../ds/pagination";
import { Card } from "../ds/card";
import { useToast } from "../ds/toast";
import { useHashPath } from "../router";
import { brl } from "../demo";

/* ----------------------------------------------------------------------------
   Dados
   ---------------------------------------------------------------------------- */
const HOJE = "2026-12-09";
type Status = "Paga" | "Em aberto" | "Atrasada";

interface Cliente { nome: string; cnpj: string; email: string; cidade: string }
interface Fatura {
  id: string; cliente: Cliente; emissao: string; vencimento: string; valor: number;
  status: Status; pagaEm?: string; forma: "Boleto" | "Pix";
}

const clientes: Cliente[] = [
  { nome: "Padaria Estrela Ltda.", cnpj: "12.345.678/0001-90", email: "financeiro@padariaestrela.com.br", cidade: "Campinas, SP" },
  { nome: "Oficina Rodrigues", cnpj: "23.456.789/0001-01", email: "contato@oficinarodrigues.com.br", cidade: "Belo Horizonte, MG" },
  { nome: "Clínica Bem Viver", cnpj: "34.567.890/0001-12", email: "adm@clinicabemviver.com.br", cidade: "Curitiba, PR" },
  { nome: "Mercado São Jorge", cnpj: "45.678.901/0001-23", email: "compras@mercadosaojorge.com.br", cidade: "Salvador, BA" },
  { nome: "Escola Aprender", cnpj: "56.789.012/0001-34", email: "secretaria@escolaaprender.com.br", cidade: "Recife, PE" },
  { nome: "Farmácia Vida Plena", cnpj: "67.890.123/0001-45", email: "financeiro@vidaplena.com.br", cidade: "Porto Alegre, RS" },
  { nome: "Construtora Alicerce S.A.", cnpj: "78.901.234/0001-56", email: "contas@alicerce.com.br", cidade: "São Paulo, SP" },
  { nome: "Pet Shop Amigo Fiel", cnpj: "89.012.345/0001-67", email: "amigofiel@petshop.com.br", cidade: "Goiânia, GO" },
  { nome: "Estúdio Movimento Pilates", cnpj: "90.123.456/0001-78", email: "ola@estudiomovimento.com.br", cidade: "Florianópolis, SC" },
  { nome: "Transportadora Rota Sul", cnpj: "01.234.567/0001-89", email: "faturas@rotasul.com.br", cidade: "Joinville, SC" },
  { nome: "Restaurante Sabor da Terra", cnpj: "11.222.333/0001-44", email: "gerencia@sabordaterra.com.br", cidade: "Fortaleza, CE" },
  { nome: "Contabilidade Exata", cnpj: "22.333.444/0001-55", email: "atendimento@exata.cnt.br", cidade: "Ribeirão Preto, SP" },
];

const iso = (t: number) => new Date(t).toISOString().slice(0, 10);
const tempo = (d: string) => Date.UTC(+d.slice(0, 4), +d.slice(5, 7) - 1, +d.slice(8, 10));
const somaDias = (d: string, n: number) => iso(tempo(d) + n * 86_400_000);
const diasEntre = (a: string, b: string) => Math.round((tempo(b) - tempo(a)) / 86_400_000);
const dataBr = (d: string) => d.split("-").reverse().join("/");

/** Gerador pseudoaleatório com semente: a mesma lista em todo carregamento e na auditoria. */
function gerador(semente: number) {
  let s = semente;
  return () => ((s = (s * 1_103_515_245 + 12_345) % 2_147_483_648) / 2_147_483_648);
}

const faturas: Fatura[] = (() => {
  const r = gerador(7);
  return Array.from({ length: 48 }, (_, i) => {
    const emissao = somaDias("2026-09-01", Math.floor(i * 2.1) + Math.floor(r() * 2));
    const vencimento = somaDias(emissao, [10, 15, 30][Math.floor(r() * 3)]);
    const valor = Math.round((300 + r() * 9_700) * 100) / 100;
    const vencida = vencimento < HOJE;
    const paga = vencida ? r() < 0.82 : r() < 0.15;
    const status: Status = paga ? "Paga" : vencida ? "Atrasada" : "Em aberto";
    const pagaEm = paga ? somaDias(vencimento, -Math.floor(r() * 6)) : undefined;
    return {
      id: String(1201 + i), cliente: clientes[Math.floor(r() * clientes.length)], emissao, vencimento, valor, status,
      pagaEm: pagaEm && pagaEm > HOJE ? HOJE : pagaEm, forma: r() < 0.6 ? "Pix" : "Boleto",
    };
  });
})();

const tom: Record<Status, BadgeTone> = { Paga: "success", "Em aberto": "info", Atrasada: "danger" };
const meses = [
  { id: "2026-12", label: "Dezembro de 2026" },
  { id: "2026-11", label: "Novembro de 2026" },
  { id: "2026-10", label: "Outubro de 2026" },
  { id: "2026-09", label: "Setembro de 2026" },
];
const POR_PAGINA = 12;
const plural = (n: number, um: string, varios: string) => `${n} ${n === 1 ? um : varios}`;

/* ----------------------------------------------------------------------------
   Roteamento interno: #/faturas, #/faturas?pagina=2, #/faturas/1235
   ---------------------------------------------------------------------------- */
export function InvoicesPage() {
  const path = useHashPath();
  const [base, query = ""] = path.split("?");
  const id = base.split("/")[2];
  if (id) return <InvoiceDetail id={id} />;
  const pagina = Number(new URLSearchParams(query).get("pagina")) || 1;
  return <InvoiceList pagina={pagina} />;
}

const trilha = (extra?: string) => (
  <Breadcrumb
    items={[
      { label: "Faturamento", href: "#/faturas" },
      { label: "Faturas", href: extra ? "#/faturas" : undefined },
      ...(extra ? [{ label: extra }] : []),
    ]}
  />
);

/* ----------------------------------------------------------------------------
   Listagem
   ---------------------------------------------------------------------------- */
function Resumo() {
  const doMes = faturas.filter((f) => f.vencimento.startsWith("2026-12"));
  const abertas = faturas.filter((f) => f.status === "Em aberto");
  const atrasadas = faturas.filter((f) => f.status === "Atrasada");
  const maisAntiga = atrasadas.reduce((m, f) => Math.max(m, diasEntre(f.vencimento, HOJE)), 0);
  const recebidoDez = faturas.filter((f) => f.pagaEm?.startsWith("2026-12"));
  const recebidoNov = faturas.filter((f) => f.pagaEm?.startsWith("2026-11"));
  const total = (l: Fatura[]) => l.reduce((s, f) => s + f.valor, 0);
  const pagas = faturas.filter((f) => f.pagaEm);
  const prazo = Math.round(pagas.reduce((s, f) => s + diasEntre(f.emissao, f.pagaEm!), 0) / pagas.length);
  const dia = Number(HOJE.slice(8));

  const itens: { termo: string; valor: string; contexto: ReactNode; alerta?: boolean }[] = [
    { termo: "A receber", valor: brl.format(total(abertas)), contexto: `${plural(abertas.length, "fatura", "faturas")} dentro do prazo` },
    {
      termo: "Atrasado", valor: brl.format(total(atrasadas)), alerta: atrasadas.length > 0,
      contexto: `${plural(atrasadas.length, "fatura", "faturas")}; a mais antiga venceu há ${maisAntiga} dias`,
    },
    {
      termo: "Recebido em dezembro", valor: brl.format(total(recebidoDez)),
      contexto: `Até o dia ${dia}. Novembro inteiro: ${brl.format(total(recebidoNov))}`,
    },
    { termo: "Prazo médio de recebimento", valor: `${prazo} dias`, contexto: `Da emissão ao pagamento, ${plural(pagas.length, "fatura paga", "faturas pagas")}` },
  ];

  return (
    <Section heading="Resumo" hideHeading>
      <p className="sr-only">{doMes.length} faturas vencem em dezembro.</p>
      <dl className="grid rounded-container border border-line-subtle bg-surface sm:grid-cols-2 xl:grid-cols-4">
        {itens.map((it, i) => (
          <div
            key={it.termo}
            className={[
              "flex flex-col gap-1 p-(--space-card)",
              i > 0 && "border-t border-line-subtle",
              i === 1 && "sm:border-t-0 sm:border-l",
              i === 2 && "xl:border-t-0 xl:border-l",
              i === 3 && "sm:border-l",
            ].filter(Boolean).join(" ")}
          >
            <dt className="text-sm text-fg-secondary">{it.termo}</dt>
            <dd className={`text-2xl font-semibold tabular-nums ${it.alerta ? "text-danger-fg" : "text-fg"}`}>{it.valor}</dd>
            <dd className="text-sm text-fg-secondary">{it.contexto}</dd>
          </div>
        ))}
      </dl>
    </Section>
  );
}

function InvoiceList({ pagina }: { pagina: number }) {
  const toast = useToast();
  const [busca, setBusca] = useState("");
  const [status, setStatus] = useState<"" | Status>("");
  const [mes, setMes] = useState("");
  const [sort, setSort] = useState<SortState>({ key: "vencimento", direction: "descending" });
  const [selected, setSelected] = useState<Set<string>>(new Set());

  const filtradas = useMemo(() => {
    const q = busca.trim().toLowerCase();
    const l = faturas.filter((f) =>
      (!q || f.id.includes(q) || f.cliente.nome.toLowerCase().includes(q)) &&
      (!status || f.status === status) &&
      (!mes || f.vencimento.startsWith(mes)),
    );
    const chave = (f: Fatura) => (sort.key === "cliente" ? f.cliente.nome : sort.key === "valor" ? f.valor : f.vencimento);
    l.sort((a, b) => (chave(a) < chave(b) ? -1 : chave(a) > chave(b) ? 1 : 0));
    return sort.direction === "ascending" ? l : l.reverse();
  }, [busca, status, mes, sort]);

  // Filtro novo volta para a página 1
  const filtrosAtivos = Boolean(busca || status || mes);
  useEffect(() => {
    if (pagina !== 1) location.hash = "#/faturas";
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [busca, status, mes]);

  const paginas = Math.max(1, Math.ceil(filtradas.length / POR_PAGINA));
  const atual = Math.min(pagina, paginas);
  const linhas = filtradas.slice((atual - 1) * POR_PAGINA, atual * POR_PAGINA);
  const de = filtradas.length ? (atual - 1) * POR_PAGINA + 1 : 0;
  const ate = (atual - 1) * POR_PAGINA + linhas.length;

  const acao = (texto: string) => toast.show({ message: texto });

  const columns: Column<Fatura>[] = [
    {
      key: "id", header: "Fatura", rowHeader: true,
      cell: (f) => <a href={`#/faturas/${f.id}`} className="font-medium text-link underline underline-offset-2">{f.id}</a>,
    },
    {
      key: "cliente", header: "Cliente", sortable: true,
      cell: (f) => (
        <div className="flex flex-col">
          <span className="text-fg">{f.cliente.nome}</span>
          <span className="text-xs text-fg-secondary tabular-nums">{f.cliente.cnpj}</span>
        </div>
      ),
    },
    { key: "emissao", header: "Emissão", cell: (f) => <span className="tabular-nums">{dataBr(f.emissao)}</span> },
    {
      key: "vencimento", header: "Vencimento", sortable: true,
      cell: (f) => {
        const d = diasEntre(HOJE, f.vencimento);
        return (
          <div className="flex flex-col">
            <span className="tabular-nums">{dataBr(f.vencimento)}</span>
            {f.status === "Atrasada" && <span className="text-xs text-danger-fg">venceu há {plural(-d, "dia", "dias")}</span>}
            {f.status === "Em aberto" && <span className="text-xs text-fg-secondary">{d === 0 ? "vence hoje" : `em ${plural(d, "dia", "dias")}`}</span>}
            {f.status === "Paga" && <span className="text-xs text-fg-secondary">paga em {dataBr(f.pagaEm!)}</span>}
          </div>
        );
      },
    },
    { key: "valor", header: "Valor", align: "end", sortable: true, cell: (f) => <span className="tabular-nums">{brl.format(f.valor)}</span> },
    { key: "status", header: "Status", cell: (f) => <Badge tone={tom[f.status]}>{f.status}</Badge> },
    {
      key: "acoes", header: "Ações", hideHeader: true, align: "end",
      cell: (f) => (
        <DropdownMenu iconLabel="Ações" context={`fatura ${f.id}`} placement="bottom end" size="sm" onAction={(a) => acao(`${a}: fatura ${f.id}`)}>
          <MenuItem id="Baixar PDF">Baixar PDF</MenuItem>
          {f.status !== "Paga" && <MenuItem id="Enviar lembrete">Enviar lembrete</MenuItem>}
          {f.status !== "Paga" && <MenuItem id="Registrar pagamento">Registrar pagamento</MenuItem>}
          <MenuItem id="Cancelar fatura" tone="danger">Cancelar fatura</MenuItem>
        </DropdownMenu>
      ),
    },
  ];

  return (
    <>
      <PageHeader
        title="Faturas"
        breadcrumb={trilha()}
        description="Emita, acompanhe e cobre as faturas dos seus clientes."
        meta={<><span>Atualizado hoje, 09/12/2026, às 08:30</span><span>{plural(faturas.length, "fatura", "faturas")} desde setembro</span></>}
        actions={
          <>
            <Button variant="primary" iconStart={<Plus />} onClick={() => acao("Criar fatura (demonstração)")}>Criar fatura</Button>
            <Button iconStart={<Download />} onClick={() => acao("Exportação em CSV iniciada (demonstração)")}>Exportar</Button>
          </>
        }
      />

      <Resumo />

      <Section heading="Lista de faturas" hideHeading>
        <form
          role="search"
          aria-label="Filtrar faturas"
          className="grid gap-4 sm:grid-cols-2 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)_minmax(0,1fr)_auto] lg:items-end"
          onSubmit={(e) => e.preventDefault()}
        >
          <FormField label="Buscar">
            <Input type="search" value={busca} onChange={(e) => setBusca(e.target.value)} placeholder="Cliente ou número da fatura" prefix={<Search />} />
          </FormField>
          <FormField label="Status">
            <Select placeholder={null} value={status} onChange={(e) => setStatus(e.target.value as "" | Status)}>
              <option value="">Todos</option>
              <option value="Em aberto">Em aberto</option>
              <option value="Atrasada">Atrasada</option>
              <option value="Paga">Paga</option>
            </Select>
          </FormField>
          <FormField label="Vencimento">
            <Select placeholder={null} value={mes} onChange={(e) => setMes(e.target.value)}>
              <option value="">Todos os meses</option>
              {meses.map((m) => <option key={m.id} value={m.id}>{m.label}</option>)}
            </Select>
          </FormField>
          <Button
            variant="ghost"
            disabled={!filtrosAtivos}
            onClick={() => { setBusca(""); setStatus(""); setMes(""); }}
          >
            Limpar filtros
          </Button>
        </form>

        {selected.size > 0 && (
          <div className="flex flex-wrap items-center gap-3 rounded-container border border-line-subtle bg-surface px-4 py-2">
            <span className="text-sm font-medium text-fg">{plural(selected.size, "fatura selecionada", "faturas selecionadas")}</span>
            <Button size="sm" onClick={() => acao(`Lembrete enviado para ${selected.size} cliente(s)`)}>Enviar lembrete</Button>
            <Button size="sm" onClick={() => acao(`${selected.size} PDF(s) em preparo`)}>Baixar PDFs</Button>
            <Button size="sm" variant="ghost" onClick={() => setSelected(new Set())}>Limpar seleção</Button>
          </div>
        )}

        <Table
          caption="Faturas"
          hideCaption
          columns={columns}
          rows={linhas}
          getRowId={(f) => f.id}
          getRowLabel={(f) => `fatura ${f.id}`}
          sort={sort}
          onSortChange={setSort}
          selected={selected}
          onSelectedChange={setSelected}
          empty={<EmptyState title="Nenhuma fatura encontrada" description="Mude a busca ou os filtros." />}
        />

        <div className="flex flex-wrap items-center justify-between gap-4">
          <p className="text-sm text-fg-secondary tabular-nums">
            {filtradas.length ? `Mostrando ${de}–${ate} de ${plural(filtradas.length, "fatura", "faturas")}` : "Nenhuma fatura"}
          </p>
          <Pagination page={atual} pageCount={paginas} getHref={(p) => (p === 1 ? "#/faturas" : `#/faturas?pagina=${p}`)} />
        </div>
      </Section>
    </>
  );
}

/* ----------------------------------------------------------------------------
   Detalhe
   ---------------------------------------------------------------------------- */
function Dados({ itens }: { itens: [string, ReactNode][] }) {
  return (
    <dl className="flex flex-col gap-3 text-sm">
      {itens.map(([t, v]) => (
        <div key={t} className="flex flex-col gap-0.5">
          <dt className="text-fg-secondary">{t}</dt>
          <dd className="text-fg wrap-anywhere">{v}</dd>
        </div>
      ))}
    </dl>
  );
}

function InvoiceDetail({ id }: { id: string }) {
  const toast = useToast();
  const f = faturas.find((x) => x.id === id);

  if (!f) {
    return (
      <>
        <PageHeader title="Fatura não encontrada" breadcrumb={trilha(`Fatura ${id}`)} />
        <EmptyState
          title={`Não existe fatura com o número ${id}`}
          description="Confira o número ou volte para a lista."
          actions={<ButtonLink href="#/faturas">Ver todas as faturas</ButtonLink>}
        />
      </>
    );
  }

  const atraso = f.status === "Atrasada" ? diasEntre(f.vencimento, HOJE) : 0;
  const itens = [
    { id: "plano", descricao: "Plano Profissional (mensalidade)", qtd: 1, valor: Math.round(f.valor * 0.7 * 100) / 100 },
    { id: "usuarios", descricao: "Usuários adicionais", qtd: 3, valor: Math.round(((f.valor * 0.2) / 3) * 100) / 100 },
  ];
  const parcial = itens.reduce((s, i) => s + i.qtd * i.valor, 0);
  itens.push({ id: "suporte", descricao: "Suporte prioritário", qtd: 1, valor: Math.round((f.valor - parcial) * 100) / 100 });
  const multa = atraso ? Math.round(f.valor * 0.02 * 100) / 100 : 0;
  const juros = atraso ? Math.round(f.valor * 0.01 * (atraso / 30) * 100) / 100 : 0;

  const historico: [string, string][] = [
    [f.emissao, "Fatura emitida"],
    [f.emissao, `Enviada por e-mail para ${f.cliente.email}`],
    [somaDias(f.emissao, 1), "Visualizada pelo cliente"],
    ...(f.status === "Atrasada" ? [[somaDias(f.vencimento, 3), "Lembrete automático de atraso enviado"] as [string, string]] : []),
    ...(f.pagaEm ? [[f.pagaEm, `Pagamento confirmado (${f.forma})`] as [string, string]] : []),
  ].filter(([d]) => d <= HOJE) as [string, string][];

  const linhaDigitavel = `23793.38128 6${f.id}0.000003 00000.${f.id}0 1 ${tempo(f.vencimento) / 86_400_000 - 10_000 + 1000}${String(Math.round(f.valor * 100)).padStart(10, "0")}`;

  return (
    <>
      <PageHeader
        title={`Fatura ${f.id}`}
        breadcrumb={trilha(`Fatura ${f.id}`)}
        meta={
          <>
            <Badge tone={tom[f.status]}>{f.status}</Badge>
            <span>Emitida em {dataBr(f.emissao)}</span>
            <span>Vence em {dataBr(f.vencimento)}</span>
            {atraso > 0 && <span className="text-danger-fg">{plural(atraso, "dia", "dias")} de atraso</span>}
          </>
        }
        actions={
          <>
            {f.status !== "Paga" && <Button variant="primary" onClick={() => toast.show({ message: `Pagamento registrado: fatura ${f.id} (demonstração)` })}>Registrar pagamento</Button>}
            {f.status !== "Paga" && <Button onClick={() => toast.show({ message: `Lembrete enviado para ${f.cliente.email}` })}>Enviar lembrete</Button>}
            <DropdownMenu label="Mais ações" placement="bottom end" onAction={(a) => toast.show({ message: `${a}: fatura ${f.id}` })}>
              <MenuItem id="Baixar PDF">Baixar PDF</MenuItem>
              <MenuItem id="Duplicar">Duplicar</MenuItem>
              <MenuItem id="Cancelar fatura" tone="danger">Cancelar fatura</MenuItem>
            </DropdownMenu>
          </>
        }
      />

      <div className="grid items-start gap-8 lg:grid-cols-[minmax(0,1fr)_20rem]">
        <div className="flex min-w-0 flex-col gap-8">
          <Section heading="Itens" headingSize="xl">
            <Table
              caption={`Itens da fatura ${f.id}`}
              hideCaption
              columns={[
                { key: "descricao", header: "Descrição", cell: (i) => i.descricao, rowHeader: true },
                { key: "qtd", header: "Qtd.", align: "end", cell: (i) => <span className="tabular-nums">{i.qtd}</span> },
                { key: "valor", header: "Valor unitário", align: "end", cell: (i) => <span className="tabular-nums">{brl.format(i.valor)}</span> },
                { key: "total", header: "Total", align: "end", cell: (i) => <span className="tabular-nums">{brl.format(i.qtd * i.valor)}</span> },
              ]}
              rows={itens}
              getRowId={(i) => i.id}
            />
            <dl className="ml-auto grid w-full max-w-sm grid-cols-[1fr_auto] gap-y-2 [&_dd]:pl-6 text-sm tabular-nums">
              <dt className="text-fg-secondary">Subtotal</dt><dd className="text-right text-fg">{brl.format(f.valor)}</dd>
              {atraso > 0 && <><dt className="text-fg-secondary">Multa (2%)</dt><dd className="text-right text-fg">{brl.format(multa)}</dd></>}
              {atraso > 0 && <><dt className="text-fg-secondary">Juros (1% ao mês, {atraso} dias)</dt><dd className="text-right text-fg">{brl.format(juros)}</dd></>}
              <dt className="border-t border-line-subtle pt-2 font-semibold text-fg">{atraso > 0 ? "Total atualizado" : "Total"}</dt>
              <dd className="border-t border-line-subtle pt-2 text-right font-semibold text-fg">{brl.format(f.valor + multa + juros)}</dd>
            </dl>
          </Section>

          <Section heading="Histórico" headingSize="xl">
            <ol role="list" className="divide-y divide-line-subtle rounded-container border border-line-subtle bg-surface">
              {historico.map(([d, texto], i) => (
                <li key={i} className="flex flex-col gap-1 px-(--space-card) py-3 text-sm sm:flex-row sm:gap-6">
                  <time dateTime={d} className="shrink-0 text-fg-secondary tabular-nums sm:w-24">{dataBr(d)}</time>
                  <span className="min-w-0 text-fg wrap-anywhere">{texto}</span>
                </li>
              ))}
            </ol>
          </Section>
        </div>

        <div className="flex min-w-0 flex-col gap-6">
          <Card title="Cliente" titleSize="lg">
            <Dados itens={[
              ["Razão social", f.cliente.nome],
              ["CNPJ", <span className="tabular-nums">{f.cliente.cnpj}</span>],
              ["E-mail de cobrança", f.cliente.email],
              ["Cidade", f.cliente.cidade],
            ]} />
          </Card>
          <Card title="Pagamento" titleSize="lg">
            <Dados itens={[
              ["Forma", f.forma],
              ...(f.pagaEm ? [["Pago em", dataBr(f.pagaEm)] as [string, ReactNode]] : []),
              ...(f.forma === "Boleto" && !f.pagaEm
                ? [["Linha digitável", <span className="font-mono text-xs break-all">{linhaDigitavel}</span>] as [string, ReactNode]]
                : []),
            ]} />
            {f.forma === "Boleto" && !f.pagaEm && (
              <Button size="sm" iconStart={<Copy />} onClick={() => toast.show({ message: "Linha digitável copiada (demonstração)" })}>
                Copiar linha digitável
              </Button>
            )}
          </Card>
        </div>
      </div>
    </>
  );
}
