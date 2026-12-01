import 'aresta.dart';
import 'item.dart';

/// Diz se os requisitos, somados à hierarquia, formam um ciclo.
///
/// Cada item vira dois eventos, início e fim, e cada regra vira uma ordem:
/// o início vem antes do fim, o pai abre antes do filho, o filho fecha antes do
/// pai, e o fim do requisito vem antes do início de quem depende dele. Assim
/// também aparecem esperas circulares que passam por pais e filhos, como um
/// módulo que exige a própria fonte. Relacionados são ignorados.
bool temCicloDeRequisitos(Iterable<Item> itens, Iterable<Aresta> arestas) {
  int inicio(int id) => id * 2;
  int fim(int id) => id * 2 + 1;

  final depois = <int, List<int>>{};
  void ordenar(int antes, int seguinte) {
    (depois[antes] ??= []).add(seguinte);
    depois[seguinte] ??= [];
  }

  for (final item in itens) {
    ordenar(inicio(item.id), fim(item.id));
    if (item.paiId case final pai?) {
      ordenar(inicio(pai), inicio(item.id));
      ordenar(fim(item.id), fim(pai));
    }
  }
  for (final aresta in arestas) {
    if (aresta.tipo == TipoAresta.requisito) {
      ordenar(fim(aresta.origem), inicio(aresta.destino));
    }
  }

  // Ordenação topológica de Kahn: o que sobra está em algum ciclo.
  final entradas = {for (final evento in depois.keys) evento: 0};
  for (final seguintes in depois.values) {
    for (final evento in seguintes) {
      entradas[evento] = entradas[evento]! + 1;
    }
  }
  final livres = [
    for (final MapEntry(:key, :value) in entradas.entries)
      if (value == 0) key,
  ];
  var visitados = 0;
  while (livres.isNotEmpty) {
    final evento = livres.removeLast();
    visitados++;
    for (final seguinte in depois[evento]!) {
      final restantes = entradas[seguinte]! - 1;
      entradas[seguinte] = restantes;
      if (restantes == 0) livres.add(seguinte);
    }
  }
  return visitados != depois.length;
}
