import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/data/roadmap_repositorio.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const arquivo =
      '# A\n'
      '- Curso\n'
      '    - Aula 1\n'
      '    - Aula 2\n'
      '- Livro [livro]\n'
      '    - Capítulo 1\n';
  const sequencia =
      '## Bloco 1\n> nota\n1. Curso > Aula 1\n2. Livro > Capítulo 1\n'
      '## Bloco 2\n1. Curso > Aula 2 (opcional)\n';

  late Banco banco;
  late RoadmapRepositorio repo;

  Future<void> importar(String texto) async => repo.importar(
    PlanoDeImportacao(await repo.carregar(), lerMarkdown(texto)),
    DateTime(2026, 11, 30),
  );

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repo = RoadmapRepositorio(banco);
  });
  tearDown(() => banco.close());

  /// "Bloco 1: Aula 1, Capítulo 1"
  Future<List<String>> etapas() async {
    final r = await repo.carregar();
    return [
      for (final e in r.etapasDe(r.objetivos.single.id))
        '${e.titulo}: ${e.passos.map((p) => '${r.item(p.itemId).titulo}'
            '${p.opcional ? '?' : ''}').join(', ')}',
    ];
  }

  test('importa, reordena, troca passos e exclui', () async {
    await importar('$arquivo$sequencia');
    expect(await etapas(), ['Bloco 1: Aula 1, Capítulo 1', 'Bloco 2: Aula 2?']);

    var r = await repo.carregar();
    final [um, dois] = r.etapasDe(r.objetivos.single.id);
    expect(um.nota, 'nota');
    await repo.ordenarEtapas([dois.id, um.id]);
    await repo.definirPassos(um.id, um.passos.reversed.toList());
    await repo.editarEtapa(um.id, titulo: 'Bloco A');
    expect(await etapas(), ['Bloco 2: Aula 2?', 'Bloco A: Capítulo 1, Aula 1']);

    // Importar de novo põe o passo que falta numa etapa que já existe.
    await importar('# A\n## Bloco A\n1. Curso > Aula 2\n');
    expect((await etapas()).last, 'Bloco A: Capítulo 1, Aula 1, Aula 2');

    await repo.excluirEtapa(dois.id);
    r = await repo.carregar();
    expect(await etapas(), hasLength(1));
    expect(r.itens, hasLength(6), reason: 'os itens ficam nas fontes');
  });

  test('excluir uma fonte tira os passos dela', () async {
    await importar('$arquivo$sequencia');
    final r = await repo.carregar();
    await repo.excluirItem(r.itens.firstWhere((i) => i.titulo == 'Livro').id);
    expect(await etapas(), ['Bloco 1: Aula 1', 'Bloco 2: Aula 2?']);
  });

  test('recusa passo de outro objetivo sem gravar', () async {
    await importar('$arquivo$sequencia');
    final antes = await etapas();
    final r = await repo.carregar();
    final etapa = r.etapasDe(r.objetivos.single.id).first;
    await expectLater(
      repo.definirPassos(etapa.id, [Passo(r.objetivos.single.id)]),
      throwsArgumentError,
    );
    expect(await etapas(), antes);
  });

  test('banco da versão 1 ganha a sequência e mantém os dados', () async {
    final pasta = Directory.systemTemp.createTempSync('studybuddy');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final local = File('${pasta.path}/antigo.sqlite');

    final antigo = Banco(NativeDatabase(local));
    repo = RoadmapRepositorio(antigo);
    await importar(arquivo);
    // A versão 1 tinha as mesmas tabelas de itens e ligações, e só elas.
    await antigo.customStatement('DROP TABLE passos');
    await antigo.customStatement('DROP TABLE etapas');
    await antigo.customStatement('PRAGMA user_version = 1');
    await antigo.close();

    var criou = false;
    final novo = Banco(
      NativeDatabase(local),
      aoCriar: (_) async => criou = true,
    );
    addTearDown(novo.close);
    repo = RoadmapRepositorio(novo);
    expect((await repo.carregar()).itens, hasLength(6));
    expect(criou, isFalse);
    await importar('# A\n$sequencia');
    expect(await etapas(), hasLength(2));
  });
}
