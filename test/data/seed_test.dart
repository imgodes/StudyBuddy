import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/data/roadmap_repositorio.dart';
import 'package:studybuddy/data/seed.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<Roadmap> semeado(DateTime agora) async {
    final banco = Banco(
      NativeDatabase.memory(),
      aoCriar: (b) => semear(b, agora),
    );
    addTearDown(banco.close);
    return RoadmapRepositorio(banco).carregar();
  }

  Item achar(Roadmap r, String titulo) =>
      r.itens.singleWhere((i) => i.titulo == titulo);

  test('traz os três campos com os estados do protótipo', () async {
    final r = await semeado(DateTime(2026, 11, 30, 10));
    expect(r.objetivos.map((o) => o.titulo), [
      'Lowlevel',
      'Forense',
      'Pentest',
    ]);
    Estado estado(String titulo) => r.estado(achar(r, titulo).id);
    expect(estado('C: fundamentos'), Estado.concluido);
    expect(estado('Ponteiros em C'), Estado.emAndamento);
    expect(estado('Assembly x86'), Estado.bloqueado);
    expect(estado('Engenharia reversa'), Estado.bloqueado);
    expect(estado('Memória'), Estado.emPausa);
    expect(estado('Análise de memória'), Estado.bloqueado);
    expect(estado('Redes (base)'), Estado.concluido);
    expect(estado('Active Directory'), Estado.emAndamento);
    expect(estado('Pós-exploração'), Estado.bloqueado);

    ({int concluidos, int total}) contagem(String t) =>
        r.contagem(achar(r, t).id);
    expect(contagem('Ponteiros em C'), (concluidos: 4, total: 9));
    expect(contagem('Módulo 5: ponteiros'), (concluidos: 1, total: 4));
    expect(contagem('Memória'), (concluidos: 3, total: 8));
    expect(contagem('Active Directory'), (concluidos: 2, total: 5));
  });

  // Qualquer dia da semana, inclusive na virada do ano.
  for (final agora in [
    DateTime(2026, 11, 30),
    DateTime(2026, 12, 6, 23, 59),
    DateTime(2027, 1, 1, 8),
  ]) {
    test('a semana de exemplo é a mesma em $agora', () async {
      final r = await semeado(agora);
      final p = Planejamento(r, atual: SemanaIso.de(agora));
      expect(
        [
          for (final i in p.itensDa(p.atual))
            (i.item.titulo, i.item.dias.single.rotulo, i.veioDaSemanaPassada),
        ],
        [
          ('Módulo 5: ponteiros', 'Seg', false),
          ('Lab AD: enumeração', 'Qua', false),
          ('Computer Systems', 'Qui', true),
          ('Smashing the Stack for Fun and Profit', 'Sáb', false),
        ],
      );
      expect(p.capacidade(p.atual), (itens: 4, sugerida: 5));
      expect(p.retomar.single.titulo, 'Memória');
      expect(p.semanasParado(p.retomar.single.id), 6);
      expect(
        p.sugestoes.map((s) => s.item.titulo),
        containsAll([
          'Redes: sub-redes avançadas',
          'Módulo 6: structs e memória',
        ]),
      );
    });
  }

  test('só semeia na criação: o que foi apagado não volta', () async {
    final pasta = await Directory.systemTemp.createTemp('studybuddy_seed');
    addTearDown(() => pasta.delete(recursive: true));
    Banco abrir() => Banco(
      NativeDatabase(File('${pasta.path}/t.sqlite')),
      aoCriar: (b) => semear(b, DateTime(2026, 11, 30)),
    );

    final primeiro = abrir();
    final repo = RoadmapRepositorio(primeiro);
    for (final o in (await repo.carregar()).objetivos) {
      await repo.excluirItem(o.id);
    }
    await primeiro.close();

    final segundo = abrir();
    final r = await RoadmapRepositorio(segundo).carregar();
    await segundo.close();
    expect(r.itens, isEmpty);
  });
}
