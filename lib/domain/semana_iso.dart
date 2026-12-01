/// Dias da semana, na ordem ISO (segunda a domingo).
enum DiaSemana {
  segunda('Seg'),
  terca('Ter'),
  quarta('Qua'),
  quinta('Qui'),
  sexta('Sex'),
  sabado('Sáb'),
  domingo('Dom');

  const DiaSemana(this.rotulo);
  final String rotulo;
}

/// Semana ISO 8601: começa na segunda, e a semana 1 contém o dia 4 de janeiro.
///
/// As datas internas são sempre UTC à meia-noite, para que horário de verão
/// não altere a conta de dias.
final class SemanaIso implements Comparable<SemanaIso> {
  factory SemanaIso(int ano, int semana) {
    if (semana < 1 || semana > semanasNoAno(ano)) {
      throw ArgumentError.value(semana, 'semana', 'não existe em $ano');
    }
    return SemanaIso._(ano, semana);
  }

  const SemanaIso._(this.ano, this.semana);

  /// Semana que contém [data], usando só o dia do calendário dela.
  factory SemanaIso.de(DateTime data) {
    final dia = DateTime.utc(data.year, data.month, data.day);
    // A quinta-feira define a que ano a semana pertence.
    final quinta = dia.add(Duration(days: DateTime.thursday - dia.weekday));
    final inicioDoAno = DateTime.utc(quinta.year);
    final semana = quinta.difference(inicioDoAno).inDays ~/ 7 + 1;
    return SemanaIso._(quinta.year, semana);
  }

  final int ano;
  final int semana;

  /// 28 de dezembro está sempre na última semana ISO do ano.
  static int semanasNoAno(int ano) =>
      SemanaIso.de(DateTime.utc(ano, 12, 28)).semana;

  DateTime get segunda {
    final quatroDeJaneiro = DateTime.utc(ano, 1, 4);
    return quatroDeJaneiro.add(
      Duration(days: (semana - 1) * 7 - (quatroDeJaneiro.weekday - 1)),
    );
  }

  DateTime get domingo => data(DiaSemana.domingo);

  DateTime data(DiaSemana dia) => segunda.add(Duration(days: dia.index));

  SemanaIso get anterior => mais(-1);
  SemanaIso get proxima => mais(1);

  SemanaIso mais(int semanas) =>
      SemanaIso.de(segunda.add(Duration(days: semanas * 7)));

  /// Quantas semanas separam esta de [outra]. Positivo se esta for depois.
  int semanasDesde(SemanaIso outra) =>
      segunda.difference(outra.segunda).inDays ~/ 7;

  bool antesDe(SemanaIso outra) => compareTo(outra) < 0;

  @override
  int compareTo(SemanaIso other) => ano != other.ano
      ? ano.compareTo(other.ano)
      : semana.compareTo(other.semana);

  @override
  bool operator ==(Object other) =>
      other is SemanaIso && other.ano == ano && other.semana == semana;

  @override
  int get hashCode => Object.hash(ano, semana);

  @override
  String toString() => '$ano-W${semana.toString().padLeft(2, '0')}';
}
