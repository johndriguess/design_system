import { useMemo, useState } from "react";
import { clsx } from "clsx";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { Table, type Column, type SortState } from "../ds/table";
import { Badge, type BadgeTone } from "../ds/badge";
import { DropdownMenu, MenuItem } from "../ds/dropdown-menu";
import { EmptyState } from "../ds/empty-state";
import { Button } from "../ds/button";
import { Switch } from "../ds/switch";
import { BarList, ChartFrame, ChartLegend, type ChartSeries } from "../ds/chart";
import { Prose } from "../ds/prose";
import { useToast } from "../ds/toast";
import { brl, Demo, Row } from "../demo";

interface Fatura { id: string; cliente: string; vencimento: string; valor: number; status: "Paga" | "Em aberto" | "Atrasada" }

const faturas: Fatura[] = [
  { id: "1234", cliente: "Padaria Estrela Ltda.", vencimento: "2026-11-05", valor: 1200, status: "Paga" },
  { id: "1235", cliente: "Oficina Rodrigues", vencimento: "2026-11-12", valor: 860.5, status: "Atrasada" },
  { id: "1236", cliente: "Clínica Bem Viver", vencimento: "2026-12-03", valor: 4320, status: "Em aberto" },
  { id: "1237", cliente: "Mercado São Jorge", vencimento: "2026-12-10", valor: 2150.9, status: "Em aberto" },
  { id: "1238", cliente: "Escola Aprender", vencimento: "2026-10-28", valor: 9800, status: "Paga" },
];

const statusTone: Record<Fatura["status"], BadgeTone> = { Paga: "success", "Em aberto": "info", Atrasada: "danger" };
const dataBr = (iso: string) => iso.split("-").reverse().join("/");

const canais: ChartSeries[] = [
  { label: "Loja física", slot: 1 },
  { label: "Site", slot: 2 },
  { label: "Aplicativo", slot: 3 },
];
const trimestres = [
  { id: "t1", label: "1º tri", values: [42, 30, 12] },
  { id: "t2", label: "2º tri", values: [40, 34, 18] },
  { id: "t3", label: "3º tri", values: [38, 39, 25] },
  { id: "t4", label: "4º tri", values: [36, 44, 31] },
];
const chartBg = ["bg-chart-1", "bg-chart-2", "bg-chart-3"] as const;

/** Colunas agrupadas em HTML: exercita legenda, slots e marcas (4px no topo, 2px entre barras). */
function GroupedColumns() {
  const max = 50;
  return (
    <div aria-hidden="true" className="flex h-48 items-end gap-6 border-b border-line-control">
      {trimestres.map((t) => (
        <div key={t.id} className="flex h-full flex-1 flex-col justify-end gap-2">
          <div className="flex h-full items-end gap-px">
            {t.values.map((v, i) => (
              <div key={i} className={clsx("flex-1 rounded-t-indicator", chartBg[i])} style={{ height: `${(v / max) * 100}%` }} />
            ))}
          </div>
          <span className="text-center text-xs text-fg-secondary">{t.label}</span>
        </div>
      ))}
    </div>
  );
}

