# Matriz de conformidade: ABNT NBR 17225:2025

> Mapeia **cada um dos 146 itens** da norma (96 requisitos + 50 recomendações) para o lugar onde o design system o atende.
> Os títulos são os nomes oficiais dos itens. As descrições são **paráfrases**: consulte o texto oficial da ABNT para a redação normativa.

## Metas

| Nível (NBR seção 4) | Exige | Nossa meta |
|---|---|---|
| **Conformidade regular** | Todos os requisitos. Alinhada a WCAG 2.2 A + AA | **Obrigatória** em todo produto |
| **Conformidade plena** | Requisitos + recomendações; recomendação não atendida exige justificativa | Recomendações baratas no nível do DS são **adotadas por padrão**. As demais ficam com justificativa abaixo ou a cargo do produto (`BRAND.md` §6) |

## Legenda

| Tipo | | Onde | |
|---|---|---|---|
| **R** | Requisito (obrigatório) | **TOK** | Tokens (`tokens/*.css`) |
| **Rec ✓** | Recomendação adotada pelo DS | **BASE** | `base.css` (comportamento global) |
| **Rec ◐** | Recomendação adotada parcialmente (justificativa na linha) | **COMP** | Contrato de componente (`DESIGN_SYSTEM.md` §11) |
| **Rec ○** | Recomendação delegada ao produto | **REG** | Regra para a IA (`DESIGN_SYSTEM.md` §§3–14) |
| | | **PROD** | Responsabilidade do produto/conteúdo |

---

