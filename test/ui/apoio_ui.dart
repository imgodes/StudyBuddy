import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Size, SizedBox;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/data/roadmap_repositorio.dart';
import 'package:studybuddy/data/seed.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:studybuddy/main.dart';
import 'package:studybuddy/ui/estado/providers.dart';

final hoje = DateTime(2026, 11, 30, 10);

/// Fonte com larguras reais. A padrão dos testes tem letras quadradas, largas
/// demais para conferir se a tela cabe.
Future<void> _carregarFonte() async {
  final pasta =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final fonte = FontLoader('Roboto');
  for (final peso in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('$pasta/Roboto-$peso.ttf').readAsBytesSync();
    fonte.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await fonte.load();
}

/// App inteiro sobre um banco em memória com o roadmap de exemplo.
class AppDeTeste {
  AppDeTeste(this.t, this.banco);

  final WidgetTester t;
  final Banco banco;

  static Future<AppDeTeste> abrir(
    WidgetTester t, {
    Size tamanho = const Size(1280, 900),
    List<Override> extras = const [],
  }) async {
    await t.runAsync(_carregarFonte);
    t.view
      ..physicalSize = tamanho
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final banco = Banco(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
      aoCriar: (b) => semear(b, hoje),
    );
    final app = AppDeTeste(t, banco);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          bancoProvider.overrideWithValue(banco),
          relogioProvider.overrideWithValue(() => hoje),
          ...extras,
        ],
        child: const StudyBuddyApp(),
      ),
    );
    await app.assentar();
    return app;
  }

  /// Deixa o banco responder e a tela se redesenhar.
  Future<void> assentar() async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await t.pumpAndSettle();
    }
  }

  Future<void> clicar(Finder alvo) async {
    await t.ensureVisible(alvo);
    await t.pumpAndSettle();
    await t.tap(alvo);
    await assentar();
  }

  Future<void> clicarEm(String texto) => clicar(find.text(texto).last);

  Future<Roadmap> roadmap() async =>
      (await t.runAsync(() => RoadmapRepositorio(banco).carregar()))!;

  /// Id de cada título, para achar linhas sem esperar o banco.
  final ids = <String, int>{};

  Future<void> lerIds() async =>
      ids.addAll({for (final i in (await roadmap()).itens) i.titulo: i.id});

  Future<Item> item(String titulo) async =>
      (await roadmap()).itens.singleWhere((i) => i.titulo == titulo);

  Future<void> fechar() async {
    await t.pumpWidget(const SizedBox());
    await t.runAsync(banco.close);
    await t.pump(const Duration(seconds: 1));
  }
}
