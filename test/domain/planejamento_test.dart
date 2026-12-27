import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  final s0 = SemanaIso(2026, 52);
  final s1 = s0.proxima; // 2026-W53
  final s2 = s1.proxima; // 2027-W01
  final s3 = s2.proxima;

  Planejamento em(SemanaIso atual, List<Item> itens) =>
      Planejamento(Roadmap(itens: [objetivo(1), ...itens]), atual: atual);

  List<(int, bool)> vistos(Planejamento p, SemanaIso semana) => [
    for (final i in p.itensDa(semana)) (i.item.id, i.veioDaSemanaPassada),
  ];

  DateTime meio(SemanaIso s) => s.data(DiaSemana.quarta);

  group('shift right derivado', () {
    test('aparece na semana planejada, sem etiqueta', () {
      expect(vistos(em(s0, [fonte(2, 1, semana: s0)]), s0), [(2, false)]);
    });

    test('sem conclusão, aparece na seguinte com a etiqueta', () {
      final item = fonte(2, 1, semana: s0);
      expect(vistos(em(s1, [item]), s1), [(2, true)]);
      expect(item.semanaPlanejada, s0, reason: 'nada é regravado');
    });

    test('atravessa a virada do ano', () {
      expect(vistos(em(s2, [fonte(2, 1, semana: s1)]), s2), [(2, true)]);
    });

    test('concluído antes não é levado adiante', () {
      final item = fonte(
        2,
        1,
        semana: s0,
        status: Status.concluido,
        concluidoEm: meio(s0),
      );
      expect(vistos(em(s1, [item]), s1), isEmpty);
      expect(vistos(em(s1, [item]), s0), [(2, false)]);
    });

    test('levado e concluído continua visível na semana em que concluiu', () {
      final item = fonte(
        2,
        1,
        semana: s0,
        status: Status.concluido,
        concluidoEm: meio(s1),
      );
      expect(vistos(em(s1, [item]), s1), [(2, true)]);
      expect(vistos(em(s2, [item]), s1), [(2, true)]);
      expect(vistos(em(s2, [item]), s2), isEmpty);
    });

    test('em pausa e sem plano não aparecem', () {
      final itens = [
        fonte(2, 1, semana: s0, status: Status.emPausa),
        fonte(3, 1),
      ];
      expect(vistos(em(s0, itens), s0), isEmpty);
      expect(vistos(em(s1, itens), s1), isEmpty);
    });

    test('a semana futura só tem o que foi planejado para ela', () {
      final p = em(s0, [fonte(2, 1, semana: s0), fonte(3, 1, semana: s1)]);
      expect(vistos(p, s1), [(3, false)]);
    });
  });

  group('volta ao roadmap', () {
    test('após duas semanas completas sem atividade', () {
      final item = fonte(2, 1, semana: s0);
      expect(vistos(em(s1, [item]), s1), hasLength(1));
      expect(vistos(em(s2, [item]), s2), isEmpty);
    });

    test('atividade depois do plano reinicia a contagem', () {
      final item = fonte(
        2,
        1,
        semana: s0,
        status: Status.emAndamento,
        atividade: meio(s1),
      );
      expect(vistos(em(s2, [item]), s2), hasLength(1));
      expect(vistos(em(s3, [item]), s3), hasLength(1));
      expect(vistos(em(s3.proxima, [item]), s3.proxima), isEmpty);
    });

    test('atividade num módulo conta para a fonte', () {
      final p = em(s2, [
        fonte(2, 1, semana: s0),
        modulo(3, 2, status: Status.emAndamento, atividade: meio(s1)),
      ]);
      expect(vistos(p, s2), [(2, true)]);
    });

    test('atividade anterior ao plano não encurta a contagem', () {
      final item = fonte(2, 1, semana: s0, atividade: meio(s0.mais(-5)));
      expect(vistos(em(s1, [item]), s1), hasLength(1));
    });

    test('planejar de novo traz o item de volta', () {
      final item = fonte(2, 1, semana: s0).planejadoPara(s3);
      expect(vistos(em(s3, [item]), s3), [(2, false)]);
    });
  });

  test('ordena pelo primeiro dia, com os sem dia no fim', () {
    final p = em(s0, [
      fonte(2, 1, semana: s0),
      fonte(3, 1, semana: s0, dias: const [DiaSemana.sexta]),
      fonte(4, 1, semana: s0, dias: const [DiaSemana.segunda]),
      fonte(5, 1, semana: s0, dias: const [DiaSemana.terca, DiaSemana.sabado]),
    ]);
    expect(vistos(p, s0).map((v) => v.$1), [4, 5, 3, 2]);
  });

  test('um item em vários dias conta uma vez na capacidade', () {
    final p = em(s0, [
      fonte(
        2,
        1,
        semana: s0,
        dias: const [DiaSemana.segunda, DiaSemana.quarta],
      ),
    ]);
    expect(p.capacidade(s0).itens, 1);
  });

  group('capacidade', () {
    test('conta o planejado e o que veio de antes', () {
      final p = em(s1, [
        fonte(2, 1, semana: s0),
        fonte(3, 1, semana: s1),
        fonte(4, 1, semana: s1),
        fonte(5, 1, semana: s1),
      ]);
      expect(p.capacidade(s1), (itens: 4, sugerida: 5));
    });

    test('é sugestão: passar do teto não esconde nada', () {
      final p = em(s0, [for (var i = 2; i < 9; i++) fonte(i, 1, semana: s0)]);
      expect(p.capacidade(s0), (itens: 7, sugerida: 5));
    });
  });

  group('retomar', () {
    test('lista o pausado mais recente antes e não repete os módulos', () {
      final p = em(s3, [
        fonte(2, 1, status: Status.emPausa, atividade: meio(s0)),
        modulo(3, 2, status: Status.emPausa),
        fonte(4, 1, status: Status.emPausa, atividade: meio(s1)),
        fonte(5, 1),
      ]);
      expect(p.retomar.map((i) => i.id), [4, 2]);
      expect(p.semanasParado(2), 3);
      expect(p.semanasParado(5), isNull);
    });

    test('não lista pausa antiga cujos filhos já foram concluídos', () {
      final p = em(s0, [
        fonte(2, 1, status: Status.emPausa),
        modulo(3, 2, status: Status.concluido),
      ]);
      expect(p.retomar, isEmpty);
    });
  });

  group('disponível agora', () {
    List<int> ids(Planejamento p) => [for (final s in p.sugestoes) s.item.id];

    test(
      'fonte não iniciada, ou o próximo módulo da que está em andamento',
      () {
        final p = em(s0, [
          fonte(2, 1),
          modulo(3, 2),
          fonte(4, 1),
          modulo(5, 4, status: Status.concluido),
          modulo(6, 4),
          modulo(7, 4),
          fonte(8, 1, status: Status.concluido),
          fonte(9, 1, status: Status.emPausa),
        ]);
        expect(ids(p), [2, 6]);
      },
    );

    test('pula o que está nesta semana ou planejado para depois', () {
      final p = em(s1, [
        fonte(2, 1, semana: s1),
        fonte(3, 1, semana: s2),
        fonte(4, 1, semana: s0),
        fonte(5, 1),
      ]);
      expect(ids(p), [5]);
    });

    test('o que voltou ao roadmap fica disponível de novo', () {
      expect(ids(em(s2, [fonte(2, 1, semana: s0)])), [2]);
    });

    test('não sugere o bloqueado nem o que é de objetivo em pausa', () {
      final r = Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1),
          fonte(3, 1),
          objetivo(10, status: Status.emPausa),
          fonte(11, 10),
        ],
        arestas: const [Aresta.requisito(2, 3)],
      );
      expect(ids(Planejamento(r, atual: s0)), [2]);
    });
  });
}