export function DataPage() {
  const toast = useToast();
  const [sort, setSort] = useState<SortState>({ key: "vencimento", direction: "ascending" });
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [empty, setEmpty] = useState(false);
  const [busy, setBusy] = useState(false);

  const rows = useMemo(() => {
    if (empty) return [];
    const sorted = [...faturas].sort((a, b) => {
      const k = sort.key as keyof Fatura;
      return a[k] < b[k] ? -1 : a[k] > b[k] ? 1 : 0;
    });
    return sort.direction === "ascending" ? sorted : sorted.reverse();
  }, [sort, empty]);

  const columns: Column<Fatura>[] = [
    { key: "id", header: "Fatura", cell: (r) => r.id, rowHeader: true, sortable: true },
    { key: "cliente", header: "Cliente", cell: (r) => r.cliente, sortable: true },
    { key: "vencimento", header: "Vencimento", cell: (r) => dataBr(r.vencimento), sortable: true },
    { key: "valor", header: "Valor", cell: (r) => brl.format(r.valor), align: "end", sortable: true },
    { key: "status", header: "Status", cell: (r) => <Badge tone={statusTone[r.status]}>{r.status}</Badge> },
    {
      key: "acoes", header: "Ações", hideHeader: true, align: "end",
      cell: (r) => (
        <DropdownMenu iconLabel="Ações" context={`fatura ${r.id}`} placement="bottom end" size="sm" onAction={(id) => toast.show({ message: `${id}: fatura ${r.id}` })}>
          <MenuItem id="Baixar PDF">Baixar PDF</MenuItem>
          <MenuItem id="Excluir" tone="danger">Excluir</MenuItem>
        </DropdownMenu>
      ),
    },
  ];

  const receita = [
    { id: "sp", label: "São Paulo", value: 184200 },
    { id: "rj", label: "Rio de Janeiro", value: 92750 },
    { id: "mg", label: "Minas Gerais", value: 61300 },
    { id: "pr", label: "Paraná", value: 40980 },
    { id: "ba", label: "Bahia com um nome de região bem longo para testar quebra", value: 18400 },
  ];

  return (
    <>
      <PageHeader title="Dados" description="Table, gráficos (ChartFrame, ChartLegend, BarList), Prose e títulos." />

      <Section heading="Table">
        <Demo title="Ordenação, seleção e ações por linha" note="Ordenar anuncia a nova ordem. A densidade compacta (Ajustes) reduz a altura das linhas.">
          <Row>
            <Switch label="Sem resultados" checked={empty} onChange={(e) => setEmpty(e.target.checked)} />
            <Switch label="Atualizando" checked={busy} onChange={(e) => setBusy(e.target.checked)} />
          </Row>
          {selected.size > 0 && (
            <Row>
              <span className="text-sm text-fg">{selected.size} selecionada(s)</span>
              <Button size="sm" onClick={() => setSelected(new Set())}>Limpar seleção</Button>
            </Row>
          )}
          <Table
            caption="Faturas de novembro e dezembro"
            description="Valores em reais. Faturas atrasadas venceram há mais de 5 dias."
            columns={columns}
            rows={rows}
            getRowId={(r) => r.id}
            getRowLabel={(r) => `fatura ${r.id}`}
            sort={sort}
            onSortChange={setSort}
            selected={selected}
            onSelectedChange={setSelected}
            busy={busy}
            empty={<EmptyState title="Nenhuma fatura encontrada" description="Mude os filtros ou o período." />}
          />
        </Demo>
      </Section>

      <Section heading="Gráficos">
        <Demo title="BarList (uma série)" note="Valores sempre visíveis, sem hover. A 320px, rótulo e valor ficam numa linha e a barra embaixo.">
          <ChartFrame
            title="Receita por estado em novembro"
            description="São Paulo concentra metade da receita; os demais estados somam a outra metade."
            table={{
              columns: [
                { key: "label", header: "Estado", cell: (r) => r.label, rowHeader: true },
                { key: "value", header: "Receita", cell: (r) => brl.format(r.value), align: "end" },
              ],
              rows: receita,
              getRowId: (r) => r.id,
            }}
          >
            <BarList items={receita} format={(v) => brl.format(v)} />
          </ChartFrame>
        </Demo>
        <Demo title="Várias séries com legenda" note="Três séries nas cores 1 a 3, legenda obrigatória e tabela equivalente.">
          <ChartFrame
            title="Vendas por canal em 2026"
            description="O site passou a loja física no 3º trimestre; o aplicativo cresceu em todos os trimestres."
            legend={<ChartLegend series={canais} />}
            table={{
              columns: [
                { key: "label", header: "Trimestre", cell: (r) => r.label, rowHeader: true },
                ...canais.map((c, i) => ({ key: c.label, header: `${c.label} (mil un.)`, cell: (r: (typeof trimestres)[number]) => r.values[i], align: "end" as const })),
              ],
              rows: trimestres,
              getRowId: (r) => r.id,
            }}
          >
            <GroupedColumns />
          </ChartFrame>
        </Demo>
      </Section>

      <Section heading="Texto longo">
        <Demo title="Prose">
          <Prose>
            <h4>Como funciona a cobrança</h4>
            <p>
              A fatura é emitida no primeiro dia útil do mês e enviada por e-mail. O pagamento pode ser feito por boleto ou
              Pix até a data de vencimento. <a href="#/dados">Veja as formas de pagamento</a>.
            </p>
            <ul>
              <li>Boleto: compensa em até 3 dias úteis.</li>
              <li>Pix: compensa na hora.</li>
            </ul>
            <p>Depois do vencimento, incidem multa de 2% e juros de 1% ao mês.</p>
          </Prose>
        </Demo>
      </Section>
    </>
  );
}
