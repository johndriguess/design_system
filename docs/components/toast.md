# Toast

> Lote: C · Status: rascunho · Itens NBR 17225: 5.1.3, 5.8.15, 5.11.1, 5.13.8, 5.15.1, 5.16.1

Notificação breve e não modal sobre o resultado de uma ação que a pessoa acabou de fazer: "Fatura enviada", "Projeto excluído · Desfazer".

## Quando usar

- Confirmar uma ação concluída **fora do campo de visão** (salvar em segundo plano, exportar, excluir com desfazer).
- Oferecer **Desfazer** depois de uma ação destrutiva reversível (§12).
- **Não** use para:
  - **erro de formulário**: o erro fica junto ao campo, mais o `ErrorSummary`;
  - informação que a pessoa precisa consultar depois: use `Alert` na página;
  - confirmar algo que já mudou visivelmente na tela (o item já apareceu na lista).
- **Não** use toast como o único lugar de uma informação essencial. Ele pode sumir.

## Anatomia

```
                                   ┌─────────────────────────────────────┐
                                   │ ✓  Projeto "Site 2026" excluído   ✕ │
                                   │    [Desfazer]                        │
                                   └─────────────────────────────────────┘
                                          canto inferior direito (≥ sm)
                                          largura total menos 16px (< sm)
```

| Slot | Elemento | Obrigatório | Notas |
|---|---|---|---|
| ícone | SVG `aria-hidden` na cor do tom | sim | Junto com o prefixo oculto ("Sucesso:"), garante que o tom não dependa só da cor (NBR 5.11.1) |
| mensagem | `<p>` `text-sm text-fg` | sim | Frase completa, no passado: "Fatura 1234 enviada" |
| ação | `Button size="sm" variant="secondary"` | não | **No máximo uma.** Verbo no infinitivo: "Desfazer", "Ver fatura" |
| fechar | `IconButton label="Fechar notificação"` | sim | Sempre presente, inclusive nos que somem sozinhos |

Visual: `bg-raised`, `border border-line-floating`, `shadow-overlay` (é sobreposição: nível 3 de §6.3), `rounded-container`, `p-4`. **Não** usa `bg-inverse`: com superfície elevada, o foco e as cores de status seguem os contratos padrão, sem precisar de `data-surface="inverse"`.

## Tons

| Tom | Ícone | Some sozinho? | Anúncio |
|---|---|---|---|
| `info` (padrão) | `Info` | Sim, se não tiver ação | educado |
| `success` | `CircleCheck` | Sim, se não tiver ação | educado |
| `warning` | `TriangleAlert` | **Não** | educado |
| `danger` | `CircleAlert` | **Não** | **assertivo** |

## Tempo (NBR 5.15.1, 5.16.1)

- Some sozinho **apenas** se for `info` ou `success` **e** não tiver ação.
- Duração mínima de **6s** (valor menor é ignorado).
- O tempo **pausa** enquanto o ponteiro está sobre qualquer toast ou o foco está dentro deles, e recomeça de onde parou.
- Toast com ação, `warning` ou `danger` **nunca** some sozinho: só ao fechar ou acionar a ação.
- No máximo **3** visíveis. Um quarto remove o mais antigo.

## Teclado e foco

Os toasts ficam numa região no **fim do DOM**, depois do conteúdo e do rodapé. Assim, não entram no meio da ordem de Tab da página.

| Tecla | Ação |
|---|---|
| **F8** | Leva o foco à ação (ou ao botão fechar) do toast mais recente, de qualquer ponto da página |
| Tab / Shift+Tab | Percorre ação e fechar dentro dos toasts |
| Esc | Dentro dos toasts: devolve o foco para onde estava antes do F8, sem fechar |
| Enter / Espaço | Aciona o botão focado |

- Com um `Dialog` aberto, os toasts continuam visíveis e o F8 continua funcionando: a pilha tem `data-react-aria-top-layer`, que o React Aria exclui do ocultamento e da contenção de foco do modal.
- O anúncio de um toast com ação inclui o atalho: "Projeto excluído. Para desfazer, pressione F8."
- Ao fechar o toast que tem o foco, o foco volta para onde estava antes de entrar nos toasts (por F8, Tab ou clique), ou para o `main`. Nunca fica perdido no `body`.

## Não cobrir o foco (NBR 5.1.3)

O provider mede a pilha de toasts e grava a altura em `--sticky-bottom`. Duas regras usam esse valor:
- o `base.css` aplica `scroll-padding-bottom`: ao navegar com Tab, o navegador rola o elemento focado para cima dos toasts;
- o `AppShell` aplica o mesmo valor como `padding-bottom` da página. Sem esse espaço extra, os últimos elementos da página (rodapé, botões no fim de um formulário) não teriam para onde rolar e ficariam atrás da pilha.

Isso só pode ser comprovado no navegador (veja os critérios de aceite). Fora do `AppShell`, o produto aplica `pb-(--sticky-bottom)` no contêiner da página.

## Acessibilidade

