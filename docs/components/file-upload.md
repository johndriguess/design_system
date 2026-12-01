# FileUpload

> Lote: E · Status: rascunho · Itens NBR 17225: 5.1.4, 5.8.13, 5.9.1, 5.9.6, 5.9.9, 5.9.10, 5.13.7, 5.13.8, 5.13.10

Envio de arquivos com botão **"Selecionar arquivo"** sempre presente. Arrastar e soltar é um atalho, nunca o único meio (NBR 5.8.13).

## Quando usar

- Anexar documentos a um formulário (contrato, comprovante, foto).
- **Não** use para importar dados que precisam de mapeamento de colunas: isso é um fluxo próprio (página com etapas).

## Anatomia

```
Contrato social (obrigatório)                       ← legend do Fieldset
PDF ou JPG, até 10 MB                               ← hint: tipos e tamanho SEMPRE visíveis
⚠ Envie o contrato social                           ← erro do grupo (só com erro)
┌ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┐
  [Selecionar arquivo]  ou arraste para cá          ← área de soltar (atalho)
└ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┘
• contrato.pdf · 1,2 MB · Enviado            [✕]   ← lista: fonte da verdade
• foto.png · 14,8 MB                          [✕]
  ⚠ foto.png: maior que 10 MB                       ← erro do arquivo, em texto
```

| Parte | Regra |
|---|---|
| grupo | `Fieldset` (legend = `label`). O botão mantém o próprio nome ("Selecionar arquivo"), que é o texto visível (NBR 5.13.7); o grupo dá o contexto |
| botão | `Button secondary` com ícone `Upload`. Abre o seletor do sistema |
| input nativo | `<input type="file" hidden>` **depois** do botão no DOM, acionado por ele. Fora da ordem de Tab |
| área de soltar | Borda tracejada `border-line-control`, `p-4`. Ao arrastar por cima: `border-accent bg-accent-subtle` |
| lista | `<ul role="list">` com nome, tamanho (pt-BR), estado e botão "Remover arquivo contrato.pdf" |
| progresso | Durante o envio: `ProgressBar` do arquivo |

## A lista é a fonte da verdade

- Um `<input type="file" multiple>` nativo não permite remover **um** arquivo da seleção, e arquivos soltos na área não passam pelo `accept` do input. Por isso **a lista do componente** (estado do produto) define o que será enviado, e não o input.
- O produto envia a partir da lista: cada item com upload imediato (estado `uploading` → `done`) ou todos juntos num `FormData` no envio do formulário.
- O input é limpo depois de cada seleção, para que escolher o mesmo arquivo de novo funcione.

## Validação (seleção e arraste, iguais)

- Tipos (`accept`: extensões e MIME, ex. `[".pdf", "image/jpeg"]`) e tamanho máximo (`maxSize`) são conferidos **para todo arquivo**, venha do seletor ou do arraste.
- Arquivo recusado entra na lista com a mensagem em texto e pode ser removido. Nada some sem explicação.

| Situação | Mensagem |
|---|---|
| Tipo | "relatorio.docx: tipo não permitido. Envie PDF ou JPG" |
| Tamanho | "foto.png: maior que 10 MB" |
| Quantidade (`maxFiles`) | "anexo6.pdf: limite de 5 arquivos atingido" (no arquivo excedente) |
| Modo único | Um novo arquivo **substitui** o anterior |
| Falha no envio | "contrato.pdf: não foi possível enviar. Remova e tente de novo" |

## Anúncios e foco

- Ao adicionar: "2 arquivos adicionados" (mais o número de recusados, se houver).
- Ao remover: "Removido: contrato.pdf". O foco vai para o botão remover do **próximo** arquivo, ou do anterior, ou para "Selecionar arquivo" se a lista esvaziou (mesma regra da `TagList`).
- Fim do envio de cada arquivo: "contrato.pdf enviado".
- `ErrorSummary`: o alvo é o `id` do Fieldset; `focusFormTarget` foca o primeiro controle do grupo, que é o botão (por isso ele vem antes do input no DOM).

## Implementação de referência

