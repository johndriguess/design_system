import { clsx } from "clsx";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { Demo } from "../demo";

const surfaces = [
  ["bg-canvas", "canvas", "Fundo da página"],
  ["bg-surface", "surface", "Cartões, painéis, gráficos"],
  ["bg-raised", "raised", "Popovers, menus, dialogs"],
  ["bg-muted", "muted", "Trilhas, linhas listradas"],
  ["bg-accent-subtle", "accent-subtle", "Item atual, seleção"],
] as const;

const solids = [
  ["bg-accent", "text-on-accent", "accent"],
  ["bg-danger", "text-on-danger", "danger"],
  ["bg-warning", "text-on-warning", "warning"],
  ["bg-success", "text-on-success", "success"],
  ["bg-info", "text-on-info", "info"],
  ["bg-inverse", "text-fg-inverse", "inverse"],
] as const;

const subtles = [
  ["bg-danger-subtle", "text-danger-fg", "danger"],
  ["bg-warning-subtle", "text-warning-fg", "warning"],
  ["bg-success-subtle", "text-success-fg", "success"],
  ["bg-info-subtle", "text-info-fg", "info"],
] as const;

const texts = [
  ["text-fg", "fg (texto principal)"],
  ["text-fg-secondary", "fg-secondary"],
  ["text-fg-placeholder", "fg-placeholder"],
  ["text-link", "link"],
  ["text-accent-fg", "accent-fg"],
] as const;

const borders = [
  ["border-line-subtle", "line-subtle (decorativa)"],
  ["border-line", "line (decorativa)"],
  ["border-line-control", "line-control (controles, 3:1)"],
  ["border-line-strong", "line-strong (indicador, 3:1)"],
  ["border-line-floating", "line-floating (borda e sombra do que flutua)"],
] as const;

const typeScale = ["text-5xl", "text-4xl", "text-3xl", "text-2xl", "text-xl", "text-lg", "text-base", "text-sm", "text-xs"] as const;

const spacing = [
  ["w-1", "1 · 4px"], ["w-2", "2 · 8px"], ["w-3", "3 · 12px"], ["w-4", "4 · 16px"], ["w-6", "6 · 24px"],
  ["w-8", "8 · 32px"], ["w-12", "12 · 48px"], ["w-16", "16 · 64px"], ["w-24", "24 · 96px"],
] as const;

const charts = ["bg-chart-1", "bg-chart-2", "bg-chart-3", "bg-chart-4", "bg-chart-5", "bg-chart-6", "bg-chart-7", "bg-chart-8"] as const;

export function TokensPage() {
  return (
    <>
      <PageHeader
        title="Tokens"
        description="Cores semânticas, tipografia, espaçamento, raios e sombras do tema e da marca ativos. Troque tema e marca em Ajustes."
      />

      <Section heading="Cores">
        <Demo title="Superfícies" note="Cada amostra mostra texto principal e secundário sobre a superfície.">
          <ul role="list" className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {surfaces.map(([bg, name, use]) => (
              <li key={name} className={clsx("flex flex-col gap-1 rounded-control border border-line p-4", bg)}>
                <span className="font-mono text-sm font-medium text-fg">{name}</span>
                <span className="text-sm text-fg-secondary">{use}</span>
              </li>
            ))}
          </ul>
        </Demo>
        <Demo title="Sólidos e texto sobre eles">
          <ul role="list" className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {solids.map(([bg, fg, name]) => (
              <li key={name} className={clsx("rounded-control p-4 font-mono text-sm font-medium", bg, fg)}>{name}</li>
            ))}
          </ul>
        </Demo>
        <Demo title="Status suaves">
          <ul role="list" className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            {subtles.map(([bg, fg, name]) => (
              <li key={name} className={clsx("rounded-control p-4 font-mono text-sm font-medium", bg, fg)}>{name}-subtle</li>
            ))}
          </ul>
        </Demo>
        <Demo title="Texto" note="fg-disabled não aparece aqui: só vale em componentes inativos, isentos de contraste. Veja os campos inativos em Formulários.">
          <ul role="list" className="flex flex-col gap-2">
            {texts.map(([cls, name]) => <li key={name} className={clsx("font-mono text-sm", cls)}>{name}</li>)}
          </ul>
        </Demo>
        <Demo title="Bordas">
          <ul role="list" className="grid gap-3 sm:grid-cols-2">
            {borders.map(([cls, name]) => (
              <li key={name} className={clsx("rounded-control border-2 bg-surface p-4 font-mono text-sm text-fg", cls)}>{name}</li>
            ))}
          </ul>
        </Demo>
        <Demo title="Paleta de gráficos" note="Ordem fixa, só sobre bg-surface. Não muda com a marca.">
          <ul role="list" className="flex flex-wrap gap-3">
            {charts.map((cls, i) => (
              <li key={cls} className="flex items-center gap-2 text-sm text-fg">
                <span aria-hidden="true" className={clsx("size-6 rounded-indicator", cls)} />
                chart-{i + 1}
              </li>
            ))}
          </ul>
        </Demo>
      </Section>

      <Section heading="Tipografia">
        <Demo title="Escala">
          <ul role="list" className="flex flex-col gap-3">
            {typeScale.map((cls) => (
              <li key={cls} className="flex flex-wrap items-baseline gap-x-4 gap-y-1">
                <span className="w-24 shrink-0 font-mono text-xs text-fg-secondary">{cls}</span>
                <span className={clsx("min-w-0 text-fg", cls, ["text-5xl", "text-4xl", "text-3xl"].includes(cls) && "font-display font-semibold")}>
                  Ação rápida
                </span>
              </li>
            ))}
          </ul>
        </Demo>
      </Section>

      <Section heading="Espaçamento, raios e sombras">
        <Demo title="Escala de espaçamento" note="Só estes passos existem: 0, 1, 2, 3, 4, 6, 8, 12, 16, 24 e px.">
          <ul role="list" className="flex flex-col gap-2">
            {spacing.map(([w, label]) => (
              <li key={w} className="flex items-center gap-3">
                <span className="w-24 shrink-0 font-mono text-xs text-fg-secondary">{label}</span>
                <span aria-hidden="true" className={clsx("h-4 bg-accent", w)} />
              </li>
            ))}
          </ul>
        </Demo>
        <Demo title="Raios e sombras">
          <ul role="list" className="grid gap-4 sm:grid-cols-3">
            <li className="rounded-indicator border border-line-control bg-surface p-4 text-sm text-fg">rounded-indicator</li>
            <li className="rounded-control border border-line-control bg-surface p-4 text-sm text-fg">rounded-control</li>
            <li className="rounded-container border border-line-control bg-surface p-4 text-sm text-fg">rounded-container</li>
            <li className="rounded-container border border-line-floating bg-raised p-4 text-sm text-fg shadow-raised">shadow-raised</li>
            <li className="rounded-container border border-line-floating bg-raised p-4 text-sm text-fg shadow-overlay">shadow-overlay</li>
          </ul>
        </Demo>
      </Section>
    </>
  );
}
