# Combobox

> Lote: D · Status: rascunho · Itens NBR 17225: 5.8.10, 5.9.1, 5.9.3, 5.9.7, 5.9.9, 5.11.1, 5.13.8, 5.13.12, 5.13.13

Campo de texto com lista de opções filtrada enquanto a pessoa digita. Para escolher **um** valor entre muitos: cidade, banco, CNAE, cliente.

## Quando usar

| Opções | Use |
|---|---|
| Até ~15, conhecidas | `Select` nativo |
| Mais de ~15, ou a pessoa sabe o que procura | **Combobox** |
| Busca global que leva a uma página de resultados | Campo de busca da `Topbar` (Enter envia) |
| Vários valores | Combobox para adicionar + `TagList` dos escolhidos abaixo (veja `tag.md`) |

- Escolher uma opção **nunca** navega nem envia o formulário sozinho (NBR 5.8.10).
- Por padrão, o valor precisa ser uma das opções (`allowsCustomValue` desligado).

## Anatomia (mesma do FormField)

```
Banco (obrigatório)                ← Label, sempre visível
Digite o nome ou o código          ← hint
⚠ Selecione um banco da lista      ← erro (só com erro)
[ Itaú                       ▾ ]   ← input + botão que abre a lista
┌──────────────────────────────┐
│ ✓ Itaú Unibanco (341)        │   ← opção selecionada: check
│   Itaú BBA (184)             │   ← opção destacada: anel interno
└──────────────────────────────┘
```

A ordem rótulo → ajuda → erro → campo e os textos seguem §10.3 e `form-field.md`. A ligação é feita pelos slots do React Aria (`Label`, `Text slot="description"`, `Text slot="errorMessage"`), então o Combobox **não** vai dentro de um `FormField`.

## Comportamento

| Ação | Resultado |
|---|---|
| Digitar | Filtra por "contém", ignorando acentos e maiúsculas ("sao" acha "São Paulo"). A lista abre |
| ↓ / Alt+↓ | Abre a lista |
| ↑ / ↓ | Move o destaque; o foco continua no campo (`aria-activedescendant`) |
| Enter | Escolhe a opção destacada e fecha |
| Esc | Fecha a lista e restaura o texto do valor escolhido (ou limpa, se nada foi escolhido) |
| Botão ▾ | Abre a lista completa |
| Sair do campo | Texto que não corresponde a uma opção volta ao valor escolhido |
| Nenhuma opção | A lista mostra "Nenhuma opção encontrada" |

O React Aria anuncia na região de status dele (que também é preservada sob modais) o número de opções e a opção destacada.

## Opção destacada

O foco fica no campo, e o destaque é virtual. Por isso o anel global de `:focus-visible` não aparece na opção. A opção destacada recebe **anel interno** `outline-focus` + fundo `accent-subtle` (mesma regra do `DropdownMenu`: o fundo sozinho some no tema escuro). A selecionada recebe um ícone de check, além do `aria-selected`.

## Acessibilidade

- Padrão APG Combobox com lista (React Aria): `role="combobox"`, `aria-expanded`, `aria-controls`, `aria-activedescendant`.
- `validationBehavior="aria"`: obrigatório vira `aria-required`, sem balão nativo (§10.3).
- Com a lista aberta, o React Aria marca o resto da página com `aria-hidden` (para leitores de tela móveis não saírem da lista). O axe acusa `aria-hidden-focus` e `page-has-heading-one` **nesse estado**: é o comportamento da biblioteca, não defeito. Tab e Esc fecham a lista e devolvem a página (conferido no Kitchen Sink).
- O botão ▾ não entra na ordem de Tab (o teclado usa ↓); ele é para ponteiro.
- **Contraste:** campo com `border-line-control` (≥ 3:1); anel ≥ 3:1 sobre `accent-subtle`; texto `text-fg` ≥ 7:1.

## Implementação de referência

