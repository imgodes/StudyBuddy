import 'dart:math';
import 'dart:ui';

import '../../domain/domain.dart';

class No {
  const No(this.item, this.coluna, this.linha, this.area);

  final Item item;
  final int coluna;

  /// Linha contada do topo do roadmap, não da trilha.
  final int linha;
  final Rect area;
}

class Trilha {
  const Trilha(this.objetivo, this.area);

  final Item objetivo;
  final Rect area;
}

class Ligacao {
  const Ligacao(this.aresta, this.pontos);

  final Aresta aresta;
  final List<Offset> pontos;
}

/// Posição de tudo na árvore. Cada objetivo é uma trilha, cada fonte um nó, e
/// a coluna é a profundidade nos requisitos. As linhas passam pelos vãos entre
/// colunas e linhas, sem cruzar nós.
class LayoutRoadmap {
  factory LayoutRoadmap(Roadmap roadmap) => _Montagem(roadmap).montar();

  const LayoutRoadmap._(this.trilhas, this.nos, this.ligacoes, this.tamanho);

  final List<Trilha> trilhas;
  final Map<int, No> nos;
  final List<Ligacao> ligacoes;
  final Size tamanho;

  static const tamanhoDoNo = Size(184, 72);
}

class _Montagem {
  _Montagem(this.roadmap);

  final Roadmap roadmap;

  static const _margem = 20.0;
  static const _topoDaTrilha = 48.0;
  static const _baseDaTrilha = 24.0;
  static const _vaoEntreTrilhas = 16.0;
  static const _vaoEntreColunas = 64.0;
  static const _vaoEntreLinhas = 32.0;
  static const _corredor = 14.0;
  static const _larguraMinima = 968.0;

  late final List<Aresta> _arestas = _entreFontes();

  LayoutRoadmap montar() {
    final profundidades = <int, int>{};
    final posicoes = <int, (int, int)>{};
    final trilhas = <(Item, double, double)>[];
    final tops = <double>[];
    var y = 0.0;
    var colunas = 0;

    for (final objetivo in roadmap.objetivos) {
      final ocupados = <(int, int)>{};
      final fontes = roadmap.filhos(objetivo.id);
      final ligadas = fontes.where((f) => _temLigacao(f.id)).toList();
      final soltas = fontes.where((f) => !_temLigacao(f.id)).toList();
      var linhas = 0;
      void colocar(Item fonte, int coluna, int linha) {
        ocupados.add((coluna, linha));
        posicoes[fonte.id] = (coluna, tops.length + linha);
        linhas = max(linhas, linha + 1);
        colunas = max(colunas, coluna + 1);
      }

      for (final fonte in ligadas) {
        final coluna = _profundidade(fonte.id, profundidades, {});
        var linha = 0;
        while (ocupados.contains((coluna, linha))) {
          linha++;
        }
        colocar(fonte, coluna, linha);
      }
      // As soltas vêm abaixo, para não parecerem parte da cadeia.
      final inicio = linhas;
      for (final (i, fonte) in soltas.indexed) {
        colocar(fonte, i % 4, inicio + i ~/ 4);
      }

      linhas = max(linhas, 1);
      final altura =
          _topoDaTrilha +
          linhas * LayoutRoadmap.tamanhoDoNo.height +
          (linhas - 1) * _vaoEntreLinhas +
          _baseDaTrilha;
      for (var i = 0; i < linhas; i++) {
        tops.add(
          y +
              _topoDaTrilha +
              i * (LayoutRoadmap.tamanhoDoNo.height + _vaoEntreLinhas),
        );
      }
      trilhas.add((objetivo, y, altura));
      y += altura + _vaoEntreTrilhas;
    }

    final largura = max(
      _larguraMinima,
      _xDaColuna(colunas) - _vaoEntreColunas + _margem,
    );
    final nos = {
      for (final MapEntry(key: id, value: (coluna, linha)) in posicoes.entries)
        id: No(
          roadmap.item(id),
          coluna,
          linha,
          Offset(_xDaColuna(coluna), tops[linha]) & LayoutRoadmap.tamanhoDoNo,
        ),
    };
    return LayoutRoadmap._(
      [
        for (final (objetivo, topo, altura) in trilhas)
          Trilha(objetivo, Rect.fromLTWH(0, topo, largura, altura)),
      ],
      nos,
      [
        for (final a in _arestas)
          Ligacao(
            a,
            a.tipo == TipoAresta.requisito
                ? _requisito(nos[a.origem]!, nos[a.destino]!)
                : _relacionado(nos[a.origem]!, nos[a.destino]!, nos.values),
          ),
      ],
      Size(largura, max(0, y - _vaoEntreTrilhas)),
    );
  }

