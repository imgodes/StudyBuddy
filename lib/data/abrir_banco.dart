import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'banco.dart';
import 'seed.dart';

/// Banco na pasta de dados do usuário. O arquivo só é aberto no primeiro uso, e
/// na criação recebe os dados de exemplo.
Banco abrirBanco() => Banco(
  LazyDatabase(() async {
    final arquivo = File(
      caminhoDoBanco(Platform.operatingSystem, Platform.environment),
    );
    await arquivo.parent.create(recursive: true);
    return NativeDatabase.createInBackground(arquivo);
  }),
  aoCriar: (banco) => semear(banco, DateTime.now()),
);

/// Pasta de dados padrão de cada sistema.
String caminhoDoBanco(String sistema, Map<String, String> ambiente) {
  String variavel(String nome) {
    final valor = ambiente[nome];
    if (valor == null || valor.isEmpty) {
      throw StateError('Variável $nome não definida.');
    }
    return valor;
  }

  switch (sistema) {
    case 'windows':
      return '${variavel('APPDATA')}\\StudyBuddy\\studybuddy.sqlite';
    case 'macos':
      return '${variavel('HOME')}/Library/Application Support/StudyBuddy/'
          'studybuddy.sqlite';
    case 'linux':
      // A especificação XDG manda ignorar caminhos relativos.
      final xdg = ambiente['XDG_DATA_HOME'] ?? '';
      final base = xdg.startsWith('/')
          ? xdg
          : '${variavel('HOME')}/.local/share';
      return '$base/studybuddy/studybuddy.sqlite';
    default:
      throw UnsupportedError('Sistema não suportado: $sistema');
  }
}
