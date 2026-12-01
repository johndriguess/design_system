import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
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
