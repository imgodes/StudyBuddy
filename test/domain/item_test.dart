import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  final agora = DateTime(2026, 11, 30, 10);
  final semana = SemanaIso(2026, 49);

  group('validação', () {
    test('toda fonte tem tipo, e só fonte tem tipo', () {
      expect(
        () => Item(id: 1, paiId: 9, nivel: Nivel.fonte, titulo: 'x'),
        throwsArgumentError,
      );
      expect(
        () => Item(
          id: 1,
          paiId: 9,
          nivel: Nivel.modulo,
          tipoFonte: TipoFonte.livro,
          titulo: 'x',
        ),
        throwsArgumentError,
      );
    });

    test('só objetivo fica sem pai', () {
      expect(
        () => Item(id: 1, nivel: Nivel.modulo, titulo: 'x'),
        throwsArgumentError,
      );
      expect(
        () => Item(id: 1, paiId: 2, nivel: Nivel.objetivo, titulo: 'x'),
        throwsArgumentError,
      );
    });

    test('recusa título vazio e progresso fora de 0 a 1', () {
      expect(
        () => Item(id: 1, nivel: Nivel.objetivo, titulo: '  '),
        throwsArgumentError,
      );
      for (final valor in [-0.1, 1.1, double.nan]) {
        expect(() => fonte(1, 9, progresso: valor), throwsRangeError);
      }
    });
  });

  group('status', () {
    test('concluir registra a data e reabrir limpa', () {
      final pronto = fonte(1, 9).comStatus(Status.concluido, agora);
      expect(pronto.concluidoEm, agora);
      expect(pronto.ultimaAtividade, agora);

      final depois = agora.add(const Duration(days: 1));
      expect(pronto.comStatus(Status.concluido, depois).concluidoEm, agora);
      final reaberto = pronto.comStatus(Status.emAndamento, depois);
      expect(reaberto.concluidoEm, isNull);
      expect(reaberto.ultimaAtividade, depois);
    });

    test('pausar guarda o progresso e o plano', () {
      final pausado = fonte(
        1,
        9,
        progresso: 0.4,
        semana: semana,
        status: Status.emAndamento,
      ).comStatus(Status.emPausa, agora);
      expect(pausado.progressoManual, 0.4);
      expect(pausado.semanaPlanejada, semana);
    });

    test('informar progresso inicia o item', () {
      final item = fonte(1, 9).comProgresso(0.3, agora);
      expect(item.status, Status.emAndamento);
      expect(item.progressoManual, 0.3);
    });
  });

  group('plano', () {
    test('planejar não conta como atividade', () {
      final item = fonte(
        1,
        9,
      ).planejadoPara(semana, dias: const [DiaSemana.quinta]);
      expect(item.semanaPlanejada, semana);
      expect(item.dias, [DiaSemana.quinta]);
      expect(item.ultimaAtividade, isNull);
    });

    test('vários dias ficam em ordem e sem repetir', () {
      final item = fonte(1, 9).planejadoPara(
        semana,
        dias: const [DiaSemana.sexta, DiaSemana.segunda, DiaSemana.sexta],
      );
      expect(item.dias, [DiaSemana.segunda, DiaSemana.sexta]);
    });

    test('tirar o plano limpa semana e dia', () {
      final item = fonte(
        1,
        9,
        semana: semana,
        dias: const [DiaSemana.sexta],
      ).semPlano();
      expect(item.semanaPlanejada, isNull);
      expect(item.dias, isEmpty);
    });
  });

  test('editar troca a descrição e preserva estudo e plano', () {
    final antes = fonte(
      1,
      9,
      status: Status.emAndamento,
      progresso: 0.4,
      semana: semana,
      dias: const [DiaSemana.terca, DiaSemana.sexta],
      atividade: agora,
      ordem: 3,
    );
    final item = antes.editado(
      titulo: ' Novo ',
      tipoFonte: TipoFonte.artigo,
      nota: 'n',
      links: const ['l'],
    );
    expect(item.titulo, 'Novo');
    expect(item.tipoFonte, TipoFonte.artigo);
    expect((item.nota, item.links.single), ('n', 'l'));
    expect(item.status, Status.emAndamento);
    expect(item.progressoManual, 0.4);
    expect(item.semanaPlanejada, semana);
    expect(item.dias, [DiaSemana.terca, DiaSemana.sexta]);
    expect(item.ultimaAtividade, agora);
    expect(item.ordem, 3);
    expect(() => antes.editado(titulo: 'x'), throwsArgumentError);
    expect(item.editado(titulo: 'x', tipoFonte: TipoFonte.curso).nota, isNull);
  });
}
