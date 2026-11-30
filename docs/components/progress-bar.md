# ProgressBar

> Lote: C · Status: rascunho · Itens NBR 17225: 5.11.1, 5.11.5, 5.13.8, 5.13.10, 5.13.13, 5.15.1

Mostra o andamento **mensurável** de uma tarefa: upload, importação, etapas de processamento.

## Quando usar

- Tarefa com mais de 2s **e** progresso conhecido (bytes, itens, etapas).
- **Não** há modo indeterminado. Uma barra animada em loop viola §7 (o spinner é o único loop permitido). Progresso desconhecido → `Spinner` com texto.
- **Não** use para medir quantidades estáticas (cota usada, nota de avaliação). Isso é um *meter*: mostre o número em texto. Um componente próprio fica para quando houver demanda.
- **Não** use para etapas de um fluxo (passo 2 de 4). Isso é um indicador de etapas, fora deste lote.

## Anatomia

```
Importando clientes                    48 de 120
████████████░░░░░░░░░░░░░░░░░░░░░░░░░░░
```

| Slot | Elemento | Obrigatório | Notas |
|---|---|---|---|
| rótulo | `<span id>` `text-sm font-medium text-fg` | sim | O que está acontecendo. Vira o nome acessível (`aria-labelledby`) |
| valor | texto `text-sm text-fg-secondary tabular-nums` | sim | Padrão: percentual ("40%"). Melhor: unidade real ("48 de 120", "12,4 MB de 30 MB") via `valueText` |
| trilha | `div role="progressbar"` `h-2 rounded-full bg-muted` | sim | Contorno transparente para o alto contraste |
| preenchimento | `div` `bg-accent` | sim | Largura proporcional; em alto contraste vira `Highlight` |

## Acessibilidade

- `role="progressbar"` com `aria-valuenow`, `aria-valuemin`, `aria-valuemax` e `aria-valuetext` (quando houver `valueText`). O leitor lê "Importando clientes, barra de progresso, 48 de 120".
- O valor **também aparece em texto** visível. A barra nunca é a única fonte da informação (NBR 5.11.1).
- **Anúncios:** a barra não é região viva. Anuncie o início e a conclusão com `announce()` ("Importação concluída: 120 clientes"). Em tarefas longas, no máximo a cada 25%. **NUNCA** a cada mudança de valor.
- Ao concluir, troque a barra por uma mensagem de resultado (`Alert` ou texto). Não deixe uma barra cheia parada.
- **Contraste:** preenchimento `accent` sobre a trilha `bg-muted` ≥ 3:1 nos dois temas (§3.3, NBR 5.11.5). A trilha em si é decorativa: o fim da barra é indicado pelo texto do valor.
- **Alto contraste (forced colors):** os fundos seriam removidos. A trilha ganha contorno (borda transparente, que o modo pinta) e o preenchimento usa `forced-color-adjust: none` com a cor de sistema `Highlight`.

## Implementação de referência

```tsx
// progress-bar.tsx
import { useId } from "react";
import { clsx } from "clsx";

export interface ProgressBarProps {
  label: string;
  value: number;
  max?: number;
  /** Texto do valor: "48 de 120". Sem ele, mostra o percentual. */
  valueText?: string;
  className?: string;
}

const pctFormat = new Intl.NumberFormat("pt-BR", { style: "percent", maximumFractionDigits: 0 });

export function ProgressBar({ label, value, max = 100, valueText, className }: ProgressBarProps) {
  const labelId = useId();
  const clamped = Math.min(Math.max(value, 0), max);
  const ratio = max > 0 ? clamped / max : 0;
  const text = valueText ?? pctFormat.format(ratio);

  return (
    <div className={clsx("flex flex-col gap-2", className)}>
      <div className="flex flex-wrap items-baseline justify-between gap-x-4 text-sm">
        <span id={labelId} className="font-medium text-fg">{label}</span>
        {/* aria-hidden: o mesmo valor já está em aria-valuetext/aria-valuenow */}
        <span aria-hidden="true" className="tabular-nums text-fg-secondary">{text}</span>
      </div>
      <div
        role="progressbar"
        aria-labelledby={labelId}
        aria-valuemin={0}
        aria-valuemax={max}
        aria-valuenow={clamped}
        aria-valuetext={valueText}
        className="h-2 overflow-hidden rounded-full border border-transparent bg-muted"
      >
        <div
          className={clsx(
            "h-full bg-accent transition-[width] duration-(--duration-base) ease-standard",
            "forced-colors:bg-[Highlight] forced-color-adjust-none",
          )}
          style={{ width: `${ratio * 100}%` }}
        />
      </div>
    </div>
  );
}
```

## Uso

```tsx exemplo
<ProgressBar label="Importando clientes" value={48} max={120} valueText="48 de 120" />
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "48 de 120" ou "12,4 MB de 30 MB" | Só a barra, sem número |
| Spinner quando o progresso é desconhecido | Barra indeterminada animada em loop |
| Anunciar início e fim | Anunciar cada 1% |
| `bg-accent` plano | Gradiente, listras animadas, brilho |

## Critérios de aceite

- [ ] Leitor de tela anuncia nome, papel e valor ("48 de 120")
- [ ] O valor visível acompanha a barra
- [ ] Preenchimento visível em alto contraste do Windows; trilha com contorno
- [ ] Valores fora da faixa são limitados a 0..max
- [ ] Nenhuma animação além da transição de largura
