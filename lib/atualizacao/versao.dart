/// Versão no formato X.Y.Z, com ou sem o "v" das tags.
final class Versao implements Comparable<Versao> {
  const Versao(this.maior, this.menor, this.correcao);

  final int maior;
  final int menor;
  final int correcao;

  /// Nulo se o texto não for uma versão estável, como "dev" ou "1.2.0-beta".
  static Versao? ler(String texto) {
    final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)$').firstMatch(texto.trim());
    if (m == null) return null;
    return Versao(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }

  @override
  int compareTo(Versao outra) => maior != outra.maior
      ? maior.compareTo(outra.maior)
      : menor != outra.menor
      ? menor.compareTo(outra.menor)
      : correcao.compareTo(outra.correcao);

  bool maisNovaQue(Versao outra) => compareTo(outra) > 0;

  @override
  bool operator ==(Object other) => other is Versao && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(maior, menor, correcao);

  @override
  String toString() => '$maior.$menor.$correcao';
}

/// Uma versão publicada nos Releases do GitHub.
final class Lancamento {
  const Lancamento({
    required this.versao,
    required this.pagina,
    required this.arquivos,
  });

  /// Lê a resposta de `releases/latest` da API do GitHub.
  static Lancamento? doJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final versao = Versao.ler(json['tag_name'] as String? ?? '');
    final pagina = json['html_url'];
    if (versao == null || pagina is! String) return null;
    final arquivos = <String, String>{};
    for (final a in json['assets'] as List<Object?>? ?? const []) {
      if (a case {
        'name': final String nome,
        'browser_download_url': final String url,
      }) {
        arquivos[nome] = url;
      }
    }
    return Lancamento(versao: versao, pagina: pagina, arquivos: arquivos);
  }

  final Versao versao;

  /// Página do Release, para quem preferir baixar à mão.
  final String pagina;

  /// Nome do arquivo para o endereço de download.
  final Map<String, String> arquivos;

  /// O arquivo que atualiza o app em cada sistema.
  String? arquivoPara(String sistema) =>
      arquivos[arquivoDeAtualizacao[sistema]];
}

/// Nomes fixos dos arquivos publicados, usados também pelo workflow.
const arquivoDeAtualizacao = {
  'macos': 'StudyBuddy-macos.zip',
  'windows': 'StudyBuddy-windows-x64-setup.exe',
  'linux': 'StudyBuddy-linux-x64.deb',
};
