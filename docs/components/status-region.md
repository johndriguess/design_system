# Região de status: AnnouncerProvider, `useAnnounce`

> Lote: C · Status: rascunho · Itens NBR 17225: 5.13.8, 5.8.15, 5.9.9

Mensagens que mudam na tela **sem receber foco** ("Alterações salvas", "3 resultados", "Carregando relatório…") precisam ser anunciadas pelo leitor de tela (NBR 5.13.8). Para isso, uma região viva precisa **já existir no DOM** antes de a mensagem entrar. Uma região criada junto com o texto costuma ser ignorada.

Este módulo monta essas regiões **uma única vez** por aplicação e expõe `announce()`. Todo anúncio do sistema passa por ele: Toast, `Button loadingText`, contagem de resultados, conclusão de upload, erro de salvamento em segundo plano.

## Quando usar

| Situação | Como anunciar |
|---|---|
| Sucesso, informação, contagem, progresso ("Exportação concluída", "12 resultados") | `announce(msg)` (educado: espera a fala atual terminar) |
| Erro que exige ação imediata e não recebe foco (falha ao salvar em segundo plano, conexão perdida) | `announce(msg, { politeness: "assertive" })` |
| Erros de formulário no envio | **Não anuncie.** Mova o foco para o `ErrorSummary` ou para o campo |
| Troca de rota em SPA | **Não anuncie.** O `AppShell` foca o `h1` |
| Mensagem que já recebe foco (dialog, resumo de erros) | **Não anuncie.** O foco já faz o leitor ler |

- **NUNCA** crie um `role="status"`, `role="alert"` ou `aria-live` novo junto com a mensagem. Use `announce()`.
- **Exceção:** a mensagem de erro do `Switch` usa uma região própria, sempre presente no DOM, porque precisa ficar ao lado do controle.

## Anatomia

```
<body>
  …aplicação…
  <div role="status" class="sr-only">  ← educado (polite)
  <div role="alert"  class="sr-only">  ← assertivo
```

Ambas visualmente ocultas, sempre montadas, `aria-atomic="true"`. O texto é limpo 7s depois do anúncio, para não ficar como conteúdo velho na navegação do leitor de tela.

## API

| Item | Tipo | Regra |
|---|---|---|
| `AnnouncerProvider` | componente | Já incluído no `AppShell`. Use direto apenas em telas fora dele (login, páginas públicas) |
| `useAnnounce()` | `() => (message: string, options?: { politeness?: "polite" \| "assertive" }) => void` | Sem provider, vira no-op (não quebra testes nem Storybook) |

Mensagens:
- **frases completas e curtas**: "Fatura 1234 enviada", não "Sucesso";
- **sem emoji** e sem repetir o que o leitor já leu;
- uma mensagem **repetida** é anunciada de novo (o provider alterna um espaço invisível no fim).

## Acessibilidade

- `role="status"` implica `aria-live="polite"`, e `role="alert"`, `aria-live="assertive"`. Os dois papéis aparecem explícitos para compatibilidade.
- As regiões usam `.sr-only` (recorte), nunca `display: none` nem `hidden`: uma região oculta assim não é lida.
- Com um `Dialog` aberto, o React Aria oculta o resto da página, mas preserva elementos com `data-live-announcer="true"`. Por isso as duas regiões têm esse atributo e continuam sendo lidas sob modais.
- O anúncio **complementa**, nunca substitui, a mudança visível. Quem não usa leitor de tela precisa ver a mesma informação (NBR 5.8.15).

## Implementação de referência

```tsx
// announcer.tsx
import { createContext, useCallback, useContext, useEffect, useRef, useState, type ReactNode } from "react";

export type Politeness = "polite" | "assertive";
export type Announce = (message: string, options?: { politeness?: Politeness }) => void;

const AnnouncerContext = createContext<Announce>(() => {});

/** Anuncia uma mensagem na região de status da aplicação (NBR 5.13.8). */
export const useAnnounce = () => useContext(AnnouncerContext);

const CLEAR_AFTER_MS = 7000;

export function AnnouncerProvider({ children }: { children: ReactNode }) {
  const [messages, setMessages] = useState<Record<Politeness, string>>({ polite: "", assertive: "" });
  const toggle = useRef<Record<Politeness, boolean>>({ polite: false, assertive: false });
  const timers = useRef<Partial<Record<Politeness, number>>>({});

  const announce = useCallback<Announce>((message, { politeness = "polite" } = {}) => {
    // espaço invisível alternado, por região: a mesma frase duas vezes seguidas é anunciada de novo
    toggle.current[politeness] = !toggle.current[politeness];
    const text = message + (toggle.current[politeness] ? "\u00A0" : "");
    setMessages((m) => ({ ...m, [politeness]: text }));
    window.clearTimeout(timers.current[politeness]);
    timers.current[politeness] = window.setTimeout(
      () => setMessages((m) => ({ ...m, [politeness]: "" })),
      CLEAR_AFTER_MS,
    );
  }, []);

  useEffect(() => () => Object.values(timers.current).forEach((t) => window.clearTimeout(t)), []);

  return (
    <AnnouncerContext.Provider value={announce}>
      {children}
      {/* data-live-announcer: o Modal do React Aria não oculta estas regiões (dialog.md) */}
      <div data-live-announcer="true" role="status" aria-live="polite" aria-atomic="true" className="sr-only">{messages.polite}</div>
      <div data-live-announcer="true" role="alert" aria-live="assertive" aria-atomic="true" className="sr-only">{messages.assertive}</div>
    </AnnouncerContext.Provider>
  );
}
```

## Uso

```tsx exemplo
const announce = useAnnounce();

async function exportar() {
  setLoading(true);                         // Button loadingText="Exportando faturas…" anuncia o início
  try {
    await api.exportar();
    announce("Exportação concluída. O arquivo foi baixado.");
  } catch {
    announce("Não foi possível exportar. Tente de novo.", { politeness: "assertive" });
  } finally {
    setLoading(false);
  }
}

// contagem após filtrar
useEffect(() => { announce(`${total} faturas encontradas`); }, [total]);
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| `announce("Fatura 1234 enviada")` | `<div role="status">` criado junto com o texto |
| Educado para quase tudo | `assertive` para sucesso ou informação |
| Anunciar início e fim de ações longas | Anunciar cada 1% de progresso |
| Foco no `ErrorSummary` para erros de formulário | `announce()` com a lista de erros |

## Critérios de aceite

- [ ] As duas regiões existem no DOM desde o carregamento, e há só um par por página
- [ ] NVDA e VoiceOver leem `announce("x")` sem mover o foco
- [ ] A mesma mensagem duas vezes seguidas é lida duas vezes
- [ ] O texto some das regiões depois de 7s
- [ ] `useAnnounce()` fora do provider não lança erro