- O anúncio vai pela região de status (`useAnnounce`), que já existe no DOM. O toast em si não é região viva (§10.4).
- A pilha é uma região nomeada "Notificações" enquanto tem conteúdo. Vazia, não aparece na lista de regiões do leitor de tela.
- Entrada com transição de opacidade e deslocamento (`starting:`). Com `prefers-reduced-motion`, o `base.css` remove o deslocamento e deixa só a opacidade.
- **Contraste:** `text-fg` sobre `raised` ≥ 7:1; ícone `status-*` sobre `raised` ≥ 3:1 (§3.3).

## Implementação de referência

```tsx
// toast.tsx
import {
  createContext, useCallback, useContext, useEffect, useLayoutEffect, useRef, useState, type ReactNode,
} from "react";
import { CircleAlert, CircleCheck, Info, TriangleAlert, X } from "lucide-react";
import { clsx } from "clsx";
import { useAnnounce } from "./announcer";
import { Button, IconButton } from "./button";

export type ToastTone = "info" | "success" | "warning" | "danger";

export interface ToastOptions {
  message: string;
  tone?: ToastTone;
  /** Uma ação no máximo. Toast com ação nunca some sozinho. */
  action?: { label: string; onAction: () => void };
  /** Em ms. Só vale para info/success sem ação. Mínimo 6000. */
  duration?: number;
}

interface ToastItem {
  id: number;
  message: string;
  tone: ToastTone;
  action?: ToastOptions["action"];
  /** null = não some sozinho */
  duration: number | null;
}

interface ToastApi {
  show: (options: ToastOptions) => number;
  dismiss: (id: number) => void;
}

const ToastContext = createContext<ToastApi | null>(null);

export function useToast(): ToastApi {
  const ctx = useContext(ToastContext);
  if (!ctx) throw new Error("useToast precisa de <ToastProvider> (já incluído no AppShell).");
  return ctx;
}

const MIN_DURATION = 6000;
const MAX_VISIBLE = 3;
const HOTKEY = "F8";

const toneIcon = { info: Info, success: CircleCheck, warning: TriangleAlert, danger: CircleAlert } as const;
const toneColor = { info: "text-info", success: "text-success", warning: "text-warning", danger: "text-danger" } as const;
const tonePrefix = { info: "Informação", success: "Sucesso", warning: "Atenção", danger: "Erro" } as const;

export function ToastProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<ToastItem[]>([]);
  const [paused, setPaused] = useState(false);
  const announce = useAnnounce();
  const nextId = useRef(1);
  const viewportRef = useRef<HTMLDivElement>(null);
  const returnFocus = useRef<HTMLElement | null>(null);

  const restoreFocus = () => {
    const back = returnFocus.current;
    returnFocus.current = null;
    (back?.isConnected ? back : document.getElementById("conteudo"))?.focus();
  };

  const dismiss = useCallback((id: number) => {
    const el = viewportRef.current?.querySelector(`[data-toast-id="${id}"]`);
    const hadFocus = Boolean(el?.contains(document.activeElement));
    // Um nó removido não dispara mouseleave/blur: sem isto, a pausa ficaria presa
    if (hadFocus || el?.matches(":hover")) setPaused(false);
    setToasts((ts) => ts.filter((t) => t.id !== id));
    if (hadFocus) restoreFocus();
  }, []);

  useEffect(() => { if (toasts.length === 0) setPaused(false); }, [toasts.length]);

  const show = useCallback((o: ToastOptions) => {
    const id = nextId.current++;
    const tone = o.tone ?? "info";
    const auto = !o.action && (tone === "info" || tone === "success");
    const duration = auto ? Math.max(o.duration ?? MIN_DURATION, MIN_DURATION) : null;
    setToasts((ts) => [...ts, { id, message: o.message, tone, action: o.action, duration }].slice(-MAX_VISIBLE));
    announce(
      o.action ? `${o.message}. Para ${o.action.label.toLowerCase()}, pressione ${HOTKEY}.` : o.message,
      { politeness: tone === "danger" ? "assertive" : "polite" },
    );
    return id;
  }, [announce]);

  // F8: leva o foco ao toast mais recente
  useEffect(() => {
    if (!toasts.length) return;
    const onKey = (e: KeyboardEvent) => {
      const vp = viewportRef.current;
      if (e.key !== HOTKEY || !vp) return;
      e.preventDefault();
      const cards = vp.querySelectorAll<HTMLElement>("[data-toast-id]");
      cards[cards.length - 1]?.querySelector<HTMLElement>("button")?.focus();
    };
    document.addEventListener("keydown", onKey);
    return () => document.removeEventListener("keydown", onKey);
  }, [toasts.length]);

  // Altura da pilha → --sticky-bottom (scroll-padding: o foco nunca fica atrás dos toasts)
  useLayoutEffect(() => {
    const el = viewportRef.current;
    if (!el) return;
    const root = document.documentElement;
    const ro = new ResizeObserver(() => {
      if (el.offsetHeight > 0) root.style.setProperty("--sticky-bottom", `${el.offsetHeight + 16}px`);
      else root.style.removeProperty("--sticky-bottom");
    });
    ro.observe(el);
    return () => { ro.disconnect(); root.style.removeProperty("--sticky-bottom"); };
  }, []);

  const hasToasts = toasts.length > 0;

  return (
    <ToastContext.Provider value={{ show, dismiss }}>
      {children}
      <div
        ref={viewportRef}
        // top layer do React Aria: continua visível e alcançável (F8) com um Dialog aberto
        data-react-aria-top-layer=""
        role={hasToasts ? "region" : undefined}
        aria-label={hasToasts ? "Notificações" : undefined}
        onMouseEnter={() => setPaused(true)}
        onMouseLeave={() => setPaused(false)}
        onFocus={(e) => {
          setPaused(true);
          // guarda de onde o foco veio (F8, Tab ou clique), para devolvê-lo ao fechar
          const from = e.relatedTarget as HTMLElement | null;
          if (!e.currentTarget.contains(from)) returnFocus.current = from;
        }}
        onBlur={(e) => { if (!e.currentTarget.contains(e.relatedTarget as Node | null)) setPaused(false); }}
        onKeyDown={(e) => { if (e.key === "Escape") restoreFocus(); }}
        className="pointer-events-none fixed inset-x-4 bottom-4 z-(--z-toast) flex flex-col gap-2 sm:left-auto sm:w-96"
      >
        {toasts.map((t) => (
          <ToastCard key={t.id} toast={t} paused={paused} onDismiss={() => dismiss(t.id)} />
        ))}
      </div>
    </ToastContext.Provider>
  );
}

/** Timer que pausa e retoma do ponto em que parou. */
function useAutoDismiss(duration: number | null, paused: boolean, onDone: () => void) {
  const remaining = useRef(duration ?? 0);
  const done = useRef(onDone);
  done.current = onDone;
  useEffect(() => {
    if (duration === null || paused) return;
    const start = Date.now();
    const t = window.setTimeout(() => done.current(), remaining.current);
    return () => { window.clearTimeout(t); remaining.current -= Date.now() - start; };
  }, [duration, paused]);
}

function ToastCard({ toast, paused, onDismiss }: { toast: ToastItem; paused: boolean; onDismiss: () => void }) {
  useAutoDismiss(toast.duration, paused, onDismiss);
  const Icon = toneIcon[toast.tone];
  return (
    <div
      data-toast-id={toast.id}
      className={clsx(
        "pointer-events-auto flex items-start gap-3 rounded-container border border-line-floating bg-raised p-4 shadow-overlay",
        "transition-[opacity,translate] duration-(--duration-base) ease-out starting:translate-y-2 starting:opacity-0",
      )}
    >
      <Icon aria-hidden="true" className={clsx("size-5 shrink-0", toneColor[toast.tone])} />
      <div className="flex min-w-0 flex-1 flex-col gap-3">
        <p className="text-sm text-fg">
          <span className="sr-only">{tonePrefix[toast.tone]}: </span>
          {toast.message}
        </p>
        {toast.action && (
          <div>
            <Button size="sm" variant="secondary" onClick={() => { toast.action?.onAction(); onDismiss(); }}>
              {toast.action.label}
            </Button>
          </div>
        )}
      </div>
      <IconButton size="sm" label="Fechar notificação" icon={<X />} onClick={onDismiss} className="-mr-2 -mt-2" />
    </div>
  );
}
```

