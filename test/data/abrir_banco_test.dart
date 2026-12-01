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
}
