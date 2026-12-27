import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/data/roadmap_repositorio.dart';
import 'package:studybuddy/domain/domain.dart';

import 'apoio_ui.dart';

const _plano =
    '# C do zero\n'
    '- Curso de C [curso]\n'
    '    - Aula 1\n'
    '    - Aula 2\n'
    '- Livro K&R [livro]\n'
    '    - Capítulo 1\n'
    '    - Capítulo 2\n';

void main() {
  void telas(
    String nome,
    String plano,
    Future<void> Function(AppDeTeste app) corpo, {
    Size tamanho = const Size(1280, 900),
  }) => testWidgets(nome, (t) async {
    final app = await AppDeTeste.abrir(t, tamanho: tamanho);
    final repo = RoadmapRepositorio(app.banco);
    await t.runAsync(
      () async => repo.importar(
        PlanoDeImportacao(await repo.carregar(), lerMarkdown(plano)),
        hoje,
      ),
    );
    await app.assentar();
    await app.clicarEm('Objetivos');
    await app.clicarEm('C do zero');
    await corpo(app);
    expect(t.takeException(), isNull);
    await app.fechar();
  });

  Future<List<String>> passos(AppDeTeste app) async {
    final r = await app.roadmap();
    final id = r.objetivos.singleWhere((o) => o.titulo == 'C do zero').id;
    return [
      for (final p in r.etapasDe(id).expand((e) => e.passos))
        '${r.item(p.itemId).titulo}${p.opcional ? '?' : ''}',
    ];
  }

  telas('monta uma etapa com itens de duas fontes', _plano, (app) async {
    await app.clicarEm('Sequência');
    await app.clicarEm('Nova etapa');
    await app.t.enterText(find.bySemanticsLabel('Título'), 'Bloco 1');
    await app.t.pump();
    await app.clicarEm('Criar');
    expect(find.text('Sem passos ainda'), findsOneWidget);

    await app.clicarEm('Adicionar passos');
    await app.clicarEm('Capítulo 1');
    await app.t.enterText(
      find.bySemanticsLabel('Buscar por título ou fonte'),
      'curso de c',
    );
    await app.assentar();
    expect(find.text('Capítulo 2'), findsNothing);
    await app.clicarEm('Aula 1');
    await app.clicarEm('Adicionar 2 passos');
    expect(await passos(app), ['Capítulo 1', 'Aula 1']);
    expect(find.text('0 de 2 passos'), findsOneWidget);

    // Concluir na sequência conclui na fonte.
    await app.clicarEm('Capítulo 1');
    expect((await app.item('Capítulo 1')).status, Status.concluido);
    expect(find.text('1 de 2 passos'), findsOneWidget);
  });

  const comSequencia =
      '$_plano'
      '## Bloco 1\n1. Livro K&R > Capítulo 1\n2. Curso de C > Aula 1\n'
      '## Bloco 2\n1. Curso de C > Aula 2\n';

  telas('abre na sequência, reordena, torna opcional e tira', comSequencia, (
    app,
  ) async {
    expect(find.text('0 de 2 passos'), findsOneWidget);
    await app.clicar(find.byTooltip('Opções do passo Aula 1'));
    await app.clicarEm('Mover para cima');
    expect(await passos(app), ['Aula 1', 'Capítulo 1', 'Aula 2']);

    final alca = find.byIcon(Icons.drag_indicator).first;
    final gesto = await app.t.startGesture(app.t.getCenter(alca));
    await app.t.pump(const Duration(milliseconds: 200));
    for (var i = 0; i < 10; i++) {
      await gesto.moveBy(const Offset(0, 8));
      await app.t.pump(const Duration(milliseconds: 50));
    }
    await gesto.up();
    await app.assentar();
    expect(await passos(app), ['Capítulo 1', 'Aula 1', 'Aula 2']);

    await app.clicar(find.byTooltip('Opções do passo Aula 1'));
    await app.clicarEm('Marcar como opcional');
    expect(find.text('0 de 1 passo · 1 opcional'), findsOneWidget);
    await app.clicar(find.byTooltip('Opções do passo Aula 1'));
    await app.clicarEm('Tirar da etapa');
    expect(await passos(app), ['Capítulo 1', 'Aula 2']);

    await app.clicar(find.byTooltip('Opções da etapa Bloco 2'));
    await app.clicarEm('Excluir etapa');
    await app.clicarEm('Excluir');
    expect(find.text('Bloco 2'), findsNothing);
    expect((await app.item('Aula 2')).titulo, 'Aula 2');
  });

  telas('a Semana diz de onde vieram os passos', comSequencia, (app) async {
    await app.clicarEm('Semana');
    await app.clicarEm('Planejar semana');
    expect(find.text('Próximos passos da sequência'), findsOneWidget);
    expect(find.text('Bloco 1 · Livro K&R'), findsWidgets);
    expect(find.text('Capítulo 2'), findsNothing);
    // O que não é próximo passo continua ao alcance da busca.
    await app.t.enterText(find.byType(TextField), 'capitulo 2');
    await app.assentar();
    expect(find.text('Capítulo 2'), findsOneWidget);
  });

  telas('avisa repetição e barra a fonte com o capítulo dela', comSequencia, (
    app,
  ) async {
    expect(find.text('Próximo'), findsOneWidget);
    expect(find.text('Disponível'), findsNothing);
    await app.clicarEm('Adicionar passos');
    expect(find.textContaining('Já está em Bloco 2'), findsOneWidget);
    await app.clicarEm('Livro inteiro');
    expect(find.text('Adicionar 1 passo'), findsNothing);
    await app.clicarEm('Aula 2');
    await app.clicarEm('Capítulo 2');
    expect(find.text('1. Aula 2'), findsOneWidget);
    expect(find.text('2. Capítulo 2'), findsOneWidget);
    await app.clicarEm('Adicionar 2 passos');
    expect(await passos(app), [
      'Capítulo 1',
      'Aula 1',
      'Aula 2',
      'Capítulo 2',
      'Aula 2',
    ]);
  });

  telas(
    'cabe numa janela estreita',
    comSequencia,
    (app) async => expect(find.text('0 de 2 passos'), findsOneWidget),
    tamanho: const Size(640, 700),
  );
}
