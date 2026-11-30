# Switch

> Lote: A · Status: rascunho · Itens NBR 17225: 5.1.1, 5.8.7, 5.8.15, 5.9.1, 5.9.3, 5.11.1, 5.11.4, 5.13.7, 5.13.8, 5.13.11

`<input type="checkbox" role="switch">` nativo, estilizado. A semântica de checkbox nativa garante teclado e estado. O `role="switch"` faz o leitor de tela anunciar "ligado/desligado".

## Quando usar

| Use `Switch` | Use `Checkbox` |
|---|---|
| Configuração com **efeito imediato** (sem botão "Salvar") | Valor aplicado **ao enviar** um formulário |
| Páginas de preferências, ativar/desativar recurso | Consentimento, filtros com botão "Aplicar", listas de opções |

**Switch dentro de formulário com botão de envio é proibido.** A pessoa espera que ele já tenha salvo.

## Anatomia

```
(●───)  Notificações por e-mail          ← trilha 40×24 · alça 16px · <label for> à direita
        Resumo diário das atividades     ← descrição opcional (aria-describedby)
```

| Slot | Regra |
|---|---|
| trilha | `w-10 h-6` (40×24px), `rounded-full` |
| alça | `size-4` (16px), `rounded-full`, desloca 16px (`translate-x-4`) |
| rótulo | À **direita**, como no Checkbox (posição previsível, NBR 5.9.2). Descreve **a configuração**, nunca o estado: "Notificações por e-mail", não "Ativar notificações" nem "Ligado" |
| descrição | Opcional |

## Estados

| Estado | Trilha | Alça | Contraste (5.11.4) |
|---|---|---|---|
| Desligado | `bg-surface` + `border-line-control` | `bg-line-control`, à esquerda | Borda e alça ≥ 3:1 contra o fundo |
| Ligado | `bg-accent` + `border-accent` | `bg-on-accent`, à direita | Trilha ≥ 3:1 contra o fundo; alça ≥ 4.5:1 contra a trilha. **Posição da alça** = indicador não cromático |
| Foco | Outline global 2px ao redor da trilha | — | — |
| Salvando | Alça na nova posição + `aria-busy="true"` no item | — | Resultado anunciado (ver abaixo) |
| Desabilitado | `opacity-50` (trilha e rótulo) | — | Isento |
| Alto contraste | `forced-colors:appearance-auto` (vira checkbox nativo) e alça oculta | — | — |

Movimento: a alça usa `transition-transform`, que `prefers-reduced-motion` remove automaticamente (`base.css`).

## Retorno da ação (NBR 5.8.15, 5.13.8)

Alteração salva no servidor:

1. Atualize na hora (otimista) e marque o item com `aria-busy="true"`.
2. **Sucesso:** opcionalmente, anuncie na região de status ("Notificações por e-mail ativadas"), sem toast visual para cada clique.
3. **Falha:** volte ao estado anterior e mostre uma mensagem de erro em texto **junto ao switch** ("Não foi possível salvar. Tente novamente."), anunciada via `role="alert"`.

## Teclado (nativo)

| Tecla | Ação |
|---|---|
| Tab | Foca o switch |
| Espaço | Liga/desliga |

## Implementação de referência

```tsx
// switch.tsx
import { forwardRef, useId, type InputHTMLAttributes, type ReactNode } from "react";
import { clsx } from "clsx";

export interface SwitchProps extends Omit<InputHTMLAttributes<HTMLInputElement>, "type" | "role"> {
  label: ReactNode;
  description?: ReactNode;
  /** Mensagem de erro de salvamento, exibida junto ao switch. */
  error?: ReactNode;
  busy?: boolean;
}

export const Switch = forwardRef<HTMLInputElement, SwitchProps>(function Switch(
  { label, description, error, busy, id, className, disabled, ...props },
  ref,
) {
  const autoId = useId();
  const inputId = id ?? autoId;
  const descId = description ? `${inputId}-desc` : undefined;
  const errorId = error ? `${inputId}-error` : undefined;

  return (
    <div className={className} aria-busy={busy || undefined}>
      <div className={clsx("flex items-start gap-3", disabled && "opacity-50")}>
        <span className="relative inline-flex h-6 w-10 shrink-0">
          <input
            ref={ref}
            id={inputId}
            type="checkbox"
            role="switch"
            disabled={disabled}
            aria-describedby={[descId, errorId].filter(Boolean).join(" ") || undefined}
            className={clsx(
              "peer absolute inset-0 appearance-none rounded-full border border-line-control bg-surface",
              "checked:border-accent checked:bg-accent",
              "transition-colors duration-(--duration-fast) ease-standard",
              "forced-colors:appearance-auto",
            )}
            {...props}
          />
          <span
            aria-hidden="true"
            className={clsx(
              "pointer-events-none absolute left-1 top-1 size-4 rounded-full bg-line-control",
              "peer-checked:translate-x-4 peer-checked:bg-on-accent",
              "transition-transform duration-(--duration-fast) ease-standard",
              "forced-colors:hidden",
            )}
          />
        </span>
        <div className="flex flex-col gap-1">
          <label htmlFor={inputId} className="text-base pointer-fine:text-sm text-fg">{label}</label>
          {description && <p id={descId} className="text-sm text-fg-secondary">{description}</p>}
        </div>
      </div>
      {/* Região viva sempre presente e nunca display:none; só o conteúdo entra e sai (NBR 5.13.8) */}
      <div role="alert">
        {error && <p id={errorId} className="mt-2 text-sm font-medium text-danger-fg">{error}</p>}
      </div>
    </div>
  );
});
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Notificações por e-mail" | "Ativar notificações", "Ligado/Desligado" como rótulo |
| Efeito imediato, com reversão e erro em caso de falha | Switch num formulário com "Salvar" |
| Rótulo à direita, clicável | Switch sem rótulo visível |
| Alça que muda de posição **e** cor | Mudar só a cor da trilha |
| Uma configuração por switch | Switch que alterna entre duas opções nomeadas ("Mensal/Anual"): use `Radio` ou segmented control |

## Critérios de aceite

- [ ] Leitor de tela anuncia "interruptor, ligado/desligado" e o rótulo
- [ ] Espaço alterna; clique no rótulo alterna
- [ ] Ligado vs desligado distinguível sem cor (posição) e com ≥ 3:1
- [ ] Falha de salvamento reverte o estado e é anunciada
- [ ] Com movimento reduzido, a alça troca de lado sem animação
- [ ] Em alto contraste do Windows, continua visível e operável
