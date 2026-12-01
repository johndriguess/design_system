import { useEffect, useState } from "react";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { Table, type Column } from "../ds/table";
import { Badge } from "../ds/badge";
import { Alert } from "../ds/alert";
import { Prose } from "../ds/prose";
import { useSettings } from "../settings";
import { SettingsForm } from "../settings-form";
import { measureContrast, type ContrastResult } from "../contrast";
import { Demo } from "../demo";

declare global {
  interface Window { __contrast?: ContrastResult[] }
}

const columns: Column<ContrastResult>[] = [
  {
    key: "fg", header: "Token", rowHeader: true,
    cell: (r) => (
      <span className="flex items-center gap-2 font-mono text-xs">
        <span aria-hidden="true" className="size-4 shrink-0 rounded-indicator border border-line" style={{ background: r.fgHex }} />
        {r.fg}
      </span>
    ),
  },
  {
    key: "bg", header: "Sobre",
    cell: (r) => (
      <span className="flex items-center gap-2 font-mono text-xs">
        <span aria-hidden="true" className="size-4 shrink-0 rounded-indicator border border-line" style={{ background: r.bgHex }} />
        {r.bg}
      </span>
    ),
  },
  { key: "ratio", header: "Razão", align: "end", cell: (r) => `${r.ratio.toFixed(2)}:1` },
  { key: "min", header: "Mínimo", align: "end", cell: (r) => `${r.min}:1` },
  { key: "item", header: "NBR", cell: (r) => r.item },
  { key: "pass", header: "Resultado", cell: (r) => <Badge tone={r.pass ? "success" : "danger"}>{r.pass ? "Passa" : "Falha"}</Badge> },
];

export function AuditPage() {
  const { settings } = useSettings();
  const [results, setResults] = useState<ContrastResult[]>([]);

  useEffect(() => {
    // espera o SettingsProvider aplicar os atributos no <html> (efeito do pai roda depois)
    const id = requestAnimationFrame(() => {
      const r = measureContrast();
      window.__contrast = r;
      setResults(r);
    });
    return () => cancelAnimationFrame(id);
  }, [settings.theme, settings.brand]);

  const failures = results.filter((r) => !r.pass);
  const sorted = [...failures, ...results.filter((r) => r.pass)];
  const combo = `tema ${settings.theme === "dark" ? "escuro" : "claro"}, marca ${settings.brand === "b" ? "B" : "padrão"}`;

  return (
    <>
      <PageHeader
        title="Auditoria"
        description="Contraste calculado ao vivo, espaçamento de texto e reflow. Combine com o script npm run audit, que percorre todas as páginas."
      />

      <Section heading="Ajustes">
        <Demo title="Tema, marca, densidade e espaçamento">
          <div className="max-w-form"><SettingsForm /></div>
        </Demo>
      </Section>

      <Section
        heading="Contraste dos tokens"
        description={`Pares da tabela §3.3 do DESIGN_SYSTEM.md, com as cores resolvidas pelo navegador (${combo}).`}
      >
        {results.length > 0 && (
          failures.length === 0 ? (
            <Alert tone="success">Todos os {results.length} pares passam ({combo}).</Alert>
          ) : (
            <Alert tone="danger" title={`${failures.length} de ${results.length} pares falham`}>
              Os pares que falham estão no topo da tabela. Corrija os primitivos da marca e confira de novo.
            </Alert>
          )
        )}
        <Table caption={`Contraste dos tokens, ${combo}`} hideCaption columns={columns} rows={sorted} getRowId={(r) => `${r.fg}|${r.bg}`} />
      </Section>

      <Section heading="Espaçamento de texto e reflow">
        <Prose>
          <p>
            <strong>Espaçamento de texto (NBR 5.1.7):</strong> ligue o ajuste acima e percorra as páginas. Nenhum texto pode ser
            cortado nem sobreposto. O script aplica o mesmo estilo e procura elementos com texto cortado.
          </p>
          <p>
            <strong>Reflow (NBR 5.1.3):</strong> a 320px de largura (ou 400% de zoom em 1280px) não pode haver rolagem horizontal,
            exceto em tabelas, que rolam dentro da própria região.
          </p>
          <p>
            <strong>Alto contraste:</strong> no Windows, ative um tema de contraste ou emule <code>forced-colors: active</code> no
            DevTools (Rendering). Anéis de foco, bordas de controles, barras de progresso e legendas devem continuar visíveis.
          </p>
        </Prose>
      </Section>
    </>
  );
}
