import 'aresta.dart';
import 'item.dart';
import 'roadmap.dart';
import 'sequencia.dart';

/// Um item lido do Markdown, ainda sem id.
final class ItemImportado {
  ItemImportado(this.titulo, {this.tipo, this.concluido = false});

  final String titulo;

  /// Só nas fontes.
  final TipoFonte? tipo;

  /// Marcado com "[x]" no arquivo.
  final bool concluido;
  final List<ItemImportado> filhos = [];
  final List<String> links = [];
  final List<LigacaoImportada> ligacoes = [];

  /// Só nos objetivos.
  final List<EtapaImportada> etapas = [];
  final List<String> _linhasDaNota = [];

  /// As linhas "> " logo abaixo do item, juntas.
  String? get nota {
    final texto = _linhasDaNota.join('\n').trim();
    return texto.isEmpty ? null : texto;
  }
}

/// Uma etapa da sequência: "## Título" e as linhas numeradas abaixo dela.
final class EtapaImportada {
  EtapaImportada(this.titulo, this.linha);

  final String titulo;
  final int linha;
  final List<PassoImportado> passos = [];
  final List<String> _linhasDaNota = [];

  String? get nota {
    final texto = _linhasDaNota.join('\n').trim();
    return texto.isEmpty ? null : texto;
  }
}

/// "1. K&R > Capítulo 1", com o caminho a partir da fonte.
final class PassoImportado {
  const PassoImportado(this.texto, this.linha);

  final String texto;
  final int linha;
}

/// Uma linha "requer:" ou "relacionado:" abaixo de um item.
final class LigacaoImportada {
  const LigacaoImportada(this.tipo, this.caminho, this.linha);

  /// Em requisito, o item de [caminho] vem antes do item que tem a linha.
  final TipoAresta tipo;

