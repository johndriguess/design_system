# Matriz de conformidade: ABNT NBR 17060:2022

> Mapeia os **54 itens** da norma de acessibilidade em aplicativos de dispositivos móveis (37 requisitos + 17 recomendações) para o lugar onde o design system os atende.

**Fonte desta matriz.** Os itens vieram do [checklist da Academia de Acessibilidade](https://www.academiadeacessibilidade.com.br/ferramentas/checklist-abnt-17060/index.html). A numeração dos 37 requisitos foi conferida com o [Ramplifica](https://www.ramplifica.com.br/bussola/requisitos). As duas são fontes secundárias: os títulos aqui são resumidos, e as descrições são paráfrases. **Falta conferir com o texto oficial da ABNT**, que é o que vale numa auditoria.

A coluna WCAG 2.1 é a leitura deste design system, não uma citação da norma.

## Meta

| Classe | Nossa meta |
|---|---|
| **R** (requisito) | Obrigatório em todo app |
| **Rec** (recomendação) | ✓ adotada pelo DS · ◐ adotada em parte · ○ decisão do produto |

## Legenda

| Onde | | Situação | |
|---|---|---|---|
| **TEMA** | Tokens e `DsThemes` | **Pronto** | No pacote, com teste automático |
| **COMP** | Componente do pacote | **Regra** | Exigido em `DESIGN_SYSTEM.md`; vale já |
| **REG** | Regra para a IA | **Lote N** | Depende de componente ainda não feito |
| **PROD** | Responsabilidade do app | | |

Enquanto o componente de um lote não existe, a regra continua valendo: o app atende o item com widgets do Flutter.

## 5.1.1 Percepção e compreensão

| Item | Assunto | Classe | WCAG 2.1 | Onde | Como é atendido | Situação |
|---|---|---|---|---|---|---|
| 5.1.1.1 | Elementos não textuais | R | 1.1.1 | COMP, PROD | `DsIconButton` exige `label`; ícone ao lado de texto é ignorado pelo leitor. Imagem: `semanticLabel`, ou `excludeFromSemantics` se decorativa. `DsChart` põe conclusão e números em texto | Pronto (botões, gráficos) · Regra (imagens) |
| 5.1.1.2 | Texto em vez de imagem de texto | Rec ✓ | 1.4.5 | REG | Imagem de texto proibida, exceto logotipo (§8) | Regra |
| 5.1.1.3 | Elementos decorativos e atenção | Rec ✓ | — | REG | Sem decoração, ilustração genérica ou animação em loop (§7, §12) | Regra |
| 5.1.1.4 | Rótulo de elementos interativos | R | 4.1.2, 3.3.2 | COMP | `label` obrigatório; papel, estado e valor expostos por `Semantics` | Pronto (componentes atuais) |
| 5.1.1.5 | Cabeçalhos e rótulos | R | 1.3.1, 2.4.6 | COMP | `DsHeading` com `header` e `headingLevel`; rótulo visível em todo campo | Pronto |
| 5.1.1.6 | Organização e nomes consistentes | R | 3.2.3, 3.2.4 | COMP, REG | `DsNavigationShell` e `DsScreen` fixam a posição da navegação e do "Voltar"; mesma ação = mesmo ícone e rótulo | Pronto (posição) · Regra (nomes) |
| 5.1.1.7 | Nome acessível contém o rótulo visível | R | 2.5.3 | COMP | `DsButton` monta o nome com o rótulo primeiro; `semanticContext` só acrescenta | Pronto |
| 5.1.1.8 | Descrição fora de contexto | R | 2.4.4 | COMP | `semanticContext` diferencia ações repetidas ("Excluir" + "fatura 1234") | Pronto |
| 5.1.1.9 | Padrão visual constante | Rec ✓ | 3.2.3 | TEMA | Um tema por app; tokens e variantes fechadas | Pronto |
| 5.1.1.10 | Posicionamento convencional | Rec ✓ | 3.2.3 | COMP | `DsScreen`: voltar no topo à esquerda; `DsNavigationShell`: navegação embaixo | Pronto |
| 5.1.1.11 | Posição do rótulo em formulários | R | 1.3.2, 3.3.2 | COMP | Rótulo acima do campo; em rádio e checkbox, à direita; ordem de leitura = ordem visual | Pronto |
| 5.1.1.12 | Um componente de formulário por linha | Rec ✓ | — | COMP | `DsForm` põe um campo por linha | Pronto |
| 5.1.1.13 | Tipo do campo declarado | R | 1.3.5 | COMP | `DsTextField` exige `type`, que define teclado e preenchimento automático | Pronto |
| 5.1.1.14 | Instruções de preenchimento | R | 3.3.2 | COMP | `help` visível acima do campo e lido com ele; não há texto de exemplo dentro do campo | Pronto (o app escreve o texto) |
| 5.1.1.15 | Foco de navegação visível | R | 2.4.7 | COMP | `DsFocusRing` (2px, ≥ 3:1) para teclado e acionadores; TalkBack e VoiceOver desenham o próprio foco | Pronto (componentes atuais) |
| 5.1.1.16 | Itens em sequência | R | 1.3.1 | COMP | Em texto: "Etapa 2 de 4" (`DsScreen.step`), "aba 2 de 3", "Faturas, 2 de 3"; "21 a 40 de 134" em `DsListScreen` | Pronto |
| 5.1.1.17 | Contraste de texto e gráficos | R | 1.4.3, 1.4.11 | TEMA | Contratos de `DsContrast`: 4,5:1 texto, 3:1 gráficos, 7:1 texto principal (decisão do DS) | Pronto |
| 5.1.1.18 | Uso da cor | R | 1.4.1 | COMP, REG | Estado sempre com ícone, texto ou forma além da cor (§3) | Pronto (componentes atuais) · Regra |
| 5.1.1.19 | Características sensoriais | R | 1.3.3 | REG | Instrução nunca depende só de cor, posição, forma ou som (§11) | Regra |
| 5.1.1.20 | Retorno da aplicação | R | 4.1.3 | COMP | `DsButton` e `DsLoadable` dizem a espera e o resultado; `showDsToast`, `DsAlert` e `DsLiveText` são vistos e lidos (§10.4) | Pronto (o app escreve a mensagem) |
| 5.1.1.21 | Saída ou retorno perceptível | R | — | COMP, REG | `DsScreen` põe "Voltar" ou "Fechar" em toda tela empilhada; `showDsSheet` tem "Fechar" e `showDsConfirm`, "Cancelar" | Pronto |
| 5.1.1.22 | Ações indisponíveis | Rec ✓ | — | REG | Preferir manter habilitado e explicar ao acionar; se desabilitar, motivo em texto visível | Regra |
| 5.1.1.23 | Título de telas e do app | R | 2.4.2 | COMP, PROD | `DsScreen` exige `title`: título de nível 1 e nome dito ao abrir e ao voltar. O app define `MaterialApp.title` e o nome nas plataformas | Pronto (telas) · Produto (nome do app) |
| 5.1.1.24 | Idioma do app e das partes | R | 3.1.1, 3.1.2 | PROD | `locale: pt_BR`; `CFBundleDevelopmentRegion` no iOS; trecho estrangeiro em `TextSpan(locale:)` | Regra |
| 5.1.1.25 | Elementos piscantes | R | 2.3.1 | REG | Nada pisca: atendido por ausência (§7) | Regra |
| 5.1.1.26 | Orientação no primeiro uso | Rec ○ | 3.3.5 | PROD | O app decide. Se houver tour: pode ser pulado e revisto na ajuda | Produto |
| 5.1.1.27 | Linguagem | Rec ✓ | 3.1.5 | REG | Linguagem simples (§11) | Regra |
| 5.1.1.28 | Textos curtos | Rec ✓ | — | REG | Frases curtas; texto longo dividido em seções com título | Regra |

## 5.1.2 Controle e interação

| Item | Assunto | Classe | WCAG 2.1 | Onde | Como é atendido | Situação |
|---|---|---|---|---|---|---|
| 5.1.2.1 | Configurações de acessibilidade do aparelho | R | — | TEMA, REG | Tema, tamanho do texto, negrito, alto contraste (iOS) e "remover animações" são respeitados: `DsThemes` (4 temas) e `DsMotion.of` | Pronto |
| 5.1.2.2 | Ações por movimento | R | 2.5.4 | REG | Sacudir ou inclinar só com alternativa na tela e opção de desligar (§10.5) | Regra |
| 5.1.2.3 | Configuração de notificações | R | 2.2.4 | PROD | Tela para escolher quais receber; permissão pedida com contexto, nunca na abertura | Produto |
| 5.1.2.4 | Aviso ao forçar orientação | R | 1.3.4 | REG | Atendido por 5.1.2.5; se uma tela exigir orientação, avisar antes | Regra |
| 5.1.2.5 | Não travar orientação | Rec ✓ | 1.3.4 | REG | `setPreferredOrientations` proibido sem motivo essencial (§5) | Regra |
| 5.1.2.6 | Limite de tempo | R | 2.2.1 | COMP, PROD | Sem limite, ou desligável, ou prorrogável ao menos 10 vezes, ou maior que 20h. `DsSessionTimeout` avisa antes e renova; o app permite renovar 10 vezes ou mais e guarda o que foi preenchido | Pronto (aviso) · Produto (renovação e rascunho) |
| 5.1.2.7 | Controle de áudio automático | R | 1.4.2 | PROD | Áudio com mais de 3s: pausar, parar ou ajustar volume | Produto |
| 5.1.2.8 | Não iniciar áudio sozinho | Rec ✓ | 1.4.2 | REG | Proibido (§7) | Regra |
| 5.1.2.9 | Conteúdo em movimento | R | 2.2.2 | REG | Sem carrossel automático nem loop. Atualização automática tem pausa (§7) | Regra |
| 5.1.2.10 | Mudança de contexto em formulários | R | 3.2.2 | REG | `DsForm` só valida por `submit()`, num botão; o app não pode navegar em `onChanged` (§10.3) | Regra |
| 5.1.2.11 | Mudança de contexto ao focar | R | 3.2.1 | COMP | Foco nunca aciona; ação só ao soltar o toque ou com Enter/Espaço | Pronto (componentes atuais) |
| 5.1.2.12 | Interação com um toque | R | 2.5.1 | COMP, REG | Todo gesto (deslizar, pinçar, arrastar, toque longo) tem botão equivalente (§10.5). `DsListItem` põe as ações num botão, sem deslizar | Pronto (listas) · Regra |
| 5.1.2.13 | Tamanho da área de toque | Rec ✓ | 2.5.5 | COMP | 48x48 em todo controle, mesmo com visual menor. Tratado como obrigatório pelo DS. Exceção: dias do calendário abaixo de 336 de largura (45,7 x 48 em 320) | Pronto (componentes atuais) |
| 5.1.2.14 | Navegação com tecnologia assistiva | R | 2.1.2 | COMP, REG | Sem armadilha de foco; modal sai por botão visível, pelo voltar e pelo gesto do VoiceOver | Pronto |
| 5.1.2.15 | Indicação e correção de erros | R | 3.3.1, 3.3.3 | COMP | Mensagem junto ao campo e no nome lido; foco no primeiro erro; dados preservados | Pronto (o app escreve a mensagem) |
| 5.1.2.16 | Ampliação da tela | R | 1.4.4 | COMP | Altura mínima, nunca fixa; testado com texto a 200% em 320 de largura. `TextScaler.noScaling` proibido. Limite: título com palavra longa pode quebrar no meio, sem perder conteúdo (`heading.md`) | Pronto (componentes atuais) |
| 5.1.2.17 | Comandos de voz | R | — | PROD | Toda ação por voz também existe na tela | Produto |
| 5.1.2.18 | Ordenação de listas e tabelas | Rec ◐ | — | COMP, PROD | Lista longa oferece ordenação por critério útil: `DsSelect` no `header` do `DsListScreen` | Pronto · Produto (escolher o critério) |
| 5.1.2.19 | Busca | Rec ○ | 2.4.5 | COMP, PROD | Apps com muito conteúdo oferecem busca: `DsSearchField` | Pronto · Produto (onde usar) |

## 5.1.3 Mídia

| Item | Assunto | Classe | WCAG 2.1 | Onde | Como é atendido | Situação |
|---|---|---|---|---|---|---|
| 5.1.3.1 | Legendas | R | 1.2.2 | PROD | Todo vídeo com fala tem legenda | Produto |
| 5.1.3.2 | Alternativa para vídeo pré-gravado | R | 1.2.1, 1.2.3 | PROD | Transcrição ou audiodescrição; preferir as duas | Produto |
| 5.1.3.3 | Transcrição de áudio pré-gravado | R | 1.2.1 | PROD | Transcrição em texto na mesma tela | Produto |
| 5.1.3.4 | Texto para áudio ao vivo | Rec ○ | 1.2.4, 1.2.9 | PROD | Legenda ao vivo | Produto |
| 5.1.3.5 | Libras | Rec ○ | 1.2.6 | PROD | Janela de Libras | Produto |
| 5.1.3.6 | Audiodescrição estendida | Rec ○ | 1.2.7 | PROD | Quando as pausas da fala não bastam | Produto |

## 5.1.4 Codificação

| Item | Assunto | Classe | WCAG 2.1 | Onde | Como é atendido | Situação |
|---|---|---|---|---|---|---|
| 5.1.4 | Codificação | R | 1.3.1, 4.1.2 | COMP | Todo controle expõe nome, papel, estado e valor na árvore de semântica; testado | Pronto (componentes atuais) |

## O que só o teste manual cobre

- [ ] TalkBack: percorrer a tela por deslize e por cabeçalhos; ouvir o loading ser anunciado
- [ ] VoiceOver: o mesmo, mais o rotor em "Cabeçalhos"
- [ ] Formulário: enviar com erro leva o leitor ao campo, que diz rótulo e erro uma vez só; fechar o select volta ao campo
- [ ] Abrir uma tela, voltar e trocar de destino: o leitor diz onde está, uma vez só
- [ ] Toast, aviso e fim de carregamento são ditos uma vez; toast logo após voltar de tela não é cortado
- [ ] Confirmação e sheet: o leitor entra no título, não sai do modal e volta ao que abriu
- [ ] Lista: "Carregar mais" leva o leitor ao começo da página nova; a contagem da busca é dita uma vez
- [ ] Calendário: percorrer os dias por deslize; anexos: voltar da câmera e do seletor sem perder o lugar
- [ ] Gerenciador de senhas e código por SMS preenchem os campos
- [ ] Acesso por voz: dizer o rótulo visível aciona o controle
- [ ] Teclado físico ou acionador: anel de foco visível, sem armadilha
- [ ] Ajustes do aparelho: maior fonte, negrito, alto contraste, remover animações
- [ ] Orientação paisagem
