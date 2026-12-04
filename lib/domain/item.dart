import 'semana_iso.dart';

/// Nível do item na hierarquia. A ordem do enum é a ordem da hierarquia.
enum Nivel {
  objetivo('Objetivo'),
  fonte('Fonte'),
  modulo('Módulo'),
  microtask('Microtask');

  const Nivel(this.rotulo);
  final String rotulo;

  /// Nível exigido do pai, ou nulo para o topo.
  Nivel? get nivelDoPai => index == 0 ? null : Nivel.values[index - 1];
}

enum TipoFonte {
  curso('Curso'),
  livro('Livro'),
  artigo('Artigo'),
  projeto('Projeto');

  const TipoFonte(this.rotulo);
  final String rotulo;
}

enum Status {
  naoIniciado('Não iniciado'),
  emAndamento('Em andamento'),
  concluido('Concluído'),
  emPausa('Em pausa');

  const Status(this.rotulo);
  final String rotulo;
}

/// Um item do roadmap. Imutável: as mudanças devolvem uma cópia.
///
/// [status] e [progressoManual] são o que o usuário marcou. Quando o item tem
/// filhos, os valores efetivos são calculados por `Roadmap`.
final class Item {
  Item({
    required this.id,
    required this.nivel,
    required this.titulo,
    this.paiId,
    this.tipoFonte,
    this.status = Status.naoIniciado,
    this.progressoManual = 0,
    this.semanaPlanejada,
    Iterable<DiaSemana> dias = const [],
    this.nota,
    List<String> links = const [],
    this.ultimaAtividade,
    this.concluidoEm,
    this.ordem = 0,
  }) : dias = List.unmodifiable(
         {...dias}.toList()..sort((a, b) => a.index.compareTo(b.index)),
       ),
       links = List.unmodifiable(links) {
    if (titulo.trim().isEmpty) {
      throw ArgumentError.value(titulo, 'titulo', 'não pode ser vazio');
    }
    if ((nivel == Nivel.fonte) != (tipoFonte != null)) {
      throw ArgumentError('Toda fonte tem tipo, e só fontes têm tipo.');
    }
    if ((nivel == Nivel.objetivo) != (paiId == null)) {
      throw ArgumentError('Só o objetivo fica no topo, sem pai.');
    }
    if (!(progressoManual >= 0 && progressoManual <= 1)) {
      throw RangeError.value(progressoManual, 'progressoManual', 'entre 0 e 1');
    }
  }

  final int id;
  final int? paiId;
  final Nivel nivel;
  final TipoFonte? tipoFonte;
  final String titulo;
  final Status status;

  /// De 0 a 1. Opcional: quem não quiser informar só marca o status.
  final double progressoManual;

  /// Única informação de planejamento gravada. O shift right é derivado dela.
  final SemanaIso? semanaPlanejada;

  /// Dias da semana para se dedicar, em ordem e sem repetir. Vazio: sem dia.
  final List<DiaSemana> dias;
  final String? nota;
  final List<String> links;
  final DateTime? ultimaAtividade;
  final DateTime? concluidoEm;

  /// Posição entre os irmãos.
  final int ordem;

  Item comStatus(Status novo, DateTime agora) => _copia(
    status: novo,
    progressoManual: novo == Status.naoIniciado ? 0 : progressoManual,
    ultimaAtividade: agora,
    concluidoEm: novo == Status.concluido ? (concluidoEm ?? agora) : null,
    manterConclusao: false,
  );

  /// Informa progresso manual. Começar a avançar também inicia o item.
  Item comProgresso(double valor, DateTime agora) => _copia(
    status: status == Status.naoIniciado && valor > 0
        ? Status.emAndamento
        : status,
    progressoManual: valor,
    ultimaAtividade: agora,
  );

  /// Planejar não conta como atividade de estudo.
  Item planejadoPara(SemanaIso semana, {Iterable<DiaSemana> dias = const []}) =>
      _copia(semanaPlanejada: semana, dias: dias, manterPlano: false);

  /// Volta o item ao roadmap, sem semana nem dia.
  Item semPlano() => _copia(manterPlano: false);

  /// Troca o que descreve o item. Não conta como atividade de estudo.
  Item editado({
    required String titulo,
    TipoFonte? tipoFonte,
    String? nota,
    List<String> links = const [],
  }) => Item(
    id: id,
    paiId: paiId,
    nivel: nivel,
    tipoFonte: tipoFonte,
    titulo: titulo.trim(),
    status: status,
    progressoManual: progressoManual,
    semanaPlanejada: semanaPlanejada,
    dias: dias,
    nota: nota,
    links: links,
    ultimaAtividade: ultimaAtividade,
    concluidoEm: concluidoEm,
    ordem: ordem,
  );

  Item _copia({
    Status? status,
    double? progressoManual,
    DateTime? ultimaAtividade,
    SemanaIso? semanaPlanejada,
    Iterable<DiaSemana> dias = const [],
    bool manterPlano = true,
    DateTime? concluidoEm,
    bool manterConclusao = true,
  }) => Item(
    id: id,
    paiId: paiId,
    nivel: nivel,
    tipoFonte: tipoFonte,
    titulo: titulo,
    status: status ?? this.status,
    progressoManual: progressoManual ?? this.progressoManual,
    semanaPlanejada: manterPlano ? this.semanaPlanejada : semanaPlanejada,
    dias: manterPlano ? this.dias : dias,
    nota: nota,
    links: links,
    ultimaAtividade: ultimaAtividade ?? this.ultimaAtividade,
    concluidoEm: manterConclusao ? this.concluidoEm : concluidoEm,
    ordem: ordem,
  );
}
