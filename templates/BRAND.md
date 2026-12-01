# BRAND.md — <Nome do Produto>

> Brief de marca do produto. Copie para a raiz do projeto, preencha **todos** os campos e mantenha ao lado do `DESIGN_SYSTEM.md`.
> A IA lê este arquivo para tomar as decisões que o design system deixa em aberto. Campo vazio vira a "média" visual do modelo, que é justamente a cara genérica de IA que queremos evitar.
>
> **Este arquivo nunca pode contrariar o `DESIGN_SYSTEM.md` nem a ABNT NBR 17225.**

---

## 1. Produto

| Campo | Resposta |
|---|---|
| O que é (1 frase) | |
| Público principal | ex.: analistas financeiros, uso diário de 6h, desktop |
| Contexto de uso | ex.: escritório, monitores grandes, muitas abas abertas |
| Tipo de interface | `app de dados` · `SaaS operacional` · `site institucional` · `painel admin` |
| Densidade padrão | `compact` · `comfortable` |
| Dispositivo principal | `desktop` · `mobile` · `ambos` |

## 2. Personalidade (escolha 3 adjetivos e 3 anti-adjetivos)

| Somos | Não somos |
|---|---|
| ex.: preciso | ex.: divertido |
| ex.: calmo | ex.: chamativo |
| ex.: técnico | ex.: infantil |

## 3. Referências concretas

Produtos reais cuja *sensação* queremos (não copiar visual):

1. ex.: Linear (densidade e tipografia)
2. ex.: Stripe Dashboard (tabelas e hierarquia)
3.

Referências que **não** queremos parecer:

1.

## 4. Decisões visuais

| Decisão | Valor | Justificativa |
|---|---|---|
| Cor-base da marca (OKLCH) | | |
| Matiz dos neutros | | |
| Fonte de texto (`--font-family-sans`) | | Proibido usar Inter/Roboto/system sem justificativa |
| Fonte de títulos (`--font-family-display`) | | Igual à de texto ou uma segunda família, nunca mais que 2 |
| Fonte mono | | |
| Espaçamento de letras (`--tracking-ui/body/heading`, `--word-spacing`) | `padrão` (0.06em / 0.08em) | Só mudar se a fonte pedir |
| Raios (indicator / control / container) | | Dentro do teto 4 / 6 / 8px |
| `--focus-ring` customizado? | `não` | Se sim: anexar prova de ≥ 3:1 contra todos os fundos |
| Ícones (biblioteca, traço) | ex.: Lucide, stroke 1.5 | Uma biblioteca só |

## 5. Voz e microcopy

| Campo | Resposta |
|---|---|
| Tratamento | `você` · `o(a) senhor(a)` |
| Tom | ex.: direto, sem exclamações |
| Termos do domínio (glossário) | ex.: "lançamento", não "transação" |
| Palavras proibidas no produto | |

## 6. Acessibilidade específica do produto

| Item | Resposta |
|---|---|
| Há formulários críticos? (NBR 3.19: financeiro, jurídico, exclusão de dados, provas) | Liste e defina a etapa de revisão/confirmação |
| Há limites de tempo / sessão? (NBR 5.16.2) | Duração e mecanismo de extensão |
| Há mídia (áudio/vídeo)? (NBR 5.14) | Legendas, audiodescrição, Libras |
| Há conteúdo de terceiros? (NBR Anexo A.1.5) | |
| Mecanismo de ajuda e sua posição fixa (NBR 5.7.16) | |
| Meta de conformidade | `regular` (mínimo) · `plena` (justificar recomendações não atendidas) |
| Alvos de 44px em qualquer ponteiro? (NBR 5.8.6 integral) | `não` (padrão: 36px no mouse, 44px no touch) · `sim`: `<html data-target-size="large">`. Recomendado para público amplo (serviços ao cidadão, idosos, baixa familiaridade digital) |

## 7. Exceções ao design system

Toda exceção precisa de justificativa e data. Exceções de acessibilidade **não são permitidas**.

| Data | Regra | Exceção | Motivo |
|---|---|---|---|
| | | | |