## Uso

```tsx exemplo
const toast = useToast();

async function excluir(projeto: Projeto) {
  await api.arquivar(projeto.id);                       // reversível: arquiva, não apaga
  toast.show({
    tone: "success",
    message: `Projeto "${projeto.nome}" excluído`,
    action: { label: "Desfazer", onAction: () => api.restaurar(projeto.id) },
  });
}
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Fatura 1234 enviada para ana.souza@empresa.com.br" | "Sucesso!", "Operação realizada" |
| Desfazer em ação destrutiva reversível | Toast "Tem certeza?" (use `AlertDialog`) |
| Erro de sistema em `danger`, persistente, dizendo o que fazer | Erro de formulário em toast |
| Um toast por ação concluída | Toast para cada clique ou para o que já mudou na tela |
| Superfície elevada com borda | Toast colorido inteiro, com gradiente, ou no topo cobrindo o cabeçalho |

## Critérios de aceite

- [ ] `info`/`success` sem ação somem após 6s; o tempo pausa com ponteiro em cima ou foco dentro
- [ ] Toast com ação, `warning` e `danger` não somem sozinhos
- [ ] O leitor de tela anuncia a mensagem sem mover o foco; o toast com ação anuncia o atalho F8
- [ ] F8 leva o foco ao toast mais recente; Esc devolve; fechar com foco dentro devolve o foco
- [ ] A 320px, com 3 toasts abertos, Tab pela página: nenhum elemento focado fica totalmente atrás dos toasts
- [ ] O tom é identificável sem cor (ícone + prefixo oculto)
