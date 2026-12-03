import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

import 'apoio.dart';

void main() {
  List<String> arvore(LeituraMarkdown leitura) => [
    for (final o in leitura.objetivos) ...[
      '# ${o.titulo}',
      for (final f in o.filhos) ...[
        '- ${f.titulo} [${f.tipo!.name}]${f.concluido ? ' x' : ''}',
        for (final m in f.filhos) ...[
          '  - ${m.titulo}${m.concluido ? ' x' : ''}',
          for (final t in m.filhos)
            '    - ${t.titulo}${t.concluido ? ' x' : ''}',
        ],
      ],
    ],
  ];

  group('leitura', () {
    test('o exemplo com tabs', () {
      final l = lerMarkdown(
        '# Certificação DCPT\n'
        '- Pentest Profissional DESEC [curso]\n'
        '\t- Web SQLi\n'
        '\t\t- Exploit SQLi teoria\n',
      );
      expect(arvore(l), [
        '# Certificação DCPT',
        '- Pentest Profissional DESEC [curso]',
        '  - Web SQLi',
        '    - Exploit SQLi teoria',
      ]);
      expect(l.avisos, isEmpty);
    });

    for (final (nome, recuo) in [
      ('2 espaços', '  '),
      ('4 espaços', '    '),
      ('tab', '\t'),
    ]) {
      test('recuo com $nome', () {
        final l = lerMarkdown(
          '# P\n- F\n$recuo- M\n$recuo$recuo- T\n$recuo- M2\n- F2 [livro]\n',
        );
        expect(arvore(l), [
          '# P',
          '- F [curso]',
          '  - M',
          '    - T',
          '  - M2',
          '- F2 [livro]',
        ]);
      });
    }

    test('tipos sem diferença de maiúscula e acento, e no fim do título', () {
      final l = lerMarkdown(
        '# P\n- A [Livro]\n- B [ARTIGO]\n- C [projeto]\n- D [Curso]\n'
        '- [Livro] E\n- Sem tipo\n',
      );
      expect(l.objetivos.single.filhos.map((f) => (f.titulo, f.tipo)), [
        ('A', TipoFonte.livro),
        ('B', TipoFonte.artigo),
        ('C', TipoFonte.projeto),
        ('D', TipoFonte.curso),
        ('[Livro] E', TipoFonte.curso),
        ('Sem tipo', TipoFonte.curso),
      ]);
    });

    test('tipo desconhecido vira curso e avisa', () {
      final l = lerMarkdown('# P\n- Vídeo do YouTube [video]\n');
      final fonte = l.objetivos.single.filhos.single;
      expect(
        (fonte.titulo, fonte.tipo),
        ('Vídeo do YouTube [video]', TipoFonte.curso),
      );
      expect(l.avisos.single.linha, 2);
      expect(l.avisos.single.mensagem, contains('"video" desconhecido'));
    });

    test('caixa marcada conclui, vazia não', () {
      final l = lerMarkdown(
        '# P\n- [x] Livro [livro]\n  - [ ] Cap 1\n  - [X] Cap 2\n    - [x] Ler\n',
      );
      expect(arvore(l), [
        '# P',
        '- Livro [livro] x',
        '  - Cap 1',
        '  - Cap 2 x',
        '    - Ler x',
      ]);
    });

    test('aceita * e + como marcador e CRLF do Windows', () {
      final l = lerMarkdown('# P\r\n* F\r\n  + M\r\n');
      expect(arvore(l), ['# P', '- F [curso]', '  - M']);
    });

    test('vários projetos, e texto solto é ignorado sem aviso', () {
      final l = lerMarkdown(
        'Meu plano de estudos\n\n# A\nalgum texto\n- F1\n\n# B\n- F2\n',
      );
      expect(arvore(l), ['# A', '- F1 [curso]', '# B', '- F2 [curso]']);
      expect(l.avisos, isEmpty);
    });

    test('o que não se encaixa vira aviso com a linha', () {
      final l = lerMarkdown(
        '- Antes do projeto\n'
        '# P\n'
        '  - Módulo sem fonte\n'
        '- F\n'
        '    - Microtask sem módulo\n'
        '  - M\n'
        '      - Fundo demais\n'
        '   - Recuo torto\n'
        '## Subtítulo\n'
        '#\n'
        '- \n',
      );
      expect(arvore(l), ['# P', '- F [curso]', '  - M']);
      expect([for (final a in l.avisos) a.linha], [1, 3, 5, 7, 8, 9, 10, 11]);
      expect(l.avisos.first.toString(), startsWith('Linha 1: Fonte antes'));
    });

    test('arquivo vazio', () {
      final l = lerMarkdown('');
      expect(l.objetivos, isEmpty);
      expect(l.avisos, isEmpty);
    });
  });

  group('plano', () {
    final atual = Roadmap(
      itens: [objetivo(1), fonte(2, 1), modulo(3, 2), microtask(4, 3)],
    );
    // Títulos dos itens de apoio: "Objetivo 1", "Fonte 2", "Módulo 3"...

    List<(Nivel, String, int?, int?)> passos(PlanoDeImportacao p) => [
      for (final s in p.passos) (s.nivel, s.titulo, s.paiExistente, s.paiNovo),
    ];

    test('tudo novo, com pais apontando para passos anteriores', () {
      final p = PlanoDeImportacao(
        atual,
        lerMarkdown('# Novo\n- F\n  - M\n    - T\n- G\n'),
      );
      expect(passos(p), [
        (Nivel.objetivo, 'Novo', null, null),
        (Nivel.fonte, 'F', null, 0),
        (Nivel.modulo, 'M', null, 1),
        (Nivel.microtask, 'T', null, 2),
        (Nivel.fonte, 'G', null, 0),
      ]);
      expect(p.novosPorNivel, {
        Nivel.objetivo: 1,
        Nivel.fonte: 2,
        Nivel.modulo: 1,
        Nivel.microtask: 1,
      });
    });

    test('junta no que já existe, ignorando maiúsculas e espaços', () {
      final p = PlanoDeImportacao(
        atual,
        lerMarkdown(
          '#  objetivo 1\n- FONTE  2\n  - módulo 3\n    - Microtask 4\n'
          '    - Nova\n  - Outro\n',
        ),
      );
      expect(passos(p), [
        (Nivel.microtask, 'Nova', 3, null),
        (Nivel.modulo, 'Outro', 2, null),
      ]);
    });

    test('importar o mesmo arquivo de novo não cria nada', () {
      final p = PlanoDeImportacao(
        atual,
        lerMarkdown('# Objetivo 1\n- Fonte 2\n  - Módulo 3\n'),
      );
      expect(p.vazio, isTrue);
    });

    test('repetidos dentro do arquivo viram um só', () {
      final p = PlanoDeImportacao(
        Roadmap(),
        lerMarkdown('# P\n- F\n  - M1\n# p\n- f\n  - M2\n'),
      );
      expect(passos(p), [
        (Nivel.objetivo, 'P', null, null),
        (Nivel.fonte, 'F', null, 0),
        (Nivel.modulo, 'M1', null, 1),
        (Nivel.modulo, 'M2', null, 1),
      ]);
    });

    test('mesmo título em lugares diferentes são itens diferentes', () {
      final p = PlanoDeImportacao(atual, lerMarkdown('# Outro\n- Fonte 2\n'));
      expect(passos(p).map((s) => s.$2), ['Outro', 'Fonte 2']);
    });
  });
}
