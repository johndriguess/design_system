# Alert

> Lote: C · Status: rascunho · Itens NBR 17225: 5.2.3, 5.11.1, 5.11.3, 5.11.5, 5.13.8, 5.13.10

Mensagem **dentro da página**, no fluxo do conteúdo, sobre o estado de algo: "Sua assinatura vence em 3 dias", "Esta fatura foi cancelada", "Não foi possível carregar os pagamentos".

## Quando usar

- Informação que precisa **continuar visível** enquanto a pessoa trabalha.
- Resultado de uma ação que a pessoa vai querer reler (ex.: relatório de importação com 3 linhas rejeitadas).
- **Não** use para:
  - erros de formulário: use `FormField error` e `ErrorSummary`;
  - confirmação breve de ação concluída: use `Toast`;
  - avisos promocionais ou novidades: não interrompa a tarefa (NBR 5.16.4);
  - empilhar 3+ avisos no topo da página. Reveja a informação.

## Anatomia

```
┌──────────────────────────────────────────────────────────┐
│ ⚠  Assinatura vence em 3 dias                         ✕ │  ← ícone · título · fechar (opcional)
│    Renove até 05/12/2026 para não perder o acesso.        │  ← texto
│    [Renovar assinatura]                                   │  ← ações (opcional)
└──────────────────────────────────────────────────────────┘
```

| Slot | Elemento | Obrigatório | Notas |
|---|---|---|---|
| prefixo oculto | `<span class="sr-only">` | automático | "Informação:", "Sucesso:", "Atenção:", "Erro:" |
| ícone | SVG `aria-hidden`, `size-5`, cor do tom | automático | Com o prefixo, garante que o tom não dependa só da cor (NBR 5.11.1) |
| `title` | `<p>` `font-medium text-fg` | recomendado | **Não** é heading: um aviso não abre seção na hierarquia |
| `children` | texto `text-sm text-fg` | sim | O que aconteceu e o que fazer |
| `actions` | `Button`/`ButtonLink` `size="sm"` | não | No máximo duas. A primeira é `secondary`, nunca `primary` (o primário é da página) |
| `onDismiss` | `IconButton label="Fechar aviso"` | não | Só para avisos que podem ser ignorados. Erros que impedem a tarefa não fecham |

Visual: `rounded-container border border-transparent bg-{tom}-subtle p-4`. O tom está no **fundo** e no **ícone**. Texto em `text-fg`.

- **Sem borda colorida.** Fundo tingido + borda saturada + ícone colorido repete a mesma informação três vezes e é o visual genérico de kit de UI; no escuro, a borda `status-*` (tom 400) fica quase branca.
- A borda existe, mas é `border-transparent`: em alto contraste (`forced-colors`) o navegador a pinta com a cor do sistema e o aviso continua delimitado.
- **Não** troque o fundo por `bg-surface`: sem o fundo do tom o aviso perde presença e fica fácil de ignorar (testado e descartado).
- O status não depende da cor: o ícone tem forma própria por tom e o prefixo oculto ("Erro:") é lido antes do texto (NBR 5.11.1).

## Tons

| Tom | Ícone | Uso |
|---|---|---|
| `info` (padrão) | `Info` | Contexto útil, sem urgência |
| `success` | `CircleCheck` | Resultado positivo que a pessoa vai querer reler |
| `warning` | `TriangleAlert` | Algo vai dar errado se nada for feito |
| `danger` | `CircleAlert` | Algo deu errado e impede ou compromete a tarefa |

Não há tom `neutral` nem `accent`: aviso sem status é texto comum ou `Card`.

## Aparecer dinamicamente (NBR 5.13.8)

- Alert presente no carregamento da página: nada a fazer. Ele é lido na ordem normal.
- Alert que **surge depois** de uma ação, sem receber foco: anuncie o texto com `announce()` (`assertive` só para `danger` urgente). O Alert em si **não** recebe `role="alert"`. A região de status já existe no DOM e é a que garante a leitura.

