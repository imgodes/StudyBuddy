import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studybuddy/atualizacao/atualizador.dart';
import 'package:studybuddy/atualizacao/versao.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:studybuddy/main.dart';
import 'package:studybuddy/ui/estado/atualizacao.dart';
import 'package:studybuddy/ui/estado/providers.dart';

import 'apoio_ui.dart';

void main() {
  void telas(String nome, Future<void> Function(AppDeTeste app) corpo) =>
      testWidgets(nome, (t) async {
        final app = await AppDeTeste.abrir(t);
        await corpo(app);
        await app.fechar();
      });

  testWidgets('explica quando o banco não abre', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          roadmapProvider.overrideWith(
            (ref) => Stream.error(StateError('arquivo em uso')),
          ),
        ],
        child: const StudyBuddyApp(),
      ),
    );
    await t.pump();
    expect(find.textContaining('Não foi possível abrir'), findsOneWidget);
  });

  group('Semana', () {
    telas('mostra os dias, a capacidade e as sugestões', (app) async {
      expect(find.text('Esta semana'), findsOneWidget);
      expect(find.text('30 nov a 6 dez'), findsOneWidget);
      expect(find.text('Seg 30'), findsOneWidget);
      expect(find.text('Livre'), findsNWidgets(2));
      expect(find.text('Descanso'), findsOneWidget);
      expect(find.text('Veio da semana passada'), findsOneWidget);
      expect(find.textContaining('4 de 5 itens.'), findsOneWidget);
      expect(
        find.textContaining('3 de 8 módulos · em pausa há 6 semanas'),
        findsOneWidget,
      );
    });

    telas('adicionar um disponível atualiza a capacidade', (app) async {
      await app.clicar(
        find
            .byWidgetPredicate(
              (w) =>
                  w is IconButton &&
                  (w.tooltip ?? '').startsWith('Adicionar ') &&
                  w.tooltip!.endsWith(' a esta semana'),
            )
            .first,
      );
      expect(find.textContaining('5 de 5 itens.'), findsOneWidget);
      expect(find.text('Sem dia'), findsOneWidget);
    });

    telas('trazer de volta o que estava em pausa', (app) async {
      await app.clicarEm('Trazer para esta semana');
      expect(find.text('Retomar quando quiser'), findsNothing);
      expect(
        (await app.roadmap()).status((await app.item('Memória')).id),
        Status.emAndamento,
      );
    });

    telas('menu conclui o item e planeja outro dia', (app) async {
      await app.clicar(
        find.byTooltip('Opções de Smashing the Stack for Fun and Profit'),
      );
      await app.clicarEm('Marcar como concluído');
      const titulo = 'Smashing the Stack for Fun and Profit';
      expect((await app.item(titulo)).status, Status.concluido);
      expect(find.text('Concluído'), findsOneWidget);

      await app.clicar(find.byTooltip('Opções de Computer Systems'));
      await app.clicarEm('Escolher dias');
      await app.clicarEm('Sex 4');
      await app.clicarEm('Salvar');
      expect((await app.item('Computer Systems')).dias, [DiaSemana.sexta]);
      expect(find.text('Veio da semana passada'), findsNothing);
      expect(find.text('Computer Systems'), findsOneWidget);

      // Mais um dia: o item aparece nos dois.
      await app.clicar(find.byTooltip('Opções de Computer Systems').first);
      await app.clicarEm('Escolher dias');
      expect(find.text('Dias escolhidos: Sex.'), findsOneWidget);
      await app.clicarEm('Seg 30');
      expect(find.text('Dias escolhidos: Seg e Sex.'), findsOneWidget);
      await app.clicarEm('Salvar');
      expect((await app.item('Computer Systems')).dias, [
        DiaSemana.segunda,
        DiaSemana.sexta,
      ]);
      expect(find.text('Computer Systems'), findsNWidgets(2));
    });

    telas('navega entre semanas e volta', (app) async {
      await app.clicar(find.byTooltip('Próxima semana'));
      expect(find.text('Semana de 7 a 13 dez'), findsOneWidget);
      expect(find.textContaining('0 de 5'), findsOneWidget);
      await app.clicarEm('Voltar para esta semana');
      await app.clicar(find.byTooltip('Semana anterior'));
      expect(find.text('Planejar semana'), findsNothing);
      expect(find.text('Computer Systems'), findsOneWidget);
    });

    telas('planejar semana lista o disponível e o que está em pausa', (
      app,
    ) async {
      await app.clicarEm('Planejar semana');
      expect(find.text('Em pausa'), findsOneWidget);
      await app.clicar(
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.text('Adicionar'),
            )
            .first,
      );
      expect(find.text('5 de 5 itens sugeridos.'), findsOneWidget);
      await app.clicarEm('Pronto');
      expect(find.byType(AlertDialog), findsNothing);
    });

    telas('planejar semana escolhe os dias, tira e devolve a pausa', (
      app,
    ) async {
      Finder naLinha(String titulo, Type tipo, String texto) => find.descendant(
        of: find.byKey(ValueKey(app.ids[titulo]!)),
        matching: find.widgetWithText(tipo, texto),
      );
      await app.lerIds();
      final antes = await app.item('Memória');
      expect(antes.status, Status.emPausa);

      await app.clicarEm('Planejar semana');
      await app.clicar(naLinha('Memória', OutlinedButton, 'Adicionar'));
      await app.clicar(naLinha('Memória', FilterChip, 'Qui 3'));
      await app.clicar(naLinha('Memória', FilterChip, 'Ter 1'));
      var item = await app.item('Memória');
      expect(item.dias, [DiaSemana.terca, DiaSemana.quinta]);
      expect(item.status, Status.emAndamento);
      await app.clicar(naLinha('Memória', FilterChip, 'Ter 1'));
      expect((await app.item('Memória')).dias, [DiaSemana.quinta]);

      await app.clicar(naLinha('Memória', TextButton, 'Tirar'));
      item = await app.item('Memória');
      expect(item.status, Status.emPausa);
      expect(item.semanaPlanejada, antes.semanaPlanejada);
      expect(item.ultimaAtividade, antes.ultimaAtividade);
      expect(naLinha('Memória', OutlinedButton, 'Adicionar'), findsOneWidget);
    });

    telas('planejar semana busca em todo o roadmap', (app) async {
      await app.clicarEm('Planejar semana');
      await app.t.enterText(find.byType(TextField), 'active dir');
      await app.assentar();
      expect(find.text('Active Directory'), findsWidgets);
      expect(find.text('Em pausa'), findsNothing);
      await app.t.enterText(find.byType(TextField), 'zzz');
      await app.assentar();
      expect(find.text('Nada encontrado.'), findsOneWidget);
    });

    telas('o + avisa o que entrou e dá para desfazer', (app) async {
      await app.clicar(
        find
            .byWidgetPredicate(
              (w) =>
                  w is IconButton &&
                  (w.tooltip ?? '').endsWith(' a esta semana'),
            )
            .first,
      );
      expect(find.textContaining('entrou na semana.'), findsOneWidget);
      expect(find.textContaining('5 de 5 itens.'), findsOneWidget);
      await app.clicarEm('Desfazer');
      expect(find.textContaining('4 de 5 itens.'), findsOneWidget);
    });
  });

  telas('clicar no cabeçalho da fonte abre e recolhe', (app) async {
    await app.clicarEm('Objetivos');
    await app.clicarEm('Lowlevel');
    // Uma fonte já vem aberta; o botão de adicionar só existe nela.
    final aberta = find.textContaining('Adicionar módulo');
    final recolher = find.byIcon(Icons.expand_less);
    expect(aberta, findsOneWidget);

    await app.clicar(recolher);
    expect(recolher, findsNothing);
    expect(aberta, findsNothing);

    await app.clicarEm('Ponteiros em C');
    expect(recolher, findsOneWidget);
    expect(aberta, findsOneWidget);
    await app.clicarEm('Requisitos de Ponteiros em C');
    expect(recolher, findsOneWidget);
    await app.clicar(find.text('Ponteiros em C').first);
    expect(recolher, findsNothing);
  });

  group('Roadmap', () {
    telas('mostra as trilhas com todas as fontes e estados em texto', (
      app,
    ) async {
      await app.clicarEm('Roadmap');
      for (final texto in [
        'Em andamento, 4 de 9',
        'Aguarda Ponteiros em C',
        'Aguarda Assembly x86',
        'Em pausa há 6 semanas',
        'Aguarda Memória',
        'Em andamento, 2 de 5',
        'Aguarda Active Directory',
        'Mini shell em C',
        'Computer Systems',
      ]) {
        expect(find.text(texto), findsWidgets, reason: texto);
      }
    });

    telas('selecionar, planejar e abrir', (app) async {
      await app.clicarEm('Roadmap');
      await app.clicarEm('Memória');
      expect(find.text('Libera depois'), findsOneWidget);
      expect(find.text('Análise de memória'), findsWidgets);
      await app.clicarEm('Adicionar à semana');
      await app.clicarEm('Ter 1');
      await app.clicarEm('Salvar');
      expect((await app.item('Memória')).dias, [DiaSemana.terca]);
      expect(find.text('Já está nesta semana'), findsOneWidget);
      await app.clicarEm('Abrir');
      expect(find.text('Objetivos › Forense'), findsOneWidget);
    });

    telas('novo campo entra como trilha nova', (app) async {
      await app.clicarEm('Roadmap');
      await app.clicarEm('Novo campo');
      await app.t.enterText(find.byType(TextField), 'Cloud');
      await app.t.pump();
      await app.clicarEm('Adicionar');
      expect(find.text('Cloud, 0%'), findsOneWidget);
    });
  });

  group('Objetivo', () {
    Future<void> abrirLowlevel(AppDeTeste app) async {
      await app.clicarEm('Objetivos');
      await app.clicarEm('Lowlevel');
    }

    telas('marcar microtask conta no módulo', (app) async {
      await abrirLowlevel(app);
      expect(find.text('1 de 4 microtasks'), findsOneWidget);
      await app.clicarEm('Aula 22: aritmética de ponteiros');
      expect(find.text('2 de 4 microtasks'), findsOneWidget);
    });

    telas('concluídos ficam recolhidos até pedir', (app) async {
      await abrirLowlevel(app);
      expect(find.text('Módulo 2: arrays'), findsNothing);
      await app.clicarEm('4 módulos concluídos. Mostrar');
      expect(find.text('Módulo 2: arrays'), findsOneWidget);
    });

    telas('adiciona fonte, módulo e microtask', (app) async {
      Future<void> preencher(String texto) async {
        await app.t.enterText(find.byType(TextField), texto);
        await app.t.pump();
        await app.clicarEm('Adicionar');
      }

      await app.clicarEm('Objetivos');
      await app.clicarEm('Pentest');
      await app.clicarEm('Adicionar fonte');
      await app.clicarEm('Livro');
      await preencher('The Hacker Playbook');
      final fonte = await app.item('The Hacker Playbook');
      expect(fonte.tipoFonte, TipoFonte.livro);

      await app.clicarEm('Adicionar capítulo');
      await preencher('Capítulo 1');
      await app.clicar(find.byTooltip('Adicionar microtask em Capítulo 1'));
      await preencher('Ler');
      final r = await app.roadmap();
      expect(r.ancestrais((await app.item('Ler')).id).map((i) => i.titulo), [
        'Pentest',
        'The Hacker Playbook',
        'Capítulo 1',
      ]);
    });

    telas('recusa escrita em texto quando o requisito faria um ciclo', (
      app,
    ) async {
      await abrirLowlevel(app);
      expect(find.text('Requisitos de Ponteiros em C'), findsOneWidget);
      await app.clicarEm('Adicionar requisito');
      await app.clicar(find.widgetWithText(ListTile, 'Engenharia reversa'));
      expect(find.textContaining('esperarem uns pelos outros'), findsOneWidget);
      expect((await app.roadmap()).arestas, hasLength(9));
    });

    telas('cria e desfaz um relacionado', (app) async {
      await abrirLowlevel(app);
      await app.clicarEm('Adicionar relacionado');
      await app.clicar(find.widgetWithText(ListTile, 'Computer Systems'));
      expect((await app.roadmap()).arestas, hasLength(10));
      await app.clicar(find.byTooltip('Desfazer ligação com Computer Systems'));
      expect((await app.roadmap()).arestas, hasLength(9));
    });

    telas('progresso manual só onde não há filhos', (app) async {
      await abrirLowlevel(app);
      await app.clicar(find.byTooltip('Opções de Ponteiros em C'));
      expect(find.text('Informar progresso'), findsNothing);
      expect(find.text('Marcar como em pausa'), findsOneWidget);
      await app.t.tapAt(Offset.zero);
      await app.assentar();

      await app.clicar(find.byTooltip('Opções de Computer Systems'));
      await app.clicarEm('Informar progresso');
      await app.t.tap(find.byType(Slider));
      await app.t.pump();
      await app.clicarEm('Salvar');
      expect((await app.item('Computer Systems')).progressoManual, 0.5);
    });
  });

  group('Editar e excluir', () {
    Future<void> salvar(AppDeTeste app, String titulo) async {
      await app.t.enterText(find.byType(TextField).first, titulo);
      await app.t.pump();
      await app.clicarEm('Salvar');
    }

    Future<void> menu(AppDeTeste app, String titulo, String opcao) async {
      await app.clicar(find.byTooltip('Editar ou excluir $titulo').first);
      await app.clicarEm(opcao);
    }

    telas('campo: criar, editar e excluir pelo roadmap', (app) async {
      await app.clicarEm('Roadmap');
      await menu(app, 'Forense', 'Editar');
      await salvar(app, 'Forense digital');
      expect(find.text('Forense digital, 19%'), findsOneWidget);

      await menu(app, 'Forense digital', 'Excluir');
      expect(
        find.text(
          'Isto também apaga 2 fontes, 8 módulos e 3 ligações. '
          'Não dá para desfazer.',
        ),
        findsOneWidget,
      );
      await app.clicarEm('Cancelar');
      expect((await app.roadmap()).objetivos, hasLength(3));

      await menu(app, 'Forense digital', 'Excluir');
      await app.clicarEm('Excluir');
      final r = await app.roadmap();
      expect(r.objetivos.map((o) => o.titulo), ['Lowlevel', 'Pentest']);
      expect(r.arestas, hasLength(6));
      expect(find.textContaining('Forense'), findsNothing);
    });

    telas('excluir tudo deixa o roadmap vazio e utilizável', (app) async {
      await app.clicarEm('Roadmap');
      for (final titulo in ['Lowlevel', 'Forense', 'Pentest']) {
        await menu(app, titulo, 'Excluir');
        await app.clicarEm('Excluir');
      }
      expect(find.textContaining('Nenhum campo ainda'), findsOneWidget);
      await app.clicarEm('Semana');
      expect(find.textContaining('0 de 5'), findsOneWidget);
      await app.clicarEm('Objetivos');
      expect(app.t.takeException(), isNull);
    });

    telas('criar objetivo abre a tela dele', (app) async {
      await app.clicarEm('Objetivos');
      await app.clicarEm('Novo objetivo');
      await app.t.enterText(find.byType(TextField), 'Cloud');
      await app.t.pump();
      await app.clicarEm('Adicionar');
      expect(find.text('Objetivos › Cloud'), findsOneWidget);
    });

    telas('excluir o objetivo aberto volta para a lista', (app) async {
      await app.clicarEm('Objetivos');
      await app.clicarEm('Pentest');
      await menu(app, 'Pentest', 'Excluir');
      await app.clicarEm('Excluir');
      expect(
        find.text('O que você quer alcançar, no seu ritmo.'),
        findsOneWidget,
      );
      expect(find.text('Pentest'), findsNothing);
    });

    telas('fonte: criar pela trilha, editar tudo e excluir', (app) async {
      await app.clicarEm('Roadmap');
      await menu(app, 'Forense', 'Adicionar fonte');
      await app.clicar(find.text('Livro').last);
      await app.t.enterText(find.byType(TextField), 'Art of Memory Forensics');
      await app.t.pump();
      await app.clicarEm('Adicionar');
      final id = (await app.item('Art of Memory Forensics')).id;

      await app.clicar(find.byTooltip('Opções de Art of Memory Forensics'));
      await app.clicarEm('Editar');
      await app.clicar(find.text('Projeto').last);
      await app.t.enterText(find.byType(TextField).at(1), ' uma nota ');
      await app.t.enterText(
        find.byType(TextField).at(2),
        'https://a.example\n\n https://b.example ',
      );
      await salvar(app, 'Lab de memória');
      final editada = (await app.roadmap()).item(id);
      expect(editada.titulo, 'Lab de memória');
      expect(editada.tipoFonte, TipoFonte.projeto);
      expect(editada.nota, 'uma nota');
      expect(editada.links, ['https://a.example', 'https://b.example']);

      await app.clicarEm('Abrir');
      expect(find.textContaining('uma nota'), findsOneWidget);
      await app.clicar(find.byTooltip('Opções de Lab de memória'));
      await app.clicarEm('Excluir');
      await app.clicarEm('Excluir');
      expect((await app.roadmap()).contem(id), isFalse);
    });

    telas('módulo e microtask', (app) async {
      await app.clicarEm('Objetivos');
      await app.clicarEm('Lowlevel');
      await app.clicar(find.byTooltip('Opções de Módulo 5: ponteiros'));
      await app.clicarEm('Editar');
      await salvar(app, 'Módulo 5: ponteiros a fundo');
      await menu(app, 'Escrever um resumo', 'Editar');
      await salvar(app, 'Publicar o resumo');
      await menu(app, 'Exercícios do módulo', 'Excluir');
      expect(find.text('Não dá para desfazer.'), findsOneWidget);
      await app.clicarEm('Excluir');
      expect(find.text('1 de 3 microtasks'), findsOneWidget);
      expect(find.text('Publicar o resumo'), findsOneWidget);

      await app.clicar(find.byTooltip('Opções de Módulo 5: ponteiros a fundo'));
      await app.clicarEm('Excluir');
      await app.clicarEm('Excluir');
      expect(find.text('4 de 8 módulos, 50%.'), findsOneWidget);
    });

    telas('excluir da semana abre vaga', (app) async {
      await app.clicar(find.byTooltip('Opções de Computer Systems'));
      await app.clicarEm('Excluir');
      await app.clicarEm('Excluir');
      expect(find.textContaining('3 de 5 itens.'), findsOneWidget);
    });

    telas('ligações podem ser feitas e desfeitas pelo roadmap', (app) async {
      await app.clicarEm('Roadmap');
      await app.clicarEm('Mini shell em C');
      await app.clicarEm('Ligações');
      await app.clicarEm('Adicionar requisito');
      await app.clicar(find.widgetWithText(ListTile, 'C: fundamentos'));
      expect((await app.roadmap()).arestas, hasLength(10));
      await app.clicar(find.byTooltip('Desfazer ligação com C: fundamentos'));
      expect((await app.roadmap()).arestas, hasLength(9));
    });

    telas('título vazio não pode ser salvo', (app) async {
      await app.clicarEm('Objetivos');
      await menu(app, 'Forense', 'Editar');
      await app.t.enterText(find.byType(TextField), '   ');
      await app.t.pump();
      final botao = app.t.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Salvar'),
      );
      expect(botao.onPressed, isNull);
      await app.clicarEm('Cancelar');
    });
  });

  group('Importar Markdown', () {
    const md =
        '# Certificação DCPT\n'
        '- Pentest Profissional DESEC [curso]\n'
        '\t- Web SQLi\n'
        '\t\t- Exploit SQLi teoria\n'
        '- Livro de redes [livrinho]\n';

    telas('mostra a prévia, avisa e importa', (app) async {
      await app.clicarEm('Roadmap');
      await app.clicar(find.byTooltip('Importar ou exportar'));
      await app.clicarEm('Importar Markdown');
      final importar = find.widgetWithText(FilledButton, 'Importar');
      expect(app.t.widget<FilledButton>(importar).onPressed, isNull);

      await app.t.enterText(find.byType(TextField), md);
      await app.t.pump();
      expect(
        find.text(
          'Vai criar: 1 objetivo, 2 fontes, 1 módulo e 1 microtask.'
              .replaceFirst(' e ', ', '),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Linha 5: Tipo "livrinho" desconhecido'),
        findsOneWidget,
      );
      await app.clicar(importar);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Certificação DCPT, 0%'), findsOneWidget);
      expect((await app.item('Exploit SQLi teoria')).nivel, Nivel.microtask);
    });

    telas('conta as ligações e avisa o caminho que não existe', (app) async {
      await app.clicarEm('Roadmap');
      await app.clicar(find.byTooltip('Importar ou exportar'));
      await app.clicarEm('Importar Markdown');
      await app.t.enterText(
        find.byType(TextField),
        '# Lowlevel\n'
        '- Shellcode [projeto]\n'
        '    requer: Lowlevel > Ponteiros em C\n'
        '    requer: Lowlevel > Não existe\n',
      );
      await app.t.pump();
      expect(find.text('Vai criar: 1 fonte, 1 ligação.'), findsOneWidget);
      expect(
        find.text('Linha 4: "Lowlevel > Não existe" não foi encontrado.'),
        findsOneWidget,
      );
      await app.clicar(find.widgetWithText(FilledButton, 'Importar'));
      final shellcode = await app.item('Shellcode');
      expect(shellcode.tipoFonte, TipoFonte.projeto);
    });

    telas('pelo objetivos, e o repetido não é importado de novo', (app) async {
      await app.clicarEm('Objetivos');
      await app.clicar(find.byTooltip('Importar ou exportar'));
      await app.clicarEm('Importar Markdown');
      await app.t.enterText(
        find.byType(TextField),
        '# Lowlevel\n- Ponteiros em C\n',
      );
      await app.t.pump();
      expect(find.text('Nada novo para importar.'), findsOneWidget);
      final importar = find.widgetWithText(FilledButton, 'Importar');
      expect(app.t.widget<FilledButton>(importar).onPressed, isNull);
      await app.clicarEm('Cancelar');
    });
  });

  group('Exportar Markdown', () {
    telas('mostra o roadmap e copia', (app) async {
      String? copiado;
      app.t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (chamada) async {
          if (chamada.method == 'Clipboard.setData') {
            copiado =
                (chamada.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => app.t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await app.clicarEm('Roadmap');
      await app.clicar(find.byTooltip('Importar ou exportar'));
      await app.clicarEm('Exportar Markdown');
      final roadmap = ProviderScope.containerOf(
        app.t.element(find.byType(AlertDialog)),
      ).read(roadmapProvider).value!;
      final esperado = escreverMarkdown(roadmap);
      expect(find.text(esperado), findsOneWidget);
      expect(find.text('Copiado.'), findsNothing);

      await app.clicar(find.widgetWithText(FilledButton, 'Copiar'));
      expect(copiado, esperado);
      expect(find.text('Copiado.'), findsOneWidget);
      await app.clicarEm('Fechar');
      expect(find.byType(AlertDialog), findsNothing);
    });

    telas('também pela tela de objetivos', (app) async {
      await app.clicarEm('Objetivos');
      await app.clicar(find.byTooltip('Importar ou exportar'));
      await app.clicarEm('Exportar Markdown');
      expect(find.textContaining('# Lowlevel'), findsOneWidget);
      await app.clicarEm('Fechar');
    });
  });

  testWidgets('Como usar explica a hierarquia do roadmap', (t) async {
    final app = await AppDeTeste.abrir(t);
    await app.clicarEm('Como usar');
    expect(find.text('Como o roadmap se organiza'), findsOneWidget);
    for (final nivel in ['Objetivo', 'Fonte', 'Módulo (opcional)']) {
      expect(find.text(nivel), findsOneWidget);
    }
    await app.fechar();
  });

  group('Atualização', () {
    const nova = Lancamento(
      versao: Versao(0, 2, 0),
      pagina: 'https://github.com/imgodes/StudyBuddy/releases/tag/v0.2.0',
      arquivos: {},
    );

    Future<AppDeTeste> abrir(
      WidgetTester t,
      _AtualizadorFalso falso, {
      void Function()? sair,
    }) => AppDeTeste.abrir(
      t,
      extras: [
        versaoDoAppProvider.overrideWithValue(const Versao(0, 1, 0)),
        atualizadorProvider.overrideWithValue(falso),
        sairProvider.overrideWithValue(sair ?? () {}),
      ],
    );

    testWidgets('sem versão, não procura nada', (t) async {
      final app = await AppDeTeste.abrir(t);
      expect(find.text('Versão de desenvolvimento'), findsOneWidget);
      expect(find.text('Verificar atualizações'), findsNothing);
      await app.fechar();
    });

    testWidgets('ao abrir, avisa da versão nova e instala', (t) async {
      final falso = _AtualizadorFalso(nova);
      var saiu = false;
      final app = await abrir(t, falso, sair: () => saiu = true);
      expect(find.text('Versão 0.1.0'), findsOneWidget);
      expect(find.text('Versão 0.2.0 disponível'), findsOneWidget);
      // Instalando mostra uma barra animada até o app fechar: sem settle.
      await app.t.tap(find.text('Atualizar'));
      await app.t.pump();
      await app.t.pump();
      expect(find.text('Baixando a versão 0.2.0…'), findsOneWidget);
      expect(falso.instalados, [nova]);
      expect(saiu, isTrue);
      await app.fechar();
    });

    testWidgets('em dia, e falha de rede só aparece se pedida', (t) async {
      final falso = _AtualizadorFalso(null, falhar: true);
      final app = await abrir(t, falso);
      expect(find.textContaining('Não foi possível'), findsNothing);
      await app.clicarEm('Verificar atualizações');
      expect(find.text('Não foi possível verificar agora.'), findsOneWidget);
      falso.falhar = false;
      await app.clicarEm('Tentar de novo');
      expect(find.text('Você está na versão mais recente.'), findsOneWidget);
      await app.fechar();
    });
  });

  testWidgets('cabe na janela mínima de 800 x 600', (t) async {
    final app = await AppDeTeste.abrir(t, tamanho: const Size(800, 600));
    for (final tela in ['Roadmap', 'Objetivos', 'Retomar', 'Semana']) {
      await app.clicar(find.widgetWithText(TextButton, tela));
      expect(t.takeException(), isNull, reason: tela);
    }
    await app.clicar(find.widgetWithText(TextButton, 'Objetivos'));
    await app.clicarEm('Lowlevel');
    expect(t.takeException(), isNull);
    await app.clicar(find.widgetWithText(TextButton, 'Roadmap'));
    await app.clicar(find.byTooltip('Importar ou exportar'));
    await app.clicarEm('Importar Markdown');
    await t.enterText(find.byType(TextField), 'x\n' * 30);
    await t.pump();
    expect(t.takeException(), isNull, reason: 'importar');
    await app.clicarEm('Cancelar');
    await app.clicar(find.byTooltip('Importar ou exportar'));
    await app.clicarEm('Exportar Markdown');
    expect(t.takeException(), isNull, reason: 'exportar');
    await app.fechar();
  });
}

class _AtualizadorFalso extends Atualizador {
  _AtualizadorFalso(this.ultimo, {this.falhar = false});

  final Lancamento? ultimo;
  bool falhar;
  final instalados = <Lancamento>[];

  @override
  Future<Lancamento?> buscarUltimo() async {
    if (falhar) throw const SocketException('sem rede');
    return ultimo;
  }

  @override
  Future<FimDaInstalacao> instalar(Lancamento lancamento) async {
    instalados.add(lancamento);
    return FimDaInstalacao.reiniciar;
  }
}
