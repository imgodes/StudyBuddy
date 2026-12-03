import 'package:studybuddy/atualizacao/versao.dart';
import 'package:test/test.dart';

void main() {
  test('lê versões com e sem v, e recusa o resto', () {
    expect(Versao.ler('v1.2.3'), const Versao(1, 2, 3));
    expect(Versao.ler(' 0.10.0 '), const Versao(0, 10, 0));
    for (final ruim in ['', 'dev', '1.2', '1.2.3-beta.1', 'v1.2.x']) {
      expect(Versao.ler(ruim), isNull, reason: ruim);
    }
  });

  test('compara número a número, não como texto', () {
    expect(Versao.ler('0.10.0')!.maisNovaQue(Versao.ler('0.9.9')!), isTrue);
    expect(Versao.ler('1.0.0')!.maisNovaQue(Versao.ler('0.99.99')!), isTrue);
    expect(Versao.ler('0.2.1')!.maisNovaQue(Versao.ler('0.2.1')!), isFalse);
    expect('${Versao.ler('v0.2.1')}', '0.2.1');
  });

  test('lê o release da API do GitHub e acha o arquivo de cada sistema', () {
    final l = Lancamento.doJson({
      'tag_name': 'v0.3.0',
      'html_url': 'https://github.com/imgodes/StudyBuddy/releases/tag/v0.3.0',
      'assets': [
        for (final nome in arquivoDeAtualizacao.values)
          {'name': nome, 'browser_download_url': 'https://x/$nome'},
        {'name': 'outro.txt'},
      ],
    })!;
    expect(l.versao, const Versao(0, 3, 0));
    expect(l.arquivoPara('macos'), 'https://x/StudyBuddy-macos.zip');
    expect(
      l.arquivoPara('windows'),
      'https://x/StudyBuddy-windows-x64-setup.exe',
    );
    expect(l.arquivoPara('linux'), 'https://x/StudyBuddy-linux-x64.deb');
    expect(l.arquivoPara('android'), isNull);
  });

  test('resposta estranha não vira lançamento', () {
    expect(Lancamento.doJson(null), isNull);
    expect(Lancamento.doJson({'tag_name': 'nightly', 'html_url': 'x'}), isNull);
    expect(Lancamento.doJson({'tag_name': 'v1.0.0'}), isNull);
  });
}
