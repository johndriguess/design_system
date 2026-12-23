# DsNavigationShell

> Lote: 3 · Código: `lib/src/layout/navigation_shell.dart` · Itens NBR 17060: 5.1.1.6, 5.1.1.10, 5.1.1.16, 5.1.1.18, 5.1.2.13, 5.1.2.16

Navegação principal, embaixo, com **3 a 5** destinos. **NUNCA** use a `NavigationBar` do Flutter: ela limita o texto a 1,3x.

```dart
DsNavigationShell(
  selectedIndex: _index,
  onSelected: (i) => setState(() => _index = i),
  destinations: const [
    DsDestination(label: 'Início', icon: Icons.home_outlined, selectedIcon: Icons.home),
    DsDestination(label: 'Faturas', icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long),
    DsDestination(label: 'Ajustes', icon: Icons.settings_outlined, selectedIcon: Icons.settings),
  ],
  child: IndexedStack(index: _index, children: const [Inicio(), Faturas(), Ajustes()]),
)
```

O componente é controlado. Com `go_router`, passe o `navigationShell` em `child`, o `currentIndex` dele e `goBranch` em `onSelected`.

## Regras

- Os mesmos destinos, na mesma ordem, em todo o app. Com 1 ou 2 áreas, não use: basta uma tela inicial.
- `label` igual ao título da tela do destino.
- Destino é lugar, nunca ação: "Criar fatura" fica na tela.
- Pendências: `count` e `countLabel` no destino ("Faturas, 3 vencidas, 2 de 3"). Acima de 9 mostra "9+". Passe `countLabel` mesmo com `count: 0`: o espaço fica reservado e a barra não muda de forma quando chega uma pendência.
- Ao trocar de destino, **mantenha** o estado da tela anterior.
- `onSelected` também é chamado no destino atual: use para voltar à raiz dele ou não faça nada.

| Destinos | Letras no rótulo (tela de 360) |
|---|---|
| 3 | até 12 |
| 4 ou 5 | até 8 |

Se algum rótulo não couber, por texto grande ou nome longo, a barra passa a **2 colunas sem ícone**. Nada é cortado nem deixa de crescer. A 200% em 320, palavra com mais de 8 ou 9 letras ainda pode quebrar no meio.

## Leitor de tela

Cada item é lido como "Faturas, 2 de 3", botão, selecionado ou não. O atual tem também borda superior, ícone preenchido e peso, nunca só cor.

| Conteúdo do `child` | Ao trocar de destino |
|---|---|
| `IndexedStack` de telas | O leitor fica no item tocado |
| Um navegador por destino (`go_router`) | O Flutter trata como tela nova e o leitor diz o nome dela |

## Critérios de aceite

- [x] Papel, nome, posição e estado
- [x] 5 destinos em linha única em 360; 2 colunas a 200% em 320, com rótulo inteiro
- [x] O teclado cobre a barra e o campo focado fica visível
- [x] Cada destino guarda a própria rolagem; o foco do teclado não entra em destino oculto
- [ ] Troca de destino no TalkBack e no VoiceOver (manual)
