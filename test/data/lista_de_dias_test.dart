import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/domain/domain.dart';

void main() {
  const conversor = ListaDeDias();

  test('lê o dia único gravado por versões antigas', () {
    expect(conversor.fromSql('sabado'), [DiaSemana.sabado]);
  });

  test('ida e volta com vários dias', () {
    const dias = [DiaSemana.segunda, DiaSemana.quarta, DiaSemana.sexta];
    expect(conversor.toSql(dias), 'segunda,quarta,sexta');
    expect(conversor.fromSql(conversor.toSql(dias)), dias);
  });

  test('ignora nomes desconhecidos', () {
    expect(conversor.fromSql('segunda,feriado'), [DiaSemana.segunda]);
  });
}
