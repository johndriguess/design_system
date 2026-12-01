// Ajustes de teste: tema, marca, densidade e espaçamento de texto.
// Ficam como atributos no <html> (como num produto) e na URL (?theme=dark&brand=b…),
// para que a auditoria automática abra cada combinação direto.
import { createContext, useContext, useEffect, useState, type ReactNode } from "react";

export interface Settings {
  theme: "light" | "dark";
  brand: "padrao" | "b";
  density: "comfortable" | "compact";
  /** Intensidade de espaçamento de letras da marca em avaliação. */
  tracking: "none" | "graded" | "half";
  /** Simula a folha de estilo do usuário da NBR 5.1.7 (entrelinha, parágrafo, letras, palavras). */
  textSpacing: boolean;
}

const params = new URLSearchParams(location.search);

function initial(): Settings {
  const stored = (() => { try { return localStorage.getItem("theme"); } catch { return null; } })();
  const theme = params.get("theme") ?? stored ?? (matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light");
  return {
    theme: theme === "dark" ? "dark" : "light",
    brand: params.get("brand") === "b" ? "b" : "padrao",
    density: params.get("density") === "compact" ? "compact" : "comfortable",
    tracking: (["graded", "half"] as const).find((v) => v === params.get("tracking")) ?? "none",
    textSpacing: params.get("spacing") === "1",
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
    html.dataset.tracking = settings.tracking;
    if (settings.textSpacing) html.dataset.textSpacing = "on";
    else delete html.dataset.textSpacing;
    try { localStorage.setItem("theme", settings.theme); } catch { /* armazenamento indisponível */ }

    const url = new URL(location.href);
    const set = (key: string, value: string, fallback: string) =>
      value === fallback ? url.searchParams.delete(key) : url.searchParams.set(key, value);
    set("theme", settings.theme, "light");
    set("brand", settings.brand, "padrao");
    set("density", settings.density, "comfortable");
    set("tracking", settings.tracking, "none");
    set("spacing", settings.textSpacing ? "1" : "0", "0");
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
