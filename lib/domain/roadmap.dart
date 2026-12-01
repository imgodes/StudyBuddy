import 'aresta.dart';
import 'ciclo.dart';
import 'item.dart';

/// Estado mostrado ao usuário, derivado do status e dos requisitos.
enum Estado {
  bloqueado('Bloqueado por requisito'),
  disponivel('Disponível'),
  emAndamento('Em andamento'),
  concluido('Concluído'),
  emPausa('Em pausa');

  const Estado(this.rotulo);
  final String rotulo;
}

/// Retrato imutável dos itens e das ligações, com tudo que deriva deles.
class Roadmap {
  Roadmap({
    Iterable<Item> itens = const [],
    Iterable<Aresta> arestas = const [],
  }) : arestas = Set.unmodifiable(arestas) {
    for (final item in itens) {
      if (_itens.containsKey(item.id)) {
        throw ArgumentError('Id repetido: ${item.id}.');
      }
      _itens[item.id] = item;
    }
    for (final item in _itens.values) {
      final paiId = item.paiId;
      if (paiId == null) continue;
      final pai = _itens[paiId];
      if (pai == null || pai.nivel != item.nivel.nivelDoPai) {
        throw ArgumentError('Pai inválido para "${item.titulo}".');
      }
      (_filhos[paiId] ??= []).add(item);
    }
    for (final irmaos in _filhos.values) {
      irmaos.sort(_porOrdem);
    }
    for (final aresta in this.arestas) {
      for (final id in [aresta.origem, aresta.destino]) {
        if (!_itens.containsKey(id)) {
          throw ArgumentError('Aresta $aresta aponta para item inexistente.');
        }
      }
      if (aresta.origem == aresta.destino) {
        throw ArgumentError('Aresta $aresta liga um item a ele mesmo.');
      }
    }
    if (temCicloDeRequisitos(_itens.values, this.arestas)) {
      throw ArgumentError('Os requisitos formam um ciclo.');
    }
  }

  final Set<Aresta> arestas;
  final Map<int, Item> _itens = {};
  final Map<int, List<Item>> _filhos = {};

  static int _porOrdem(Item a, Item b) =>
      a.ordem != b.ordem ? a.ordem.compareTo(b.ordem) : a.id.compareTo(b.id);

  // Hierarquia

  Iterable<Item> get itens => _itens.values;

  List<Item> get objetivos =>
      itens.where((i) => i.nivel == Nivel.objetivo).toList()..sort(_porOrdem);

  Item item(int id) =>
      _itens[id] ?? (throw ArgumentError.value(id, 'id', 'item inexistente'));

  List<Item> filhos(int id) {
    item(id);
    return List.unmodifiable(_filhos[id] ?? const []);
  }

  bool contem(int id) => _itens.containsKey(id);

  /// Filhos, filhos dos filhos e assim por diante.
  List<Item> descendentes(int id) => [
    for (final filho in filhos(id)) ...[filho, ...descendentes(filho.id)],
  ];

  /// Ligações do item e dos descendentes: as que somem se ele for excluído.
  Set<Aresta> ligacoesDe(int id) {
    final ids = {id, ...descendentes(id).map((i) => i.id)};
    return arestas
        .where((a) => ids.contains(a.origem) || ids.contains(a.destino))
        .toSet();
  }

  /// Do objetivo até o pai direto.
  List<Item> ancestrais(int id) {
    final caminho = <Item>[];
    var paiId = item(id).paiId;
    while (paiId != null) {
      final pai = item(paiId);
      caminho.add(pai);
      paiId = pai.paiId;
    }
    return caminho.reversed.toList();
  }

  // Status e progresso

  /// Status efetivo: o marcado, se não há filhos; senão, o que os filhos dizem.
  ///
  /// Uma pausa marcada no pai vale até que todos os filhos estejam concluídos.
  Status status(int id) {
    final proprio = item(id).status;
    final dosFilhos = filhos(id).map((f) => status(f.id)).toList();
    if (dosFilhos.isEmpty) return proprio;
    if (dosFilhos.every((s) => s == Status.concluido)) return Status.concluido;
    if (proprio == Status.emPausa) return Status.emPausa;
    if (proprio != Status.naoIniciado ||
        dosFilhos.any((s) => s != Status.naoIniciado)) {
      return Status.emAndamento;
    }
    return Status.naoIniciado;
  }

