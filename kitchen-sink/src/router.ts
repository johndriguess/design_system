// Roteador mínimo por hash (#/formularios). O Kitchen Sink não depende de roteador.
// Só hashes que começam com "#/" são rotas: âncoras como "#conteudo" (skip link)
// não podem trocar de página.
import { useEffect, useState } from "react";

const isRoute = (hash: string) => hash.startsWith("#/");

export function useHashPath() {
  const [path, setPath] = useState(() => (isRoute(location.hash) ? location.hash.slice(1) : "/"));
  useEffect(() => {
    const onChange = () => { if (isRoute(location.hash)) setPath(location.hash.slice(1)); };
    window.addEventListener("hashchange", onChange);
    return () => window.removeEventListener("hashchange", onChange);
  }, []);
  return path;
}
