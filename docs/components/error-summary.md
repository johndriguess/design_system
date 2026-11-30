# ErrorSummary

> Lote: C · Status: rascunho · Itens NBR 17225: 5.1.4, 5.3.5, 5.9.9, 5.9.10, 5.11.1, 5.13.8

Lista dos erros de um formulário, no topo, mostrada **no envio**. Recebe o foco e tem um link para cada campo com problema.

## Quando usar

| Erros no envio | O que fazer |
|---|---|
| 0 | Enviar |
| **1** | Foco direto no campo com erro (o `ErrorSummary` faz isso e não aparece) |
| **2 ou mais** | `ErrorSummary` no topo do formulário, que recebe o foco |

O `ErrorSummary` fica sempre no topo do `<form>` e decide sozinho entre os dois casos, a cada envio.

- Cada campo continua mostrando o próprio erro (`FormField error`). O resumo **repete** as mensagens, não as substitui.
- **Não** use para erros de sistema ("servidor indisponível"): use `Alert tone="danger"`.
- **Não** mostre o resumo antes do primeiro envio, nem o atualize a cada tecla.

## Anatomia

```
┌─────────────────────────────────────────────────────────┐
│ Corrija 2 campos para continuar                          │  ← Heading (nível automático), size lg
│  • Informe o CPF                                         │  ← links para os campos
│  • Informe a data no formato dd/mm/aaaa                  │
└─────────────────────────────────────────────────────────┘
```

| Slot | Regra |
|---|---|
| contêiner | `rounded-container border-2 border-danger bg-surface p-4`. `tabIndex={-1}` para receber o foco. **Com** anel de foco visível, via `focus:` explícito (o anel global usa `:focus-visible`, que não aparece após um envio por clique): ele mostra para onde o foco foi |
| título | `Heading size="lg"`: "Corrija 1 campo para continuar" / "Corrija N campos para continuar" |
| lista | `<ul role="list">` de links `text-danger-fg underline`. O texto do link é **a mesma mensagem** do campo |

**Sem** `role="alert"`: o resumo recebe o foco, e o foco já faz o leitor ler o título. Uma região viva aqui duplicaria o anúncio.

## Ligação com os campos

Cada erro tem um `target`, que é o **id explícito** do `FormField` ou do `Fieldset`:

```tsx exemplo
<FormField id="cpf" label="CPF" error={errors.cpf}>…</FormField>
<Fieldset id="contato" legend="Forma de contato" error={errors.contato}>…</Fieldset>
```

- `FormField` → o link foca o controle e rola até o **rótulo**, para que rótulo e campo fiquem visíveis juntos.
- `Fieldset` → o link foca o primeiro controle do grupo (o marcado, se houver) e rola até a `legend`.
- Ids gerados por `useId` **não** servem: os erros vêm do produto e precisam de ids estáveis. Use ids legíveis ("cpf", "data-nascimento").
- A busca é por `document.getElementById`, nunca por seletor CSS montado com o id.

## Ciclo de vida

Há **dois estados de erro** separados:

| Estado | Atualiza quando | Alimenta |
|---|---|---|
| `submitErrors` | Só no envio (retrato do último envio) | `ErrorSummary` |
| `fieldErrors` | No envio e no `blur` dos campos editados | `error` de cada `FormField`/`Fieldset` |

Se o resumo usasse o estado ao vivo, ele encolheria ou sumiria acima do campo enquanto a pessoa corrige, e o conteúdo da página pularia.

1. A pessoa envia com erros. O produto grava os dois estados e incrementa `submitCount`.
2. Depois da renderização (efeito), o `ErrorSummary` move o foco: com 1 erro, para o campo, que já tem a mensagem e `aria-invalid`; com 2+, para o próprio resumo.
3. O foco só muda a cada **novo envio** (mudança de `submitCount`), nunca a cada re-render.
4. A pessoa segue um link e corrige. O erro do campo some no `blur` (§10.3); o resumo continua igual até o próximo envio.
5. Novo envio: sem erros, o formulário segue e o resumo some; com erros, o resumo se atualiza e recebe o foco outra vez.

## Acessibilidade

- O foco no resumo faz o leitor anunciar o título e o número de erros (NBR 5.13.8 por foco, sem região viva).
- A ordem dos links é a ordem dos campos na tela (NBR 5.1.4).
- Mensagens específicas: dizem **o que** e **como** corrigir (NBR 5.9.9, 5.9.10). O texto é o mesmo do campo, então a pessoa reconhece o erro ao chegar lá.
- Borda `border-danger` de 2px como sinal visual além do título: a cor nunca é o único sinal (NBR 5.11.1).
- **Contraste:** `danger-fg` sobre `surface` ≥ 4.5:1 nos links; borda `danger` sobre o fundo ≥ 3:1 (§3.3).

## Implementação de referência

