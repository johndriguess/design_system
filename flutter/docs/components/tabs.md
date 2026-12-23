# DsTabs

> Lote: 3 · Código: `lib/src/components/tabs.dart` · Itens NBR 17060: 5.1.1.4, 5.1.1.16, 5.1.1.18, 5.1.2.11, 5.1.2.12, 5.1.2.13

Alterna entre partes do **mesmo** objeto, na mesma tela: "Resumo, Itens, Histórico" de uma fatura.

```dart
DsTabs(
  tabs: [
    DsTab(label: 'Resumo', child: Resumo(fatura)),
    DsTab(label: 'Histórico', child: Historico(fatura)),
  ],
)
```

| Situação | Use |
|---|---|
| 2 a 5 partes, vistas uma por vez | **`DsTabs`** |
| Áreas do app | `DsNavigationShell` |
| Etapas em ordem | Uma `DsScreen` por etapa, com `step` |
| Conteúdo para comparar | Seções na mesma tela |

- Rótulo de uma ou duas palavras. Aba que não cabe vai para a linha de baixo: nenhuma fica escondida.
- A aba só muda com toque, Enter ou Espaço. As setas movem só o foco. É diferente da web, que troca ao mover: a §10.2 proíbe.
- Não há gesto de deslizar entre painéis.
- O painel é montado na primeira visita e guarda o estado.
- **NUNCA** divida um `DsForm` entre abas: campo de aba não visitada não existe e escapa da validação. Um formulário inteiro dentro de uma aba pode.

## Leitor de tela

"Histórico, aba 2 de 2", botão, selecionado ou não. Android e iOS não recebem do Flutter o papel de aba, por isso ele vai no nome.

## Critérios de aceite

- [x] Nome, posição e seleção; painel oculto fora da leitura
- [x] Setas não trocam; Enter troca
- [x] O que foi digitado continua ao voltar para a aba
