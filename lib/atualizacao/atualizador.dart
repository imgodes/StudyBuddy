import 'dart:convert';
import 'dart:io';

import 'versao.dart';

/// Versão deste build, passada pelo workflow com
/// `--dart-define=VERSAO_DO_APP=X.Y.Z`. Nula em builds de desenvolvimento.
final versaoDoApp = Versao.ler(const String.fromEnvironment('VERSAO_DO_APP'));

const enderecoDoUltimoLancamento =
    'https://api.github.com/repos/imgodes/StudyBuddy/releases/latest';

/// Como terminou uma instalação.
enum FimDaInstalacao {
  /// O instalador vai trocar o app e abri-lo de novo: feche este.
  reiniciar,

  /// Não dá para instalar sozinho aqui; a página do Release foi aberta.
  abriuAPagina,
}

/// Procura e instala versões novas a partir dos Releases do GitHub.
class Atualizador {
  Atualizador({
    this.endereco = enderecoDoUltimoLancamento,
    String? sistema,
    String? executavel,
  }) : sistema = sistema ?? Platform.operatingSystem,
       executavel = executavel ?? Platform.resolvedExecutable;

  final String endereco;
  final String sistema;

  /// Caminho do programa em execução, para saber onde ele está instalado.
  final String executavel;

  static const _limite = Duration(seconds: 15);

  /// O último Release, ou nulo se ainda não há nenhum.
  Future<Lancamento?> buscarUltimo() async {
    final cliente = HttpClient()..connectionTimeout = _limite;
    try {
      final pedido = await cliente.getUrl(Uri.parse(endereco));
      pedido.headers
        ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json')
        ..set(HttpHeaders.userAgentHeader, 'StudyBuddy');
      final resposta = await pedido.close().timeout(_limite);
      final corpo = await resposta.transform(utf8.decoder).join();
      if (resposta.statusCode == HttpStatus.notFound) return null;
      if (resposta.statusCode != HttpStatus.ok) {
        throw HttpException('GitHub respondeu ${resposta.statusCode}');
      }
      return Lancamento.doJson(jsonDecode(corpo));
    } finally {
      cliente.close();
    }
  }

  /// Baixa e instala [lancamento]. Se o resultado for
  /// [FimDaInstalacao.reiniciar], quem chamou deve fechar o app.
  Future<FimDaInstalacao> instalar(Lancamento lancamento) async {
    final url = lancamento.arquivoPara(sistema);
    final sozinho = switch (sistema) {
      'windows' => url != null,
      'macos' => url != null && _pacoteDoMac() != null,
      'linux' => url != null && _instaladoPeloDeb(),
      _ => false,
    };
    if (!sozinho) return _abrirPagina(lancamento.pagina);

    final pasta = await Directory.systemTemp.createTemp('studybuddy');
    final arquivo = File(
      '${pasta.path}${Platform.pathSeparator}'
      '${arquivoDeAtualizacao[sistema]}',
    );
    await _baixar(Uri.parse(url!), arquivo);
    return switch (sistema) {
      'windows' => _instalarNoWindows(arquivo),
      'macos' => _instalarNoMac(arquivo, pasta),
      _ => _instalarNoLinux(arquivo, lancamento.pagina),
    };
  }

  Future<void> _baixar(Uri url, File destino) async {
    final cliente = HttpClient()..connectionTimeout = _limite;
    try {
      final pedido = await cliente.getUrl(url);
      pedido.headers.set(HttpHeaders.userAgentHeader, 'StudyBuddy');
      final resposta = await pedido.close();
      if (resposta.statusCode != HttpStatus.ok) {
        throw HttpException('Download respondeu ${resposta.statusCode}');
      }
      await resposta.pipe(destino.openWrite());
    } finally {
      cliente.close();
    }
  }

  /// O instalador fecha este app, troca os arquivos e abre a versão nova.
  Future<FimDaInstalacao> _instalarNoWindows(File instalador) async {
    await Process.start(instalador.path, const [
      '/SILENT',
      '/SUPPRESSMSGBOXES',
      '/NORESTART',
      '/CLOSEAPPLICATIONS',
    ], mode: ProcessStartMode.detached);
    return FimDaInstalacao.reiniciar;
  }

  /// O `.app` em execução, se dá para trocá-lo: dentro de um pacote e numa
  /// pasta em que o usuário pode escrever.
  String? _pacoteDoMac() {
    final macos = File(executavel).parent; // Contents/MacOS
    final pacote = macos.parent.parent;
    if (!pacote.path.endsWith('.app')) return null;
    final teste = File('${pacote.parent.path}/.studybuddy-teste-escrita');
    try {
      teste.writeAsStringSync('');
      teste.deleteSync();
      return pacote.path;
    } on FileSystemException {
      return null;
    }
  }

  /// Um script espera este app fechar, troca o `.app` e abre o novo. Se a
  /// troca falhar, o antigo volta para o lugar.
  Future<FimDaInstalacao> _instalarNoMac(File zip, Directory pasta) async {
    final extraido = Directory('${pasta.path}/novo');
    final ditto = await Process.run('/usr/bin/ditto', [
      '-x',
      '-k',
      zip.path,
      extraido.path,
    ]);
    if (ditto.exitCode != 0) {
      throw ProcessException('ditto', const [], '${ditto.stderr}');
    }
    final novo = extraido.listSync().whereType<Directory>().firstWhere(
      (d) => d.path.endsWith('.app'),
    );
    const script = r'''
while kill -0 "$1" 2>/dev/null; do sleep 0.5; done
rm -rf "$2.antigo"
if mv "$2" "$2.antigo"; then
  if mv "$3" "$2"; then rm -rf "$2.antigo"; else mv "$2.antigo" "$2"; fi
fi
/usr/bin/xattr -dr com.apple.quarantine "$2" 2>/dev/null
/usr/bin/open "$2"
''';
    await Process.start('/bin/sh', [
      '-c',
      script,
      'sh',
      '$pid',
      _pacoteDoMac()!,
      novo.path,
    ], mode: ProcessStartMode.detached);
    return FimDaInstalacao.reiniciar;
  }

  bool _instaladoPeloDeb() =>
      executavel.startsWith('/opt/studybuddy/') &&
      File('/usr/bin/pkexec').existsSync();

  /// Pede a senha pelo pkexec e instala o .deb. Sem permissão, abre a página.
  Future<FimDaInstalacao> _instalarNoLinux(File deb, String pagina) async {
    final apt = await Process.run('/usr/bin/pkexec', [
      'apt-get',
      'install',
      '-y',
      '--allow-downgrades',
      deb.path,
    ]);
    if (apt.exitCode != 0) return _abrirPagina(pagina);
    await Process.start(
      '/opt/studybuddy/studybuddy',
      const [],
      mode: ProcessStartMode.detached,
    );
    return FimDaInstalacao.reiniciar;
  }

  Future<FimDaInstalacao> _abrirPagina(String url) async {
    final (programa, argumentos) = switch (sistema) {
      'macos' => ('/usr/bin/open', [url]),
      'windows' => ('rundll32', ['url.dll,FileProtocolHandler', url]),
      _ => ('xdg-open', [url]),
    };
    await Process.start(programa, argumentos, mode: ProcessStartMode.detached);
    return FimDaInstalacao.abriuAPagina;
  }
}
