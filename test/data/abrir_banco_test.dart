import 'dart:io';

import 'package:studybuddy/data/abrir_banco.dart';
import 'package:test/test.dart';

void main() {
  test('usa a pasta de dados de cada sistema', () {
    expect(
      caminhoDoBanco('macos', {'HOME': '/Users/a'}),
      '/Users/a/Library/Application Support/StudyBuddy/studybuddy.sqlite',
    );
    expect(
      caminhoDoBanco('windows', {'APPDATA': r'C:\Users\a\AppData\Roaming'}),
      r'C:\Users\a\AppData\Roaming\StudyBuddy\studybuddy.sqlite',
    );
    expect(
      caminhoDoBanco('linux', {'HOME': '/home/a'}),
      '/home/a/.local/share/studybuddy/studybuddy.sqlite',
    );
  });

  test('no Linux respeita XDG_DATA_HOME absoluto e ignora relativo', () {
    expect(
      caminhoDoBanco('linux', {'HOME': '/home/a', 'XDG_DATA_HOME': '/dados'}),
      '/dados/studybuddy/studybuddy.sqlite',
    );
    expect(
      caminhoDoBanco('linux', {'HOME': '/home/a', 'XDG_DATA_HOME': 'dados'}),
      '/home/a/.local/share/studybuddy/studybuddy.sqlite',
    );
  });

  test('falha com clareza sem a variável ou em outro sistema', () {
    expect(() => caminhoDoBanco('macos', {}), throwsStateError);
    expect(() => caminhoDoBanco('android', {}), throwsUnsupportedError);
  });

  test('no Mac procura o banco do contêiner da versão com sandbox', () {
    expect(caminhosAntigos('macos', {'HOME': '/Users/a'}), [
      '/Users/a/Library/Containers/com.studybuddy.studybuddy/Data/Library/'
          'Application Support/StudyBuddy/studybuddy.sqlite',
    ]);
    expect(caminhosAntigos('windows', {'APPDATA': 'x'}), isEmpty);
    expect(caminhosAntigos('linux', {'HOME': '/home/a'}), isEmpty);
  });

  group('trazerBancoAntigo', () {
    late Directory pasta;
    setUp(() => pasta = Directory.systemTemp.createTempSync('migracao'));
    tearDown(() => pasta.deleteSync(recursive: true));

    File arquivo(String nome, [String? conteudo]) {
      final f = File('${pasta.path}/$nome');
      if (conteudo != null) f.writeAsStringSync(conteudo);
      return f;
    }

    test('copia o antigo e os auxiliares, e mantém o original', () async {
      final antigo = arquivo('antigo.sqlite', 'dados');
      arquivo('antigo.sqlite-wal', 'wal');
      final novo = arquivo('novo.sqlite');
      await trazerBancoAntigo(novo, [arquivo('nao-existe.sqlite'), antigo]);
      expect(novo.readAsStringSync(), 'dados');
      expect(arquivo('novo.sqlite-wal').readAsStringSync(), 'wal');
      expect(arquivo('novo.sqlite-shm').existsSync(), isFalse);
      expect(antigo.existsSync(), isTrue);
    });

    test('não mexe num banco que já existe', () async {
      final novo = arquivo('novo.sqlite', 'atual');
      await trazerBancoAntigo(novo, [arquivo('antigo.sqlite', 'velho')]);
      expect(novo.readAsStringSync(), 'atual');
    });
  });
}
