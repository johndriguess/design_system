# Tabs

> Lote: D · Status: rascunho · Itens NBR 17225: 5.1.1, 5.1.4, 5.10.4, 5.11.1, 5.11.4, 5.13.12, 5.13.13

Alterna entre **painéis de conteúdo da mesma página**: "Dados gerais · Endereços · Histórico" de um cliente.

## Quando usar

- Conteúdo relacionado, de mesmo nível, que a pessoa consulta um de cada vez.
- **Não** use para:
  - **navegação entre páginas** (URLs diferentes): use links numa `<nav>` com `aria-current="page"`. Tabs com `role="tablist"` não são navegação;
  - etapas sequenciais (passo 1, 2, 3);
  - conteúdo que precisa ser comparado lado a lado;
  - mais de ~6 abas: reorganize a informação.

## Anatomia

```
 Dados gerais   Endereços (2)   Histórico
 ━━━━━━━━━━━━                                 ← aba ativa: borda inferior de 2px accent
─────────────────────────────────────────────  ← linha da lista: border-line-subtle
[painel da aba ativa]
```

| Slot | Regra |
|---|---|
| aba | `min-h-control-md px-3 text-sm`. Inativa `text-fg-secondary`; ativa `text-fg font-medium` + **borda inferior 2px `border-accent`** |
| contagem | `Badge count` opcional ("Endereços" + 2) |
| painel | Recebe o conteúdo da aba ativa. `pt-6` |

## Indicador da aba ativa (NBR 5.11.1, 5.11.4)

- A **borda inferior** de 2px é o indicador. Ela é de forma (não só cor) e tem ≥ 3:1 contra a aba inativa, cuja borda é transparente: `accent` sobre `surface`/`canvas` (§3.3).
- É **borda**, não fundo nem pseudo-elemento com `background`. Assim continua visível no alto contraste do Windows.
- Peso `font-medium` acompanha, mas sozinho não conta.

## Teclado (padrão APG Tabs, via React Aria)

| Tecla | Ação |
|---|---|
| Tab | Entra na aba ativa; o próximo Tab vai para o painel |
| ← / → | Move entre abas (circular) |
| Home / End | Primeira / última aba |
| Enter / Espaço | Ativa a aba focada (no modo manual) |

**Ativação:**
- **automática** (padrão): mover com as setas já troca o painel. Para painéis leves, já carregados.
- **manual** (`activation="manual"`): as setas só movem o foco; Enter/Espaço ativa. **Obrigatória** quando o painel busca dados ou é pesado, para que percorrer as abas não dispare carregamentos.

## 320px (NBR 5.10.4)

A lista de abas rola na horizontal dentro de si mesma (`overflow-x-auto`), sem rolar a página. A aba focada entra na área visível ao receber foco. O anel de foco é interno (`-outline-offset-2`) para não ser cortado pela rolagem.

## Acessibilidade

- `role="tablist"`/`tab`/`tabpanel`, `aria-selected`, `aria-controls`: React Aria.
- Nome da lista: `aria-label` obrigatório ("Seções do cliente").
- O painel é focável (`tabIndex=0`) só quando não tem elementos focáveis (React Aria cuida disso).
- O painel inativo sai do DOM. Estado de formulário em abas diferentes deve ficar no produto, não nos campos desmontados.

## Implementação de referência

```tsx
// tabs.tsx
import type { ReactNode } from "react";
import { Tab as AriaTab, TabList, TabPanel, Tabs as AriaTabs } from "react-aria-components";
import { clsx } from "clsx";

export interface TabItem {
  id: string;
  label: ReactNode;
  content: ReactNode;
}

export interface TabsProps {
  /** Nome da lista de abas: "Seções do cliente". */
  "aria-label": string;
  items: TabItem[];
  selected?: string;
  onSelectedChange?: (id: string) => void;
  defaultSelected?: string;
  activation?: "automatic" | "manual";
  className?: string;
}

export function Tabs({
  items, selected, onSelectedChange, defaultSelected, activation = "automatic", className, ...aria
}: TabsProps) {
  return (
    <AriaTabs
      selectedKey={selected}
      defaultSelectedKey={defaultSelected}
      onSelectionChange={(key) => onSelectedChange?.(String(key))}
      keyboardActivation={activation}
      className={clsx("flex flex-col", className)}
    >
      <TabList
        aria-label={aria["aria-label"]}
        className="flex gap-1 overflow-x-auto border-b border-line-subtle"
      >
        {items.map((t) => (
          <AriaTab
            key={t.id}
            id={t.id}
            className={clsx(
              "flex min-h-control-md shrink-0 cursor-default items-center gap-2 whitespace-nowrap",
              "border-b-2 border-transparent px-3 text-sm text-fg-secondary",
              "transition-colors duration-(--duration-fast) ease-standard",
              "data-hovered:text-fg",
              "data-selected:border-accent data-selected:font-medium data-selected:text-fg",
              // outline-none zera o estilo do contorno; outline-solid o devolve no foco
              "outline-none data-focus-visible:outline-2 data-focus-visible:outline-solid data-focus-visible:-outline-offset-2 data-focus-visible:outline-focus",
              "data-disabled:opacity-50",
            )}
          >
            {t.label}
          </AriaTab>
        ))}
      </TabList>
      {items.map((t) => (
        <TabPanel
          key={t.id}
          id={t.id}
          className="pt-6 outline-none data-focus-visible:outline-2 data-focus-visible:outline-solid data-focus-visible:outline-offset-2 data-focus-visible:outline-focus"
        >
          {t.content}
        </TabPanel>
      ))}
    </AriaTabs>
  );
}
```

## Uso

```tsx exemplo
<Tabs
  aria-label="Seções do cliente"
  activation="manual"
  items={[
    { id: "dados", label: "Dados gerais", content: <DadosGerais /> },
    { id: "enderecos", label: <>Endereços <Badge count={2} countLabel="endereços" /></>, content: <Enderecos /> },
    { id: "historico", label: "Histórico", content: <Historico /> },
  ]}
/>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Borda inferior de 2px na aba ativa | Aba ativa só com cor ou só com negrito |
| `activation="manual"` quando o painel carrega dados | Disparar uma requisição a cada seta |
| Links com `aria-current` para navegar entre páginas | `role="tablist"` como menu de navegação |
| Rolagem horizontal da lista a 320px | Abas quebrando em duas linhas ou cortadas |
| Abas planas | Abas em "pílula" com fundo colorido e sombra |

## Critérios de aceite

- [ ] Setas, Home e End movem entre abas; Tab vai ao painel
- [ ] Modo manual: setas não trocam o painel até Enter/Espaço
- [ ] Aba ativa identificável sem cor e em alto contraste (borda)
- [ ] A 320px, a lista rola sozinha e a aba focada fica visível com o anel inteiro
- [ ] Leitor anuncia "aba, selecionada, 2 de 3"
