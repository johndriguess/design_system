# DateField

> Lote: E · Status: rascunho · Itens NBR 17225: 5.8.10, 5.9.1, 5.9.5, 5.9.8, 5.9.9, 5.9.10, 5.11.1, 5.13.9

Campo de data em **texto** (`dd/mm/aaaa`), com calendário **opcional** como atalho. A digitação é sempre possível e é o caminho principal.

## Quando usar

| Data | Como |
|---|---|
| Conhecida de cor (nascimento, emissão de documento) | `DateField` **sem** calendário. Ninguém navega 35 anos num calendário |
| Próxima e relativa a hoje (vencimento, agendamento) | `DateField` com `calendar` |
| Período (de/até) | Dois `DateField` num `Fieldset` ("Período"), com rótulos "Início" e "Fim" |
| Mês e ano (validade de cartão) | Dois campos curtos ou um `Input` com `autoComplete="cc-exp"`: não use `DateField` |

- **Não** use `<input type="date">`: o formato exibido segue o idioma do navegador e não do produto, o seletor nativo varia entre sistemas, e colar "25/12/1990" falha em vários navegadores.
- **Não** use campo segmentado (dia/mês/ano como blocos navegáveis por setas): é pouco previsível para leitores de tela e atrapalha colar.
- **Nunca** só calendário.

## Anatomia (dentro do `FormField`)

```
Data de vencimento (obrigatório)
dd/mm/aaaa, por exemplo 25/12/2026          ← hint do FormField: SEMPRE com o formato
[ 05/12/2026            ]  [📅]             ← Input numérico · IconButton "Escolher data no calendário" (opcional)
```

- O **formato vai no hint** (NBR 5.9.5): placeholder some ao digitar e não é rótulo.
- `inputMode="numeric"`: teclado numérico no celular, com a barra disponível em quase todos. A barra é opcional na digitação.
- Para data de nascimento: `autoComplete="bday"` (NBR 5.13.9).

## Formatação: ao sair do campo, nunca durante a digitação

| A pessoa digita | Ao sair do campo vira |
|---|---|
| `25121990` | `25/12/1990` |
| `25/12/1990` | `25/12/1990` |
| `5/2/2026` | `05/02/2026` |
| `25-12-1990`, `25.12.1990` | `25/12/1990` |
| `31/02/2026` | continua `31/02/2026` + erro "Esta data não existe…" |

**Sem máscara que insere caracteres enquanto se digita.** Ela move o cursor, quebra a edição no meio do texto e o colar. A normalização acontece no `blur`.

## Valor

- O valor do componente é uma string ISO **`aaaa-mm-dd`** (ou `null`). O texto exibido é derivado dela.
- **NUNCA** `new Date("2026-12-05")`: é interpretado em UTC e, no Brasil, mostra **o dia anterior**. Compare e calcule datas com `@internationalized/date` (`parseDate`, `today(getLocalTimeZone())`), que é dependência do React Aria.
- A validação de calendário é real: 31/02, 29/02 fora de ano bissexto e mês 13 são erros.

## Mensagens de erro

| Situação | Mensagem (no `FormField error`) |
|---|---|
| Vazio e obrigatório | "Informe a data de vencimento" |
| Formato | "Informe a data no formato dd/mm/aaaa, por exemplo 25/12/2026" |
| Inexistente | "Esta data não existe. Confira o dia e o mês" |
| Fora do intervalo | "A data de vencimento deve ser a partir de hoje" / "…até 31/12/2027" |

## Calendário (opcional)

- Aberto pelo `IconButton` "Escolher data no calendário", ao lado do campo, num `Popover`.
- Abre no mês da data digitada (ou no mês atual). Escolher uma data preenche o campo, fecha o calendário e devolve o foco ao botão.
- Teclado (React Aria `Calendar`): setas movem por dia/semana, PageUp/PageDown por mês, Home/End início/fim da semana, Enter escolhe, Esc fecha.
- Semana começa no **domingo** (pt-BR); cabeçalho com as iniciais e nome completo para o leitor.

**Largura a 320px:** 7 colunas × 40px + 8px de respiro = **288px**, a largura útil (320 − 2 × 16). Células de 40px ficam acima do mínimo de 24px (NBR 5.8.7); abaixo dos 44px recomendados (5.8.6, recomendação já marcada como parcial). Digitar continua sendo o caminho principal.

| Estado da célula | Visual (nunca só cor) |
|---|---|
| Selecionada | `bg-accent text-on-accent font-semibold` (preenchimento) |
| Hoje | Sublinhado de 2px (`underline decoration-2 underline-offset-4`) |
| Foco | Anel `outline-focus` (com `outline-solid`, ver §3.3) |
| Fora do mês | `text-fg-disabled` |
| Indisponível (fora de min/max) | `opacity-50`, riscado (`line-through`) |

