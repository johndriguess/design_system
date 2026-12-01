# Dialog, AlertDialog, Drawer

> Lote: D · Status: rascunho · Itens NBR 17225: 5.1.2, 5.1.4, 5.3.1, 5.8.3, 5.9.12, 5.13.10, 5.13.13

Janelas **modais**: enquanto abertas, o resto da página fica inerte e o foco fica preso nelas.

| Componente | Uso | Papel |
|---|---|---|
| `Dialog` | Tarefa curta e focada: editar um registro, formulário de até ~6 campos, detalhes que exigem decisão | `role="dialog"` |
| `AlertDialog` | Confirmar uma ação **irreversível** ou crítica (NBR 5.9.12): "Excluir projeto 'Site 2026'?" | `role="alertdialog"` |
| `Drawer` | Painel lateral: formulário auxiliar mais longo, detalhes de um item da lista sem perder o contexto | `role="dialog"` |

## Quando usar

- **Não** use modal para:
  - conteúdo que a pessoa precisa comparar com a página atrás: use `Drawer` ou outra página;
  - avisos, novidades, promoções que surgem sozinhos (NBR 5.16.4);
  - ação reversível: execute e ofereça "Desfazer" num `Toast` (§12);
  - fluxos longos (assistentes de várias etapas): use uma página.
- **NUNCA** dialog sobre dialog. Se um `Dialog` precisa de confirmação ("Descartar alterações?"), mostre a pergunta **dentro** dele, no rodapé, no lugar dos botões. Única exceção: o aviso de sessão expirando (`session-timeout.md`).

## Mecanismo: React Aria `Modal`, não `<dialog>` nativo

O sistema usa o `ModalOverlay`/`Modal` do React Aria, e não `<dialog>` com `showModal()`. Esta é uma **exceção justificada** à preferência por elementos nativos (NBR 5.13.11, recomendação):
- `showModal()` torna inerte tudo fora do `<dialog>`, inclusive menus, tooltips e listas de Combobox que o React Aria renderiza num portal no `body`. Dentro de um dialog nativo, eles ficariam mortos;
- o `Modal` do React Aria oculta o resto da página **exceto** a região de status e os toasts (marcados com `data-live-announcer` e `data-react-aria-top-layer`). Assim, `announce()` e o atalho F8 continuam funcionando com um modal aberto.

## Anatomia

```
┌──────────────────────────────────────────────┐
│ Editar cliente                            ✕ │  ← título (h2, nome do dialog) · Fechar
│ Altere os dados de contato.                  │  ← descrição (opcional)
├──────────────────────────────────────────────┤
│ [conteúdo com rolagem própria]               │
├──────────────────────────────────────────────┤
│ [Salvar alterações] [Cancelar]               │  ← rodapé: primária primeiro
└──────────────────────────────────────────────┘
```

| Slot | Regra |
|---|---|
| `title` | Obrigatório. `Heading slot="title"`, nível 2 (o modal é um contexto novo). Vira o nome acessível |
| `description` | Opcional. `text-sm text-fg-secondary` |
| Fechar | `IconButton label="Fechar"`. Sempre presente em `Dialog` e `Drawer`. **Ausente** no `AlertDialog`: lá a saída é "Cancelar" |
| corpo | Rola sozinho quando passa da altura; título e rodapé ficam fixos |
| `footer` | Ações. **Primária primeiro**, à esquerda (regra global de botões) |

Visual: `bg-raised rounded-container shadow-overlay border border-line-floating`. Scrim `bg-scrim`. `z-(--z-modal)`; o Drawer usa `z-(--z-drawer)`.

| Tamanho | Largura máxima |
|---|---|
| `sm` | `max-w-md` (28rem): `AlertDialog`, confirmações |
| `md` (padrão) | `max-w-lg` (32rem) |
| `lg` | `max-w-2xl` (42rem) |
| Drawer | `w-full sm:max-w-md`, altura total, à direita |

A 320px, o `Dialog` ocupa a largura menos 16px de cada lado, e a altura máxima é a da tela menos 32px.

## Comportamento e foco

| Momento | Dialog / Drawer | AlertDialog |
|---|---|---|
| Ao abrir | O foco vai para o contêiner do dialog, e o leitor lê o título e a descrição. Num formulário, ponha `autoFocus` no primeiro campo | O foco vai para **"Cancelar"** (`autoFocus`): Enter por engano não destrói nada |
| Tab | Fica preso dentro do modal | Igual |
| Esc | Fecha | Fecha (= Cancelar) |
| Clique no scrim | Fecha (`isDismissable`) | **Não** fecha |
| Ao fechar | O foco volta ao elemento que abriu o modal | Igual |
| Página atrás | Inerte e sem rolagem | Igual |

