# FormField, Fieldset

> Lote: A · Status: rascunho · Itens NBR 17225: 5.9.1–5.9.7, 5.9.9, 5.9.10, 5.9.13, 5.11.1, 5.13.7, 5.13.10

`FormField` é o contêiner de **todo** campo de formulário com um único controle (Input, Textarea, Select). `Fieldset` agrupa controles relacionados: grupo de checkbox/radio, endereço, data em partes.

Os controles **nunca** são usados soltos num formulário: o rótulo, o texto de ajuda e o erro vêm sempre destes componentes.

## Anatomia (ordem fixa, NBR 5.9.2 / 5.9.5)

```
Rótulo (obrigatório)            ← <label for>      text-sm font-medium text-fg
Texto de ajuda                  ← <p id=…-hint>    text-sm text-fg-secondary
⚠ Mensagem de erro              ← <p id=…-error>   text-sm font-medium text-danger-fg (só com erro)
[ controle ]                    ← recebe id, aria-describedby, aria-invalid, aria-required
```

| Slot | Obrigatório | Regra |
|---|---|---|
| `label` | sim | Sempre visível. Substantivo curto que identifica o dado ("CPF", "Data de nascimento") |
| marcador | quando obrigatório | Texto " (obrigatório)" dentro do `<label>`, `font-normal text-fg-secondary`. Nunca só asterisco |
| `hint` | não | Formato esperado, exemplo, restrição: "Somente números", "Ex.: 01310-100" |
| `error` | quando inválido | Diz **o que** está errado e **como** corrigir (NBR 5.9.9, 5.9.10) |
| controle | sim | Recebe as props de ligação via `useField()` |

Espaçamento: `gap-1` entre rótulo e ajuda; `gap-2` entre esse bloco, o erro e o controle; `gap-6` entre campos do formulário.

**Por que o erro fica acima do controle:**
- o leitor de tela lê na ordem rótulo → ajuda → erro → campo;
- o erro não é coberto pelo teclado virtual nem por autocompletes;
- é o padrão validado em testes do GOV.UK Design System.

## Regras do formulário

- `<form noValidate>`: a validação é do produto. Os balões nativos do navegador são inconsistentes, não seguem o tema e não aparecem no resumo de erros.
- Campo obrigatório: `aria-required="true"` (o `useField` aplica) **e** o marcador visível. Não use o atributo `required`, que dispara o balão nativo.
- Se quase todos os campos forem obrigatórios, ainda assim marque **cada** obrigatório. Não troque por "todos são obrigatórios, exceto…": o marcador por campo é perceptível a todos (NBR 5.9.7).
- Validação: no envio, e depois no `blur` dos campos que a pessoa já editou. Nunca a cada tecla.
- Com 2 ou mais erros no envio: `ErrorSummary` no topo, que recebe foco e tem links para cada campo ([`error-summary.md`](error-summary.md)). Com 1 erro: foco no próprio campo (o `ErrorSummary` faz isso também).
- Campo que pode ter erro precisa de **`id` explícito** no `FormField` ou no `Fieldset` (ex.: `id="cpf"`): é o alvo dos links do resumo.
- O erro some quando o valor fica válido (no `blur` ou no próximo envio), nunca enquanto a pessoa digita.

## Mensagens de erro: como escrever

| Situação | ✅ Escreva | ❌ Não escreva |
|---|---|---|
| Vazio | "Informe o CPF" | "Campo obrigatório" |
| Formato | "Informe a data no formato dd/mm/aaaa, por exemplo 25/12/1990" | "Data inválida" |
| Faixa | "O valor deve ser entre R$ 1,00 e R$ 10.000,00" | "Valor fora do limite" |
| Regra de negócio | "Este e-mail já está cadastrado. Entre na sua conta ou use outro e-mail" | "Erro 409" |
| Segurança (NBR 5.9.10, exceção) | "E-mail ou senha incorretos" | "Senha incorreta" (revela que o e-mail existe) |

## Estados

| Estado | Visual | Técnico |
|---|---|---|
| Padrão | Rótulo + controle | `aria-describedby` = ajuda (se houver) |
| Erro | Ícone + mensagem em `text-danger-fg`; borda do controle `border-danger` | `aria-invalid="true"`; `aria-describedby` = ajuda + erro |
| Desabilitado | O controle fica com `opacity-50`; rótulo inalterado | `disabled` no controle. Evite: prefira ocultar o campo ou explicar por quê |

## Acessibilidade

- `<label htmlFor>` ligado ao `id` do controle (NBR 5.9.3). Clicar no rótulo foca o campo.
- O nome acessível é o rótulo inteiro, incluindo "(obrigatório)" (NBR 5.13.7).
- A mensagem de erro começa com "Erro:" oculto visualmente, para que fique claro fora do contexto visual.
- Ícone de erro `aria-hidden`; a cor nunca é o único sinal (NBR 5.11.1): o texto sempre existe.
- Erros inseridos no envio **não** usam `role="alert"` por campo (anúncios em cascata). O foco vai para o `ErrorSummary` ou para o campo.

## Implementação de referência

