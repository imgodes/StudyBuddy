import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('SemanaIso.de', () {
    final casos = {
      DateTime(2026, 11, 30): (2026, 49),
      DateTime(2026, 12, 6, 23, 59): (2026, 49),
      DateTime(2026, 12, 7): (2026, 50),
      // Dias de um ano que pertencem à semana de outro.
      DateTime(2024, 12, 30): (2025, 1),
      DateTime(2021, 1, 3): (2020, 53),
      DateTime(2027, 1, 1): (2026, 53),
      DateTime(2026, 1, 1): (2026, 1),
    };
    casos.forEach((data, esperado) {
      test('$data', () {
        expect(SemanaIso.de(data), SemanaIso(esperado.$1, esperado.$2));
      });
    });

    test('a segunda de cada semana volta para a mesma semana, por 60 anos', () {
      var dia = DateTime.utc(2000, 1, 3);
      while (dia.year < 2060) {
        final semana = SemanaIso.de(dia);
        expect(semana.segunda, dia);
        expect(SemanaIso.de(semana.domingo), semana);
        dia = dia.add(const Duration(days: 7));
      }
    });
  });

  test('só existe semana 53 nos anos longos', () {
    expect(SemanaIso.semanasNoAno(2026), 53);
    expect(SemanaIso.semanasNoAno(2025), 52);
    expect(() => SemanaIso(2025, 53), throwsArgumentError);
    expect(() => SemanaIso(2025, 0), throwsArgumentError);
  });

  test('anda e mede distância atravessando a virada do ano', () {
    final ultima = SemanaIso(2026, 53);
    expect(ultima.proxima, SemanaIso(2027, 1));
    expect(SemanaIso(2027, 1).anterior, ultima);
    expect(SemanaIso(2027, 2).semanasDesde(SemanaIso(2026, 52)), 3);
    expect(SemanaIso(2026, 52).semanasDesde(SemanaIso(2027, 2)), -3);
  });

  test('ordena por ano e depois por semana', () {
    expect(SemanaIso(2026, 53).antesDe(SemanaIso(2027, 1)), isTrue);
    expect(SemanaIso(2026, 9).antesDe(SemanaIso(2026, 10)), isTrue);
    expect(SemanaIso(2026, 9).antesDe(SemanaIso(2026, 9)), isFalse);
  });

  test('dá a data de um dia da semana', () {
    expect(
      SemanaIso(2026, 49).data(DiaSemana.sabado),
      DateTime.utc(2026, 12, 5),
    );
  });
}
