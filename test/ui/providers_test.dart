import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/data/seed.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:studybuddy/ui/estado/providers.dart';

void main() {
  var hoje = DateTime(2026, 11, 30, 10);
  late Banco banco;
  late ProviderContainer container;

  setUp(() {
    hoje = DateTime(2026, 11, 30, 10);
    banco = Banco(NativeDatabase.memory(), aoCriar: (b) => semear(b, hoje));
    container = ProviderContainer(
      overrides: [
        bancoProvider.overrideWithValue(banco),
        relogioProvider.overrideWithValue(() => hoje),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await banco.close();
  });

  /// Espera o planejamento emitir algo que satisfaça [pronto].
  Future<Planejamento> ate(bool Function(Planejamento) pronto) {
    final resultado = Completer<Planejamento>();
    final escuta = container.listen(planejamentoProvider, (_, atual) {
      final p = atual.value;
      if (atual.hasError && !resultado.isCompleted) {
        resultado.completeError(atual.error!);
      } else if (p != null && pronto(p) && !resultado.isCompleted) {
        resultado.complete(p);
      }
    }, fireImmediately: true);
    return resultado.future
        .timeout(const Duration(seconds: 5))
        .whenComplete(escuta.close);
  }

  Item achar(Planejamento p, String titulo) =>
      p.roadmap.itens.singleWhere((i) => i.titulo == titulo);

  test('carrega o roadmap semeado', () async {
    final p = await ate((_) => true);
    expect(p.roadmap.objetivos, hasLength(3));
    expect(p.atual, SemanaIso(2026, 49));
  });

  test('marcar microtask atualiza o progresso de quem está acima', () async {
    final antes = await ate((_) => true);
    final acoes = container.read(acoesProvider);
    final ponteiros = achar(antes, 'Ponteiros em C').id;
    final aula = achar(antes, 'Aula 22: aritmética de ponteiros').id;
    await acoes.marcarStatus(aula, Status.concluido);
    final depois = await ate((p) => p.roadmap.status(aula) == Status.concluido);
    expect(
      depois.roadmap.progresso(ponteiros),
      greaterThan(antes.roadmap.progresso(ponteiros)),
    );
    expect(depois.roadmap.item(aula).concluidoEm, hoje);
  });

  test('concluir o requisito libera o dependente', () async {
    final p = await ate((_) => true);
    final acoes = container.read(acoesProvider);
    for (final m in p.roadmap.filhos(achar(p, 'Active Directory').id)) {
      await acoes.marcarStatus(m.id, Status.concluido);
    }
    final pos = achar(p, 'Pós-exploração').id;
    await ate((p) => p.roadmap.estado(pos) == Estado.disponivel);
  });

  test('trazer de volta retoma e guarda o progresso', () async {
    final antes = await ate((_) => true);
    final memoria = antes.retomar.single.id;
    await container.read(acoesProvider).trazerParaEstaSemana(memoria);
    final p = await ate((p) => p.retomar.isEmpty);
    expect(p.itensDa(p.atual).map((i) => i.item.id), contains(memoria));
    expect(p.roadmap.contagem(memoria), (concluidos: 3, total: 8));
    expect(p.roadmap.estado(memoria), Estado.emAndamento);
  });

  test('devolver ao roadmap tira da semana', () async {
    final antes = await ate((_) => true);
    final id = achar(antes, 'Computer Systems').id;
    await container.read(acoesProvider).devolverAoRoadmap(id);
    final p = await ate((p) => p.itensDa(p.atual).length == 3);
    expect(p.roadmap.item(id).semanaPlanejada, isNull);
  });

  testWidgets('a virada da semana muda o que aparece sem gravar', (t) async {
    await t.pumpWidget(const SizedBox());
    final escuta = container.listen(semanaVistaProvider, (_, _) {});
    final vista = container.read(semanaVistaProvider.notifier);
    vista.proxima();
    vista.proxima();
    expect(escuta.read(), SemanaIso(2026, 51));
    vista.anterior();
    expect(escuta.read(), SemanaIso(2026, 50));
    vista.voltarParaAtual();
    expect(escuta.read(), SemanaIso(2026, 49));

    hoje = DateTime(2026, 12, 7);
    await t.pump(const Duration(minutes: 1));
    expect(container.read(semanaAtualProvider), SemanaIso(2026, 50));
    expect(escuta.read(), SemanaIso(2026, 50));
    container.dispose();
  });
}
