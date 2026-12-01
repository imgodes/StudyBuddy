import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('lib/domain só importa o próprio domínio', () {
    final diretiva = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');
    final arquivos = Directory('lib/domain')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    expect(arquivos, isNotEmpty);
    for (final arquivo in arquivos) {
      for (final linha in arquivo.readAsLinesSync()) {
        final alvo = diretiva.firstMatch(linha)?.group(1);
        if (alvo == null) continue;
        expect(
          alvo.contains(':') || alvo.contains('..'),
          isFalse,
          reason: '${arquivo.path}: $alvo',
        );
      }
    }
  });
}
