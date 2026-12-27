/// Um passo da sequência: aponta para um item que já existe numa fonte.
///
/// Não tem status próprio. Concluir o item na fonte conclui o passo, e o
/// contrário também.
final class Passo {
  const Passo(this.itemId, {this.opcional = false});

  final int itemId;

  /// Fica na sequência, mas não conta na etapa nem é sugerido.
  final bool opcional;

  Passo comOpcional(bool valor) => Passo(itemId, opcional: valor);

  @override
  bool operator ==(Object other) =>
      other is Passo && other.itemId == itemId && other.opcional == opcional;

  @override
  int get hashCode => Object.hash(itemId, opcional);

  @override
  String toString() => 'Passo($itemId${opcional ? ', opcional' : ''})';
}

/// Um trecho da ordem de estudos de um objetivo, que pode cruzar várias
/// fontes: um capítulo de um livro, depois uma aula de um curso.
///
/// É só uma ordem sugerida: não bloqueia nada.
final class Etapa {
  Etapa({
    required this.id,
    required this.objetivoId,
    required this.titulo,
    this.nota,
    this.ordem = 0,
    Iterable<Passo> passos = const [],
  }) : passos = List.unmodifiable(passos) {
    if (titulo.trim().isEmpty) {
      throw ArgumentError.value(titulo, 'titulo', 'não pode ser vazio');
    }
    if ({for (final p in this.passos) p.itemId}.length != this.passos.length) {
      throw ArgumentError('A etapa "$titulo" repete um item.');
    }
  }

  final int id;
  final int objetivoId;
  final String titulo;
  final String? nota;

  /// Posição entre as etapas do objetivo.
  final int ordem;
  final List<Passo> passos;
}