O controle é externo (`open` + `onOpenChange`): o produto abre o modal a partir de qualquer `Button`, e o React Aria devolve o foco a ele.

## AlertDialog: como escrever

| Parte | ✅ | ❌ |
|---|---|---|
| Título | "Excluir o projeto 'Site 2026'?" | "Tem certeza?" |
| Descrição | O que se perde: "As 48 tarefas e os arquivos do projeto serão excluídos. Esta ação não pode ser desfeita." | "Esta ação é irreversível." sozinho |
| Botão destrutivo | `danger`: "Excluir projeto" | "Sim", "OK", "Confirmar" |
| Saída | `secondary`: "Cancelar" | "Não" |

Para exclusões críticas (conta, organização), peça para digitar o nome do item antes de habilitar a ação (§12).

## Acessibilidade

- `aria-modal` e o ocultamento do resto da página são feitos pelo React Aria.
- Título em `h2` dentro do modal (NBR 5.3.1; o `Heading` do React Aria usa `h3` por padrão, por isso `level={2}` explícito). O corpo reinicia o contexto de títulos em 2 (`HeadingLevelProvider`): uma `Section` dentro do modal vira `h3`, sem herdar o nível da página que o abriu.
- **Contraste:** tokens normais sobre `raised`. Scrim é decorativo.
- **Movimento:** scrim e painel entram com transição de opacidade (Drawer: também deslocamento), via `starting:`. O `base.css` remove o deslocamento com `prefers-reduced-motion`. A saída é imediata.

## Implementação de referência

```tsx
// dialog.tsx
import { useId, type ReactNode } from "react";
import { Dialog as AriaDialog, Heading, Modal, ModalOverlay } from "react-aria-components";
import { HeadingLevelProvider } from "./heading";
import { X } from "lucide-react";
import { clsx } from "clsx";
import { Button, IconButton } from "./button";

type Size = "sm" | "md" | "lg";
const widths: Record<Size, string> = { sm: "max-w-md", md: "max-w-lg", lg: "max-w-2xl" };

const overlay =
  "fixed inset-0 bg-scrim transition-opacity duration-(--duration-slow) ease-out starting:opacity-0";

interface BaseProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: ReactNode;
  children?: ReactNode;
  footer?: ReactNode | ((close: () => void) => ReactNode);
}

function Frame({ title, description, children, footer, onClose, role = "dialog" }: Omit<BaseProps, "open" | "onOpenChange"> & {
  onClose?: () => void; role?: "dialog" | "alertdialog";
}) {
  const descId = useId();
  return (
    // aria-describedby explícito: o React Aria só liga a descrição sozinho em alertdialog com slot
    <AriaDialog role={role} aria-describedby={description ? descId : undefined} className="flex max-h-full min-h-0 flex-col outline-none">
      {({ close }) => (
        <>
          <div className="flex items-start gap-4 border-b border-line-subtle p-6">
            <div className="flex min-w-0 flex-1 flex-col gap-1">
              <Heading slot="title" level={2} className="text-xl font-semibold text-fg text-balance">{title}</Heading>
              {description && <p id={descId} className="text-sm text-fg-secondary">{description}</p>}
            </div>
            {onClose && <IconButton label="Fechar" icon={<X />} onClick={close} className="-mr-2 -mt-2" />}
          </div>
          {/* nível 2: Sections dentro do modal começam em h3, qualquer que seja a página atrás */}
          {children && (
            <HeadingLevelProvider level={2}>
              <div className="min-h-0 flex-1 overflow-y-auto p-6">{children}</div>
            </HeadingLevelProvider>
          )}
          {footer && (
            <div className="flex flex-wrap gap-3 border-t border-line-subtle p-6">
              {typeof footer === "function" ? footer(close) : footer}
            </div>
          )}
        </>
      )}
    </AriaDialog>
  );
}

/* ------------------------------------------------------------------ Dialog */

export interface DialogProps extends BaseProps {
  size?: Size;
}

export function Dialog({ open, onOpenChange, size = "md", ...frame }: DialogProps) {
  return (
    <ModalOverlay isOpen={open} onOpenChange={onOpenChange} isDismissable className={clsx(overlay, "z-(--z-modal) flex items-center justify-center p-4")}>
      <Modal
        className={clsx(
          "flex max-h-full w-full flex-col rounded-container border border-line-floating bg-raised shadow-overlay",
          "transition-opacity duration-(--duration-slow) ease-out starting:opacity-0",
          widths[size],
        )}
      >
        <Frame {...frame} onClose={() => onOpenChange(false)} />
      </Modal>
    </ModalOverlay>
  );
}

/* ------------------------------------------------------------- AlertDialog */

export interface AlertDialogProps extends Omit<BaseProps, "footer" | "children"> {
  /** Rótulo do botão destrutivo: verbo + objeto ("Excluir projeto"). */
  confirmLabel: string;
  cancelLabel?: string;
  onConfirm: () => void | Promise<void>;
  /** Mostra loading no botão destrutivo enquanto a ação roda. */
  confirming?: boolean;
  children?: ReactNode;
}

export function AlertDialog({
  open, onOpenChange, confirmLabel, cancelLabel = "Cancelar", onConfirm, confirming, ...frame
}: AlertDialogProps) {
  return (
    <ModalOverlay isOpen={open} onOpenChange={onOpenChange} className={clsx(overlay, "z-(--z-modal) flex items-center justify-center p-4")}>
      <Modal className="flex max-h-full w-full max-w-md flex-col rounded-container border border-line-floating bg-raised shadow-overlay">
        <Frame
          {...frame}
          role="alertdialog"
          footer={(close) => (
            <>
              <Button variant="danger" loading={confirming} onClick={() => void onConfirm()}>{confirmLabel}</Button>
              {/* Foco inicial em Cancelar: Enter por engano não destrói nada */}
              <Button variant="secondary" autoFocus onClick={close}>{cancelLabel}</Button>
            </>
          )}
        />
      </Modal>
    </ModalOverlay>
  );
}

/* ------------------------------------------------------------------ Drawer */

export function Drawer({ open, onOpenChange, ...frame }: BaseProps) {
  return (
    <ModalOverlay isOpen={open} onOpenChange={onOpenChange} isDismissable className={clsx(overlay, "z-(--z-drawer) flex justify-end")}>
      <Modal
        className={clsx(
          "flex h-full w-full flex-col border-l border-line-floating bg-raised shadow-overlay sm:max-w-md",
          "transition-[opacity,translate] duration-(--duration-slow) ease-out starting:translate-x-8 starting:opacity-0",
        )}
      >
        <Frame {...frame} onClose={() => onOpenChange(false)} />
      </Modal>
    </ModalOverlay>
  );
}
```

