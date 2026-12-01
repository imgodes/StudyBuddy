import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/data/roadmap_repositorio.dart';
import 'package:studybuddy/data/seed.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:studybuddy/ui/roadmap/layout_roadmap.dart';

import '../domain/apoio.dart';

void main() {
  void semCruzamentos(LayoutRoadmap l) {
    final nos = l.nos.values.toList();
    for (final a in nos) {
      for (final b in nos) {
        if (a != b) expect(a.area.overlaps(b.area), isFalse);
      }
    }
    for (final Ligacao(:aresta, :pontos) in l.ligacoes) {
      for (var i = 0; i < pontos.length - 1; i++) {
        final trecho = Rect.fromPoints(pontos[i], pontos[i + 1]).inflate(0.5);
        for (final no in nos) {
          expect(
            trecho.overlaps(no.area.deflate(1)),
            isFalse,
            reason: '$aresta passa por ${no.item.titulo}',
          );
        }
      }
    }
  }

  test('o roadmap de exemplo mostra tudo, sem linha sobre nó', () async {
    final banco = Banco(
      NativeDatabase.memory(),
      aoCriar: (b) => semear(b, DateTime(2026, 11, 30)),
    );
    addTearDown(banco.close);
    final r = await RoadmapRepositorio(banco).carregar();
    final l = LayoutRoadmap(r);
    expect(
      l.nos.keys,
      unorderedEquals(
        r.itens.where((i) => i.nivel == Nivel.fonte).map((i) => i.id),
      ),
    );
    semCruzamentos(l);
    for (final a in l.ligacoes.where(
      (l) => l.aresta.tipo == TipoAresta.requisito,
    )) {
      expect(
        l.nos[a.aresta.origem]!.coluna,
        lessThan(l.nos[a.aresta.destino]!.coluna),
      );
    }
  });

  test('ligações longas contornam os nós', () {
    final l = LayoutRoadmap(
      Roadmap(
        itens: [
          objetivo(1),
          for (var i = 2; i <= 8; i++) fonte(i, 1),
          objetivo(10),
          for (var i = 11; i <= 14; i++) fonte(i, 10),
        ],
        arestas: const [
          Aresta.requisito(2, 3),
          Aresta.requisito(3, 4),
          Aresta.requisito(2, 4),
          Aresta.requisito(2, 5),
          Aresta.requisito(4, 11),
          Aresta.relacionado(2, 14),
          Aresta.relacionado(3, 4),
          Aresta.relacionado(6, 11),
          Aresta.relacionado(2, 4),
        ],
      ),
    );
    semCruzamentos(l);
    expect(l.nos[4]!.coluna, 2);
    expect(l.nos[11]!.coluna, 3);
  });

  test('requisito entre módulos aparece entre as fontes', () {
    final l = LayoutRoadmap(
      Roadmap(
        itens: [
          objetivo(1),
          fonte(2, 1),
          modulo(3, 2),
          modulo(4, 2),
          fonte(5, 1),
          modulo(6, 5),
        ],
        // Vai e volta entre as fontes, sem ciclo real entre os módulos.
        arestas: const [Aresta.requisito(3, 6), Aresta.requisito(6, 4)],
      ),
    );
    expect(l.ligacoes, hasLength(2));
    semCruzamentos(l);
  });

  test('roadmap vazio e campo sem fontes', () {
    expect(LayoutRoadmap(Roadmap()).nos, isEmpty);
    expect(LayoutRoadmap(Roadmap(itens: [objetivo(1)])).trilhas, hasLength(1));
  });
}
