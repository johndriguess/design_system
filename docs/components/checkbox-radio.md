# Checkbox, Radio, RadioCard

> Lote: A · Status: rascunho · Itens NBR 17225: 5.1.1, 5.8.7, 5.9.1–5.9.3, 5.9.6, 5.9.7, 5.11.1, 5.11.4, 5.11.6, 5.13.11

Inputs **nativos** (`type="checkbox"` / `type="radio"`) com `appearance-none` e visual próprio. A semântica, o teclado e os estados vêm do navegador. Grupos usam sempre `Fieldset` (veja `form-field.md`).

## Quando usar

| Componente | Use para |
|---|---|
| `Checkbox` único | Consentimento ou opção independente ("Receber resumo semanal por e-mail") que vale **ao enviar** o formulário |
| Grupo de `Checkbox` | Escolher **zero ou mais** opções de uma lista curta (até ~10) |
| Grupo de `Radio` | Escolher **exatamente uma** entre 2–5 opções visíveis |
| `RadioCard` | Como Radio, quando cada opção precisa de descrição (planos, formas de entrega) |
| ❌ `Switch` | Configuração com efeito **imediato**, fora de formulário (veja `switch.md`) |

## Anatomia

```
[■]  Rótulo da opção                 ← <input> 20px dentro de área de 24px · <label for>
     Descrição opcional              ← text-sm text-fg-secondary, ligada por aria-describedby
```

| Slot | Regra |
|---|---|
| caixa | `size-5` (20px), centralizada numa área `size-6` (24px). Checkbox `rounded-indicator`; Radio `rounded-full` |
| indicador | Checkbox: ícone `Check` (marcado) ou `Minus` (indeterminado) em `text-on-accent`. Radio: ponto `size-2` `bg-on-accent` |
| rótulo | `<label htmlFor>` à **direita** da caixa, clicável. `text-base pointer-fine:text-sm text-fg` |
| descrição | Opcional, abaixo do rótulo |

Alvo de clique: a caixa (24px) **mais** o rótulo inteiro, o que atende 5.8.7 com folga.

Lista de opções: `flex flex-col gap-3`. Opções lado a lado só para 2 opções curtas (Sim/Não) e com `gap-6`.

## Estados

| Estado | Visual | Contraste (5.11.4) |
|---|---|---|
| Desmarcado | `border-line-control` + `bg-surface` | Borda ≥ 3:1 contra o fundo |
| Marcado | `bg-accent` + `border-accent` + ícone/ponto `on-accent` | Preenchimento `accent` ≥ 3:1 contra o fundo (o indicador de estado); ícone ≥ 4.5:1 contra `accent` |
| Indeterminado (checkbox "selecionar todos" parcial) | Como marcado, com `Minus` | Idem |
| Hover (mouse) | Halo circular `bg-muted` atrás da caixa; borda passa a `line-strong` (marcado: fundo `accent-hover`); cursor de mão. Vale para o controle **e** para o rótulo | Feedback transitório, fora do 3:1 entre estados (§9) |
| Foco | Outline global 2px ao redor da caixa | `--focus-ring` ≥ 3:1 |
| Erro | `border-danger` em cada opção + mensagem no `Fieldset` | `aria-invalid` em cada input |
| Desabilitado | `opacity-50` na caixa e no rótulo | Isento |
| Alto contraste (Windows) | Volta à aparência nativa (`forced-colors:appearance-auto`) e oculta os ícones próprios | — |

## Teclado (nativo)

| Tecla | Checkbox | Radio |
|---|---|---|
| Tab | Foca cada checkbox | Foca o grupo (a opção marcada, ou a primeira) |
| Espaço | Marca/desmarca | Marca a opção focada |
| ↑ ↓ ← → | — | Move **e marca** a opção anterior/próxima do mesmo `name` |

## Implementação de referência

