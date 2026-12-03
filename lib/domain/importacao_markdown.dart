import 'item.dart';
import 'roadmap.dart';

/// Um item lido do Markdown, ainda sem id.
final class ItemImportado {
  ItemImportado(this.titulo, {this.tipo, this.concluido = false});

  final String titulo;

  /// Só nas fontes.
  final TipoFonte? tipo;

  /// Marcado com "[x]" no arquivo.
  final bool concluido;
  final List<ItemImportado> filhos = [];
}

/// Linha que não entrou na importação, e por quê.
final class AvisoDeImportacao {
  const AvisoDeImportacao(this.linha, this.mensagem);

  /// Contada a partir de 1.
  final int linha;
  final String mensagem;

  @override
  String toString() => 'Linha $linha: $mensagem';
}

final class LeituraMarkdown {
  const LeituraMarkdown(this.objetivos, this.avisos);

  final List<ItemImportado> objetivos;
  final List<AvisoDeImportacao> avisos;
}

/// Lê um roadmap escrito em Markdown:
///
/// ```markdown
/// # Certificação DCPT
/// - Pentest Profissional DESEC [curso]
///     - Web SQLi
///         - Exploit SQLi teoria
/// ```
///
/// "#" abre um objetivo, "-" no começo da linha é uma fonte, e cada nível de
/// recuo desce um degrau: módulo, depois microtask. O recuo pode ser feito com
/// tab ou com espaços; com espaços, o menor recuo do arquivo vale um nível.
/// Uma fonte sem tipo vira curso. "[x]" logo após o "-" marca como concluído.
/// O resto do arquivo é ignorado, e o que não se encaixa vira aviso.
LeituraMarkdown lerMarkdown(String texto) {
  final linhas = texto.replaceAll('\r\n', '\n').split('\n');
  final unidade = _unidadeDeRecuo(linhas);
  final objetivos = <ItemImportado>[];
  final avisos = <AvisoDeImportacao>[];
  // Último item aberto em cada nível: objetivo, fonte, módulo.
  final abertos = <ItemImportado?>[null, null, null];

  for (final (i, linha) in linhas.indexed) {
    void avisar(String mensagem) =>
        avisos.add(AvisoDeImportacao(i + 1, mensagem));

    if (_titulo.firstMatch(linha) case final m?) {
      final hashes = m.group(1)!;
      final titulo = (m.group(2) ?? '').trim();
      if (hashes.length > 1) {
        avisar('"$hashes" foi ignorado: use "#" para um objetivo.');
      } else if (titulo.isEmpty) {
        avisar('Objetivo sem título.');
      } else {
        final objetivo = ItemImportado(titulo);
        objetivos.add(objetivo);
        abertos
          ..[0] = objetivo
          ..[1] = null
          ..[2] = null;
      }
      continue;
    }

    final m = _marcador.firstMatch(linha);
    if (m == null) continue;
    final recuo = _largura(m.group(1)!);
    if (recuo % unidade != 0) {
      avisar('Recuo diferente do resto do arquivo.');
      continue;
    }
    final nivel = recuo ~/ unidade;
    if (nivel > 2) {
      avisar('Recuo maior que o de uma microtask.');
      continue;
    }
    final pai = abertos[nivel];
    if (pai == null) {
      avisar(switch (nivel) {
        0 => 'Fonte antes de qualquer objetivo ("#").',
        1 => 'Módulo sem fonte acima.',
        _ => 'Microtask sem módulo acima.',
      });
      continue;
    }

    final concluido = (m.group(2) ?? ' ') != ' ';
    var titulo = m.group(3)!.trim();
    TipoFonte? tipo;
    if (nivel == 0) {
      tipo = TipoFonte.curso;
      if (_tipoNoFim.firstMatch(titulo) case final t?) {
        final lido = _tipoPorNome[_semAcento(t.group(1)!.toLowerCase())];
        if (lido == null) {
          avisar('Tipo "${t.group(1)}" desconhecido; entrou como curso.');
        } else {
          tipo = lido;
          titulo = titulo.substring(0, t.start).trim();
        }
      }
    }
    if (titulo.isEmpty) {
      avisar('Item sem título.');
      continue;
    }
    final item = ItemImportado(titulo, tipo: tipo, concluido: concluido);
    pai.filhos.add(item);
    for (var n = nivel + 1; n < abertos.length; n++) {
      abertos[n] = null;
    }
    if (nivel + 1 < abertos.length) abertos[nivel + 1] = item;
  }
  return LeituraMarkdown(objetivos, avisos);
}

