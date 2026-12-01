# Prompt para iniciar o MVP no Claude Code

Abra o Claude Code nesta pasta e cole o prompt abaixo.

```
Leia o CLAUDE.md, docs/visao-e-arquitetura.md e docs/plano-de-estudos-flutter.md antes de começar. Quero um MVP navegável para ver como o app fica: Flutter desktop (Mac, Windows e Linux), só Dart, sem outras linguagens.

Escopo:
1. Projeto Flutter com desktop habilitado e estrutura lib/domain, lib/data e lib/ui.
2. Domínio em Dart puro, sem imports de Flutter: Item (objetivo, fonte, módulo, microtask), tipos de fonte (curso, livro, artigo, projeto), status (não iniciado, em andamento, concluído, em pausa), Aresta (requisito e relacionado) com validação de ciclo só para requisito, cálculo de progresso (pai calculado pelos filhos, manual sem filhos), estados derivados bloqueado e disponível, e regras de semana (semana ISO, shift right derivado em vez de gravado, capacidade sugerida de 5). Com testes unitários.
3. Persistência com drift e SQLite.
4. Estado com Riverpod.
5. Telas conforme os protótipos (https://claude.ai/artifact/A2j7m5ccazBPwMNNBPonGS): Semana, Roadmap (árvore com CustomPainter, setas de requisito e linhas tracejadas de relacionado) e Objetivo (fontes, módulos e microtasks).
6. Dados de exemplo (seed) com o roadmap do documento: Lowlevel, Forense e Pentest.
7. Visual simples e clean: tema neutro com um verde de acento, sem vermelho, estados escritos em texto.

Fora do escopo desta etapa: captura rápida, Ctrl+K, sincronização, notificações e qualquer gamificação.

Forma de trabalho: faça em etapas, começando pelo domínio e os testes. Rode flutter analyze e flutter test ao fim de cada etapa e me avise antes de seguir. Não adicione dependências além de drift, riverpod e as de teste sem perguntar. No fim, me dê os comandos para rodar (flutter run -d macos, windows ou linux).
```

Nota: o prompt usa "Objetivo" no lugar de "Projeto" para o topo da hierarquia. Se preferir manter "Projeto", troque nos itens 2 e 5.
