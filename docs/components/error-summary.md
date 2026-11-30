# ErrorSummary

> Lote: C · Status: rascunho · Itens NBR 17225: 5.1.4, 5.9.9, 5.9.10, 5.11.1, 5.13.8

Lista dos erros de um formulário, no topo, mostrada **no envio**. Recebe o foco e tem um link para cada campo com problema.

## Quando usar

| Erros no envio | O que fazer |
|---|---|
| 0 | Enviar |
| **1** | Foco direto no campo com erro: `focusFormTarget(id)` |
| **2 ou mais** | `ErrorSummary` no topo do formulário, que recebe o foco |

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
| contêiner | `rounded-container border-2 border-danger bg-surface p-4`. `tabIndex={-1}` para receber o foco. **Com** anel de foco visível: ele mostra para onde o foco foi |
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

1. A pessoa envia com 2+ erros.
2. O produto renderiza `<ErrorSummary errors={…} submitCount={n} />` no topo do `<form>`.
3. O resumo recebe o foco a cada **novo envio** (mudança de `submitCount`), não a cada re-render.
4. Um link leva ao campo. A pessoa corrige; o erro do campo some no `blur` (§10.3).
5. Ao enviar de novo: sem erros, o formulário segue; com erros, o resumo se atualiza e recebe o foco outra vez.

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
  errors: FormError[];
  /** Número de envios. O resumo recebe o foco quando ele muda. */
  submitCount: number;
  className?: string;
}

const titleFor = (n: number) => (n === 1 ? "Corrija 1 campo para continuar" : `Corrija ${n} campos para continuar`);

export function ErrorSummary({ errors, submitCount, className }: ErrorSummaryProps) {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (errors.length > 0) ref.current?.focus();
    // foco só a cada novo envio, nunca a cada re-render
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [submitCount]);

  if (errors.length === 0) return null;

  const onLink = (e: MouseEvent<HTMLAnchorElement>, target: string) => {
    if (focusFormTarget(target)) e.preventDefault();
  };

  return (
    <div
      ref={ref}
      tabIndex={-1}
      className={clsx("flex flex-col gap-3 rounded-container border-2 border-danger bg-surface p-4", className)}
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
const [errors, setErrors] = useState<FormError[]>([]);
const [submitCount, setSubmitCount] = useState(0);

function onSubmit(e: FormEvent) {
  e.preventDefault();
  const found = validar(valores);          // FormError[] na ordem dos campos na tela
  setErrors(found);
  setSubmitCount((n) => n + 1);
  if (found.length === 1) focusFormTarget(found[0].target);
  if (found.length === 0) enviar();
}

<form noValidate onSubmit={onSubmit} className="flex max-w-form flex-col gap-6">
  {errors.length >= 2 && <ErrorSummary errors={errors} submitCount={submitCount} />}
  <FormField id="cpf" label="CPF" required error={errors.find((x) => x.target === "cpf")?.message}>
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
- [ ] Com 1 erro, o foco vai direto ao campo e não há resumo
