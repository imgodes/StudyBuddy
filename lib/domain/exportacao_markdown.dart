import 'aresta.dart';
import 'item.dart';
import 'roadmap.dart';

/// Escreve o roadmap no Markdown que `lerMarkdown` lê, para levá-lo a outro
/// computador:
///
/// ```markdown
/// # Certificação DCPT
/// - [ ] Pentest Profissional DESEC [curso]
///     > Anotações do curso
///     link: https://exemplo.com
///     requer: Lowlevel > Ponteiros em C
///     - [x] Web SQLi
///         - [x] Exploit SQLi teoria
/// ```
///
/// Leva a hierarquia, os tipos das fontes, o que foi concluído, as notas, os
/// links e as ligações, na ordem do app. Todo item abaixo do objetivo leva a
/// caixinha, marcada ou não: assim um título que comece com "[x]" não é
/// confundido com a marcação.
///
/// A sequência de estudos vem depois das fontes, com "##" para cada etapa e uma
/// linha numerada para cada passo. Etapas sem passos ficam de fora.
///
/// Cada ligação é escrita uma vez: o requisito no item que espera por ele, e o
/// relacionado no item de origem.
String escreverMarkdown(Roadmap roadmap) {
  final saida = StringBuffer();

  void escreverNota(String? nota, String recuo) {
    if (nota == null) return;
    for (final linha in nota.split('\n')) {
      saida.writeln(linha.trim().isEmpty ? '$recuo>' : '$recuo> $linha');
    }
  }

  void detalhes(Item item, String recuo) {
    escreverNota(item.nota, recuo);
    for (final link in item.links) {
      saida.writeln('${recuo}link: ${_umaLinha(link)}');
    }
    final requer = [
      for (final r in roadmap.requisitos(item.id)) _caminho(roadmap, r),
    ]..sort();
    for (final caminho in requer) {
      saida.writeln('${recuo}requer: $caminho');
    }
    final relacionados = [
      for (final a in roadmap.arestas)
        if (a.tipo == TipoAresta.relacionado && a.origem == item.id)
          _caminho(roadmap, roadmap.item(a.destino)),
    ]..sort();
    for (final caminho in relacionados) {
      saida.writeln('${recuo}relacionado: $caminho');
    }
  }

  void escrever(Item item, int nivel) {
    final caixa = item.status == Status.concluido ? '[x]' : '[ ]';
    final tipo = switch (item.tipoFonte) {
      final t? => ' [${t.rotulo.toLowerCase()}]',
      null => '',
    };
    saida.writeln('${_recuo(nivel)}- $caixa ${_umaLinha(item.titulo)}$tipo');
    detalhes(item, _recuo(nivel + 1));
    for (final filho in roadmap.filhos(item.id)) {
      escrever(filho, nivel + 1);
    }
  }

  for (final objetivo in roadmap.objetivos) {
    if (saida.isNotEmpty) saida.writeln();
    saida.writeln('# ${_umaLinha(objetivo.titulo)}');
    detalhes(objetivo, '');
    for (final fonte in roadmap.filhos(objetivo.id)) {
      escrever(fonte, 0);
    }
    for (final etapa in roadmap.etapasDe(objetivo.id)) {
      if (etapa.passos.isEmpty) continue;
      saida
        ..writeln()
        ..writeln('## ${_umaLinha(etapa.titulo)}');
      escreverNota(etapa.nota, '');
      for (final (i, passo) in etapa.passos.indexed) {
        final caminho = _caminho(
          roadmap,
          roadmap.item(passo.itemId),
          desdeAFonte: true,
        );
        saida.writeln(
          '${i + 1}. $caminho${passo.opcional ? ' (opcional)' : ''}',
        );
      }
    }
  }
  return saida.toString();
}

String _recuo(int nivel) => '    ' * nivel;

/// Uma quebra de linha no título quebraria a estrutura do arquivo.
String _umaLinha(String texto) => texto.replaceAll(RegExp(r'\s+'), ' ').trim();

/// Do objetivo até o item, com "\" e ">" dos títulos protegidos.
String _caminho(Roadmap roadmap, Item item, {bool desdeAFonte = false}) =>
    [...roadmap.ancestrais(item.id).skip(desdeAFonte ? 1 : 0), item]
        .map(
          (i) =>
              _umaLinha(i.titulo)
                  .replaceAll(r'\', r'\\')
                  .replaceAll('>', r'\>'),
        )
        .join(' > ');
