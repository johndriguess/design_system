# Select

> Lote: A · Status: rascunho · Itens NBR 17225: 5.8.10, 5.9.1, 5.9.3, 5.11.3, 5.11.4, 5.13.11

`<select>` **nativo** estilizado. Sempre dentro de um `FormField`.

## Quando usar

| Situação | Componente |
|---|---|
| 2 a 5 opções curtas, e ver todas ajuda a decidir | `Radio` (opções visíveis, um clique a menos) |
| 6 a ~15 opções | **`Select`** |
| Mais de ~15 opções, ou quando a pessoa sabe o que procura (cidades, bancos, CNAE) | `Combobox` com busca ([`combobox.md`](combobox.md)) |
| Várias opções selecionáveis | Grupo de `Checkbox` (até ~10) ou Combobox múltiplo. **NUNCA** `<select multiple>` |
| Ação ou navegação ("Ir para…") | `DropdownMenu` ou links. **NUNCA** select que navega no `onChange` (NBR 5.8.10) |

## Anatomia

```
┌──────────────────────────────────────┐
│ Opção selecionada                  ⌄ │   ⌄ = ChevronDown, aria-hidden, pointer-events-none
└──────────────────────────────────────┘
```

| Slot | Regra |
|---|---|
| `<select>` | `appearance-none`; mesmos tokens do `Input` |
| primeira opção | `<option value="">Selecione…</option>` quando não há padrão sensato. **Não** é desabilitada: a pessoa pode voltar a "nenhuma" |
| chevron | `size-4 text-fg-secondary`, posicionado à direita, fora do fluxo |

## Tamanhos e estados

Mesmos do `Input` (`input.md`): `min-h-control-sm|md|lg`; `border-line-control`; erro `border-danger`; `disabled:opacity-50`. Padding direito `pr-8` para o chevron não sobrepor o texto.

A lista aberta é do sistema operacional. `color-scheme` (definido em `semantic.css`) faz o navegador desenhá-la no tema correto.

## Teclado (nativo)

| Tecla | Ação |
|---|---|
| Espaço / Enter / Alt+↓ | Abre a lista |
| ↑ / ↓ | Muda a opção (com a lista fechada, troca o valor direto: por isso o `onChange` nunca pode navegar) |
| Letra | Pula para a opção que começa com ela |
| Esc | Fecha sem alterar |

## Implementação de referência

```tsx
// select.tsx
import { forwardRef, type SelectHTMLAttributes } from "react";
import { ChevronDown } from "lucide-react";
import { clsx } from "clsx";
import { useField } from "./form-field";

type Size = "sm" | "md" | "lg";

const heights: Record<Size, string> = {
  sm: "min-h-control-sm",
  md: "min-h-control-md",
  lg: "min-h-control-lg",
};

export interface SelectProps extends Omit<SelectHTMLAttributes<HTMLSelectElement>, "size" | "multiple"> {
  size?: Size;
  /** Texto da opção vazia. Passe `null` quando houver um valor padrão sensato. */
  placeholder?: string | null;
}

export const Select = forwardRef<HTMLSelectElement, SelectProps>(function Select(
  { size = "md", placeholder = "Selecione…", id, "aria-describedby": describedBy, className, children, ...props },
  ref,
) {
  const field = useField({ id, "aria-describedby": describedBy });
  return (
    <div className={clsx("relative w-full", className)}>
      <select
        ref={ref}
        {...props}
        {...field}
        className={clsx(
          "block w-full appearance-none rounded-control border border-line-control bg-surface",
          "py-2 pl-3 pr-8 text-base pointer-fine:text-sm text-fg",
          "aria-invalid:border-danger disabled:bg-muted disabled:opacity-50",
          heights[size],
        )}
      >
        {placeholder !== null && <option value="">{placeholder}</option>}
        {children}
      </select>
      <ChevronDown
        aria-hidden="true"
        className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 text-fg-secondary"
      />
    </div>
  );
});
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Opções em ordem lógica (alfabética, frequência, natural: meses em ordem) | Ordem aleatória |
| Rótulos de opção curtos e distintos | Opções que começam com a mesma palavra longa |
| `Radio` para 2–5 opções | Select para "Sim/Não" |
| Combobox para listas longas | Select com 200 municípios |
| Aplicar filtros com botão ou atualizar resultados na mesma página | Navegar ou recarregar a página no `onChange` |

## Critérios de aceite

- [ ] Abre e opera só com teclado, sem mudança de contexto ao navegar pelas opções
- [ ] Borda ≥ 3:1; texto ≥ 4.5:1; chevron não captura clique
- [ ] Lista nativa no tema escuro quando `data-theme="dark"`
- [ ] Texto longo da opção selecionada não passa por baixo do chevron
