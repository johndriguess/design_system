# Input, Textarea

> Lote: A · Status: rascunho · Itens NBR 17225: 5.1.1, 5.8.7, 5.9.1, 5.9.3, 5.9.8, 5.9.15, 5.9.18, 5.10.4, 5.11.3, 5.11.4, 5.12.7, 5.13.9

Sempre dentro de um `FormField` (veja `form-field.md`).

## Quando usar

| Use | Para |
|---|---|
| `Input` | Texto de uma linha: nome, e-mail, CPF, valor, busca |
| `Textarea` | Texto livre de várias linhas: descrição, observação, mensagem |
| ❌ `Select` / `Radio` | Escolha entre opções conhecidas (use esses componentes) |
| ❌ `DateField` | Datas ([`date-field.md`](date-field.md)) |

## Anatomia

```
┌──────────────────────────────────────────┐
│ [prefixo]  valor digitado        [sufixo] │   prefixo/sufixo: "R$", "%", "kg", ícone de busca
└──────────────────────────────────────────┘
```

| Slot | Obrigatório | Regra |
|---|---|---|
| campo | sim | `<input>` / `<textarea>` |
| `prefix` / `suffix` | não | Unidade ou ícone, `text-fg-secondary`, `aria-hidden`. A unidade também deve estar no rótulo ou na ajuda ("Valor (R$)"), porque o slot é oculto para tecnologia assistiva |
| contador (Textarea) | quando há limite | "120 de 500 caracteres", abaixo do campo |

## Tamanhos

| Tamanho | Altura mínima | Padding | Fonte |
|---|---|---|---|
| `sm` | `min-h-control-sm` | `px-3 py-2` | `text-base` no touch · `text-sm` com mouse |
| `md` (padrão) | `min-h-control-md` | `px-3 py-2` | idem |
| `lg` | `min-h-control-lg` | `px-4 py-2` | `text-base` |
| Textarea | `min-h-24` (96px) | `px-3 py-2` | idem; `resize-y` |

A fonte nunca fica abaixo de 16px em ponteiro grosso (`text-base pointer-fine:text-sm`). Abaixo disso, o iOS aplica zoom automático ao focar o campo.

**Largura** comunica o tamanho esperado do dado: CEP `max-w-40`, CPF `max-w-52`, telefone `max-w-56`, nome e e-mail `w-full`. Em telas estreitas, todos ocupam `w-full`.

## Estados

| Estado | Visual | Técnico |
|---|---|---|
| Padrão | `border-line-control` (≥ 3:1) · `bg-surface` | — |
| Focus | Outline global 2px. Com prefixo/sufixo, o outline envolve o contêiner inteiro | `has-focus-visible:` no contêiner |
| Erro | `border-danger` + mensagem do `FormField` | `aria-invalid` (via `useField`) |
| Desabilitado | `opacity-50` + `bg-muted` | `disabled`. Evite: prefira read-only ou ocultar |
| Read-only | `bg-muted` + `border-line-subtle` | `readOnly`: continua focável, selecionável e copiável |

Sem estilo de hover: o cursor de texto já comunica a interação, e trocar a borda no hover cria ruído em formulários longos.

## Tipos de dado (NBR 5.9.8, 5.13.9)

| Dado | `type` | `inputMode` | `autoComplete` | Observação |
|---|---|---|---|---|
| Nome completo | `text` | — | `name` | |
| E-mail | `email` | — | `email` | `spellCheck={false}` |
| Telefone/celular | `tel` | — | `tel` | Aceitar com ou sem DDD/máscara |
| CEP | `text` | `numeric` | `postal-code` | |
| Endereço | `text` | — | `street-address`, `address-line1`, `address-level2` (cidade), `address-level1` (UF) | |
| CPF / CNPJ | `text` | `numeric` | `off` | Não existe token padrão |
| Valor monetário | `text` | `decimal` | `off` (ou `transaction-amount`) | Prefixo "R$"; aceitar vírgula |
| Quantidade inteira | `text` | `numeric` | `off` | |
| Data de nascimento | `text` | `numeric` | `bday` | Use `DateField` sem calendário ([`date-field.md`](date-field.md)) |
| Senha atual | `password` | — | `current-password` | Botão "Mostrar senha"; permitir colar |
| Nova senha | `password` | — | `new-password` | Regras visíveis antes de digitar |
| Código por SMS/e-mail | `text` | `numeric` | `one-time-code` | Um campo só, nunca 6 caixas separadas |
| Busca | `search` | — | `off` | Dentro de `role="search"`; rótulo pode ser `sr-only` se houver botão "Buscar" visível |

Regras:

- **NUNCA** `type="number"`:
  - a roda do mouse altera o valor sem querer;
  - zeros à esquerda somem;
  - a validação nativa é inconsistente.
  
  Para números, use `type="text"` + `inputMode` + validação própria.
- **Máscaras** (CPF, CEP, telefone):
  - aceite a entrada **com ou sem** pontuação;
  - formate no `blur`, nunca reposicionando o cursor enquanto a pessoa digita;
  - **NUNCA** bloqueie colar (NBR 5.9.18).
- **NUNCA** `maxLength` em campos com máscara ou em Textarea: ele corta silenciosamente o que é colado. Valide e mostre o erro.
- Dados já informados no mesmo fluxo vêm preenchidos ou selecionáveis (NBR 5.9.15).

