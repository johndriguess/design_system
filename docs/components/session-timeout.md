# SessionTimeoutDialog, `useSessionTimeout`

> Lote: E · Status: rascunho · Itens NBR 17225: 5.16.1, 5.16.2, 5.16.4, 5.16.5, 5.16.6, 5.13.8

Aviso **antes** de a sessão expirar, com a opção de continuar conectado. Atende a NBR 5.16.2: "há um mecanismo para […] estender o limite de tempo antes de atingi-lo".

## Quando usar

- Toda aplicação cuja sessão expira por inatividade ou por prazo fixo.
- Melhor ainda é **não ter limite** (NBR 5.16.1, recomendação) ou renová-lo sozinho enquanto a pessoa usa o produto. O aviso é para quando o limite é exigência de segurança.

## Comportamento

| Momento | O que acontece |
|---|---|
| 2 min antes de expirar (`warnBefore`, padrão 120s) | Abre o `SessionTimeoutDialog` (`role="alertdialog"`). O foco vai para **"Continuar conectado"**; o leitor lê o título e a descrição fixa (`aria-describedby`) |
| Contagem | Texto visível "Tempo restante: 1 min 45 s", atualizado a cada segundo **sem** região viva (seria lido a cada segundo) e fora da descrição |
| 60s e 15s restantes | `announce("Restam 60 segundos")`, um anúncio em cada marco |
| "Continuar conectado" ou Esc | Chama `onExtend` (o produto renova a sessão no servidor) e fecha. Esc **renova**, porque fechar sem renovar deixaria a sessão expirar em silêncio |
| "Sair" | Chama `onSignOut` |
| Tempo esgotado | Chama `onExpire`: o produto salva o que estava sendo preenchido e leva ao login |

O tempo restante é **sempre recalculado a partir do horário de expiração** (`expiresAt`), a cada segundo e quando a aba volta a ficar visível (`visibilitychange`). Abas em segundo plano atrasam os timers do navegador, e um contador decrescente acumularia o erro.

## Dados preservados (NBR 5.16.5, 5.16.6)

Ao expirar, o produto **DEVE** guardar o rascunho do que estava sendo feito (formulário aberto, filtros) antes de ir ao login, e restaurá-lo depois de reautenticar. Ex.: `sessionStorage` com a rota e os valores do formulário. Dados sensíveis (senha, número de cartão) não são guardados.

## Exceções a regras do sistema (registradas)

Este é o único componente que pode:
1. **abrir sem ação da pessoa** (§10.7 e NBR 5.16.4 proíbem interrupções espontâneas). A interrupção existe justamente para evitar perda de dados, e o aviso é o mecanismo que a 5.16.2 exige;
2. **abrir sobre outro dialog** (`dialog.md` proíbe dialog sobre dialog). O React Aria empilha os modais: o de cima prende o foco e, ao fechar, devolve o foco ao elemento que estava focado antes (no dialog de baixo). Menus, popovers, tooltips e a lista do Combobox fecham quando perdem o foco (comportamento do React Aria, conferido na fonte), então não ficam por cima do aviso. Empilhamento conferido no Kitchen Sink: o aviso fica por cima, prende o foco e, com Esc, devolve o foco ao dialog de baixo.

## Acessibilidade

- `role="alertdialog"` com título e descrição fixa: ao abrir, o leitor lê os dois. A contagem fica fora da descrição e só é anunciada nos marcos.
- O foco inicial fica em "Continuar conectado", a ação segura e a mais provável.
- Os botões são as duas únicas saídas; clique fora não fecha.
- **Contraste:** tokens normais sobre `raised`.

## Implementação de referência

