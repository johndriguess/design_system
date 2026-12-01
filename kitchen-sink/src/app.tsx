// Casca do Kitchen Sink: o próprio AppShell + Topbar + Sidebar do DS.
import { useState, type ReactNode } from "react";
import {
  BarChart3, Bell, ClipboardCheck, FormInput, Layers, MousePointerClick, Navigation, Palette, SlidersHorizontal,
} from "lucide-react";
import { AppFooter, AppShell, PageContainer } from "./ds/app-shell";
import { Topbar } from "./ds/topbar";
import { Sidebar, type NavGroup } from "./ds/sidebar";
import { Popover } from "./ds/popover";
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

export const routes: { path: string; label: string; icon: ReactNode; page: () => ReactNode }[] = [
  { path: "/", label: "Tokens", icon: <Palette />, page: TokensPage },
  { path: "/acoes", label: "Ações", icon: <MousePointerClick />, page: ActionsPage },
  { path: "/formularios", label: "Formulários", icon: <FormInput />, page: FormsPage },
  { path: "/feedback", label: "Feedback", icon: <Bell />, page: FeedbackPage },
  { path: "/sobreposicoes", label: "Sobreposições", icon: <Layers />, page: OverlaysPage },
  { path: "/navegacao", label: "Navegação", icon: <Navigation />, page: NavigationPage },
  { path: "/dados", label: "Dados", icon: <BarChart3 />, page: DataPage },
  { path: "/auditoria", label: "Auditoria", icon: <ClipboardCheck />, page: AuditPage },
];

function Brand({ compact = false }: { compact?: boolean }) {
  return (
    <a href="#/" className="flex min-h-11 min-w-11 items-center gap-2 rounded-control font-display text-lg font-semibold text-fg">
      <span aria-hidden="true" className="size-6 rounded-indicator bg-accent" />
      {/* < sm: só a marca gráfica; o nome continua como texto para o leitor */}
      <span className={compact ? "sr-only" : undefined}>Kitchen Sink</span>
    </a>
  );
}

export function App() {
  const path = useHashPath();
  const [collapsed, setCollapsed] = useState(false);
  const route = routes.find((r) => r.path === path) ?? routes[0];
  const Page = route.page;

  const groups: NavGroup[] = [
    {
      label: "Componentes",
      items: routes.map((r) => ({ label: r.label, href: `#${r.path}`, icon: r.icon, current: r === route })),
    },
  ];

  return (
    <AppShell
      productName="Kitchen Sink"
      routeKey={route.path}
      topbar={
        <Topbar
          brand={<Brand />}
          brandCompact={<Brand compact />}
          actions={
            <Popover trigger={<><SlidersHorizontal aria-hidden="true" className="size-4" /> Ajustes</>} title="Ajustes de teste" placement="bottom end">
              <SettingsForm />
            </Popover>
          }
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