## Implementação de referência

```tsx
// date-field.tsx
import { useEffect, useRef, useState, type ComponentProps } from "react";
import {
  Button as AriaButton, Calendar, CalendarCell, CalendarGrid, CalendarGridBody, CalendarGridHeader,
  CalendarHeaderCell, Dialog, DialogTrigger, Heading, Popover, Pressable,
} from "react-aria-components";
import { parseDate, type CalendarDate } from "@internationalized/date";
import { CalendarDays, ChevronLeft, ChevronRight } from "lucide-react";
import { clsx } from "clsx";
import { IconButton } from "./button";
import { Input } from "./input";

/* ------------------------------------------------------------- parse/format */

export type ParsedDate = { ok: true; iso: string } | { ok: false; reason: "empty" | "format" | "invalid" };

const daysInMonth = (y: number, m: number) => [31, (y % 4 === 0 && y % 100 !== 0) || y % 400 === 0 ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][m - 1];
const pad = (n: number, len = 2) => String(n).padStart(len, "0");

/** "25121990", "25/12/1990", "5-2-2026" → ISO. Sem new Date (fuso). */
export function parseBrDate(text: string): ParsedDate {
  const t = text.trim();
  if (!t) return { ok: false, reason: "empty" };
  const m = t.replace(/[.\-\s]/g, "/").match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})$|^(\d{2})(\d{2})(\d{4})$/);
  if (!m) return { ok: false, reason: "format" };
  const [d, mo, y] = (m[1] ? [m[1], m[2], m[3]] : [m[4], m[5], m[6]]).map(Number);
  if (mo < 1 || mo > 12 || d < 1 || d > daysInMonth(y, mo)) return { ok: false, reason: "invalid" };
  return { ok: true, iso: `${y}-${pad(mo)}-${pad(d)}` };
}

/** ISO → "dd/mm/aaaa". */
export function formatBrDate(iso: string): string {
  const [y, m, d] = iso.split("-");
  return `${d}/${m}/${y}`;
}

/* ---------------------------------------------------------------- DateField */

type PressableChild = ComponentProps<typeof Pressable>["children"];

export interface DateFieldProps {
  /** ISO aaaa-mm-dd ou null. */
  value: string | null;
  /**
   * Chamado a cada alteração (digitação ou calendário). `iso` é null enquanto o texto não é
   * uma data válida; `parsed` diz por quê (vazio, formato, inexistente) para o produto montar o erro.
   */
  onChange: (iso: string | null, parsed: ParsedDate) => void;
  /** Chamado ao sair do campo, só se a pessoa editou (§10.3: validar no blur após edição). */
  onBlur?: () => void;
  /** Mostra o botão de calendário. */
  calendar?: boolean;
  /** ISO. Limita o calendário; a mensagem de erro é do produto. */
  min?: string;
  max?: string;
  autoComplete?: "bday" | "off";
  name?: string;
  disabled?: boolean;
}

export function DateField({ value, onChange, onBlur, calendar = false, min, max, autoComplete = "off", name, disabled }: DateFieldProps) {
  const [text, setText] = useState(value ? formatBrDate(value) : "");
  const edited = useRef(false);

  // Valor externo mudou (ex.: reset do formulário): só sincroniza se for DIFERENTE do que o
  // texto atual representa. Assim "31/02/2026" (value = null) continua no campo, com o erro.
  useEffect(() => {
    const parsed = parseBrDate(text);
    const current = parsed.ok ? parsed.iso : null;
    if (value !== current && !(value === null && !parsed.ok && text !== "")) setText(value ? formatBrDate(value) : "");
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [value]);

  const change = (raw: string) => {
    edited.current = true;
    setText(raw);
    const parsed = parseBrDate(raw);
    onChange(parsed.ok ? parsed.iso : null, parsed);
  };

  const blur = () => {
    if (!edited.current) return; // campo só percorrido com Tab: não valida
    const parsed = parseBrDate(text);
    if (parsed.ok) setText(formatBrDate(parsed.iso)); // normaliza ao sair
    onBlur?.();
  };

  return (
    <div className="flex items-start gap-2">
      <Input
        inputMode="numeric"
        autoComplete={autoComplete}
        name={name}
        disabled={disabled}
        value={text}
        onChange={(e) => change(e.target.value)}
        onBlur={blur}
        className="w-36"
      />
      {calendar && (
        <DialogTrigger>
          <Pressable>
            {(<IconButton label="Escolher data no calendário" icon={<CalendarDays />} variant="secondary" disabled={disabled} />) as unknown as PressableChild}
          </Pressable>
          <Popover placement="bottom end" offset={8} className="z-(--z-popover) rounded-container border border-line-floating bg-raised p-1 shadow-raised">
            <Dialog aria-label="Calendário" className="outline-none">
              {({ close }) => (
                <Calendar<CalendarDate>
                  value={value ? parseDate(value) : null}
                  minValue={min ? parseDate(min) : undefined}
                  maxValue={max ? parseDate(max) : undefined}
                  firstDayOfWeek="sun"
                  onChange={(d) => { const iso = d.toString(); edited.current = true; setText(formatBrDate(iso)); onChange(iso, { ok: true, iso }); close(); }}
                  className="flex flex-col gap-2"
                >
                  <header className="flex items-center justify-between gap-2 px-1 pt-1">
                    <AriaButton slot="previous" aria-label="Mês anterior" className="inline-flex size-10 items-center justify-center rounded-control text-fg hover:bg-muted [&_svg]:size-4">
                      <ChevronLeft aria-hidden="true" />
                    </AriaButton>
                    <Heading className="text-sm font-semibold text-fg first-letter:uppercase" />
                    <AriaButton slot="next" aria-label="Próximo mês" className="inline-flex size-10 items-center justify-center rounded-control text-fg hover:bg-muted [&_svg]:size-4">
                      <ChevronRight aria-hidden="true" />
                    </AriaButton>
                  </header>
                  <CalendarGrid className="border-collapse">
                    <CalendarGridHeader>
                      {(day) => <CalendarHeaderCell className="size-10 text-xs font-medium text-fg-secondary">{day}</CalendarHeaderCell>}
                    </CalendarGridHeader>
                    <CalendarGridBody>
                      {(date) => (
                        <CalendarCell
                          date={date}
                          className={clsx(
                            "flex size-10 cursor-default items-center justify-center rounded-control text-sm text-fg tabular-nums outline-none",
                            "data-hovered:bg-muted",
                            "data-today:underline data-today:decoration-2 data-today:underline-offset-4",
                            "data-selected:bg-accent data-selected:font-semibold data-selected:text-on-accent",
                            "data-outside-month:text-fg-disabled",
                            "data-unavailable:line-through data-unavailable:opacity-50 data-disabled:opacity-50",
                            "data-focus-visible:outline-2 data-focus-visible:outline-solid data-focus-visible:outline-offset-2 data-focus-visible:outline-focus",
                          )}
                        />
                      )}
                    </CalendarGridBody>
                  </CalendarGrid>
                </Calendar>
              )}
            </Dialog>
          </Popover>
        </DialogTrigger>
      )}
    </div>
  );
}
```