## 5.1 Interação por teclado

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.1.1 Indicador de foco visível | R | 2.4.7 | BASE | Outline global 2px `--focus-ring` em `:focus-visible`; remoção proibida (§9, §14 #32) |
| 5.1.2 Elemento em foco totalmente visível | Rec ✓ | 2.4.11, 2.4.12 | BASE, COMP | `scroll-padding` com `--sticky-top/bottom`; toasts não cobrem o foco |
| 5.1.3 Elemento em foco parcialmente visível | R | 2.4.11 | BASE | Atendido por 5.1.2 |
| 5.1.4 Ordem de foco previsível | R | 2.4.3 | REG | DOM = ordem visual; `tabIndex` > 0 proibido; foco volta ao gatilho ao fechar overlays (§10.2) |
| 5.1.5 Uso de foco | Rec ✓ | 2.1.1, 2.1.3 | REG | Só elementos interativos (e regiões roláveis) são focáveis |
| 5.1.6 Armadilha de foco | R | 2.1.2 | COMP | Dialog/Drawer prendem o foco **com** saída por Esc; nenhum outro componente prende |
| 5.1.7 Conteúdo adicional | Rec ◐ | 1.4.13 | COMP | Menus abrem por clique. **Justificativa:** tooltip em hover/foco é mantido para rótulos de IconButton, sempre redundante ao nome acessível e à ação |
| 5.1.8 Conteúdo adicional persistente | R | 1.4.13 | COMP | Tooltip (React Aria) reabre no hover do próprio tooltip, fecha com atraso de 300ms, sem timer (`tooltip.md`) |
| 5.1.9 Conteúdo adicional dispensável | R | 1.4.13 | COMP | Esc fecha o tooltip sem mover o foco (`tooltip.md`) |
| 5.1.10 Atalhos de teclado | Rec ✓ | 2.1.4 | REG | Atalhos globais sempre com modificador |
| 5.1.11 Atalhos de teclado sem tecla modificadora | R | 2.1.4 | REG | Atendido por 5.1.10; atalhos de tecla única só com o componente em foco |
| 5.1.12 Acessibilidade por teclado total | Rec ✓ | 2.1.1, 2.1.3 | COMP | Todos os componentes do catálogo seguem o ARIA APG |
| 5.1.13 Acessibilidade por teclado parcial | R | 2.1.1 | COMP | Atendido por 5.1.12 |
| 5.1.14 Mecanismos de entrada simultâneos | Rec ✓ | 2.5.6 | REG | Proibido desativar mouse, touch ou teclado por detecção de dispositivo |
| 5.1.15 Comportamento de componentes customizados | Rec ✓ | 2.1.1, 2.1.3 | COMP | Padrões de teclado do APG via React Aria Components |
| 5.1.16 Instruções para componentes customizados | R | 3.3.2 | COMP | Componentes complexos (reordenação, editor, multi-combobox) exibem instruções visíveis ligadas por `aria-describedby` |

## 5.2 Imagens

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.2.1 Texto alternativo para imagens de conteúdo | R | 1.1.1 | COMP, PROD | `Image` exige `alt`; o produto escreve o texto (§8.2) |
| 5.2.2 Texto alternativo para imagens funcionais | R | 1.1.1, 2.4.4, 2.4.9 | COMP | `IconButton` exige `label`; imagem dentro de link descreve o destino |
| 5.2.3 Texto alternativo para imagens decorativas | R | 1.1.1 | COMP | Ícones com texto ao lado: `aria-hidden`; `alt=""` explícito |
| 5.2.4 Descrição para imagens complexas | R | 1.1.1 | COMP, PROD | `ChartFrame`: descrição com a conclusão + "Ver dados em tabela" obrigatório (`chart.md`); diagramas com descrição adjacente |
| 5.2.5 Imagens de texto | R | 1.1.1, 1.4.5, 1.4.9 | REG | Proibidas (exceto logotipo) |
| 5.2.6 Texto alternativo para mapas de imagens | R | 1.1.1 | PROD | Evitar mapas de imagem; se usados, `alt` por área |

## 5.3 Cabeçalhos

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.3.1 Semântica de cabeçalho | R | 1.3.1 | COMP | `Heading` renderiza `h1`–`h6` reais; `level` independente de `size` |
| 5.3.2 Uso de cabeçalhos | R | 1.3.1, 2.4.6 | REG | Heading só para identificar seção, nunca para estilizar texto |
| 5.3.3 Cabeçalho principal | Rec ✓ | 2.4.6, 2.4.10 | COMP | `PageHeader` renderiza o único `h1`; `Section` e `Card` calculam os demais níveis |
| 5.3.4 Seções com cabeçalhos | Rec ✓ | 2.4.10 | REG | Toda seção tem heading (visível ou `sr-only`) |
| 5.3.5 Estrutura de cabeçalhos | R | 1.3.1, 2.4.6, 2.4.10 | REG | Sem pular níveis |

## 5.4 Regiões

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.4.1 Semântica de região | R | 1.3.1, 1.3.6 | COMP | `AppShell` com `header`/`nav`/`main`/`aside`/`footer` nativos |
| 5.4.2 Uso de regiões | R | 1.3.1, 1.3.6 | REG | Cada região contém o tipo de conteúdo correspondente |
| 5.4.3 Conteúdo em regiões | Rec ✓ | 1.3.6 | COMP | `AppShell` garante que todo conteúdo esteja em alguma região |
| 5.4.4 Regiões únicas | Rec ✓ | 1.3.1, 1.3.6 | COMP | Um único `header`, `main` e `footer` de página |
| 5.4.5 Regiões identificadas unicamente | R | 1.3.1, 4.1.2 | REG | Vários `nav`/`aside`/`section[aria-label]` com nomes distintos |

## 5.5 Listas

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.5.1 Semântica de lista | R | 1.3.1 | REG, BASE | `ul`/`ol`/`dl`; `role="list"` quando sem marcador (Safari) |
| 5.5.2 Uso de listas | R | 1.3.1 | REG | Listas só para itens da mesma natureza |

## 5.6 Tabelas

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.6.1 Semântica de tabela | R | 1.3.1 | COMP | `Table` usa `<table>`; proibido grid de `div` para dados |
| 5.6.2 Uso de tabelas | R | 1.3.1 | REG | Proibidas tabelas de layout |
| 5.6.3 Cabeçalhos de tabela | R | 1.3.1 | COMP | `<th scope="col|row">`; tabelas complexas com `headers`/`id` |
| 5.6.4 Título de tabela | Rec ✓ | 2.4.6, 2.4.10 | COMP | `caption` é prop obrigatória do `Table` |
| 5.6.5 Título de tabela associado | R | 1.3.1 | COMP | Renderizado como `<caption>` |
| 5.6.6 Descrição para tabelas complexas | Rec ✓ | 3.1.5 | COMP | Prop `description` ligada por `aria-describedby` |

## 5.7 Links e navegação

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.7.1 Semântica de link | R | 1.3.1 | REG | `<a href>` sempre |
| 5.7.2 Uso de links | R | 1.3.1 | REG | Links navegam, botões executam |
| 5.7.3 Propósito do link sem contexto | Rec ✓ | 2.4.4, 2.4.9 | REG | Proibido "clique aqui"/"saiba mais" sem complemento |
| 5.7.4 Propósito do link no contexto | R | 2.4.4 | REG | Atendido por 5.7.3 |
| 5.7.5 Links com identificação consistente | Rec ✓ | 3.2.4, 2.4.9 | REG | Mesmo texto → mesmo destino |
| 5.7.6 Links que abrem em uma nova guia ou janela | Rec ✓ | 2.4.4, 2.4.9, 3.2.5 | COMP | Ícone + "(abre em nova aba)" oculto |
| 5.7.7 Links para arquivos (não HTML) | Rec ✓ | 2.4.4, 2.4.9 | REG | "Nome (PDF, 2,4 MB)" |
| 5.7.8 Links para sites externos | Rec ✓ | 2.4.4, 2.4.9 | COMP | Indicador de link externo |
| 5.7.9 Texto complementar do link | Rec ✓ | 2.4.4 | REG | Sem `title`/`aria-label` repetindo o texto visível |
| 5.7.10 Links adjacentes | Rec ✓ | 2.4.4 | COMP | Card clicável com um único link |
| 5.7.11 Links para contornar blocos de conteúdo | Rec ✓ | 2.4.1 | COMP | `SkipLink` em toda página |
| 5.7.12 Links para contornar blocos em conjunto de páginas | R | 2.4.1 | COMP | `SkipLink` no `AppShell` |
| 5.7.13 Alternativas para localização | R | 2.4.5 | PROD | Navegação + busca ou mapa do site; etapas de processo são exceção |
| 5.7.14 Localização em conjunto de páginas | Rec ✓ | 2.4.8 | COMP | `Breadcrumb` e `aria-current="page"` na navegação |
| 5.7.15 Navegação consistente | R | 3.2.3 | COMP | `AppShell` fixa a ordem da navegação |
| 5.7.16 Ajuda consistente | R | 3.2.6 | COMP | Slot `help` do `AppShell` em posição fixa |

## 5.8 Botões e controles

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.8.1 Semântica de botão | R | 1.3.1 | COMP | `<button>` nativo |
| 5.8.2 Uso de botões | R | 1.3.1 | REG | Botões só para ações |
| 5.8.3 Propósito do botão | R | 4.1.2, 2.4.6 | COMP | Rótulo verbo + objeto; `IconButton` com `label` obrigatório |
| 5.8.4 Identificação consistente na página | Rec ✓ | 3.2.4 | REG | Mesma ação = mesmo rótulo e ícone |
| 5.8.5 Identificação consistente em conjunto de páginas | R | 3.2.4 | REG | Tabela ação → ícone → rótulo no `BRAND.md` |
| 5.8.6 Área de acionamento (aprimorada) | Rec ◐ | 2.5.8, 2.5.5 | TOK | 44×44px em ponteiro grosso (automático) e no tamanho `lg`. Produto pode ativar 44px em tudo com `data-target-size="large"` (`BRAND.md` §6). **Justificativa:** sem essa opção, o mínimo em ponteiro fino é 36px, para preservar densidade em apps de dados de uso desktop |
| 5.8.7 Área de acionamento (mínima) | R | 2.5.8 | TOK | Controles ≥ 36px; piso absoluto de 24px |
| 5.8.8 Mudança de contexto previsível | Rec ✓ | 3.2.1, 3.2.2, 3.2.5 | REG | Mudança de contexto só por ação explícita |
| 5.8.9 Mudança de contexto previsível no foco | R | 3.2.1 | REG | Nada navega em foco/hover |
| 5.8.10 Mudança de contexto previsível na entrada | R | 3.2.2 | REG | `select` não navega no `onChange`; botão "Aplicar" |
| 5.8.11 Acionamento por ponteiro único | R | 2.5.2 | REG | Ações no `click` (up-event), nunca `pointerdown` |
| 5.8.12 Operação por gestos de ponteiro | R | 2.5.1 | REG | Alternativa por clique/toque simples |
| 5.8.13 Operação por movimento de arrastar | R | 2.5.7 | COMP | Reordenação com botões/menu; slider com clique e teclado; `FileUpload` com botão "Selecionar arquivo" (arrastar é atalho) |
| 5.8.14 Operação por movimento | R | 2.5.4 | REG | Sem funções acionadas por movimento do aparelho sem alternativa |
| 5.8.15 Controles com retorno | Rec ✓ | 1.3.3, 4.1.3 | COMP | Estados pressed/loading + mensagem de status |

## 5.9 Formulários e entrada de dados

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.9.1 Rótulo de campo | R | 3.3.2, 4.1.2 | COMP | `FormField` com rótulo visível; busca com botão pode usar `aria-label` |
| 5.9.2 Rótulo de campo previsível | R | 1.3.2, 3.3.2 | COMP | Rótulo sempre acima; checkbox/radio à direita |
| 5.9.3 Rótulo de campo associado | R | 1.3.1 | COMP | `htmlFor` gerado automaticamente |
| 5.9.4 Rótulo de campo descritivo | R | 2.4.6 | REG | Rótulo identifica o propósito |
| 5.9.5 Textos de ajuda previsíveis | R | 3.3.2 | COMP | Ajuda sempre entre rótulo e campo |
| 5.9.6 Campos relacionados | R | 1.3.1 | COMP | `fieldset` + `legend` |
| 5.9.7 Campos obrigatórios | R | 3.3.2 | COMP | Texto "(obrigatório)" no rótulo + `aria-required="true"` no controle (formulários com `noValidate`; atributo `required` proibido) |
| 5.9.8 Tipo de dado determinado | R | 1.3.5 | REG | `type`, `inputMode`, `autoComplete` |
| 5.9.9 Mensagem de erro descritiva | R | 3.3.1 | COMP | Erro em texto, nomeando o campo; `ErrorSummary` com links e foco (`error-summary.md`) |
| 5.9.10 Sugestão de correção | R | 3.3.3 | REG | Mensagem diz como corrigir |
| 5.9.11 Prevenção de erro | Rec ◐ | 3.3.4, 3.3.6 | REG | Desfazer ou confirmação em toda ação destrutiva. **Justificativa:** formulários simples e reversíveis (ex.: editar nome de exibição) não exigem etapa de revisão |
| 5.9.12 Prevenção de erro para formulários críticos | R | 3.3.4 | REG, PROD | Revisão, confirmação ou desfazer; o produto lista os formulários críticos no `BRAND.md` |
| 5.9.13 Ajuda contextual | Rec ✓ | 3.3.5 | COMP | Slot de texto de ajuda no `FormField` |
| 5.9.14 Botão de submissão | Rec ✓ | 3.2.2 | REG | Todo formulário tem botão de envio |
| 5.9.15 Reentrada de dados | R | 3.3.7 | REG | Preenchimento automático/"usar o mesmo endereço" |
| 5.9.16 Validação sensorial ou por movimento | R | 1.1.1, 2.5.4, 2.5.6 | REG, PROD | Alternativa sem exigência sensorial/motora (Anexo A.1.1, A.1.2) |
| 5.9.17 Autenticação acessível (aprimorado) | Rec ○ | 3.3.8, 3.3.9 | PROD | Recomendado: passkey/link mágico |
| 5.9.18 Autenticação acessível (mínima) | R | 3.3.8 | REG | Colar e gerenciador de senha permitidos, mostrar senha, `one-time-code` |

## 5.10 Apresentação

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.10.1 Características sensoriais | R | 1.3.3 | REG | Instruções sem "botão verde"/"à direita" |
| 5.10.2 Ordem de apresentação | R | 1.3.2 | REG | Sem reordenação visual que altere o sentido |
| 5.10.3 Orientação de exibição | R | 1.3.4 | REG | Sem bloqueio de orientação |
| 5.10.4 Design responsivo | R | 1.4.10 | REG | Funciona em 320px; rolagem 2D só em tabela/gráfico/mapa dentro de região focável |
| 5.10.5 Área do indicador de foco visível | Rec ✓ | 2.4.13 | BASE | Outline 2px ao redor de todo o perímetro |

## 5.11 Uso de cores

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.11.1 Uso de cores | R | 1.4.1 | REG, BASE | Status com ícone+texto; links sublinhados; estados selecionados com indicador de forma (peso de fonte sozinho não conta) |
| 5.11.2 Contraste para texto (aprimorado) | Rec ◐ | 1.4.3, 1.4.6 | TOK | `text-primary` ≥ 7:1. **Justificativa:** `text-secondary` e textos de status ficam em ≥ 4.5:1 para manter hierarquia visual |
| 5.11.3 Contraste para texto (mínimo) | R | 1.4.3 | TOK | Contratos da §3.3; placeholder incluso |
| 5.11.4 Contraste para componentes | R | 1.4.11 | TOK | `border-control` ≥ 3:1; indicador de estado com significado ≥ 3:1 contra o estado oposto. *Interpretação:* hover/pressed fora da exigência |
| 5.11.5 Contraste para objetos gráficos | R | 1.4.11 | TOK | `accent`/`status` ≥ 3:1; paleta `--chart-1..8` ≥ 3:1 sobre `bg-surface` nos dois temas, validada para daltonismo (`chart.md`) |
| 5.11.6 Contraste para indicador de foco visível | R | 1.4.11, 2.4.13 | TOK | `--focus-ring` ≥ 3:1 sobre fundos neutros; `data-surface="inverse"` obrigatório em contêineres preenchidos (troca para `--focus-ring-inverse`) |

## 5.12 Conteúdo textual

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.12.1 Espaçamento entre as linhas | R | 1.4.12, 1.4.8 | TOK | Proposição 1: entrelinha 1.5 em blocos de texto |
| 5.12.2 Espaçamento entre os parágrafos | R | 1.4.12, 1.4.8 | REG | Proposição 1 no componente `Prose` (2em entre parágrafos por padrão); proposição 2 nos textos curtos de interface (layout suporta 2em sem perda) |
| 5.12.3 Espaçamento entre as letras | R | 1.4.12 | REG | Proposição 2: suporta 0.12em sem perda |
| 5.12.4 Espaçamento entre as palavras | R | 1.4.12 | REG | Proposição 2: suporta 0.16em sem perda |
| 5.12.5 Alinhamento de blocos de texto | Rec ✓ | 1.4.8 | REG | Alinhado à esquerda; justificado proibido |
| 5.12.6 Largura de blocos de texto | R | 1.4.10, 1.4.8 | TOK | `max-w-reading` = 60ch (≈ 65–75 caracteres reais; ≤ 80) |
| 5.12.7 Texto redimensionado | R | 1.4.4, 1.4.8 | TOK, REG | Fontes em `rem`; sem altura fixa em texto; teste a 200% |
| 5.12.8 Semântica de texto especial | R | 1.3.1 | REG | `em`, `strong`, `blockquote`, `abbr`, `code` |
| 5.12.9 Uso de texto especial | R | 1.3.1 | REG | Elementos usados só pelo significado |
| 5.12.10 Definições de significado | Rec ○ | 3.1.3 | PROD | Glossário do domínio |
| 5.12.11 Siglas e abreviaturas | Rec ✓ | 3.1.4 | REG | Por extenso na 1ª ocorrência ou `<abbr>` |
| 5.12.12 Nível de linguagem | Rec ✓ | 3.1.5 | REG | Linguagem simples (§13) |
| 5.12.13 Pronúncia identificada | Rec ○ | 3.1.6 | PROD | Caso a caso |

## 5.13 Codificação e marcação semântica

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.13.1 Título da página | R | 2.4.2 | COMP, PROD | `PageHeader` define `"Página — Produto"` via `useDocumentTitle`; o produto garante títulos únicos por rota |
| 5.13.2 Idioma da página | R | 3.1.1 | PROD | `<html lang="pt-BR">` |
| 5.13.3 Idioma das partes da página | R | 3.1.2 | REG | `lang` em trechos estrangeiros |
| 5.13.4 Título do frame | R | 1.3.1, 4.1.2 | REG | Todo `iframe` com `title` único |
| 5.13.5 Zoom não bloqueado | R | 1.4.4, 1.4.10 | PROD | Viewport sem `maximum-scale`/`user-scalable=no` |
| 5.13.6 Ordem de leitura | R | 1.3.2 | REG | DOM em ordem lógica |
| 5.13.7 Texto visível no nome acessível | R | 2.5.3 | REG | `aria-label` começa com o texto visível |
| 5.13.8 Mensagens de status | R | 4.1.3 | COMP | Região de status única montada pelo `AppShell` + `announce()` (`status-region.md`); usada por Toast, `Button loadingText`, contagens e cargas; `ErrorSummary` por foco (§10.4) |
| 5.13.9 Propósito identificável | Rec ✓ | 1.3.6 | REG | `autoComplete` + regiões nativas |
| 5.13.10 Componentes com nome acessível | R | 4.1.2 | COMP | Props de rótulo obrigatórias |
| 5.13.11 Elementos nativos | Rec ◐ | 1.3.1 | COMP | Nativo primeiro. **Justificativa:** sem equivalente nativo (combobox, menu, tabs, tooltip) usa-se React Aria Components, que atende 5.13.12 e 5.13.13. Modais usam o `Modal` do React Aria em vez de `<dialog>`: o nativo deixaria inertes os menus e listas em portal (`dialog.md`) |
| 5.13.12 Semântica de componentes customizados | R | 1.3.1, 4.1.2 | COMP | React Aria Components: função, estado e valor programáticos |
| 5.13.13 Estados, propriedades e valores de componentes customizados | R | 4.1.2 | COMP | Idem |

## 5.14 Áudio e vídeo

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.14.1 Alternativa em texto para áudio | R | 1.2.1 | PROD | Transcrição |
| 5.14.2 Legendas descritivas para vídeo | R | 1.2.2 | PROD, COMP | Player com `<track kind="captions">` |
| 5.14.3 Transcrição para vídeo | Rec ○ | 1.2.1, 1.2.3, 1.2.8 | PROD | |
| 5.14.4 Audiodescrição para vídeo | R | 1.2.1, 1.2.3, 1.2.5 | PROD | |
| 5.14.5 Audiodescrição estendida para vídeo | Rec ○ | 1.2.3, 1.2.5, 1.2.7 | PROD | |
| 5.14.6 Janela de Libras para conteúdo em áudio | Rec ○ | 1.2.6 | PROD | |
| 5.14.7 Controle de áudio | R | 1.4.2 | COMP | Sem autoplay > 3s; volume próprio |
| 5.14.8 Áudio sem ruído | Rec ○ | 1.4.7 | PROD | |
| 5.14.9 Legendas para áudio e vídeo ao vivo | R | 1.2.4 | PROD | |
| 5.14.10 Transcrição para áudio ao vivo | Rec ○ | 1.2.9 | PROD | |

## 5.15 Animação

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.15.1 Controle de animação | R | 2.2.2 | REG | Proibidos loops decorativos, carrossel automático e shimmer (§7) |
| 5.15.2 Animações acionadas por interação | Rec ✓ | 2.3.3 | BASE | `prefers-reduced-motion` remove movimento |
| 5.15.3 Flash intermitente | Rec ✓ | 2.3.1, 2.3.2 | REG | Nada pisca mais de 3×/s |
| 5.15.4 Flash intermitente limitado | R | 2.3.1 | REG | Atendido por 5.15.3 |

## 5.16 Tempo

| Item | Tipo | C.S. WCAG 2.2 (citados na norma) | Onde | Como é atendido |
|---|---|---|---|---|
| 5.16.1 Limite de tempo | Rec ○ | 2.2.1, 2.2.3 | PROD | Evitar limites; quando existirem, ver 5.16.2 |
| 5.16.2 Limite de tempo ajustável | R | 2.2.1 | COMP | `SessionTimeoutDialog`: aviso 2 min antes, "Continuar conectado" (e Esc) renovam; tempo derivado do horário de expiração (`session-timeout.md`) |
| 5.16.3 Controle de atualização | R | 2.2.2 | REG | Pausar/frequência em conteúdo ao vivo; "N novos itens: mostrar" |
| 5.16.4 Interrupções | Rec ✓ | 2.2.4 | REG | Sem modais espontâneos; avisos não críticos não interrompem |
| 5.16.5 Reautenticação | Rec ✓ | 2.2.1, 2.2.5 | REG, PROD | Dados preservados após reautenticar: `onExpire` do `SessionTimeoutDialog` salva o rascunho (`session-timeout.md`) |
| 5.16.6 Tempo de inatividade | Rec ✓ | 2.2.1, 2.2.6 | REG, PROD | Aviso antes de perda de dados por inatividade (`SessionTimeoutDialog`) |

---

## Anexo A: itens problemáticos (informativo)

| Item | Posição do DS |
|---|---|
| A.1.1 CAPTCHA | Evitar. Se inevitável: identificado como CAPTCHA + alternativa em outra modalidade, sem dificuldade excessiva |
| A.1.2 Reconhecimento facial / biometria | Orientações de posicionamento acessíveis + método alternativo de identificação |
| A.1.3 Conteúdo só por foco/hover | Tooltip nunca é fonte exclusiva; `title` proibido; ações nunca só no hover |
| A.1.4 Conteúdo inserido por CSS | Proibido texto significativo em `::before`/`::after` |
| A.1.5 Conteúdo de terceiros | Preferir fontes acessíveis; avisar quando houver barreira (registrar no `BRAND.md`) |
| A.1.6 Componentes customizados | Nativo primeiro; senão, biblioteca APG |
| A.1.7 Arquivos acessíveis | PDFs/planilhas disponibilizados devem ser acessíveis no próprio formato |
| A.1.8 Tabelas para leiaute | Proibidas |
| A.1.9 Marcação conforme especificação | Lint de HTML/JSX (ex.: `eslint-plugin-jsx-a11y`) no CI |

## Contagem

| Seção | Requisitos | Recomendações |
|---|---|---|
| 5.1 Teclado | 9 | 7 |
| 5.2 Imagens | 6 | 0 |
| 5.3 Cabeçalhos | 3 | 2 |
| 5.4 Regiões | 3 | 2 |
| 5.5 Listas | 2 | 0 |
| 5.6 Tabelas | 4 | 2 |
| 5.7 Links | 7 | 9 |
| 5.8 Botões | 11 | 4 |
| 5.9 Formulários | 14 | 4 |
| 5.10 Apresentação | 4 | 1 |
| 5.11 Cores | 5 | 1 |
| 5.12 Texto | 8 | 5 |
| 5.13 Codificação | 11 | 2 |
| 5.14 Mídia | 5 | 5 |
| 5.15 Animação | 2 | 2 |
| 5.16 Tempo | 2 | 4 |
| **Total** | **96** | **50** |