> O botão destrutivo vem **primeiro** (regra global: primária primeiro), mas o foco inicial fica em "Cancelar".

## Uso

```tsx exemplo
const [open, setOpen] = useState(false);

<Button variant="danger" onClick={() => setOpen(true)}>Excluir projeto</Button>
<AlertDialog
  open={open}
  onOpenChange={setOpen}
  title="Excluir o projeto 'Site 2026'?"
  description="As 48 tarefas e os arquivos do projeto serão excluídos. Esta ação não pode ser desfeita."
  confirmLabel="Excluir projeto"
  onConfirm={async () => { await api.excluir(id); setOpen(false); toast.show({ tone: "success", message: "Projeto excluído" }); }}
/>

<Dialog
  open={editing}
  onOpenChange={setEditing}
  title="Editar cliente"
  footer={(close) => (<>
    <Button variant="primary" type="submit" form="form-cliente">Salvar alterações</Button>
    <Button onClick={close}>Cancelar</Button>
  </>)}
>
  <form id="form-cliente" noValidate onSubmit={salvar} className="flex flex-col gap-6">…</form>
</Dialog>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Excluir o projeto 'Site 2026'?" + consequência | "Tem certeza?" |
| Foco inicial em "Cancelar" no AlertDialog | Foco inicial no botão destrutivo |
| Confirmação de descarte dentro do próprio Dialog | Dialog sobre dialog |
| `Drawer` para detalhes ao lado da lista | Modal para conteúdo que precisa ser comparado com a página |
| Modal só por ação da pessoa | Modal que abre sozinho ao carregar a página |

## Critérios de aceite

- [ ] Ao abrir, o leitor lê título e descrição; Tab não sai do modal
- [ ] Esc fecha; o foco volta ao botão que abriu
- [ ] AlertDialog: foco inicial em "Cancelar"; clique no scrim não fecha
- [ ] Com modal aberto, `announce()` é lido e F8 alcança um toast
- [ ] Conteúdo longo rola dentro do corpo; título e rodapé visíveis a 320px e com zoom de 200%
- [ ] Menu, Combobox e Tooltip funcionam dentro do Dialog
