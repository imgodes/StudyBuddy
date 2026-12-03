import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  test('escreve a hierarquia, os tipos e o que foi concluído', () {
    final r = Roadmap(
      itens: [
        objetivo(1),
        Item(id: 9, nivel: Nivel.objetivo, titulo: 'Sem fontes', ordem: 1),
        fonte(2, 1),
        Item(
          id: 5,
          paiId: 1,
          nivel: Nivel.fonte,
          tipoFonte: TipoFonte.artigo,
          titulo: 'Leitura',
          status: Status.concluido,
          ordem: 1,
        ),
        modulo(3, 2),
        microtask(4, 3, status: Status.concluido),
        microtask(6, 3, status: Status.emAndamento),
      ],
    );
    expect(
      escreverMarkdown(r),
      '# Objetivo 1\n'
      '- [ ] Fonte 2 [curso]\n'
      '    - [ ] Módulo 3\n'
      '        - [x] Microtask 4\n'
      '        - [ ] Microtask 6\n'
      '- [x] Leitura [artigo]\n'
      '\n'
      '# Sem fontes\n',
    );
  });

  test('escreve notas, links e cada ligação uma vez', () {
    final r = Roadmap(
      itens: [
        Item(
          id: 1,
          nivel: Nivel.objetivo,
          titulo: 'Objetivo 1',
          nota: 'Meta do ano',
        ),
        Item(
          id: 2,
          paiId: 1,
          nivel: Nivel.fonte,
          tipoFonte: TipoFonte.curso,
          titulo: 'Fonte > 2',
          nota: 'Linha 1\n\nLinha 3',
          links: ['https://a.com', 'https://b.com'],
        ),
        modulo(3, 2),
        fonte(4, 1, ordem: 1),
      ],
      arestas: [const Aresta.requisito(3, 4), const Aresta.relacionado(4, 2)],
    );
    expect(
      escreverMarkdown(r),
      '# Objetivo 1\n'
      '> Meta do ano\n'
      '- [ ] Fonte > 2 [curso]\n'
      '    > Linha 1\n'
      '    >\n'
      '    > Linha 3\n'
      '    link: https://a.com\n'
      '    link: https://b.com\n'
      '    - [ ] Módulo 3\n'
      '- [ ] Fonte 4 [curso]\n'
      '    requer: Objetivo 1 > Fonte \\> 2 > Módulo 3\n'
      '    relacionado: Objetivo 1 > Fonte \\> 2\n',
    );

    final leitura = lerMarkdown(escreverMarkdown(r));
    expect(leitura.avisos, isEmpty);
    final copia = PlanoDeImportacao(Roadmap(), leitura);
    expect(copia.avisos, isEmpty);
    expect(copia.passos[1].nota, 'Linha 1\n\nLinha 3');
    expect(copia.ligacoes, [
      const Aresta.requisito(-3, -4),
      const Aresta.relacionado(-4, -2),
    ]);
  });

  test('roadmap vazio', () {
    expect(escreverMarkdown(Roadmap()), '');
  });

  test('o que foi exportado volta igual pela importação', () {
    final r = Roadmap(
      itens: [
        Item(id: 1, nivel: Nivel.objetivo, titulo: '#hashtag no começo'),
        Item(
          id: 2,
          paiId: 1,
          nivel: Nivel.fonte,
          tipoFonte: TipoFonte.livro,
          titulo: 'Termina com colchete [vídeo]',
        ),
        Item(
          id: 3,
          paiId: 1,
          nivel: Nivel.fonte,
          tipoFonte: TipoFonte.projeto,
          titulo: 'Título\ncom quebra',
          ordem: 1,
        ),
        Item(id: 4, paiId: 2, nivel: Nivel.modulo, titulo: '[x] não marcado'),
        Item(
          id: 5,
          paiId: 4,
          nivel: Nivel.microtask,
          titulo: '- começa com traço',
          status: Status.concluido,
        ),
        Item(id: 6, paiId: 4, nivel: Nivel.microtask, titulo: '[ ] caixa'),
      ],
    );
    final leitura = lerMarkdown(escreverMarkdown(r));
    expect(leitura.avisos, isEmpty);

    final o = leitura.objetivos.single;
    expect(o.titulo, '#hashtag no começo');
    expect(
      [for (final f in o.filhos) (f.titulo, f.tipo, f.concluido)],
      [
        ('Termina com colchete [vídeo]', TipoFonte.livro, false),
        ('Título com quebra', TipoFonte.projeto, false),
      ],
    );
    final m = o.filhos.first.filhos.single;
    expect((m.titulo, m.concluido), ('[x] não marcado', false));
    expect(
      [for (final t in m.filhos) (t.titulo, t.concluido)],
      [('- começa com traço', true), ('[ ] caixa', false)],
    );

    expect(PlanoDeImportacao(r, leitura).vazio, isTrue);
  });
}