```tsx
// session-timeout.tsx
import { useEffect, useId, useRef, useState } from "react";
import { Dialog as AriaDialog, Heading, Modal, ModalOverlay } from "react-aria-components";
import { Button } from "./button";
import { useAnnounce } from "./announcer";

/* -------------------------------------------------------- useSessionTimeout */

export interface SessionTimeoutOptions {
  /** Horário de expiração em ms (Date.now()). Atualize ao renovar a sessão. */
  expiresAt: number;
  /** Quanto antes avisar, em ms. Padrão: 2 min. */
  warnBefore?: number;
  onExpire: () => void;
}

/** Tempo restante derivado do horário de expiração (nunca um contador decrescente). */
export function useSessionTimeout({ expiresAt, warnBefore = 120_000, onExpire }: SessionTimeoutOptions) {
  const [remaining, setRemaining] = useState(() => expiresAt - Date.now());
  const expire = useRef(onExpire);
  expire.current = onExpire;

  useEffect(() => {
    let expired = false;
    const tick = () => {
      const left = expiresAt - Date.now();
      setRemaining(left);
      if (left <= 0 && !expired) { expired = true; expire.current(); }
    };
    tick();
    const id = window.setInterval(tick, 1000);
    document.addEventListener("visibilitychange", tick);
    return () => { window.clearInterval(id); document.removeEventListener("visibilitychange", tick); };
  }, [expiresAt]);

  return { remainingMs: Math.max(0, remaining), warning: remaining > 0 && remaining <= warnBefore };
}

/* --------------------------------------------------- SessionTimeoutDialog */

const formatRemaining = (ms: number) => {
  const total = Math.ceil(ms / 1000);
  const min = Math.floor(total / 60);
  const s = total % 60;
  return min > 0 ? `${min} min ${s} s` : `${s} s`;
};

export interface SessionTimeoutDialogProps {
  open: boolean;
  remainingMs: number;
  onExtend: () => void;
  onSignOut: () => void;
}

export function SessionTimeoutDialog({ open, remainingMs, onExtend, onSignOut }: SessionTimeoutDialogProps) {
  const announce = useAnnounce();
  const descId = useId();
  const seconds = Math.ceil(remainingMs / 1000);
  const announced = useRef(new Set<number>());

  // anúncios só nos marcos (a contagem visível não é região viva)
  useEffect(() => {
    if (!open) { announced.current.clear(); return; }
    for (const mark of [60, 15]) {
      if (seconds <= mark && !announced.current.has(mark)) {
        announced.current.add(mark);
        // só anuncia o marco na hora em que ele é cruzado (abrir com 40s não anuncia "60")
        if (seconds > mark - 3) announce(`Restam ${mark} segundos para a sessão terminar`, { politeness: "assertive" });
      }
    }
  }, [open, seconds, announce]);

  return (
    <ModalOverlay
      isOpen={open}
      // Esc renova: fechar sem renovar deixaria a sessão expirar em silêncio
      onOpenChange={(next) => { if (!next) onExtend(); }}
      className="fixed inset-0 z-(--z-modal) flex items-center justify-center bg-scrim p-4"
    >
      <Modal className="w-full max-w-md rounded-container border border-line-floating bg-raised shadow-overlay">
        {/* descrição = frase fixa (não a contagem, que muda a cada segundo) */}
        <AriaDialog role="alertdialog" aria-describedby={descId} className="flex flex-col gap-4 p-6 outline-none">
          <Heading slot="title" level={2} className="text-xl font-semibold text-fg">Sua sessão vai terminar</Heading>
          <p id={descId} className="text-sm text-fg">
            Por segurança, sua sessão vai terminar. Continue conectado para não perder o que está fazendo.
          </p>
          <p className="text-sm text-fg">
            Tempo restante: <span className="font-semibold tabular-nums">{formatRemaining(remainingMs)}</span>
          </p>
          <div className="flex flex-wrap gap-3">
            <Button variant="primary" autoFocus onClick={onExtend}>Continuar conectado</Button>
            <Button variant="secondary" onClick={onSignOut}>Sair</Button>
          </div>
        </AriaDialog>
      </Modal>
    </ModalOverlay>
  );
}
```

## Uso

```tsx exemplo
// uma vez, perto da raiz, dentro do AppShell
function SessionGuard() {
  const { expiresAt, renovar, sair } = useSessao();
  const { remainingMs, warning } = useSessionTimeout({
    expiresAt,
    onExpire: () => { salvarRascunho(); navegarParaLogin({ voltarPara: location.pathname }); },
  });
  return <SessionTimeoutDialog open={warning} remainingMs={remainingMs} onExtend={renovar} onSignOut={sair} />;
}
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Avisar 2 min antes, com "Continuar conectado" | Expirar sem aviso e perder o formulário |
| Recalcular pelo horário de expiração | `setInterval` decrescendo um contador |
| Anunciar só nos marcos de 60s e 15s | Região viva lida a cada segundo |
| Guardar o rascunho e restaurar após o login | Voltar para a página inicial vazia |
| Esc = continuar conectado | Esc fecha o aviso e a sessão expira |

## Critérios de aceite

- [x] Abre `warnBefore` antes da expiração, com foco em "Continuar conectado"
- [ ] Com a aba em segundo plano por 5 min, ao voltar o tempo exibido está correto
- [ ] Leitor anuncia título e descrição ao abrir, e os marcos de 60s e 15s (só quando cruzados)
- [ ] "Continuar conectado" e Esc renovam; clique fora não fecha
- [ ] Ao expirar, o rascunho é preservado e restaurado após o login
- [x] Abre corretamente sobre um Dialog aberto; ao fechar, o foco volta ao Dialog de baixo
