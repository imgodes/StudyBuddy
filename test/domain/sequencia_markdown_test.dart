import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  const arquivo =
      '# C do zero\n'
      '- Curso de C [curso]\n'
      '    - Aula 1\n'
      '    - Aula 2\n'
      '- K&R [livro]\n'
      '    - Capítulo 1\n'
      '    - Extra (opcional)\n'
      '\n'
      '## Bloco 1\n'
      '> Sem pressa.\n'
      '1. Curso de C > Aula 1\n'
      '1. K&R > Capítulo 1 (opcional)\n'
      '7) K&R > Extra (opcional)\n'
      '## Bloco 2\n'
      '1. Curso de C > Aula 2\n'
      '2. K&R > Capítulo 1\n';

  PlanoDeImportacao planejar(String texto, [Roadmap? roadmap]) =>
      PlanoDeImportacao(roadmap ?? Roadmap(), lerMarkdown(texto));

  test('lê etapas, notas e passos na ordem das linhas', () {
    final p = planejar(arquivo);
    expect(p.avisos, isEmpty);
    // Passos da importação: 0 objetivo, 1 curso, 2-3 aulas, 4 livro, 5-6.
    expect(p.etapas.map((e) => (e.objetivoId, e.titulo, e.nota)), [
      (-1, 'Bloco 1', 'Sem pressa.'),
      (-1, 'Bloco 2', null),
    ]);
    expect(p.etapas.first.passos, const [
      Passo(-3),
      Passo(-6, opcional: true),
      // "(opcional)" faz parte deste título.
      Passo(-7),
    ]);
    expect(p.etapas.last.passos, const [Passo(-4), Passo(-6)]);
  });

  test('o que não existe, etapa solta e etapa vazia viram aviso', () {
    final p = planejar(
      '## Solta\n'
      '# A\n'
      '- F\n'
      '## Vazia\n'
      '## Etapa\n'
      '1. F\n'
      '2. F\n'
      '3. F > Não existe\n',
    );
    expect(p.avisos.map((a) => a.linha), [1, 4, 8]);
    expect(p.etapas.single.passos, const [Passo(-2)]);
  });

  test('módulo e fonte dele não entram na mesma etapa', () {
    const base = '# A\n- F\n    - M\n    - N\n';
    final p = planejar('$base## E\n1. F > M\n2. F\n3. F > N\n## G\n1. F\n');
    expect(p.avisos.map((a) => a.linha), [7]);
    expect(p.etapas.map((e) => e.passos), const [
      [Passo(-3), Passo(-4)],
      [Passo(-2)],
    ]);

    // Vale também para o que já estava na etapa.
    final r = Roadmap(
      itens: [objetivo(1), fonte(2, 1), modulo(3, 2)],
      etapas: [
        Etapa(id: 1, objetivoId: 1, titulo: 'E', passos: const [Passo(3)]),
      ],
    );
    final outra = planejar('# Objetivo 1\n## E\n1. Fonte 2\n', r);
    expect(outra.avisos.single.linha, 3);
    expect(outra.vazio, isTrue);
  });

  test('números fora de uma etapa continuam ignorados', () {
    final p = planejar('# A\n1. qualquer coisa\n- F\n');
    expect(p.avisos, isEmpty);
    expect(p.etapas, isEmpty);
  });

  test('importar de novo só acrescenta os passos que faltam', () {
    final r = Roadmap(
      itens: [objetivo(1), fonte(2, 1), modulo(3, 2), modulo(4, 2)],
      etapas: [
        Etapa(id: 7, objetivoId: 1, titulo: 'Bloco', passos: const [Passo(3)]),
      ],
    );
    const antes = '# Objetivo 1\n## Bloco\n1. Fonte 2 > Módulo 3\n';
    expect(planejar(antes, r).vazio, isTrue);
    final novo = planejar('${antes}2. Fonte 2 > Módulo 4\n', r).etapas.single;
    expect((novo.existente, novo.objetivoId), (7, 1));
    expect(novo.passos, const [Passo(4)]);
  });

  test('o que se exporta, se importa igual', () {
    final r = Roadmap(
      itens: [
        objetivo(1),
        fonte(2, 1),
        modulo(3, 2),
        Item(id: 4, paiId: 2, nivel: Nivel.modulo, titulo: r'a > b \ c'),
      ],
      etapas: [
        Etapa(
          id: 1,
          objetivoId: 1,
          titulo: 'Bloco 1',
          nota: 'Linha 1\n\nLinha 2',
          passos: const [Passo(4, opcional: true), Passo(3)],
        ),
      ],
    );
    final texto = escreverMarkdown(r);
    expect(
      texto,
      endsWith(
        '\n## Bloco 1\n> Linha 1\n>\n> Linha 2\n'
        '1. Fonte 2 > a \\> b \\\\ c (opcional)\n'
        '2. Fonte 2 > Módulo 3\n',
      ),
    );
    final copia = planejar(texto);
    expect(copia.avisos, isEmpty);
    expect(copia.etapas.single.nota, 'Linha 1\n\nLinha 2');
    expect(copia.etapas.single.passos, const [
      Passo(-4, opcional: true),
      Passo(-3),
    ]);
    expect(planejar(texto, r).vazio, isTrue);
  });
}