```tsx
// file-upload.tsx
import { useRef, useState, type DragEvent, type ReactNode } from "react";
import { CircleAlert, Upload, X } from "lucide-react";
import { clsx } from "clsx";
import { Button } from "./button";
import { Fieldset } from "./form-field";
import { ProgressBar } from "./progress-bar";
import { useAnnounce } from "./announcer";

export interface UploadItem {
  id: string;
  file: File;
  status: "ready" | "uploading" | "done" | "error";
  /** 0–100, durante o envio. */
  progress?: number;
  /** Mensagem completa, com o nome do arquivo. */
  error?: string;
}

const sizeFmt = (bytes: number) =>
  bytes < 1024 * 1024
    ? new Intl.NumberFormat("pt-BR", { style: "unit", unit: "kilobyte", maximumFractionDigits: 0 }).format(Math.max(1, bytes / 1024))
    : new Intl.NumberFormat("pt-BR", { style: "unit", unit: "megabyte", maximumFractionDigits: 1 }).format(bytes / (1024 * 1024));

const matches = (file: File, accept: string[]) =>
  accept.length === 0 ||
  accept.some((a) => {
    const rule = a.trim().toLowerCase();
    if (rule.startsWith(".")) return file.name.toLowerCase().endsWith(rule);
    if (rule.endsWith("/*")) return file.type.toLowerCase().startsWith(rule.slice(0, -1));
    return file.type.toLowerCase() === rule;
  });

/** Valida do mesmo jeito arquivos do seletor e do arraste. */
export function toUploadItems(files: File[], opts: { accept: string[]; maxSize: number; acceptLabel: string }): UploadItem[] {
  return files.map((file) => {
    const id = `${file.name}-${file.size}-${file.lastModified}-${Math.random().toString(36).slice(2, 8)}`;
    if (!matches(file, opts.accept)) return { id, file, status: "error", error: `${file.name}: tipo não permitido. Envie ${opts.acceptLabel}` };
    if (file.size > opts.maxSize) return { id, file, status: "error", error: `${file.name}: maior que ${sizeFmt(opts.maxSize)}` };
    return { id, file, status: "ready" };
  });
}

const statusText: Record<UploadItem["status"], string> = { ready: "Pronto para enviar", uploading: "Enviando", done: "Enviado", error: "" };

export interface FileUploadProps {
  /** id do Fieldset (alvo do ErrorSummary). */
  id?: string;
  label: string;
  /** Tipos e tamanho em texto: "PDF ou JPG, até 10 MB". Obrigatório. */
  hint: ReactNode;
  error?: ReactNode;
  required?: boolean;
  multiple?: boolean;
  accept: string[];
  /** Usado nas mensagens: "PDF ou JPG". */
  acceptLabel: string;
  maxSize: number;
  /** Máximo de arquivos (modo múltiplo). Excedentes entram na lista com erro. */
  maxFiles?: number;
  items: UploadItem[];
  onAdd: (items: UploadItem[]) => void;
  onRemove: (id: string) => void;
}

export function FileUpload({
  id, label, hint, error, required, multiple = false, accept, acceptLabel, maxSize, maxFiles, items, onAdd, onRemove,
}: FileUploadProps) {
  const input = useRef<HTMLInputElement>(null);
  const selectButton = useRef<HTMLButtonElement>(null);
  const removeButtons = useRef(new Map<string, HTMLButtonElement>());
  const [dragging, setDragging] = useState(false);
  const announce = useAnnounce();

  const add = (files: File[]) => {
    if (files.length === 0) return;
    // modo único: o novo arquivo SUBSTITUI o anterior
    if (!multiple) items.forEach((i) => onRemove(i.id));
    const list = toUploadItems(multiple ? files : files.slice(0, 1), { accept, maxSize, acceptLabel });
    if (multiple && maxFiles) {
      let room = maxFiles - items.filter((i) => i.status !== "error").length;
      for (const item of list) {
        if (item.status === "error") continue;
        if (room > 0) room--;
        else Object.assign(item, { status: "error", error: `${item.file.name}: limite de ${maxFiles} arquivos atingido` });
      }
    }
    onAdd(list);
    const rejected = list.filter((i) => i.status === "error").length;
    const ok = list.length - rejected;
    announce(
      [ok && (ok === 1 ? "1 arquivo adicionado" : `${ok} arquivos adicionados`),
       rejected && (rejected === 1 ? "1 arquivo recusado" : `${rejected} arquivos recusados`)].filter(Boolean).join(". "),
    );
  };

  const remove = (index: number) => {
    const item = items[index];
    const next = items[index + 1] ?? items[index - 1];
    onRemove(item.id);
    announce(`Removido: ${item.file.name}`);
    requestAnimationFrame(() => (next ? removeButtons.current.get(next.id) : selectButton.current)?.focus());
  };

  const onDrop = (e: DragEvent<HTMLDivElement>) => {
    e.preventDefault();
    setDragging(false);
    add(Array.from(e.dataTransfer.files));
  };

  return (
    <Fieldset id={id} legend={label} hint={hint} error={error} required={required}>
      <div
        onDragOver={(e) => { e.preventDefault(); setDragging(true); }}
        onDragLeave={() => setDragging(false)}
        onDrop={onDrop}
        className={clsx(
          "flex flex-wrap items-center gap-3 rounded-container border border-dashed p-4 text-sm text-fg-secondary",
          dragging ? "border-accent bg-accent-subtle" : "border-line-control",
        )}
      >
        <Button ref={selectButton} iconStart={<Upload />} onClick={() => input.current?.click()}>
          {multiple ? "Selecionar arquivos" : "Selecionar arquivo"}
        </Button>
        <span aria-hidden="true">ou arraste para cá</span>
        {/* depois do botão: focusFormTarget foca o 1º controle do grupo */}
        <input
          ref={input}
          type="file"
          hidden
          multiple={multiple}
          accept={accept.join(",")}
          onChange={(e) => { add(Array.from(e.target.files ?? [])); e.target.value = ""; }}
        />
      </div>

      {items.length > 0 && (
        <ul role="list" aria-label="Arquivos selecionados" className="flex flex-col gap-2">
          {items.map((item, i) => (
            <li key={item.id} className="flex flex-col gap-2 rounded-control border border-line-subtle bg-surface p-3">
              <div className="flex items-center gap-3">
                <div className="flex min-w-0 flex-1 flex-col">
                  <span className="text-sm font-medium text-fg [overflow-wrap:anywhere]">{item.file.name}</span>
                  <span className="text-xs text-fg-secondary">
                    {sizeFmt(item.file.size)}{statusText[item.status] && ` · ${statusText[item.status]}`}
                  </span>
                </div>
                <button
                  type="button"
                  ref={(el) => { if (el) removeButtons.current.set(item.id, el); else removeButtons.current.delete(item.id); }}
                  aria-label={`Remover arquivo ${item.file.name}`}
                  onClick={() => remove(i)}
                  className="inline-flex size-control-sm shrink-0 items-center justify-center rounded-control text-fg-secondary hover:bg-muted hover:text-fg"
                >
                  <X aria-hidden="true" className="size-4" />
                </button>
              </div>
              {item.status === "uploading" && (
                <ProgressBar label={`Enviando ${item.file.name}`} value={item.progress ?? 0} />
              )}
              {item.error && (
                <p className="text-sm font-medium text-danger-fg">
                  <CircleAlert aria-hidden="true" className="mr-1 inline-block size-4 align-text-bottom" />
                  <span className="sr-only">Erro: </span>
                  {item.error}
                </p>
              )}
            </li>
          ))}
        </ul>
      )}
    </Fieldset>
  );
}
```