```tsx
// checkbox-radio.tsx
import { forwardRef, useEffect, useId, useImperativeHandle, useRef, type InputHTMLAttributes, type ReactNode } from "react";
import { Check, Minus } from "lucide-react";
import { clsx } from "clsx";

const box =
  "peer size-5 cursor-pointer appearance-none border border-line-control bg-surface " +
  "checked:border-accent checked:bg-accent " +
  "transition-colors duration-(--duration-fast) ease-standard " +
  // Hover na linha inteira (controle + rótulo): o pai tem "group/choice" só quando habilitado.
  // Só existe com mouse: o Tailwind 4 gera hover dentro de @media (hover: hover).
  "group-hover/choice:border-line-strong " +
  "checked:group-hover/choice:border-accent-hover checked:group-hover/choice:bg-accent-hover " +
  "aria-invalid:border-danger forced-colors:appearance-auto"; // opacidade de disabled fica no layout (uma vez só)

// Halo de hover atrás da caixa (36px). "isolate" + -z-10 deixa o halo sob o input, dentro do span.
const controlSlot =
  "relative isolate flex size-6 shrink-0 items-center justify-center " +
  "before:absolute before:-inset-1.5 before:-z-10 before:rounded-full before:bg-muted before:opacity-0 " +
  "before:transition-opacity before:duration-(--duration-fast) before:ease-standard " +
  "group-hover/choice:before:opacity-100 forced-colors:before:hidden";

// :indeterminate SÓ no checkbox. Em CSS, todo radio de um grupo sem opção marcada
// também casa com :indeterminate: com esta classe no box, o grupo vazio parecia todo marcado.
const boxIndeterminate =
  "indeterminate:border-accent indeterminate:bg-accent " +
  "indeterminate:group-hover/choice:border-accent-hover indeterminate:group-hover/choice:bg-accent-hover";

const icon = "pointer-events-none absolute hidden text-on-accent forced-colors:hidden";

interface ChoiceProps extends Omit<InputHTMLAttributes<HTMLInputElement>, "type"> {
  label: ReactNode;
  description?: ReactNode;
  invalid?: boolean;
}

function ChoiceLayout({ id, label, description, descId, disabled, control }: {
  id: string; label: ReactNode; description?: ReactNode; descId?: string; disabled?: boolean; control: ReactNode;
}) {
  return (
    // w-fit: o hover cobre controle + rótulo, não o espaço vazio à direita da linha.
    <div className={clsx("flex w-fit items-start gap-3", disabled ? "opacity-50" : "group/choice")}>
      <span className={controlSlot}>{control}</span>
      <div className="flex flex-col gap-1">
        <label htmlFor={id} className={clsx("text-base pointer-fine:text-sm text-fg", !disabled && "cursor-pointer")}>{label}</label>
        {description && <p id={descId} className="text-sm text-fg-secondary">{description}</p>}
      </div>
    </div>
  );
}

/* ---------------------------------------------------------------- Checkbox */

export interface CheckboxProps extends ChoiceProps {
  indeterminate?: boolean;
}

export const Checkbox = forwardRef<HTMLInputElement, CheckboxProps>(function Checkbox(
  { label, description, invalid, indeterminate = false, id, className, disabled, ...props },
  ref,
) {
  const autoId = useId();
  const inputId = id ?? autoId;
  const descId = description ? `${inputId}-desc` : undefined;
  const inner = useRef<HTMLInputElement>(null);
  useImperativeHandle(ref, () => inner.current!);
  useEffect(() => { if (inner.current) inner.current.indeterminate = indeterminate; }, [indeterminate]);

  return (
    <div className={className}>
      <ChoiceLayout
        id={inputId} label={label} description={description} descId={descId} disabled={disabled}
        control={
          <>
            <input
              ref={inner} id={inputId} type="checkbox" disabled={disabled}
              aria-describedby={descId} aria-invalid={invalid || undefined}
              className={clsx(box, boxIndeterminate, "rounded-indicator")}
              {...props}
            />
            <Check aria-hidden="true" strokeWidth={3} className={clsx(icon, "size-4 peer-checked:block peer-indeterminate:hidden")} />
            <Minus aria-hidden="true" strokeWidth={3} className={clsx(icon, "size-4 peer-indeterminate:block")} />
          </>
        }
      />
    </div>
  );
});

/* ------------------------------------------------------------------- Radio */

export interface RadioProps extends ChoiceProps {
  name: string;
  value: string;
}

export const Radio = forwardRef<HTMLInputElement, RadioProps>(function Radio(
  { label, description, invalid, id, className, disabled, ...props },
  ref,
) {
  const autoId = useId();
  const inputId = id ?? autoId;
  const descId = description ? `${inputId}-desc` : undefined;
  return (
    <div className={className}>
      <ChoiceLayout
        id={inputId} label={label} description={description} descId={descId} disabled={disabled}
        control={
          <>
            <input
              ref={ref} id={inputId} type="radio" disabled={disabled}
              aria-describedby={descId} aria-invalid={invalid || undefined}
              className={clsx(box, "rounded-full")}
              {...props}
            />
            <span aria-hidden="true" className={clsx(icon, "size-2 rounded-full bg-on-accent peer-checked:block")} />
          </>
        }
      />
    </div>
  );
});

/* --------------------------------------------------------------- RadioCard */

export interface RadioCardProps extends RadioProps {}

/** Opção em cartão. O cartão inteiro é o <label>; o foco é desenhado no cartão. */
export const RadioCard = forwardRef<HTMLInputElement, RadioCardProps>(function RadioCard(
  { label, description, invalid, id, className, disabled, ...props },
  ref,
) {
  const autoId = useId();
  const inputId = id ?? autoId;
  const descId = description ? `${inputId}-desc` : undefined;
  return (
    <label
      htmlFor={inputId}
      className={clsx(
        "flex cursor-pointer items-start gap-3 rounded-container border border-line-control bg-surface p-4",
        "transition-colors duration-(--duration-fast) ease-standard",
        "has-checked:border-line-strong has-checked:bg-accent-subtle",
        // Hover no cartão inteiro: borda forte e a caixa reage junto (group/choice)
        !disabled && "group/choice hover:border-line-strong",
        "has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-focus",
        "has-aria-invalid:border-danger has-disabled:cursor-default has-disabled:opacity-50",
        className,
      )}
    >
      <span className="relative flex size-6 shrink-0 items-center justify-center">
        <input
          ref={ref} id={inputId} type="radio" disabled={disabled}
          aria-describedby={descId} aria-invalid={invalid || undefined}
          className={clsx(box, "rounded-full focus-visible:outline-none")}
          {...props}
        />
        <span aria-hidden="true" className={clsx(icon, "size-2 rounded-full bg-on-accent peer-checked:block")} />
      </span>
      <span className="flex flex-col gap-1">
        <span className="text-base pointer-fine:text-sm font-medium text-fg">{label}</span>
        {description && <span id={descId} className="text-sm text-fg-secondary">{description}</span>}
      </span>
    </label>
  );
});
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Rótulo à direita, clicável | Rótulo à esquerda, ou texto solto não associado |
| Grupo dentro de `Fieldset` com `legend` | Título visual sem `legend` |
| Radio com uma opção marcada por padrão quando há escolha segura | Radio sem padrão quando o padrão é óbvio (mas nunca pré-marcar consentimento) |
| Checkbox de aceite desmarcado; link para os termos **fora** do `<label>` (na descrição) | Link dentro do rótulo (o clique marca a caixa e abre o link) |
| Checkbox para valor aplicado ao enviar | Checkbox que salva na hora (é `Switch`) |
| `RadioCard` com o ponto visível | Cartão selecionável que só muda de cor |

## Critérios de aceite

- [ ] Clicar no rótulo marca/desmarca
- [ ] Estado marcado distinguível sem cor (ícone/ponto) e com ≥ 3:1 contra o desmarcado
- [ ] Setas navegam no grupo de radio; Tab entra e sai do grupo uma vez
- [ ] Indeterminado anunciado como "parcialmente marcado" (nativo via `.indeterminate`)
- [ ] Em alto contraste do Windows, os controles continuam visíveis e com estado
- [ ] `RadioCard`: foco desenhado no cartão; borda `line-strong` + ponto quando marcado
- [ ] Mouse sobre a caixa **ou** sobre o rótulo: halo, borda forte e cursor de mão. Desabilitado: nenhum efeito. Touch: nenhum hover preso
