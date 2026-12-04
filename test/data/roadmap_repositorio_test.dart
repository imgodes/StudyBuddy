import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/data/roadmap_repositorio.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  // O teste de reabertura usa dois bancos, um depois do outro.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Banco banco;
  late RoadmapRepositorio repo;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    repo = RoadmapRepositorio(banco);
  });
  tearDown(() => banco.close());

  Future<int> objetivo() async =>
      (await repo.criarItem(nivel: Nivel.objetivo, titulo: 'Lowlevel')).id;

  Future<int> fonte(int pai, [String titulo = 'Curso de C']) async =>
      (await repo.criarItem(
        nivel: Nivel.fonte,
        paiId: pai,
        tipoFonte: TipoFonte.curso,
        titulo: titulo,
      )).id;

  final agora = DateTime(2026, 11, 30, 10);

  group('itens', () {
    test('banco novo começa vazio', () async {
      expect((await repo.carregar()).itens, isEmpty);
    });

    test('cria a hierarquia na ordem em que foi adicionada', () async {
      final o = await objetivo();
      final a = await fonte(o, 'A');
      final b = await fonte(o, 'B');
      await repo.criarItem(nivel: Nivel.modulo, paiId: a, titulo: ' M1 ');
      final r = await repo.carregar();
      expect(r.filhos(o).map((i) => i.id), [a, b]);
      expect(r.filhos(a).single.titulo, 'M1');
      expect(r.item(a).tipoFonte, TipoFonte.curso);
    });

    test('recusa pai inexistente ou de outro nível sem gravar', () async {
      final o = await objetivo();
      for (final pai in [o, 999]) {
        await expectLater(
          repo.criarItem(nivel: Nivel.modulo, paiId: pai, titulo: 'x'),
          throwsArgumentError,
        );
      }
      expect((await repo.carregar()).itens, hasLength(1));
    });

    test('todos os campos sobrevivem à gravação', () async {
      final id = await fonte(await objetivo());
      final semana = SemanaIso(2026, 53);
      await repo.atualizarItem(
        id,
        (i) => Item(
          id: i.id,
          paiId: i.paiId,
          nivel: i.nivel,
          tipoFonte: TipoFonte.livro,
          titulo: 'Novo título',
          status: Status.concluido,
          progressoManual: 0.4,
          semanaPlanejada: semana,
          dias: const [DiaSemana.quarta, DiaSemana.sabado],
          nota: 'uma nota',
          links: const ['https://example.com/?a="b"', 'outro'],
          ultimaAtividade: agora,
          concluidoEm: agora,
          ordem: 7,
        ),
      );
      final lido = (await repo.carregar()).item(id);
      expect(lido.tipoFonte, TipoFonte.livro);
      expect(lido.titulo, 'Novo título');
      expect(lido.status, Status.concluido);
      expect(lido.progressoManual, 0.4);
      expect(lido.semanaPlanejada, semana);
      expect(lido.dias, [DiaSemana.quarta, DiaSemana.sabado]);
      expect(lido.nota, 'uma nota');
      expect(lido.links, ['https://example.com/?a="b"', 'outro']);
      expect(lido.ultimaAtividade, agora);
      expect(lido.concluidoEm, agora);
      expect(lido.ordem, 7);
    });

    test('limpar plano e reabrir gravam nulo', () async {
      final id = await fonte(await objetivo());
      await repo.atualizarItem(
        id,
        (i) => i
            .planejadoPara(SemanaIso(2026, 49), dias: const [DiaSemana.segunda])
            .comStatus(Status.concluido, agora),
      );
      await repo.atualizarItem(
        id,
        (i) => i.semPlano().comStatus(Status.emAndamento, agora),
      );
      final lido = (await repo.carregar()).item(id);
      expect(lido.semanaPlanejada, isNull);
      expect(lido.dias, isEmpty);
      expect(lido.concluidoEm, isNull);
    });

    test('atualizar recusa item inexistente e troca de nível', () async {
      final o = await objetivo();
      await expectLater(repo.atualizarItem(99, (i) => i), throwsArgumentError);
      await expectLater(
        repo.atualizarItem(
          o,
          (i) => Item(
            id: i.id,
            paiId: o,
            nivel: Nivel.fonte,
            tipoFonte: TipoFonte.curso,
            titulo: 'x',
          ),
        ),
        throwsArgumentError,
      );
    });

    test('excluir leva descendentes e ligações', () async {
      final o = await objetivo();
      final a = await fonte(o, 'A');
      final b = await fonte(o, 'B');
      await repo.criarItem(nivel: Nivel.modulo, paiId: a, titulo: 'M');
      await repo.criarAresta(Aresta.requisito(a, b));
      await repo.excluirItem(a);
      final r = await repo.carregar();
      expect(r.itens.map((i) => i.id), unorderedEquals([o, b]));
      expect(r.arestas, isEmpty);
    });
  });

  group('arestas', () {
    late int a, b, c;
    setUp(() async {
      final o = await objetivo();
      a = await fonte(o, 'A');
      b = await fonte(o, 'B');
      c = await fonte(o, 'C');
    });

    test('grava e recupera os dois tipos', () async {
      expect(await repo.criarAresta(Aresta.requisito(a, b)), isNull);
      expect(await repo.criarAresta(Aresta.relacionado(b, c)), isNull);
      final r = await repo.carregar();
      expect(r.arestas, {Aresta.requisito(a, b), Aresta.relacionado(b, c)});
      expect(r.estado(b), Estado.bloqueado);
    });

    test('recusa ciclo e duplicata sem gravar', () async {
      await repo.criarAresta(Aresta.requisito(a, b));
      await repo.criarAresta(Aresta.relacionado(b, c));
      expect(
        await repo.criarAresta(Aresta.requisito(b, a)),
        isA<CicloDeRequisitos>(),
      );
      expect(
        await repo.criarAresta(Aresta.relacionado(c, b)),
        isA<ArestaDuplicada>(),
      );
      expect((await repo.carregar()).arestas, hasLength(2));
    });

    test('pedidos simultâneos não criam ciclo', () async {
      final erros = await Future.wait([
        repo.criarAresta(Aresta.requisito(a, b)),
        repo.criarAresta(Aresta.requisito(b, a)),
      ]);
      expect(erros.nonNulls.single, isA<CicloDeRequisitos>());
    });

    test('remove só a ligação pedida', () async {
      await repo.criarAresta(Aresta.requisito(a, b));
      await repo.criarAresta(Aresta.relacionado(a, b));
      await repo.removerAresta(Aresta.relacionado(b, a));
      expect((await repo.carregar()).arestas, {Aresta.requisito(a, b)});
      await repo.removerAresta(Aresta.requisito(b, a));
      expect((await repo.carregar()).arestas, hasLength(1));
      await repo.removerAresta(Aresta.requisito(a, b));
      expect((await repo.carregar()).arestas, isEmpty);
    });

    test('o banco recusa ligação com item inexistente', () async {
      await expectLater(
        banco
            .into(banco.arestas)
            .insert(
              ArestasCompanion.insert(
                origem: a,
                destino: 999,
                tipo: TipoAresta.relacionado,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  test('observar emite o atual e cada mudança, em itens e arestas', () async {
    final o = await objetivo();
    final a = await fonte(o, 'A');
    final b = await fonte(o, 'B');
    final fila = StreamIterator(repo.observar());
    addTearDown(fila.cancel);

    Future<Roadmap> proximo() async {
      expect(await fila.moveNext().timeout(const Duration(seconds: 5)), isTrue);
      return fila.current;
    }

    expect((await proximo()).itens, hasLength(3));
    await repo.criarAresta(Aresta.requisito(a, b));
    expect((await proximo()).estado(b), Estado.bloqueado);
    await repo.atualizarItem(a, (i) => i.comStatus(Status.concluido, agora));
    expect((await proximo()).estado(b), Estado.disponivel);
  });

  test('os dados continuam no arquivo depois de fechar e reabrir', () async {
    final pasta = await Directory.systemTemp.createTemp('studybuddy_teste');
    addTearDown(() => pasta.delete(recursive: true));
    final arquivo = File('${pasta.path}/teste.sqlite');

    final primeiro = Banco(NativeDatabase(arquivo));
    await RoadmapRepositorio(primeiro)
        .criarItem(nivel: Nivel.objetivo, titulo: 'Forense');
    await primeiro.close();

    final segundo = Banco(NativeDatabase(arquivo));
    final r = await RoadmapRepositorio(segundo).carregar();
    await segundo.close();
    expect(r.objetivos.single.titulo, 'Forense');
  });
}
