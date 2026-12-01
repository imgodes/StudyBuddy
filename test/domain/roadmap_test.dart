import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  group('hierarquia', () {
    test('recusa pai inexistente, de outro nível e id repetido', () {
      expect(() => Roadmap(itens: [fonte(2, 1)]), throwsArgumentError);
      expect(
        () => Roadmap(itens: [objetivo(1), modulo(2, 1)]),
        throwsArgumentError,
      );
      expect(
        () => Roadmap(itens: [objetivo(1), objetivo(1)]),
        throwsArgumentError,
      );
    });

    test('filhos seguem a ordem e ancestrais vão do topo ao pai', () {
      final r = Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1, ordem: 2),
          fonte(3, 1, ordem: 1),
          modulo(4, 3),
        ],
      );
      expect(r.filhos(1).map((i) => i.id), [3, 2]);
      expect(r.ancestrais(4).map((i) => i.id), [1, 3]);
    });
  });

  group('progresso', () {
    test('sem filhos é manual, e concluído vale tudo', () {
      final r = Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1, progresso: 0.4, status: Status.emAndamento),
          fonte(3, 1, progresso: 0.4, status: Status.concluido),
        ],
      );
      expect(r.progresso(2), 0.4);
      expect(r.progresso(3), 1);
    });

    test('com filhos ignora o manual e agrega até o topo', () {
      final r = Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1, progresso: 0.9),
          modulo(3, 2, status: Status.concluido),
          modulo(4, 2),
          microtask(5, 4, status: Status.concluido),
          microtask(6, 4),
          fonte(7, 1),
          objetivo(8),
        ],
      );
      expect(r.progresso(4), 0.5);
      expect(r.progresso(2), 0.75);
      expect(r.progresso(1), 0.375);
      expect(r.progressoGeral, 0.1875);
      expect(r.contagem(2), (concluidos: 1, total: 2));
    });

    test('roadmap vazio tem progresso zero', () {
      expect(Roadmap().progressoGeral, 0);
    });
  });

  group('status do pai', () {
    Status comFilhos(Status pai, List<Status> filhos) {
      final r = Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1, status: pai),
          for (final (i, s) in filhos.indexed) modulo(10 + i, 2, status: s),
        ],
      );
      return r.status(2);
    }

    const nao = Status.naoIniciado;
    const and = Status.emAndamento;
    const ok = Status.concluido;
    const pausa = Status.emPausa;

    test('vem dos filhos', () {
      expect(comFilhos(nao, [nao, nao]), nao);
      expect(comFilhos(nao, [ok, nao]), and);
      expect(comFilhos(nao, [pausa, nao]), and);
      expect(comFilhos(nao, [ok, ok]), ok);
    });

    test('pausa do pai vale até todos os filhos concluírem', () {
      expect(comFilhos(pausa, [ok, nao]), pausa);
      expect(comFilhos(pausa, [ok, ok]), ok);
    });

    test('ganhar um filho novo reabre o que estava concluído', () {
      expect(comFilhos(ok, [ok, nao]), and);
    });

    test('datas vêm dos descendentes', () {
      final d1 = DateTime(2026, 11, 2);
      final d2 = DateTime(2026, 11, 9);
      final r = Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1, atividade: DateTime(2026, 10)),
          modulo(3, 2, status: ok, atividade: d2, concluidoEm: d2),
          modulo(4, 2, status: ok, atividade: d1, concluidoEm: d1),
          fonte(5, 1),
        ],
      );
      expect(r.ultimaAtividade(2), d2);
      expect(r.concluidoEm(2), d2);
      expect(r.concluidoEm(1), isNull);
      expect(r.ultimaAtividade(5), isNull);
    });
  });

  group('estado derivado', () {
    Roadmap com(Status requisito, {Status destino = Status.naoIniciado}) =>
        Roadmap(
          itens: [
            objetivo(1),
            fonte(2, 1, status: requisito),
            fonte(3, 1, status: destino),
            modulo(4, 3, status: destino),
          ],
          arestas: const [Aresta.requisito(2, 3)],
        );

    test('bloqueado enquanto algum requisito não foi concluído', () {
      for (final s in Status.values.where((s) => s != Status.concluido)) {
        expect(com(s).estado(3), Estado.bloqueado, reason: s.name);
      }
      expect(com(Status.emAndamento).requisitosPendentes(3).single.id, 2);
    });

    test('disponível quando todos os requisitos foram concluídos', () {
      expect(com(Status.concluido).estado(3), Estado.disponivel);
      expect(com(Status.naoIniciado).estado(2), Estado.disponivel);
    });

    test('com vários requisitos, basta um pendente para bloquear', () {
      final r = Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1, status: Status.concluido),
          fonte(3, 1),
          fonte(4, 1),
        ],
        arestas: const [Aresta.requisito(2, 4), Aresta.requisito(3, 4)],
      );
      expect(r.estado(4), Estado.bloqueado);
      expect(r.requisitosPendentes(4).map((i) => i.id), [3]);
    });

    test('o módulo herda o requisito da fonte', () {
      expect(com(Status.naoIniciado).estado(4), Estado.bloqueado);
      expect(com(Status.concluido).estado(4), Estado.disponivel);
    });

    test('quem já começou não volta a bloqueado', () {
      final r = com(Status.naoIniciado, destino: Status.emAndamento);
      expect(r.estado(3), Estado.emAndamento);
    });

    test('relacionado nunca bloqueia', () {
      final r = Roadmap(
        itens: [objetivo(1), fonte(2, 1), fonte(3, 1)],
        arestas: const [Aresta.relacionado(2, 3)],
      );
      expect(r.estado(2), Estado.disponivel);
      expect(r.estado(3), Estado.disponivel);
      expect(r.relacionados(2).single.id, 3);
      expect(r.relacionados(3).single.id, 2);
    });
  });

  test('descendentes e ligações que somem com a exclusão', () {
    final r = Roadmap(
      itens: [
        objetivo(1),
        fonte(2, 1),
        modulo(3, 2),
        microtask(4, 3),
        fonte(5, 1),
        fonte(6, 1),
      ],
      arestas: const [
        Aresta.requisito(2, 5),
        Aresta.relacionado(3, 6),
        Aresta.requisito(5, 6),
      ],
    );
    expect(r.descendentes(2).map((i) => i.id), [3, 4]);
    expect(r.ligacoesDe(2), hasLength(2));
    expect(r.ligacoesDe(1), hasLength(3));
    expect((r.contem(4), r.contem(99)), (true, false));
  });
}