```tsx
// combobox.tsx
import type { ReactNode } from "react";
import {
  Button as AriaButton, ComboBox, Input, Label, ListBox, ListBoxItem, Popover, Text, useFilter,
} from "react-aria-components";
import { Check, ChevronDown, CircleAlert } from "lucide-react";
import { clsx } from "clsx";

export interface ComboboxOption {
  id: string;
  label: string;
  /** Texto auxiliar à direita, ex.: código do banco. */
  detail?: string;
}

export interface ComboboxProps {
  label: string;
  hint?: ReactNode;
  error?: ReactNode;
  required?: boolean;
  options: ComboboxOption[];
  value: string | null;
  onChange: (id: string | null) => void;
  placeholder?: string;
  /** id do input (o React Aria liga o <label for> a ele). Alvo do ErrorSummary. */
  id?: string;
  name?: string;
  className?: string;
}

export function Combobox({
  label, hint, error, required, options, value, onChange, placeholder, id, name, className,
}: ComboboxProps) {
  const { contains } = useFilter({ sensitivity: "base" });

  return (
    <ComboBox
      defaultItems={options}
      selectedKey={value}
      onSelectionChange={(key) => onChange(key === null ? null : String(key))}
      defaultFilter={contains}
      isRequired={required}
      isInvalid={Boolean(error)}
      validationBehavior="aria"
      menuTrigger="input"
      id={id}
      name={name}
      className={clsx("flex flex-col gap-2", className)}
    >
      <div className="flex flex-col gap-1">
        <Label className="text-sm font-medium text-fg">
          {label}
          {required && <span className="font-normal text-fg-secondary"> (obrigatório)</span>}
        </Label>
        {hint && <Text slot="description" className="text-sm text-fg-secondary">{hint}</Text>}
      </div>
      {error && (
        <Text slot="errorMessage" className="text-sm font-medium text-danger-fg">
          <CircleAlert aria-hidden="true" className="mr-1 inline-block size-4 align-text-bottom" />
          <span className="sr-only">Erro: </span>
          {error}
        </Text>
      )}
      <div
        className={clsx(
          "relative flex min-h-control-md items-center rounded-control border bg-surface",
          error ? "border-danger" : "border-line-control",
          "has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-focus",
        )}
      >
        <Input
          placeholder={placeholder}
          className="min-w-0 flex-1 bg-transparent px-3 py-2 text-base text-fg outline-none placeholder:text-fg-placeholder pointer-fine:text-sm"
        />
        <AriaButton className="flex h-full items-center px-2 text-fg-secondary [&_svg]:size-4">
          <ChevronDown aria-hidden="true" />
        </AriaButton>
      </div>
      <Popover
        offset={4}
        className="z-(--z-popover) w-(--trigger-width) rounded-container border border-line-floating bg-raised p-1 shadow-raised"
      >
        <ListBox<ComboboxOption>
          className="max-h-72 overflow-y-auto outline-none"
          renderEmptyState={() => <p className="px-3 py-2 text-sm text-fg-secondary">Nenhuma opção encontrada</p>}
        >
          {(item) => (
            <ListBoxItem
              id={item.id}
              textValue={item.label}
              className={clsx(
                "flex min-h-control-md cursor-default items-center gap-2 rounded-control px-3 text-sm text-fg outline-none",
                "data-focused:bg-accent-subtle",
                // destaque virtual: anel interno sempre (o foco DOM está no input)
                "data-focused:outline-2 data-focused:outline-solid data-focused:-outline-offset-2 data-focused:outline-focus",
              )}
            >
              {({ isSelected }) => (
                <>
                  <Check aria-hidden="true" className={clsx("size-4 shrink-0", isSelected ? "visible" : "invisible")} />
                  <span className={clsx("flex-1", isSelected && "font-medium")}>{item.label}</span>
                  {item.detail && <span className="tabular-nums text-fg-secondary">{item.detail}</span>}
                </>
              )}
            </ListBoxItem>
          )}
        </ListBox>
      </Popover>
    </ComboBox>
  );
}
```

> O botão ▾ do React Aria já sai da ordem de Tab (`excludeFromTabOrder`), como o padrão APG recomenda.

## Uso

```tsx exemplo
<Combobox
  id="banco"
  label="Banco"
  hint="Digite o nome ou o código"
  required
  options={bancos}             // [{ id: "341", label: "Itaú Unibanco", detail: "341" }, …]
  value={banco}
  onChange={setBanco}
  error={fieldErrors.banco}
/>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Filtro por "contém", sem acento | Filtro só pelo começo, sensível a acento |
| "Nenhuma opção encontrada" | Lista vazia sem texto |
| Escolher só preenche o campo | Escolher já envia ou navega |
| Rótulo visível acima | Placeholder como rótulo |
| `Select` nativo para poucas opções | Combobox para 5 opções fixas |

## Critérios de aceite

- [ ] Digitar "sao" encontra "São Paulo"
- [ ] ↑/↓ destacam opções com anel visível nos dois temas; Enter escolhe; Esc fecha e restaura o texto
- [ ] Leitor anuncia número de resultados e a opção destacada
- [ ] Obrigatório e erro anunciados como no FormField; sem balão nativo
- [ ] Funciona dentro de um Dialog
- [ ] A 320px, a lista tem a largura do campo