final _titulo = RegExp(r'^(#{1,6})(?:\s+(.*))?$');
final _marcador = RegExp(r'^([ \t]*)[-*+]\s+(?:\[([ xX])\]\s+)?(.*)$');
final _tipoNoFim = RegExp(r'\[([^\[\]]+)\]\s*$');

final _tipoPorNome = {
  for (final tipo in TipoFonte.values)
    _semAcento(tipo.rotulo.toLowerCase()): tipo,
};

String _semAcento(String texto) => texto
    .replaceAll(RegExp('[áàâã]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ç', 'c');

/// Um tab vale 4 espaços.
int _largura(String recuo) =>
    recuo.split('').fold(0, (soma, c) => soma + (c == '\t' ? 4 : 1));

/// Menor recuo positivo entre os itens, ou 4 se não houver.
int _unidadeDeRecuo(List<String> linhas) {
  var menor = 0;
  for (final linha in linhas) {
    final recuo = _largura(_marcador.firstMatch(linha)?.group(1) ?? '');
    if (recuo > 0 && (menor == 0 || recuo < menor)) menor = recuo;
  }
  return menor == 0 ? 4 : menor;
}

/// Um item a criar. O pai é um item que já existe ou um passo anterior.
final class PassoDeImportacao {
  const PassoDeImportacao({
    required this.nivel,
    required this.titulo,
    this.tipo,
    this.concluido = false,
    this.paiExistente,
    this.paiNovo,
  });

  final Nivel nivel;
  final String titulo;
  final TipoFonte? tipo;
  final bool concluido;

  /// Id de um item que já está no roadmap.
  final int? paiExistente;

  /// Índice, na lista de passos, do pai criado nesta importação.
  final int? paiNovo;
}

/// O que a importação vai criar, na ordem em que deve ser criado.
///
/// Itens com o mesmo título no mesmo lugar, ignorando maiúsculas e espaços,
/// são o mesmo item: o que já existe fica como está e só recebe o que é novo.
/// Assim dá para importar o mesmo arquivo de novo depois de aumentá-lo.
final class PlanoDeImportacao {
  factory PlanoDeImportacao(Roadmap roadmap, LeituraMarkdown leitura) {
    final passos = <PassoDeImportacao>[];
    final porNivel = {for (final n in Nivel.values) n: 0};

    void juntar(
      List<ItemImportado> lidos,
      Nivel nivel,
      Map<String, _Destino> presentes,
      _Destino? pai,
    ) {
      for (final lido in lidos) {
        final chave = chaveDeTitulo(lido.titulo);
        var destino = presentes[chave];
        if (destino == null) {
          passos.add(
            PassoDeImportacao(
              nivel: nivel,
              titulo: lido.titulo,
              tipo: lido.tipo,
              concluido: lido.concluido,
              paiExistente: pai?.existente,
              paiNovo: pai?.novo,
            ),
          );
          porNivel[nivel] = porNivel[nivel]! + 1;
          destino = presentes[chave] = _Destino(novo: passos.length - 1);
        }
        if (nivel.index + 1 < Nivel.values.length) {
          juntar(
            lido.filhos,
            Nivel.values[nivel.index + 1],
            destino.filhos(roadmap),
            destino,
          );
        }
      }
    }

    juntar(
      leitura.objetivos,
      Nivel.objetivo,
      _Destino.indexar(roadmap.objetivos),
      null,
    );
    return PlanoDeImportacao._(
      List.unmodifiable(passos),
      Map.unmodifiable(porNivel),
    );
  }

  const PlanoDeImportacao._(this.passos, this.novosPorNivel);

  final List<PassoDeImportacao> passos;
  final Map<Nivel, int> novosPorNivel;

  bool get vazio => passos.isEmpty;
}

/// Título comparável: sem diferença de maiúsculas, acentos e espaços extras.
String chaveDeTitulo(String titulo) =>
    _semAcento(titulo.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' '));

/// Onde os filhos de um item lido vão parar: num item existente ou num novo.
final class _Destino {
  _Destino({this.existente, this.novo});

  static Map<String, _Destino> indexar(Iterable<Item> itens) => {
    for (final item in itens)
      chaveDeTitulo(item.titulo): _Destino(existente: item.id),
  };

  final int? existente;
  final int? novo;
  Map<String, _Destino>? _filhos;

  Map<String, _Destino> filhos(Roadmap roadmap) =>
      _filhos ??= switch (existente) {
        final id? => indexar(roadmap.filhos(id)),
        null => {},
      };
}
