# StudyBuddy: plano de estudos Flutter x o que já dá para construir

Stack decidida: Flutter puro (Dart), desktop (Mac, Windows, Linux), SQLite local.
O plano segue a lógica do próprio app: sem datas, só etapas. Se uma etapa não fechar, ela segue para a semana seguinte.

## Regra de ouro
O domínio (modelo, grafo de requisitos, progresso, semana) fica em `lib/domain/`, em Dart puro, sem nenhum import de Flutter. As telas só consomem esse código.

## Etapas

### Etapa 1: Dart sem Flutter
- Aprender: sintaxe, null safety, classes, enums, sealed classes e records, coleções (List, Map, Set), Future e Stream, pacote `test`.
- Já dá para construir no app: modelo `Item` (projeto, fonte, módulo, microtask) com `parent_id` e tipo, arestas de requisito e relacionado, validação de ciclos no DAG de requisitos, cálculo de progresso (pai calculado pelos filhos, ou manual quando não há filhos). Tudo com testes unitários e rodando só no terminal.

### Etapa 2: Fundamentos de Flutter
- Aprender: árvore de widgets, StatelessWidget e StatefulWidget, layout (Row, Column, Expanded, ListView), Material 3, navegação, formulários.
- Já dá para construir: tela de lista de projetos e formulário de criar item, ainda com dados em memória.

### Etapa 3: Gerenciamento de estado (Riverpod)
- Aprender: providers, notifiers, separação entre estado de tela e estado de domínio.
- Já dá para construir: ligar o domínio às telas, hierarquia expansível (projeto, fonte, módulo, microtask) com progresso atualizando ao marcar status.

### Etapa 4: Persistência (drift + SQLite)
- Aprender: tabelas e DAOs no drift, migrations, queries reativas (streams), testes com banco em memória.
- Já dá para construir: repositórios, tabelas de itens e de arestas, persistência real de tudo que existe até aqui.

### Etapa 5: Planejamento semanal
- Aprender: datas em Dart, semana ISO, derivação de estado a partir de dados.
- Já dá para construir: a tela da semana. A task guarda só a semana planejada. Se não foi concluída, a interface a mostra na semana atual como pendente, sem estado de atrasada (o "shift right" é calculado, não gravado).

### Etapa 6: Específico de desktop
- Aprender: atalhos de teclado (Shortcuts e Actions), menus nativos, drag and drop, tamanho e janela, build por plataforma.
- Já dá para construir: arrastar tasks para um dia da semana, atalhos para marcar status e criar item, primeiro build nos três sistemas.

### Etapa 7: CustomPainter e grafos
- Aprender: CustomPainter, InteractiveViewer (zoom e pan), ordenação topológica, layout em camadas.
- Já dá para construir: a tela da árvore do roadmap, com requisitos como setas sólidas e relacionados como linhas tracejadas, mais o progresso por nó.

### Etapa 8: Polimento
- Aprender: testes de widget, serialização JSON, empacotamento.
- Já dá para construir: exportar e importar o roadmap em JSON (backup), visão de progresso por conta, empacotamento para Mac, Windows e Linux.

## Marcos de uso real
- Fim da etapa 4: já dá para cadastrar seus projetos e fontes de verdade.
- Fim da etapa 5: o app passa a ser usado no dia a dia de estudo.
- Fim da etapa 7: o roadmap com requisitos fica completo.

## Onde aprender
- Caminho oficial: https://docs.flutter.dev/learn/pathway (tutorial de Dart e três apps pequenos de Flutter)
- Dart language tour e library tour: https://docs.flutter.dev/resources/bootstrap-into-dart
- Codelabs oficiais: https://docs.flutter.dev/codelabs
- Riverpod e arquitetura: curso Flutter Foundations, de Andrea Bizzotto (https://codewithandrea.com/courses/flutter-foundations/), pago e opcional. Para as etapas 4 a 7, a documentação oficial do drift, do desktop em Flutter, do CustomPainter e do InteractiveViewer.