```tsx
// form-field.tsx
import { createContext, useContext, useId, type ReactNode } from "react";
import { CircleAlert } from "lucide-react";
import { clsx } from "clsx";

interface FieldContextValue {
  id: string;
  describedBy?: string;
  invalid: boolean;
  required: boolean;
}

const FieldContext = createContext<FieldContextValue | null>(null);

/**
 * Props de ligação para o controle dentro de <FormField>.
 * Dentro de um FormField, o `id` é SEMPRE o do campo (senão o <label for> se perde),
 * e o `aria-describedby` do controle é somado ao da ajuda/erro, nunca substitui.
 * Espalhe o retorno DEPOIS das props do controle.
 */
export function useField(own: { id?: string; "aria-describedby"?: string } = {}) {
  const ctx = useContext(FieldContext);
  const describedBy = [ctx?.describedBy, own["aria-describedby"]].filter(Boolean).join(" ") || undefined;
  return {
    id: ctx?.id ?? own.id,
    "aria-describedby": describedBy,
    "aria-invalid": ctx?.invalid || undefined,
    "aria-required": ctx?.required || undefined,
  } as const;
}

function RequiredMark() {
  return <span className="font-normal text-fg-secondary"> (obrigatório)</span>;
}

function ErrorMessage({ id, children }: { id: string; children: ReactNode }) {
  return (
    <p id={id} className="text-sm font-medium text-danger-fg">
      <CircleAlert aria-hidden="true" className="mr-1 inline-block size-4 align-text-bottom" />
      <span className="sr-only">Erro: </span>
      {children}
    </p>
  );
}

export interface FormFieldProps {
  /** id do controle. Opcional; passe aqui (não no controle) quando precisar de um id fixo. */
  id?: string;
  label: string;
  hint?: ReactNode;
  error?: ReactNode;
  required?: boolean;
  children: ReactNode;
  className?: string;
}

export function FormField({ id: idProp, label, hint, error, required = false, children, className }: FormFieldProps) {
  const autoId = useId();
  const id = idProp ?? autoId;
  const hintId = hint ? `${id}-hint` : undefined;
  const errorId = error ? `${id}-error` : undefined;
  const describedBy = [hintId, errorId].filter(Boolean).join(" ") || undefined;

  return (
    <div className={clsx("flex flex-col gap-2", className)}>
      <div className="flex flex-col gap-1">
        <label htmlFor={id} className="text-sm font-medium text-fg">
          {label}
          {required && <RequiredMark />}
        </label>
        {hint && <p id={hintId} className="text-sm text-fg-secondary">{hint}</p>}
      </div>
      {error && errorId && <ErrorMessage id={errorId}>{error}</ErrorMessage>}
      <FieldContext.Provider value={{ id, describedBy, invalid: Boolean(error), required }}>
        {children}
      </FieldContext.Provider>
    </div>
  );
}

/* ---------------------------------------------------------------- Fieldset */

export interface FieldsetProps {
  /** id do fieldset. Explícito quando o grupo pode ter erro (alvo do ErrorSummary). */
  id?: string;
  legend: string;
  hint?: ReactNode;
  error?: ReactNode;
  required?: boolean;
  children: ReactNode;
  className?: string;
}

export function Fieldset({ id: idProp, legend, hint, error, required = false, children, className }: FieldsetProps) {
  const autoId = useId();
  const id = idProp ?? autoId;
  const hintId = hint ? `${id}-hint` : undefined;
  const errorId = error ? `${id}-error` : undefined;

  return (
    <fieldset
      id={id}
      aria-describedby={[hintId, errorId].filter(Boolean).join(" ") || undefined}
      className={clsx("min-w-0", className)}
    >
      {/* legend DEVE ser o primeiro filho direto do fieldset */}
      <legend className="text-sm font-medium text-fg">
        {legend}
        {required && <RequiredMark />}
      </legend>
      <div className="mt-1 flex flex-col gap-3">
        {hint && <p id={hintId} className="text-sm text-fg-secondary">{hint}</p>}
        {error && errorId && <ErrorMessage id={errorId}>{error}</ErrorMessage>}
        {children}
      </div>
    </fieldset>
  );
}
```

> `aria-invalid` não é válido em `fieldset`. O erro de grupo é comunicado pela mensagem ligada via `aria-describedby`, e cada controle do grupo recebe `aria-invalid` individualmente.

## Uso

```tsx exemplo
<form noValidate onSubmit={handleSubmit} className="flex max-w-form flex-col gap-6">
  <FormField id="cpf" label="CPF" hint="Somente números" required error={errors.cpf}>
    <Input inputMode="numeric" autoComplete="off" />
  </FormField>

  <Fieldset id="contato" legend="Forma de contato preferida" required error={errors.contato}>
    <Radio name="contato" value="email" label="E-mail" />
    <Radio name="contato" value="telefone" label="Telefone" />
  </Fieldset>

  <div className="flex gap-3">
    <Button type="submit" variant="primary">Salvar cadastro</Button>
    <Button variant="secondary" onClick={onCancel}>Cancelar</Button>
  </div>
</form>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Rótulo sempre visível acima do campo | Placeholder no lugar do rótulo; rótulo flutuante |
| "(obrigatório)" em texto | Só `*`, ou só cor vermelha no rótulo |
| Erro em texto, específico, acima do controle | Erro só em borda vermelha; erro em toast; erro genérico |
| `Fieldset` para grupos de radio/checkbox | Rótulo solto acima de um grupo sem `legend` |
| `noValidate` + validação própria | Balões nativos de validação do navegador |

## Critérios de aceite

- [ ] Clicar no rótulo foca o controle
- [ ] Leitor de tela anuncia: rótulo, "obrigatório", ajuda e erro (quando houver), nesta ordem
- [ ] `aria-invalid` só presente com erro
- [ ] Erro visível sem depender de cor (ícone + texto)
- [ ] `legend` é o primeiro filho direto do `fieldset`
- [ ] Layout íntegro a 320px e com espaçamento de texto aumentado
