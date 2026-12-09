// Casca do Kitchen Sink: o próprio AppShell + Topbar + Sidebar do DS.
import { useState, type ReactNode } from "react";
import {
  BarChart3, Bell, CircleHelp, ClipboardCheck, FormInput, Layers, MousePointerClick, Navigation, Palette, Search, SlidersHorizontal,
  LayoutDashboard, ReceiptText, Table2,
} from "lucide-react";
import { AppFooter, AppShell, PageContainer } from "./ds/app-shell";
import { Topbar } from "./ds/topbar";
import { Sidebar, type NavGroup } from "./ds/sidebar";
import { Popover } from "./ds/popover";
import { Input } from "./ds/input";
import { ButtonLink, iconButtonClasses } from "./ds/button";
import { Tooltip } from "./ds/tooltip";
import { useToast } from "./ds/toast";
import { SettingsForm } from "./settings-form";
import { useHashPath } from "./router";
import { TokensPage } from "./pages/tokens";
import { ActionsPage } from "./pages/actions";
import { FormsPage } from "./pages/forms";
import { FeedbackPage } from "./pages/feedback";
import { OverlaysPage } from "./pages/overlays";
import { NavigationPage } from "./pages/navigation";
import { DataPage } from "./pages/data";
import { AuditPage } from "./pages/audit";
import { InvoicesPage } from "./pages/invoices";
import { OverviewPage } from "./pages/overview";

export const routes: { path: string; label: string; icon: ReactNode; page: () => ReactNode }[] = [
  { path: "/", label: "Tokens", icon: <Palette />, page: TokensPage },
  { path: "/acoes", label: "Ações", icon: <MousePointerClick />, page: ActionsPage },
  { path: "/formularios", label: "Formulários", icon: <FormInput />, page: FormsPage },
  { path: "/feedback", label: "Feedback", icon: <Bell />, page: FeedbackPage },
  { path: "/sobreposicoes", label: "Sobreposições", icon: <Layers />, page: OverlaysPage },
  { path: "/navegacao", label: "Navegação", icon: <Navigation />, page: NavigationPage },
  { path: "/dados", label: "Dados", icon: <BarChart3 />, page: DataPage },
  { path: "/auditoria", label: "Auditoria", icon: <ClipboardCheck />, page: AuditPage },
  { path: "/inicio", label: "Visão geral", icon: <LayoutDashboard />, page: OverviewPage },
  { path: "/faturas", label: "Faturas", icon: <ReceiptText />, page: InvoicesPage },
];

/** "/faturas?pagina=2" e "/faturas/1235" pertencem à rota "/faturas". */
function matchRoute(path: string) {
  const base = path.split("?")[0];
  return routes.find((r) => r.path === base)
    ?? routes.find((r) => r.path !== "/" && base.startsWith(`${r.path}/`))
    ?? routes[0];
}

function Brand({ compact = false }: { compact?: boolean }) {
  return (
    <a href="#/" className="flex min-h-11 min-w-11 items-center gap-2 rounded-control font-display text-lg font-semibold text-fg">
      <span aria-hidden="true" className="size-6 rounded-indicator bg-accent" />
      {/* < sm: só a marca gráfica; o nome continua como texto para o leitor */}
      <span className={compact ? "sr-only" : undefined}>Kitchen Sink</span>
    </a>
  );
}

/** Link com só ícone (< sm), no orçamento de 44px da Topbar (topbar.md). */
function IconLink({ href, label, icon }: { href: string; label: string; icon: ReactNode }) {
  return (
    <Tooltip content={label} redundant>
      <a href={href} aria-label={label} className={iconButtonClasses("ghost")}>
        <span aria-hidden="true" className="inline-flex">{icon}</span>
      </a>
    </Tooltip>
  );
}

/** Ajuda na mesma posição em todos os tamanhos: texto ≥ sm, ícone < sm. */
function HelpLink() {
  return (
    <>
      {/* display no invólucro: no próprio ButtonLink, o inline-flex dele venceria o hidden */}
      <span className="hidden sm:inline-flex"><ButtonLink href="#/auditoria" variant="ghost">Ajuda</ButtonLink></span>
      <span className="inline-flex sm:hidden"><IconLink href="#/auditoria" label="Ajuda" icon={<CircleHelp />} /></span>
    </>
  );
}

/** Busca da Topbar (topbar.md): rótulo sr-only, Enter envia. Aqui só mostra um toast. */
function SearchForm() {
  const toast = useToast();
  return (
    <form
      role="search"
      className="w-full"
      onSubmit={(e) => {
        e.preventDefault();
        const q = new FormData(e.currentTarget).get("q");
        toast.show({ message: `Busca de demonstração: "${q}"` });
      }}
    >
      <label htmlFor="busca-global" className="sr-only">Buscar no Kitchen Sink</label>
      <Input id="busca-global" type="search" name="q" placeholder="Buscar componentes…" prefix={<Search />} />
    </form>
  );
}

export function App() {
  const path = useHashPath();
  const [collapsed, setCollapsed] = useState(false);
  const route = matchRoute(path);
  const Page = route.page;

  const item = (path: string) => {
    const r = routes.find((x) => x.path === path)!;
    return { label: r.label, href: `#${r.path}`, icon: r.icon, current: r === route };
  };
  // "Navegação e dados" tem subitens: exercita o submenu e o modo recolhido da Sidebar
  const groups: NavGroup[] = [
    { label: "Fundamentos", items: [item("/"), item("/auditoria")] },
    { label: "Telas de produto", items: [item("/inicio"), item("/faturas")] },
    {
      label: "Componentes",
      items: [
        item("/acoes"), item("/formularios"), item("/feedback"), item("/sobreposicoes"),
        { label: "Navegação e dados", icon: <Table2 />, children: [item("/navegacao"), item("/dados")] },
      ],
    },
  ];

  return (
    <AppShell
      productName="Kitchen Sink"
      routeKey={path.split("?")[0]}
      topbar={
        <Topbar
          brand={<Brand />}
          brandCompact={<Brand compact />}
          search={<SearchForm />}
          help={<HelpLink />}
          actions={
            <Popover trigger={<><SlidersHorizontal aria-hidden="true" className="size-4" /> Ajustes</>} title="Ajustes de teste" placement="bottom end">
              <SettingsForm />
            </Popover>
          }
          // < sm: uma ação só (topbar.md). Os mesmos ajustes estão na página Auditoria.
          actionsCompact={<IconLink href="#/auditoria" label="Ajustes" icon={<SlidersHorizontal />} />}
        />
      }
      sidebar={<Sidebar groups={groups} collapsed={collapsed} onCollapsedChange={setCollapsed} />}
      footer={<AppFooter>Kitchen Sink do Design System. Os componentes vêm das specs em docs/components.</AppFooter>}
    >
      <PageContainer>
        <Page />
      </PageContainer>
    </AppShell>
  );
}
