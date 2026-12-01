enum TipoAresta {
  requisito('Requisito'),
  relacionado('Relacionado');

  const TipoAresta(this.rotulo);
  final String rotulo;
}

/// Ligação entre dois itens.
///
/// Em requisito, [origem] vem antes de [destino]. Em relacionado não há ordem,
/// então (a, b) e (b, a) são a mesma ligação.
final class Aresta {
  const Aresta(this.origem, this.destino, this.tipo);
  const Aresta.requisito(int origem, int destino)
    : this(origem, destino, TipoAresta.requisito);
  const Aresta.relacionado(int origem, int destino)
    : this(origem, destino, TipoAresta.relacionado);

  final int origem;
  final int destino;
  final TipoAresta tipo;

  (int, int) get _par => tipo == TipoAresta.relacionado && origem > destino
      ? (destino, origem)
      : (origem, destino);

  @override
  bool operator ==(Object other) =>
      other is Aresta && other.tipo == tipo && other._par == _par;

  @override
  int get hashCode => Object.hash(tipo, _par);

  @override
  String toString() => '${tipo.name}($origem -> $destino)';
}

/// Motivo pelo qual uma aresta não pode ser criada.
sealed class ErroAresta {
  const ErroAresta();
  String get mensagem;
}

final class ItemInexistente extends ErroAresta {
  const ItemInexistente(this.id);
  final int id;

  @override
  String get mensagem => 'Este item não existe mais no roadmap.';
}

final class ArestaParaSiMesmo extends ErroAresta {
  const ArestaParaSiMesmo();

  @override
  String get mensagem => 'Um item não pode ser ligado a ele mesmo.';
}

final class ArestaDuplicada extends ErroAresta {
  const ArestaDuplicada();

  @override
  String get mensagem => 'Esta ligação já existe.';
}

final class CicloDeRequisitos extends ErroAresta {
  const CicloDeRequisitos();

  @override
  String get mensagem =>
      'Esta ligação faria os itens esperarem uns pelos outros.';
}