> O `Input` recebe `id`, `aria-describedby`, `aria-invalid` e `aria-required` do `FormField` (via `useField`), como qualquer controle. O botão do calendário fica **fora** do slot `suffix` do Input, que é oculto para tecnologia assistiva.

## Uso

```tsx exemplo
<FormField id="vencimento" label="Data de vencimento" hint="dd/mm/aaaa, por exemplo 25/12/2026" required error={fieldErrors.vencimento}>
  <DateField
    value={vencimento}
    calendar
    min={hojeIso}
    onChange={(iso, parsed) => { setVencimento(iso); setVencimentoParsed(parsed); }}
    onBlur={() => setFieldErrors((e) => ({ ...e, vencimento: mensagemDeData(vencimentoParsed, "a data de vencimento") }))}
  />
</FormField>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Formato no hint, com exemplo | Formato só no placeholder |
| Aceitar `25121990`, `25/12/1990`, `25-12-1990` | Bloquear caracteres ou recusar colar |
| Normalizar ao sair do campo | Máscara que pula o cursor enquanto digita |
| Calendário como atalho opcional | Só calendário; calendário para data de nascimento |
| `@internationalized/date` para comparar | `new Date("aaaa-mm-dd")` |
| Erro "Esta data não existe" para 31/02 | Aceitar 31/02 e salvar 03/03 |

## Critérios de aceite

- [ ] Digitar `25121990` e sair do campo mostra `25/12/1990`; o valor é `1990-12-25`
- [ ] `31/02/2026` e `29/02/2025` geram erro de data inexistente
- [ ] Colar `25/12/1990` (inclusive com espaços em volta) funciona
- [ ] Percorrer o campo vazio com Tab não mostra erro; o erro aparece no blur só depois de editar
- [ ] Com `31/02/2026` digitado, o texto continua no campo junto com o erro
- [ ] Calendário: abre no mês da data digitada; setas, PageUp/PageDown, Enter, Esc; foco volta ao botão
- [ ] Hoje e selecionada distinguíveis sem cor; anel de foco visível nas células
- [ ] A 320px, o calendário cabe na tela
