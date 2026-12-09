// Ajustes de teste: tema, marca, densidade, tipografia (em avaliação) e espaçamento de texto.
// Ficam como atributos no <html> (como num produto) e na URL (?theme=dark&brand=b…),
// para que a auditoria automática abra cada combinação direto.
import { createContext, useContext, useEffect, useState, type ReactNode } from "react";

export interface Settings {
  theme: "light" | "dark";
  brand: "padrao" | "b";
  density: "comfortable" | "compact";
  /** Simula a folha de estilo do usuário da NBR 5.1.7 (entrelinha, parágrafo, letras, palavras). */
  textSpacing: boolean;
  /** Em avaliação: fonte do corpo e espaçamento de letras nos títulos. */
  font: "system" | "public" | "plex" | "atkinson";
  headingTracking: "open" | "0";
  /** Em avaliação: cabeçalho da página numa faixa bg-surface. */
  headerBand: boolean;
}

const params = new URLSearchParams(location.search);

function initial(): Settings {
  const stored = (() => { try { return localStorage.getItem("theme"); } catch { return null; } })();
  const theme = params.get("theme") ?? stored ?? (matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light");
  return {
    theme: theme === "dark" ? "dark" : "light",
    brand: params.get("brand") === "b" ? "b" : "padrao",
    density: params.get("density") === "compact" ? "compact" : "comfortable",
    textSpacing: params.get("spacing") === "1",
    font: (["public", "plex", "atkinson"] as const).find((v) => v === params.get("font")) ?? "system",
    headingTracking: params.get("htrack") === "0" ? "0" : "open",
    headerBand: params.get("band") === "1",
  };
}

const SettingsContext = createContext<{ settings: Settings; update: (next: Partial<Settings>) => void } | null>(null);

export function SettingsProvider({ children }: { children: ReactNode }) {
  const [settings, setSettings] = useState(initial);

  useEffect(() => {
    const html = document.documentElement;
    html.dataset.theme = settings.theme;
    html.dataset.brand = settings.brand;
    html.dataset.density = settings.density;
    if (settings.textSpacing) html.dataset.textSpacing = "on";
    else delete html.dataset.textSpacing;
    if (settings.font !== "system") html.dataset.font = settings.font;
    else delete html.dataset.font;
    if (settings.headingTracking === "0") html.dataset.headingTracking = "0";
    else delete html.dataset.headingTracking;
    if (settings.headerBand) html.dataset.headerBand = "on";
    else delete html.dataset.headerBand;
    try { localStorage.setItem("theme", settings.theme); } catch { /* armazenamento indisponível */ }

    const url = new URL(location.href);
    const set = (key: string, value: string, fallback: string) =>
      value === fallback ? url.searchParams.delete(key) : url.searchParams.set(key, value);
    set("theme", settings.theme, "light");
    set("brand", settings.brand, "padrao");
    set("density", settings.density, "comfortable");
    set("spacing", settings.textSpacing ? "1" : "0", "0");
    set("font", settings.font, "system");
    set("htrack", settings.headingTracking, "open");
    set("band", settings.headerBand ? "1" : "0", "0");
    history.replaceState(null, "", url);
  }, [settings]);

  return (
    <SettingsContext.Provider value={{ settings, update: (next) => setSettings((s) => ({ ...s, ...next })) }}>
      {children}
    </SettingsContext.Provider>
  );
}

export function useSettings() {
  const ctx = useContext(SettingsContext);
  if (!ctx) throw new Error("useSettings fora do SettingsProvider");
  return ctx;
}