  double _xDaColuna(int coluna) =>
      _margem + coluna * (LayoutRoadmap.tamanhoDoNo.width + _vaoEntreColunas);

  bool _temLigacao(int id) => _arestas.any(
    (a) =>
        a.tipo == TipoAresta.requisito && (a.origem == id || a.destino == id),
  );

  /// Ligações de módulos e microtasks aparecem na fonte a que pertencem.
  List<Aresta> _entreFontes() {
    int? fonte(int id) {
      final item = roadmap.item(id);
      if (item.nivel == Nivel.fonte) return id;
      final acima = roadmap.ancestrais(id);
      return acima.length > 1 ? acima[1].id : null;
    }

    final resultado = <Aresta>{};
    for (final a in roadmap.arestas) {
      final origem = fonte(a.origem);
      final destino = fonte(a.destino);
      if (origem != null && destino != null && origem != destino) {
        resultado.add(Aresta(origem, destino, a.tipo));
      }
    }
    return resultado.toList();
  }

  /// Maior caminho de requisitos até a fonte. Módulos cruzados podem formar
  /// volta entre fontes sem haver ciclo real, e a volta é ignorada aqui.
  int _profundidade(int id, Map<int, int> prontas, Set<int> caminho) {
    if (prontas[id] case final pronta?) return pronta;
    caminho.add(id);
    var resultado = 0;
    for (final a in _arestas) {
      if (a.tipo == TipoAresta.requisito &&
          a.destino == id &&
          !caminho.contains(a.origem)) {
        resultado = max(
          resultado,
          _profundidade(a.origem, prontas, caminho) + 1,
        );
      }
    }
    caminho.remove(id);
    return prontas[id] = resultado;
  }

  List<Offset> _requisito(No de, No para) {
    final inicio = de.area.centerRight;
    final fim = para.area.centerLeft;
    final xInicio = inicio.dx + _vaoEntreColunas / 2;
    if (para.coluna == de.coluna + 1) {
      return inicio.dy == fim.dy
          ? [inicio, fim]
          : [inicio, Offset(xInicio, inicio.dy), Offset(xInicio, fim.dy), fim];
    }
    final corredor = para.area.top - _corredor;
    final xFim = max(8.0, fim.dx - _vaoEntreColunas / 2);
    return [
      inicio,
      Offset(xInicio, inicio.dy),
      Offset(xInicio, corredor),
      Offset(xFim, corredor),
      Offset(xFim, fim.dy),
      fim,
    ];
  }

  List<Offset> _relacionado(No a, No b, Iterable<No> todos) {
    final (cima, baixo) = a.linha <= b.linha ? (a, b) : (b, a);
    final inicio = cima.area.bottomCenter;
    if (cima.linha == baixo.linha) {
      final y = inicio.dy + _corredor;
      final fim = baixo.area.bottomCenter;
      return [inicio, Offset(inicio.dx, y), Offset(fim.dx, y), fim];
    }
    final fim = baixo.area.topCenter;
    final livre = !todos.any(
      (n) =>
          n.coluna == cima.coluna &&
          n.linha > cima.linha &&
          n.linha < baixo.linha,
    );
    if (cima.coluna == baixo.coluna && livre) return [inicio, fim];
    final x = cima.area.right + _vaoEntreColunas / 4;
    final ySaida = inicio.dy + _corredor;
    final yChegada = fim.dy - _corredor;
    return [
      inicio,
      Offset(inicio.dx, ySaida),
      Offset(x, ySaida),
      Offset(x, yChegada),
      Offset(fim.dx, yChegada),
      fim,
    ];
  }
}
