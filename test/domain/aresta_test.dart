import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  final itens = [
    objetivo(1),
    fonte(2, 1),
    modulo(3, 2),
    modulo(4, 2),
    fonte(5, 1),
    modulo(6, 5),
    fonte(7, 1),
  ];
  Roadmap com(List<Aresta> arestas) => Roadmap(itens: itens, arestas: arestas);

  test('aceita requisito e relacionado válidos', () {
    expect(com([]).validarNovaAresta(const Aresta.requisito(2, 5)), isNull);
    expect(com([]).validarNovaAresta(const Aresta.relacionado(2, 5)), isNull);
  });

  test('recusa item inexistente, laço e duplicata', () {
    final r = com(const [Aresta.requisito(2, 5), Aresta.relacionado(2, 7)]);
    expect(
      r.validarNovaAresta(const Aresta.requisito(2, 99)),
      isA<ItemInexistente>(),
    );
    for (final tipo in TipoAresta.values) {
      expect(r.validarNovaAresta(Aresta(2, 2, tipo)), isA<ArestaParaSiMesmo>());
    }
    expect(
      r.validarNovaAresta(const Aresta.requisito(2, 5)),
      isA<ArestaDuplicada>(),
    );
    // Relacionado não tem ordem.
    expect(
      r.validarNovaAresta(const Aresta.relacionado(7, 2)),
      isA<ArestaDuplicada>(),
    );
  });

  group('ciclos', () {
    void recusa(List<Aresta> atuais, Aresta nova) =>
        expect(com(atuais).validarNovaAresta(nova), isA<CicloDeRequisitos>());

    test('direto e indireto', () {
      recusa(const [Aresta.requisito(2, 5)], const Aresta.requisito(5, 2));
      recusa(const [
        Aresta.requisito(2, 5),
        Aresta.requisito(5, 7),
      ], const Aresta.requisito(7, 2));
    });

    test('losango não é ciclo', () {
      final r = com(const [
        Aresta.requisito(3, 5),
        Aresta.requisito(4, 5),
        Aresta.requisito(3, 7),
      ]);
      expect(r.validarNovaAresta(const Aresta.requisito(5, 7)), isNull);
    });

    test('relacionado não entra na conta, em nenhum sentido', () {
      final r = com(const [Aresta.requisito(2, 5), Aresta.relacionado(5, 7)]);
      expect(r.validarNovaAresta(const Aresta.relacionado(5, 2)), isNull);
      expect(r.validarNovaAresta(const Aresta.requisito(7, 2)), isNull);
    });

    test('entre um item e o próprio pai, nos dois sentidos', () {
      recusa(const [], const Aresta.requisito(2, 3));
      recusa(const [], const Aresta.requisito(3, 2));
      recusa(const [], const Aresta.requisito(3, 1));
    });

    test('entre irmãos é permitido', () {
      expect(com([]).validarNovaAresta(const Aresta.requisito(3, 4)), isNull);
    });

    test('que passa pela hierarquia', () {
      // A fonte 5 espera a fonte 2, cujo módulo 3 esperaria o módulo 6, de 5.
      recusa(const [Aresta.requisito(2, 5)], const Aresta.requisito(6, 3));
    });

    test('módulos cruzados sem espera circular são aceitos', () {
      final r = com(const [Aresta.requisito(3, 6)]);
      expect(r.validarNovaAresta(const Aresta.requisito(6, 4)), isNull);
    });

    test('um roadmap com ciclo não chega a ser montado', () {
      expect(
        () => com(const [Aresta.requisito(2, 5), Aresta.requisito(5, 2)]),
        throwsArgumentError,
      );
    });
  });
}