  /// De 0 a 1. Média dos filhos diretos, ou o valor manual se não há filhos.
  double progresso(int id) {
    final diretos = filhos(id);
    if (diretos.isNotEmpty) return _media(diretos);
    final folha = item(id);
    return folha.status == Status.concluido ? 1 : folha.progressoManual;
  }

  double get progressoGeral => _media(objetivos);

  double _media(List<Item> lista) => lista.isEmpty
      ? 0
      : lista.map((i) => progresso(i.id)).reduce((a, b) => a + b) /
            lista.length;

  /// Para textos como "3 de 8 módulos".
  ({int concluidos, int total}) contagem(int id) {
    final diretos = filhos(id);
    return (
      concluidos: diretos.where((f) => status(f.id) == Status.concluido).length,
      total: diretos.length,
    );
  }

  /// Última atividade no item ou em qualquer descendente.
  DateTime? ultimaAtividade(int id) => _maisRecente([
    item(id).ultimaAtividade,
    ...filhos(id).map((f) => ultimaAtividade(f.id)),
  ]);

  /// Quando o item ficou concluído, ou nulo se não está.
  DateTime? concluidoEm(int id) {
    if (status(id) != Status.concluido) return null;
    final diretos = filhos(id);
    return diretos.isEmpty
        ? item(id).concluidoEm
        : _maisRecente(diretos.map((f) => concluidoEm(f.id)));
  }

  DateTime? _maisRecente(Iterable<DateTime?> datas) => datas.nonNulls.fold(
    null,
    (atual, data) => atual == null || data.isAfter(atual) ? data : atual,
  );

  // Requisitos e relacionados

  List<Item> requisitos(int id) => [
    for (final a in arestas)
      if (a.tipo == TipoAresta.requisito && a.destino == id) item(a.origem),
  ];

  /// Itens que têm este como requisito.
  List<Item> dependentes(int id) => [
    for (final a in arestas)
      if (a.tipo == TipoAresta.requisito && a.origem == id) item(a.destino),
  ];

  List<Item> relacionados(int id) => [
    for (final a in arestas)
      if (a.tipo == TipoAresta.relacionado)
        if (a.origem == id)
          item(a.destino)
        else if (a.destino == id)
          item(a.origem),
  ];

  /// Requisitos não concluídos, do item e dos seus ancestrais: um módulo
  /// espera pelo que a sua fonte espera.
  List<Item> requisitosPendentes(int id) {
    final pendentes = <int, Item>{};
    for (final dono in [...ancestrais(id), item(id)]) {
      for (final requisito in requisitos(dono.id)) {
        if (status(requisito.id) != Status.concluido) {
          pendentes[requisito.id] = requisito;
        }
      }
    }
    return pendentes.values.toList();
  }

  /// Bloqueado e disponível só se aplicam ao que ainda não começou. Criar um
  /// requisito depois não tira o usuário do que ele já está estudando.
  Estado estado(int id) => switch (status(id)) {
    Status.concluido => Estado.concluido,
    Status.emAndamento => Estado.emAndamento,
    Status.emPausa => Estado.emPausa,
    Status.naoIniciado =>
      requisitosPendentes(id).isEmpty ? Estado.disponivel : Estado.bloqueado,
  };

  /// Devolve o motivo da recusa, ou nulo se a ligação pode ser criada.
  ErroAresta? validarNovaAresta(Aresta nova) {
    for (final id in [nova.origem, nova.destino]) {
      if (!_itens.containsKey(id)) return ItemInexistente(id);
    }
    if (nova.origem == nova.destino) return const ArestaParaSiMesmo();
    if (arestas.contains(nova)) return const ArestaDuplicada();
    if (nova.tipo == TipoAresta.requisito &&
        temCicloDeRequisitos(itens, [...arestas, nova])) {
      return const CicloDeRequisitos();
    }
    return null;
  }
}
