import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'banco.dart';
import 'seed.dart';

/// Banco na pasta de dados do usuário. O arquivo só é aberto no primeiro uso, e
/// na criação recebe os dados de exemplo.
Banco abrirBanco() => Banco(
  LazyDatabase(() async {
    final sistema = Platform.operatingSystem;
    final ambiente = Platform.environment;
    final arquivo = File(caminhoDoBanco(sistema, ambiente));
    await arquivo.parent.create(recursive: true);
    await trazerBancoAntigo(
      arquivo,
      caminhosAntigos(sistema, ambiente).map(File.new),
    );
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

/// Onde versões anteriores do app guardavam o banco.
///
/// Até a 0.1, o app do Mac rodava em sandbox, com outro identificador, e os
/// dados ficavam dentro do contêiner dele.
List<String> caminhosAntigos(String sistema, Map<String, String> ambiente) {
  final home = ambiente['HOME'];
  if (sistema != 'macos' || home == null || home.isEmpty) return const [];
  return [
    '$home/Library/Containers/com.studybuddy.studybuddy/Data/Library/'
        'Application Support/StudyBuddy/studybuddy.sqlite',
  ];
}

/// Se ainda não há banco em [destino], copia o primeiro antigo que existir,
/// com os arquivos auxiliares do SQLite. O antigo fica onde está, como cópia
/// de segurança.
Future<void> trazerBancoAntigo(File destino, Iterable<File> antigos) async {
  if (await destino.exists()) return;
  for (final antigo in antigos) {
    if (!await antigo.exists()) continue;
    for (final sufixo in const ['', '-wal', '-shm']) {
      final auxiliar = File('${antigo.path}$sufixo');
      if (await auxiliar.exists()) {
        await auxiliar.copy('${destino.path}$sufixo');
      }
    }
    return;
  }
}
