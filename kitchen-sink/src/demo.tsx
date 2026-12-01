// Blocos de demonstração. Usam só componentes e tokens do DS.
import type { ReactNode } from "react";
import { clsx } from "clsx";
import { Heading } from "./ds/heading";

/** Um exemplo: título no nível seguinte ao da seção, nota opcional (o que observar) e a amostra numa superfície. */
export function Demo({ title, note, children, surface = "surface", className }: {
  title: string;
  note?: ReactNode;
  children: ReactNode;
  surface?: "surface" | "canvas";
  className?: string;
}) {
  return (
    <div className="flex flex-col gap-3">
      <Heading size="lg">{title}</Heading>
      {note && <p className="max-w-reading text-sm text-fg-secondary">{note}</p>}
      <div
        className={clsx(
          "flex flex-col gap-4 rounded-container border border-line-subtle p-4",
          surface === "surface" ? "bg-surface" : "bg-canvas",
          className,
        )}
      >
        {children}
      </div>
    </div>
  );
}

/** Linha de amostras que quebra em telas estreitas. */
export function Row({ children, className }: { children: ReactNode; className?: string }) {
  return <div className={clsx("flex flex-wrap items-center gap-3", className)}>{children}</div>;
}

export const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