> "ou arraste para cá" é `aria-hidden`: arrastar não é operável por teclado nem por leitor de tela, e a instrução só confundiria. O botão é o caminho para todos.

## Uso

```tsx exemplo
<FileUpload
  id="contrato"
  label="Contrato social"
  hint="PDF ou JPG, até 10 MB"
  required
  accept={[".pdf", ".jpg", ".jpeg"]}
  acceptLabel="PDF ou JPG"
  maxSize={10 * 1024 * 1024}
  items={arquivos}
  onAdd={(novos) => setArquivos((a) => [...a, ...novos])}
  onRemove={(id) => setArquivos((a) => a.filter((x) => x.id !== id))}
  error={fieldErrors.contrato}
/>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Botão "Selecionar arquivo" sempre visível | Área de arrastar como único meio |
| Tipos e tamanho no hint | Descobrir o limite só depois do erro |
| Erro por arquivo, com o nome e o motivo | Arquivo recusado que some sem aviso |
| Lista com "Remover arquivo contrato.pdf" | Todos os botões chamados "Remover" |
| Validar seleção e arraste do mesmo jeito | Confiar no `accept` do input (o arraste o ignora) |

## Critérios de aceite

- [ ] Teclado: Tab chega a "Selecionar arquivo"; Enter abre o seletor do sistema
- [ ] Arquivo do tipo errado ou grande demais, por seleção **ou** arraste: aparece na lista com o motivo
- [ ] Remover move o foco conforme a regra; nunca para o `body`
- [ ] Adicionar e remover são anunciados
- [ ] Selecionar o mesmo arquivo de novo, depois de removê-lo, funciona
- [ ] `ErrorSummary` com alvo no Fieldset foca "Selecionar arquivo"