  /// Títulos do objetivo até o item ligado.
  final List<String> caminho;
  final int linha;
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
///
/// Abaixo de um item, com qualquer recuo, podem vir detalhes dele:
///
/// ```markdown
///     > Uma linha da nota
///     link: https://exemplo.com
///     requer: Certificação DCPT > Pentest Profissional DESEC > Web SQLi
///     relacionado: Lowlevel > Ponteiros em C
/// ```
///
/// O caminho vai do objetivo até o item ligado, separado por ">"; um ">"
/// dentro de um título é escrito "\>".
///
/// "##" abre uma etapa da sequência de estudos do objetivo. Cada linha
/// numerada é um passo, com o caminho a partir da fonte:
///
/// ```markdown
/// ## Bloco 1: Introdução
/// > Uma linha da nota
/// 1. Curso de C > O que é o curso
/// 2. K&R > Capítulo 1
/// 3. Manual de C > Capítulo 1 (opcional)
/// ```
///
/// O número em si não importa: vale a ordem das linhas.
///
/// O resto do arquivo é ignorado, e o que não se encaixa vira aviso.
LeituraMarkdown lerMarkdown(String texto) {
  final linhas = texto.replaceAll('\r\n', '\n').split('\n');
  final unidade = _unidadeDeRecuo(linhas);
  final objetivos = <ItemImportado>[];
  final avisos = <AvisoDeImportacao>[];
  // Último item aberto em cada nível: objetivo, fonte, módulo.
  final abertos = <ItemImportado?>[null, null, null];
  // Quem recebe as linhas de detalhe. Nulo depois de um item recusado, para
  // os detalhes dele não irem parar no item anterior.
  ItemImportado? ultimo;
  // Recebe os passos, e as notas enquanto não vier um item.
  EtapaImportada? etapa;
  var notaDaEtapa = false;

  for (final (i, linha) in linhas.indexed) {
    void avisar(String mensagem) {
      avisos.add(AvisoDeImportacao(i + 1, mensagem));
      ultimo = null;
      notaDaEtapa = false;
    }

    if (_titulo.firstMatch(linha) case final m?) {
      final hashes = m.group(1)!;
      final titulo = (m.group(2) ?? '').trim();
      if (hashes.length > 2) {
        avisar(
          '"$hashes" foi ignorado: use "#" para um objetivo e "##" para uma '
          'etapa.',
        );
      } else if (hashes.length == 2) {
        etapa = null;
        final objetivo = abertos[0];
        if (objetivo == null) {
          avisar('Etapa antes de qualquer objetivo ("#").');
        } else if (titulo.isEmpty) {
          avisar('Etapa sem título.');
        } else {
          objetivo.etapas.add(etapa = EtapaImportada(titulo, i + 1));
          ultimo = null;
          notaDaEtapa = true;
        }
      } else if (titulo.isEmpty) {
        avisar('Objetivo sem título.');
      } else {
        final objetivo = ultimo = ItemImportado(titulo);
        etapa = null;
        notaDaEtapa = false;
        objetivos.add(objetivo);
        abertos
          ..[0] = objetivo
          ..[1] = null
          ..[2] = null;
      }
      continue;
    }

    if (_linhaDeNota.firstMatch(linha) case final n?) {
      (notaDaEtapa ? etapa?._linhasDaNota : ultimo?._linhasDaNota)?.add(
        n.group(1)!.trimRight(),
      );
      continue;
    }

    if (_passo.firstMatch(linha) case final p? when etapa != null) {
      etapa.passos.add(PassoImportado(p.group(1)!.trim(), i + 1));
      continue;
    }

    if (_detalhe.firstMatch(linha) case final d?) {
      final chave = d.group(1)!.toLowerCase();
      final valor = d.group(2)!.trim();
      final item = ultimo;
      if (item == null) {
        avisar('"$chave:" sem item acima.');
        continue;
      }
      if (chave == 'link') {
        item.links.add(valor);
        continue;
      }
      final caminho = _lerCaminho(valor);
      if (caminho.any((parte) => parte.isEmpty)) {
        avisar('Caminho com um título vazio.');
        ultimo = item;
        continue;
      }
      item.ligacoes.add(
        LigacaoImportada(
          chave == 'requer' ? TipoAresta.requisito : TipoAresta.relacionado,
          caminho,
          i + 1,
        ),
      );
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
    notaDaEtapa = false;
    final item = ultimo = ItemImportado(
      titulo,
      tipo: tipo,
      concluido: concluido,
    );
    pai.filhos.add(item);
    for (var n = nivel + 1; n < abertos.length; n++) {
      abertos[n] = null;
    }
    if (nivel + 1 < abertos.length) abertos[nivel + 1] = item;
  }
  for (final objetivo in objetivos) {
    for (final vazia in objetivo.etapas.where((e) => e.passos.isEmpty)) {
      avisos.add(
        AvisoDeImportacao(
          vazia.linha,
          'Etapa "${vazia.titulo}" sem passos ("1. Fonte > Módulo").',
        ),
      );
    }
    objetivo.etapas.removeWhere((e) => e.passos.isEmpty);
  }
  avisos.sort((a, b) => a.linha.compareTo(b.linha));
  return LeituraMarkdown(objetivos, avisos);
}

final _titulo = RegExp(r'^(#{1,6})(?:\s+(.*))?$');
final _marcador = RegExp(r'^([ \t]*)[-*+]\s+(?:\[([ xX])\]\s+)?(.*)$');
final _tipoNoFim = RegExp(r'\[([^\[\]]+)\]\s*$');
final _linhaDeNota = RegExp(r'^\s*>\s?(.*)$');
bool _umContemOOutro(List<String> a, List<String> b) {
  for (var i = 0; i < a.length && i < b.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final _passo = RegExp(r'^\s*\d+[.)]\s+(\S.*)$');
final _opcional = RegExp(r'\s*\(opcional\)\s*$', caseSensitive: false);
final _detalhe = RegExp(
  r'^\s*(link|requer|relacionado)\s*:\s*(\S.*)$',
  caseSensitive: false,
);

/// "A > B \> C" vira ["A", "B > C"].
List<String> _lerCaminho(String texto) {
  final partes = <String>[];
  final atual = StringBuffer();
  for (var i = 0; i < texto.length; i++) {
    final c = texto[i];
    if (c == r'\' && i + 1 < texto.length) {
      atual.write(texto[++i]);
    } else if (c == '>') {
      partes.add(atual.toString().trim());
      atual.clear();
    } else {
      atual.write(c);
    }
  }
  return partes..add(atual.toString().trim());
}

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
    this.nota,
    this.links = const [],
    this.paiExistente,
    this.paiNovo,
  });

  final Nivel nivel;
  final String titulo;
  final TipoFonte? tipo;
  final bool concluido;
  final String? nota;
  final List<String> links;

  /// Id de um item que já está no roadmap.
  final int? paiExistente;

  /// Índice, na lista de passos, do pai criado nesta importação.
  final int? paiNovo;
}

/// Uma etapa a criar, ou uma que já existe e ganha passos no fim.
final class EtapaDoPlano {
  const EtapaDoPlano({
    required this.objetivoId,
    required this.titulo,
    required this.passos,
    this.nota,
    this.existente,
  });

