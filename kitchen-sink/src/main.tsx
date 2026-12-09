import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
// Fontes em avaliação (Ajustes → Fonte). Locais (OFL), sem requisição a terceiros.
import "@fontsource-variable/public-sans";
import "@fontsource-variable/ibm-plex-sans";
import "@fontsource-variable/atkinson-hyperlegible-next";
import "./app.css";
import { SettingsProvider } from "./settings";
import { App } from "./app";

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <SettingsProvider>
      <App />
    </SettingsProvider>
  </StrictMode>,
);