## Textarea: contador de caracteres

- Mostre o limite na ajuda ("Até 500 caracteres") e o contador abaixo do campo: `text-xs text-fg-secondary`, `tabular-nums`.
- Passou do limite: o contador fica `text-danger-fg` ("12 caracteres acima do limite") e o envio mostra erro. Nada é cortado.
- Anúncio para leitor de tela: uma região `aria-live="polite"` **separada e oculta**, atualizada só quando faltam 20 caracteres ou menos, com debounce de 1s. Anunciar a cada tecla é proibido.

## Implementação de referência

```tsx
// input.tsx
import { forwardRef, type InputHTMLAttributes, type ReactNode, type TextareaHTMLAttributes } from "react";
import { clsx } from "clsx";
import { useField } from "./form-field";

type Size = "sm" | "md" | "lg";

const heights: Record<Size, string> = {
  sm: "min-h-control-sm px-3",
  md: "min-h-control-md px-3",
  lg: "min-h-control-lg px-4",
};

const surface = "rounded-control border border-line-control bg-surface text-fg";

// Estados aplicados ao próprio <input>/<textarea>.
// ATENÇÃO: `read-only:` só pode ir em campo editável. `:read-only` casa com QUALQUER
// elemento não editável (um <div> inclusive), então no contêiner usamos has-[input:…].
const fieldStates =
  "aria-invalid:border-danger disabled:bg-muted disabled:opacity-50 " +
  "read-only:border-line-subtle read-only:bg-muted";

// Os mesmos estados, lidos a partir do contêiner com prefixo/sufixo.
const wrapperStates =
  "has-[input[aria-invalid=true]]:border-danger has-[input:disabled]:bg-muted has-[input:disabled]:opacity-50 " +
  "has-[input:read-only]:border-line-subtle has-[input:read-only]:bg-muted";

const text = "py-2 text-base pointer-fine:text-sm placeholder:text-fg-placeholder";

export interface InputProps extends Omit<InputHTMLAttributes<HTMLInputElement>, "size" | "prefix"> {
  size?: Size;
  prefix?: ReactNode;
  suffix?: ReactNode;
}

export const Input = forwardRef<HTMLInputElement, InputProps>(function Input(
  { size = "md", prefix, suffix, id, "aria-describedby": describedBy, className, type = "text", ...props },
  ref,
) {
  const field = useField({ id, "aria-describedby": describedBy });

  if (!prefix && !suffix) {
    return (
      <input
        ref={ref}
        type={type}
        {...props}
        {...field}
        className={clsx("block w-full", surface, fieldStates, heights[size], text, className)}
      />
    );
  }

  return (
    <div
      className={clsx(
        "flex w-full items-center gap-2", surface, wrapperStates, heights[size],
        // o foco é desenhado no contêiner, não no input
        "has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-focus",
        className,
      )}
    >
      {prefix && <span aria-hidden="true" className="shrink-0 text-sm text-fg-secondary [&_svg]:size-4">{prefix}</span>}
      <input
        ref={ref}
        type={type}
        {...props}
        {...field}
        className={clsx("min-w-0 flex-1 bg-transparent focus-visible:outline-none", text)}
      />
      {suffix && <span aria-hidden="true" className="shrink-0 text-sm text-fg-secondary [&_svg]:size-4">{suffix}</span>}
    </div>
  );
});

export interface TextareaProps extends TextareaHTMLAttributes<HTMLTextAreaElement> {}

export const Textarea = forwardRef<HTMLTextAreaElement, TextareaProps>(function Textarea(
  { id, "aria-describedby": describedBy, className, rows = 4, ...props },
  ref,
) {
  const field = useField({ id, "aria-describedby": describedBy });
  return (
    <textarea
      ref={ref}
      rows={rows}
      {...props}
      {...field}
      className={clsx("block min-h-24 w-full resize-y px-3 leading-normal", surface, fieldStates, text, className)}
    />
  );
});
```

> `focus-visible:outline-none` no input com adornos só é permitido porque o contêiner desenha o substituto (`has-focus-visible:outline-*`). Fora desse caso, a regra §14 #32 continua valendo.

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Placeholder só como exemplo de formato ("Ex.: 01310-100"), e repetido na ajuda | Placeholder como rótulo ou como única instrução |
| `inputMode="numeric"` para CPF/CEP | `type="number"` |
| Largura proporcional ao dado | CEP ocupando a largura inteira em desktop |
| Aceitar "123.456.789-09" e "12345678909" | Bloquear caracteres ou colar |
| Um campo para código OTP com `one-time-code` | 6 caixas de um dígito |
| `readOnly` para valor exibido que pode ser copiado | `disabled` para "mostrar" um valor |

## Critérios de aceite

- [ ] Borda do campo ≥ 3:1 contra `bg-surface` e `bg-canvas` nos dois temas
- [ ] Texto e placeholder ≥ 4.5:1
- [ ] Focus visível no campo simples e no contêiner com prefixo/sufixo
- [ ] 16px de fonte em `pointer: coarse`
- [ ] Colar funciona em todos os campos, inclusive senha e campos com máscara
- [ ] Gerenciador de senhas preenche os campos de login
- [ ] Textarea cresce sem cortar o texto com espaçamento aumentado; contador não anuncia a cada tecla