  /// Como nas ligações, um id negativo aponta um passo da importação.
  final int objetivoId;
  final String titulo;
  final String? nota;
  final List<Passo> passos;
  final int? existente;
}

/// O que a importação vai criar, na ordem em que deve ser criado.
///
/// Itens com o mesmo título no mesmo lugar, ignorando maiúsculas e espaços,
/// são o mesmo item: o que já existe fica como está (nota e links incluídos)
/// e só recebe o que é novo: filhos e ligações. Assim dá para importar o
/// mesmo arquivo de novo depois de aumentá-lo.
final class PlanoDeImportacao {
  factory PlanoDeImportacao(Roadmap roadmap, LeituraMarkdown leitura) {
    final passos = <PassoDeImportacao>[];
    final porNivel = {for (final n in Nivel.values) n: 0};
    final destinos = <ItemImportado, _Destino>{};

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
              nota: lido.nota,
              links: lido.links,
              paiExistente: pai?.existente,
              paiNovo: pai?.novo,
            ),
          );
          porNivel[nivel] = porNivel[nivel]! + 1;
          destino = presentes[chave] = _Destino(novo: passos.length - 1);
        }
        destinos[lido] = destino;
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

    final raiz = _Destino.indexar(roadmap.objetivos);
    juntar(leitura.objetivos, Nivel.objetivo, raiz, null);

    // As ligações são conferidas num roadmap de faz de conta, com os itens
    // novos e as ligações já aceitas, para recusar ciclos de requisito.
    int idDe(_Destino d) => d.existente ?? _idNovo(d.novo!);
    var hipotese = Roadmap(
      itens: [
        ...roadmap.itens,
        for (final (i, p) in passos.indexed)
          Item(
            id: _idNovo(i),
            nivel: p.nivel,
            titulo: p.titulo,
            tipoFonte: p.tipo,
            paiId: switch (p.paiNovo) {
              final n? => _idNovo(n),
              null => p.paiExistente,
            },
          ),
      ],
      arestas: roadmap.arestas,
    );
    final ligacoes = <Aresta>[];
    final avisos = [...leitura.avisos];

    _Destino? achar(List<String> caminho) {
      var nivel = raiz;
      _Destino? achado;
      for (final parte in caminho) {
        achado = nivel[chaveDeTitulo(parte)];
        if (achado == null) return null;
        nivel = achado.filhos(roadmap);
      }
      return achado;
    }

    void ligar(ItemImportado lido) {
      for (final l in lido.ligacoes) {
        final alvo = achar(l.caminho);
        if (alvo == null) {
          avisos.add(
            AvisoDeImportacao(
              l.linha,
              '"${l.caminho.join(' > ')}" não foi encontrado.',
            ),
          );
          continue;
        }
        final dono = idDe(destinos[lido]!);
        final aresta = l.tipo == TipoAresta.requisito
            ? Aresta.requisito(idDe(alvo), dono)
            : Aresta.relacionado(dono, idDe(alvo));
        switch (hipotese.validarNovaAresta(aresta)) {
          case null:
            ligacoes.add(aresta);
            hipotese = Roadmap(
              itens: hipotese.itens,
              arestas: [...hipotese.arestas, aresta],
            );
          case ArestaDuplicada():
            break;
          case final erro:
            avisos.add(AvisoDeImportacao(l.linha, erro.mensagem));
        }
      }
      lido.filhos.forEach(ligar);
    }

    leitura.objetivos.forEach(ligar);

    final etapas = <EtapaDoPlano>[];
    for (final objetivo in leitura.objetivos) {
      final destino = destinos[objetivo]!;
      final atuais = {
        if (destino.existente case final id?)
          for (final e in roadmap.etapasDe(id)) chaveDeTitulo(e.titulo): e,
      };
      // A mesma etapa pode aparecer duas vezes no arquivo.
      final novas = <String, (EtapaImportada, List<Passo>)>{};
      final trechos = <String, List<List<String>>>{};
      for (final lida in objetivo.etapas) {
        final chave = chaveDeTitulo(lida.titulo);
        final (_, passos) = novas[chave] ??= (lida, []);
        final presentes = {
          ...?atuais[chave]?.passos.map((p) => p.itemId),
          ...passos.map((p) => p.itemId),
        };
        final caminhos = trechos[chave] ??= [
          for (final p in atuais[chave]?.passos ?? const <Passo>[])
            [
              for (final i in [
                ...roadmap.ancestrais(p.itemId),
                roadmap.item(p.itemId),
              ])
                chaveDeTitulo(i.titulo),
            ],
        ];
        for (final p in lida.passos) {
          List<String> partes(String texto) => [
            objetivo.titulo,
            ..._lerCaminho(texto),
          ];
          _Destino? alvo(String texto) => achar(partes(texto));
          // Um título pode terminar em "(opcional)": tenta como está antes.
          final direto = alvo(p.texto);
          final achado = direto ?? alvo(p.texto.replaceFirst(_opcional, ''));
          if (achado == null) {
            avisos.add(
              AvisoDeImportacao(p.linha, '"${p.texto}" não foi encontrado.'),
            );
            continue;
          }
          final id = idDe(achado);
          if (presentes.contains(id)) continue;
          final caminho = [
            for (final parte in partes(
              direto != null ? p.texto : p.texto.replaceFirst(_opcional, ''),
            ))
              chaveDeTitulo(parte),
          ];
          if (caminhos.any((c) => _umContemOOutro(c, caminho))) {
            avisos.add(
              AvisoDeImportacao(
                p.linha,
                '"${p.texto}" ficou de fora: a etapa já tem algo que o contém '
                'ou que está dentro dele.',
              ),
            );
            continue;
          }
          caminhos.add(caminho);
          if (presentes.add(id)) {
            passos.add(Passo(id, opcional: direto == null));
          }
        }
      }
      for (final MapEntry(key: chave, value: (lida, passos)) in novas.entries) {
        if (passos.isEmpty) continue;
        etapas.add(
          EtapaDoPlano(
            objetivoId: idDe(destino),
            titulo: lida.titulo,
            nota: lida.nota,
            passos: List.unmodifiable(passos),
            existente: atuais[chave]?.id,
          ),
        );
      }
    }
    avisos.sort((a, b) => a.linha.compareTo(b.linha));

    return PlanoDeImportacao._(
      List.unmodifiable(passos),
      Map.unmodifiable(porNivel),
      List.unmodifiable(ligacoes),
      List.unmodifiable(etapas),
      List.unmodifiable(avisos),
    );
  }

  const PlanoDeImportacao._(
    this.passos,
    this.novosPorNivel,
    this.ligacoes,
    this.etapas,
    this.avisos,
  );

  final List<PassoDeImportacao> passos;
  final Map<Nivel, int> novosPorNivel;

  /// Ligações novas. Um id negativo aponta um passo: -1 é o primeiro, -2 o
  /// segundo, e assim por diante.
  final List<Aresta> ligacoes;

  final List<EtapaDoPlano> etapas;

  /// Os da leitura, os das ligações recusadas e os dos passos não encontrados,
  /// pela ordem das linhas.
  final List<AvisoDeImportacao> avisos;

  bool get vazio => passos.isEmpty && ligacoes.isEmpty && etapas.isEmpty;

  /// O índice do passo a que um id negativo de [ligacoes] se refere.
  static int passoDoId(int id) => -id - 1;
}

int _idNovo(int indice) => -indice - 1;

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