## Acessibilidade

- O `title` e o texto ficam em `text-fg` sobre `{tom}-subtle`: ≥ 7:1 (§3.3).
- Ícone `status-*` sobre `status-*-subtle`: ≥ 3:1 nos dois temas (§3.3).
- Alto contraste: o fundo some, a borda transparente vira a cor do sistema e o ícone permanece.
- Ao fechar, o foco vai para o próximo elemento lógico. O produto passa `onDismiss` e decide onde (normalmente o `h1` ou o contêiner seguinte). Foco nunca cai no `body`.

## Implementação de referência

```tsx
// alert.tsx
import type { ReactNode } from "react";
import { CircleAlert, CircleCheck, Info, TriangleAlert, X } from "lucide-react";
import { clsx } from "clsx";
import { IconButton } from "./button";

export type AlertTone = "info" | "success" | "warning" | "danger";

const tones = {
  info:    { box: "bg-info-subtle",    icon: "text-info",    Icon: Info,          prefix: "Informação" },
  success: { box: "bg-success-subtle", icon: "text-success", Icon: CircleCheck,   prefix: "Sucesso" },
  warning: { box: "bg-warning-subtle", icon: "text-warning", Icon: TriangleAlert, prefix: "Atenção" },
  danger:  { box: "bg-danger-subtle",  icon: "text-danger",  Icon: CircleAlert,   prefix: "Erro" },
} as const;

export interface AlertProps {
  tone?: AlertTone;
  title?: ReactNode;
  children: ReactNode;
  actions?: ReactNode;
  /** Exibe "Fechar aviso". O produto decide para onde vai o foco depois. */
  onDismiss?: () => void;
  className?: string;
}

export function Alert({ tone = "info", title, children, actions, onDismiss, className }: AlertProps) {
  const t = tones[tone];
  return (
    <div className={clsx("flex items-start gap-3 rounded-container border border-transparent p-4", t.box, className)}>
      <t.Icon aria-hidden="true" className={clsx("size-5 shrink-0", t.icon)} />
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        {title && (
          <p className="font-medium text-fg">
            <span className="sr-only">{t.prefix}: </span>
            {title}
          </p>
        )}
        <div className="text-sm text-fg">
          {!title && <span className="sr-only">{t.prefix}: </span>}
          {children}
        </div>
        {actions && <div className="mt-2 flex flex-wrap gap-3">{actions}</div>}
      </div>
      {onDismiss && (
        <IconButton size="sm" label="Fechar aviso" icon={<X />} onClick={onDismiss} className="-mr-2 -mt-2" />
      )}
    </div>
  );
}
```

## Uso

```tsx exemplo
<Alert
  tone="warning"
  title="Assinatura vence em 3 dias"
  actions={<ButtonLink href="/assinatura" size="sm">Renovar assinatura</ButtonLink>}
>
  Renove até 05/12/2026 para não perder o acesso às faturas emitidas.
</Alert>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Título específico + o que fazer | "Atenção!", "Erro", "Algo deu errado." sozinho |
| Texto em `text-fg` sobre fundo suave | Texto colorido em parágrafo inteiro; fundo sólido saturado |
| Borda completa + ícone | Só borda lateral grossa colorida (anti-padrão #10) |
| Alert no fluxo, abaixo do `PageHeader` | Alert flutuante sobre o conteúdo |
| `announce()` quando surge depois de uma ação | `role="alert"` em todo aviso estático |

## Critérios de aceite

- [ ] Leitor de tela lê o prefixo do tom antes do título
- [ ] Tom identificável em escala de cinza (ícone) e em alto contraste (borda + ícone)
- [ ] Alert inserido após uma ação é anunciado uma única vez
- [ ] Fechar move o foco para um elemento definido, nunca para o `body`
- [ ] A 320px, ações quebram linha sem cortar