```tsx
// error-summary.tsx
import { useEffect, useRef, type MouseEvent } from "react";
import { clsx } from "clsx";
import { Heading } from "./heading";

export interface FormError {
  /** id do FormField ou do Fieldset. */
  target: string;
  message: string;
}

const CONTROL = "input:not([type=hidden]), select, textarea, button";

/**
 * Leva o foco a um campo pelo id do FormField/Fieldset.
 * Rola até o rótulo (ou a legend) para que rótulo e campo fiquem visíveis juntos.
 */
export function focusFormTarget(target: string): boolean {
  const el = document.getElementById(target);
  if (!el) return false;

  if (el instanceof HTMLFieldSetElement) {
    const control =
      el.querySelector<HTMLElement>("input:checked") ?? el.querySelector<HTMLElement>(CONTROL);
    (el.querySelector("legend") ?? el).scrollIntoView({ block: "start" });
    control?.focus({ preventScroll: true });
    return Boolean(control);
  }

  const label = (el as HTMLInputElement).labels?.[0];
  (label ?? el).scrollIntoView({ block: "start" });
  el.focus({ preventScroll: true });
  return true;
}

export interface ErrorSummaryProps {
  /** Erros do ÚLTIMO ENVIO, na ordem dos campos (não o estado ao vivo dos campos). */
  errors: FormError[];
  /** Número de envios. O foco muda quando ele muda. */
  submitCount: number;
  className?: string;
}

const titleFor = (n: number) => (n === 1 ? "Corrija 1 campo para continuar" : `Corrija ${n} campos para continuar`);

export function ErrorSummary({ errors, submitCount, className }: ErrorSummaryProps) {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    // Roda depois da renderização: o campo já tem a mensagem e aria-invalid.
    // Foco só a cada novo envio, nunca a cada re-render.
    if (errors.length === 1) focusFormTarget(errors[0].target);
    else if (errors.length > 1) ref.current?.focus();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [submitCount]);

  if (errors.length < 2) return null;

  const onLink = (e: MouseEvent<HTMLAnchorElement>, target: string) => {
    if (focusFormTarget(target)) e.preventDefault();
  };

  return (
    <div
      ref={ref}
      tabIndex={-1}
      className={clsx(
        "flex flex-col gap-3 rounded-container border-2 border-danger bg-surface p-4",
        "focus:outline-2 focus:outline-offset-2 focus:outline-focus", // anel também após envio por clique
        className,
      )}
    >
      <Heading size="lg">{titleFor(errors.length)}</Heading>
      <ul role="list" className="flex flex-col gap-2">
        {errors.map((err) => (
          <li key={err.target}>
            <a
              href={`#${err.target}`}
              onClick={(e) => onLink(e, err.target)}
              className="text-sm font-medium text-danger-fg underline underline-offset-2"
            >
              {err.message}
            </a>
          </li>
        ))}
      </ul>
    </div>
  );
}
```

## Uso

```tsx exemplo
const [submitErrors, setSubmitErrors] = useState<FormError[]>([]);       // retrato do envio → resumo
const [fieldErrors, setFieldErrors] = useState<Record<string, string>>({}); // ao vivo → campos
const [submitCount, setSubmitCount] = useState(0);

function onSubmit(e: FormEvent) {
  e.preventDefault();
  const found = validar(valores);          // FormError[] na ordem dos campos na tela
  setSubmitErrors(found);
  setFieldErrors(Object.fromEntries(found.map((x) => [x.target, x.message])));
  setSubmitCount((n) => n + 1);            // o ErrorSummary move o foco depois de renderizar
  if (found.length === 0) enviar();
}

// no blur de um campo já editado: revalida só ele e atualiza fieldErrors (não submitErrors)

<form noValidate onSubmit={onSubmit} className="flex max-w-form flex-col gap-6">
  <ErrorSummary errors={submitErrors} submitCount={submitCount} />
  <FormField id="cpf" label="CPF" required error={fieldErrors.cpf}>
    <Input inputMode="numeric" />
  </FormField>
  …
</form>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Corrija 2 campos para continuar" + links | "Formulário inválido" sem dizer o quê |
| Mesmo texto no resumo e no campo | Mensagem resumida no topo diferente da do campo |
| Foco no resumo a cada envio | `role="alert"` + foco (anúncio duplo) |
| Ids explícitos nos campos | Links para ids gerados por `useId` |
| Resumo **e** erro em cada campo | Só o resumo, ou só um toast |

## Critérios de aceite

- [ ] Enviar com 2+ erros move o foco para o resumo, e o leitor lê o título com o número de erros
- [ ] Cada link foca o campo certo, com o rótulo visível acima (inclusive sob a Topbar fixa)
- [ ] Link para `Fieldset` foca o primeiro controle (ou o marcado)
- [ ] Re-render sem novo envio não rouba o foco
- [ ] Com 1 erro, o foco vai direto ao campo (já com a mensagem anunciada) e não há resumo
- [ ] Corrigir um campo não altera o resumo até o próximo envio
- [ ] O anel de foco aparece no resumo também após envio por clique
