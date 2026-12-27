import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  final semana = SemanaIso(2026, 49);

  // Curso 2 (módulos 21 a 23) e livro 3 (módulos 31 e 32).
  Roadmap montar(
    List<Etapa> etapas, {
    Set<int> concluidos = const {},
    Status livro = Status.naoIniciado,
    Map<int, SemanaIso> planos = const {},
    List<Aresta> arestas = const [],
  }) {
    Item m(int id, int pai) {
      final item = modulo(
        id,
        pai,
        status: concluidos.contains(id) ? Status.concluido : Status.naoIniciado,
      );
      final plano = planos[id];
      return plano == null ? item : item.planejadoPara(plano);
    }

    return Roadmap(
      itens: [
        objetivo(1),
        fonte(2, 1),
        fonte(3, 1, status: livro),
        for (final id in [21, 22, 23]) m(id, 2),
        for (final id in [31, 32]) m(id, 3),
        objetivo(9),
        fonte(8, 9),
      ],
      arestas: arestas,
      etapas: etapas,
    );
  }

  Etapa etapa(int id, List<Passo> passos, {int ordem = 0}) => Etapa(
    id: id,
    objetivoId: 1,
    titulo: 'Bloco $id',
    ordem: ordem,
    passos: passos,
  );

  final cruzada = [
    etapa(2, const [Passo(22), Passo(31)], ordem: 1),
    etapa(1, const [Passo(21), Passo(32), Passo(23, opcional: true)]),
  ];

  List<int> sugeridos(Roadmap r) =>
      Planejamento(r, atual: semana).sugestoes.map((s) => s.item.id).toList();

  test('as etapas saem na ordem de estudo', () {
    expect(montar(cruzada).etapasDe(1).map((e) => e.id), [1, 2]);
    expect(montar(cruzada).etapasDe(9), isEmpty);
  });

  test('recusa título vazio, item repetido e item de outro objetivo', () {
    expect(() => Etapa(id: 1, objetivoId: 1, titulo: ' '), throwsArgumentError);
    expect(
      () => etapa(1, const [Passo(21), Passo(21, opcional: true)]),
      throwsArgumentError,
    );
    for (final alvo in [8, 1, 999]) {
      expect(
        () => montar([
          etapa(1, [Passo(alvo)]),
        ]),
        throwsArgumentError,
        reason: '$alvo',
      );
    }
    expect(
      () => montar([Etapa(id: 1, objetivoId: 2, titulo: 'x')]),
      throwsArgumentError,
    );
  });

  test('conta só os obrigatórios, com o status que vem da fonte', () {
    final r = montar(cruzada, concluidos: {21, 23});
    expect(r.contagemDaEtapa(r.etapasDe(1).first), (concluidos: 1, total: 2));
  });

  test('pendentes seguem a sequência, sem repetir', () {
    final r = montar(
      [
        ...cruzada,
        etapa(3, const [Passo(21), Passo(32)], ordem: 2),
      ],
      concluidos: {21},
    );
    expect(r.passosPendentes(1).map((i) => i.id), [32, 22, 31]);
  });

  test('sabe quando um item contém o outro', () {
    final r = montar(const []);
    expect(r.umContemOOutro(2, 21), isTrue);
    expect(r.umContemOOutro(21, 2), isTrue);
    expect(r.umContemOOutro(21, 22), isFalse);
    expect(r.umContemOOutro(3, 21), isFalse);
  });

  group('sugestões da semana', () {
    test('são os próximos passos, cruzando as fontes', () {
      // O objetivo 9 não tem sequência: segue sugerindo pela fonte.
      expect(sugeridos(montar(cruzada)), [21, 32, 22, 8]);
      expect(sugeridos(montar(cruzada, concluidos: {21})), [32, 22, 31, 8]);
    });

    test('pulam o que já está na semana ou numa futura', () {
      final r = montar(cruzada, planos: {21: semana, 32: semana.proxima});
      expect(sugeridos(r), [22, 31, 8]);
    });

    test('pulam fonte em pausa e passo bloqueado', () {
      expect(sugeridos(montar(cruzada, livro: Status.emPausa)), [21, 22, 8]);
      expect(
        sugeridos(montar(cruzada, arestas: const [Aresta.requisito(2, 3)])),
        [21, 22, 8],
      );
    });

    test('dizem de que etapa vieram', () {
      final s = Planejamento(montar(cruzada), atual: semana).sugestoes;
      expect(s.map((s) => s.etapa?.titulo), [
        'Bloco 1',
        'Bloco 1',
        'Bloco 2',
        null,
      ]);
    });

    test('com todos os passos presos, vêm das fontes em vez de sumir', () {
      final r = montar(
        [
          etapa(1, const [Passo(31)]),
        ],
        arestas: const [Aresta.requisito(2, 3)],
      );
      expect(sugeridos(r), [2, 8]);
    });

    test('com a sequência concluída, voltam a vir das fontes', () {
      final r = montar(
        [
          etapa(1, const [Passo(21)]),
        ],
        concluidos: {21},
      );
      expect(sugeridos(r), [22, 3, 8]);
    });
  });
}
