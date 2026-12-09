// Tela de produto "Visão geral": o topo mostra o que exige ação (§14, regra 26),
// depois números com contexto e a evolução da receita. Sem saudação, sem métrica de vaidade.
import { Plus } from "lucide-react";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { Table } from "../ds/table";
import { Button, ButtonLink } from "../ds/button";
import { BarList, ChartFrame } from "../ds/chart";
import { useToast } from "../ds/toast";
import { brl } from "../demo";
import { HOJE, dataBr, diasEntre, faturas, plural } from "./invoice-data";
import { Resumo } from "./invoices";

const mesesReceita = [
  { id: "2026-09", label: "Setembro" },
  { id: "2026-10", label: "Outubro" },
  { id: "2026-11", label: "Novembro" },
  { id: "2026-12", label: "Dezembro (até dia 9)" },
];

export function OverviewPage() {
  const toast = useToast();
  const atrasadas = faturas
    .filter((f) => f.status === "Atrasada")
    .sort((a, b) => (a.vencimento < b.vencimento ? -1 : 1));
  const proximas = faturas
    .filter((f) => f.status === "Em aberto" && diasEntre(HOJE, f.vencimento) <= 7)
    .sort((a, b) => (a.vencimento < b.vencimento ? -1 : 1));
  const receita = mesesReceita.map((m) => ({
    id: m.id,
    label: m.label,
    value: faturas.filter((f) => f.pagaEm?.startsWith(m.id)).reduce((s, f) => s + f.valor, 0),
  }));

  return (
    <>
      <PageHeader
        title="Visão geral"
        description="Faturamento até hoje, 09/12/2026."
        actions={<ButtonLink href="#/faturas/nova" variant="primary" iconStart={<Plus />}>Criar fatura</ButtonLink>}
      />

      <Section
        heading="Precisa de atenção"
        headingSize="xl"
        description={`${plural(atrasadas.length, "fatura atrasada", "faturas atrasadas")}, da mais antiga para a mais recente.`}
        actions={<ButtonLink href="#/faturas" variant="ghost" size="sm">Ver todas as faturas</ButtonLink>}
      >
        <Table
          caption="Faturas atrasadas"
          hideCaption
          rows={atrasadas}
          getRowId={(f) => f.id}
          columns={[
            {
              key: "id", header: "Fatura", rowHeader: true,
              cell: (f) => <a href={`#/faturas/${f.id}`} className="font-medium text-link underline underline-offset-2">{f.id}</a>,
            },
            { key: "cliente", header: "Cliente", cell: (f) => f.cliente.nome },
            {
              key: "atraso", header: "Atraso",
              cell: (f) => <span className="text-danger-fg">{plural(diasEntre(f.vencimento, HOJE), "dia", "dias")}</span>,
            },
            { key: "valor", header: "Valor", align: "end", cell: (f) => <span className="tabular-nums">{brl.format(f.valor)}</span> },
            {
              key: "acao", header: "Ação", hideHeader: true, align: "end",
              cell: (f) => (
                <Button size="sm" onClick={() => toast.show({ message: `Lembrete enviado para ${f.cliente.email}` })}>
                  Enviar lembrete<span className="sr-only"> da fatura {f.id}</span>
                </Button>
              ),
            },
          ]}
        />
      </Section>

      <Resumo />

      <div className="grid items-start gap-8 xl:grid-cols-2">
        <ChartFrame
            title="Receita recebida por mês"
            description="Soma das faturas pagas em cada mês. Dezembro ainda está no começo."
            table={{
              columns: [
                { key: "label", header: "Mês", cell: (r) => r.label, rowHeader: true },
                { key: "value", header: "Recebido", cell: (r) => brl.format(r.value), align: "end" },
              ],
              rows: receita,
              getRowId: (r) => r.id,
            }}
          >
            <BarList items={receita} format={(v) => brl.format(v)} sort={false} />
          </ChartFrame>

        <Section heading="Vencem nos próximos 7 dias" headingSize="xl" description={brl.format(proximas.reduce((s, f) => s + f.valor, 0)) + " no total."}>
          {proximas.length ? (
            <ul role="list" className="divide-y divide-line-subtle rounded-container border border-line-subtle bg-surface">
              {proximas.map((f) => {
                const d = diasEntre(HOJE, f.vencimento);
                return (
                  <li key={f.id} className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 px-(--space-card) py-3 text-sm">
                    <div className="flex min-w-0 flex-col">
                      <a href={`#/faturas/${f.id}`} className="font-medium text-link underline underline-offset-2">
                        Fatura {f.id}<span className="sr-only">, {f.cliente.nome}</span>
                      </a>
                      <span className="text-fg-secondary" aria-hidden="true">{f.cliente.nome}</span>
                    </div>
                    <div className="flex flex-col items-end">
                      <span className="text-fg tabular-nums">{brl.format(f.valor)}</span>
                      <span className="text-fg-secondary tabular-nums">
                        {d === 0 ? "vence hoje" : `${dataBr(f.vencimento)}, em ${plural(d, "dia", "dias")}`}
                      </span>
                    </div>
                  </li>
                );
              })}
            </ul>
          ) : (
            <p className="text-sm text-fg-secondary">Nenhuma fatura vence nos próximos 7 dias.</p>
          )}
        </Section>
      </div>
    </>
  );
}
