# DsButton, DsIconButton

> Lote: 1 · Código: `lib/src/components/button.dart`, `icon_button.dart` · Itens NBR 17060: 5.1.1.1, 5.1.1.4, 5.1.1.7, 5.1.1.8, 5.1.1.15, 5.1.1.20, 5.1.2.11, 5.1.2.13, 5.1.2.16, 5.1.4

## Quando usar

| Componente | Use para |
|---|---|
| `DsButton` | Executar uma ação ou abrir uma tela |
| `DsIconButton` | Ação recorrente e reconhecível em espaço restrito: voltar, fechar, buscar, favoritar |

**Não** use `DsIconButton` para ação rara ou ambígua: use `DsButton`.

## Uso

```dart
DsButton(
  label: 'Salvar alterações',
  variant: DsButtonVariant.primary,
  fullWidth: true,
  loading: salvando,
  loadingLabel: 'Salvando alterações',
  onPressed: salvar,
)

// Numa lista: o visual é "Excluir", o leitor diz "Excluir fatura 1234"
DsButton(label: 'Excluir', semanticContext: 'fatura 1234', onPressed: excluir)

DsIconButton(icon: Icons.arrow_back, label: 'Voltar', onPressed: voltar)
```

## Variantes

| Variante | Uso | Quantidade |
|---|---|---|
| `primary` | A ação principal | Uma por região |
| `secondary` (padrão) | Alternativas ("Cancelar", "Exportar") | Livre |
| `ghost` | Terciárias, barras de ferramentas | Livre |
| `danger` | Destrutiva, **dentro** da confirmação | Uma por região |

`DsIconButton` aceita `ghost` (padrão) e `secondary`.

Em `DsInverseSurface`, use `secondary`. `ghost` não tem fundo e o texto ficaria sem contraste: um `assert` impede.

Ordem: primária primeiro. Empilhadas, ela fica em cima.

## Tamanhos

| Tamanho | Visual | Área de toque | Texto |
|---|---|---|---|
| `sm` | 40 | 48 | 14 |
| `md` (padrão) | 48 | 48 | 16 |
| `lg` | 56 | 56 | 18 |

São alturas **mínimas**: com texto ampliado o rótulo quebra linha e o botão cresce. O ícone cresce junto com o texto.

## Estados

| Estado | Visual | Leitor de tela |
|---|---|---|
| Pressionado | Primary e danger um tom adiante; secondary e ghost em `bgMuted` com borda | — |
| Foco (teclado, acionador) | Anel de 2px, afastado 2px. Dentro de `DsInverseSurface`, anel inverso | O leitor desenha o próprio foco |
| Desabilitado (`onPressed: null`) | 50% de opacidade | "desativado", sem ação |
| Loading | Spinner no lugar do rótulo, mesma largura, cor cheia (o spinner precisa de 3:1) | Anuncia `loadingLabel`; toques ignorados; o foco fica |
| Ligado (`pressed: true`) | `accentSubtle` + borda `borderStrong` | "ativado". O rótulo **não muda** |

**PREFIRA** manter habilitado e explicar o erro ao acionar. Se desabilitar, o motivo fica em texto visível.

## Acessibilidade

- O nome começa sempre pelo rótulo visível, para o controle por voz funcionar.
- `opensExternally` mostra o ícone, muda o papel para link e acrescenta "abre fora do aplicativo".
- O toque longo no `DsIconButton` mostra o `label`. É reforço, nunca a única fonte.
- O fim do loading **não** é anunciado pelo botão: mostre o resultado em região viva (`DESIGN_SYSTEM.md` §10.4).

## Faça / Não faça

| Faça | Não faça |
|---|---|
| "Criar fatura", "Excluir projeto" | "OK", "Enviar", "Clique aqui" |
| `loading: true` durante o envio | Trocar o rótulo por "Carregando..." |
| `semanticContext` em lista | Rótulos "Excluir" idênticos para o leitor |
| Botão "Desfazer" dentro de `DsInverseSurface` | Botão sobre fundo escuro sem ele |

## Critérios de aceite

- [x] Quatro diretrizes do Flutter, nos dois temas, nas duas marcas, com texto a 100% e 200%, em 320 de largura
- [x] Nome, papel e estado testados
- [x] Loading preserva tamanho e foco, ignora toque e Enter
- [x] Arrastar para fora cancela
- [ ] TalkBack e VoiceOver em aparelho real (manual)
