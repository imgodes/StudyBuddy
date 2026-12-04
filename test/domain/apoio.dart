import 'package:studybuddy/domain/domain.dart';

/// Atalhos para montar roadmaps curtos nos testes.
Item objetivo(int id, {Status status = Status.naoIniciado}) =>
    Item(id: id, nivel: Nivel.objetivo, titulo: 'Objetivo $id', status: status);

Item fonte(
  int id,
  int pai, {
  Status status = Status.naoIniciado,
  double progresso = 0,
  SemanaIso? semana,
  List<DiaSemana> dias = const [],
  DateTime? atividade,
  DateTime? concluidoEm,
  int ordem = 0,
}) => Item(
  id: id,
  paiId: pai,
  nivel: Nivel.fonte,
  tipoFonte: TipoFonte.curso,
  titulo: 'Fonte $id',
  status: status,
  progressoManual: progresso,
  semanaPlanejada: semana,
  dias: dias,
  ultimaAtividade: atividade,
  concluidoEm: concluidoEm,
  ordem: ordem,
);

Item modulo(
  int id,
  int pai, {
  Status status = Status.naoIniciado,
  DateTime? atividade,
  DateTime? concluidoEm,
}) => Item(
  id: id,
  paiId: pai,
  nivel: Nivel.modulo,
  titulo: 'Módulo $id',
  status: status,
  ultimaAtividade: atividade,
  concluidoEm: concluidoEm,
);

Item microtask(int id, int pai, {Status status = Status.naoIniciado}) => Item(
  id: id,
  paiId: pai,
  nivel: Nivel.microtask,
  titulo: 'Microtask $id',
  status: status,
);
