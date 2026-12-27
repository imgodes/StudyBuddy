import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import 'estado/providers.dart';
import 'tema.dart';
import 'textos.dart';

Future<void> importarMarkdown(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const _DialogoImportar(),
);

const _exemplo =
    '# Certificação DCPT\n'
    '- Pentest Profissional DESEC [curso]\n'
    '\t- Web SQLi\n'
    '\t\trequer: Lowlevel > Ponteiros em C\n'
    '\t\t- Exploit SQLi teoria\n'
    '## Primeira etapa\n'
    '1. Pentest Profissional DESEC > Web SQLi';

class _DialogoImportar extends ConsumerStatefulWidget {
  const _DialogoImportar();

  @override
  ConsumerState<_DialogoImportar> createState() => _DialogoImportarState();
}

class _DialogoImportarState extends ConsumerState<_DialogoImportar> {
  final _texto = TextEditingController();
  bool _importando = false;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _importar(PlanoDeImportacao plano) async {
    setState(() => _importando = true);
    final acoes = ref.read(acoesProvider);
    final navegador = Navigator.of(context);
    try {
      await acoes.importar(plano);
      navegador.pop();
    } finally {
      if (mounted) setState(() => _importando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roadmap = ref.watch(roadmapProvider).value;
    return AlertDialog(
      title: const Text('Importar Markdown'),
      scrollable: true,
      content: SizedBox(
        width: 560,
        child: ValueListenableBuilder(
          valueListenable: _texto,
          builder: (context, valor, _) {
            final plano = roadmap == null
                ? null
                : PlanoDeImportacao(roadmap, lerMarkdown(valor.text));
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                const Text(
                  '"#" é um objetivo, "-" uma fonte com o tipo entre '
                  'colchetes, e cada recuo desce um nível: módulo, depois '
                  'microtask. Abaixo de um item podem vir "> nota", "link:", '
                  '"requer:" e "relacionado:". Depois das fontes, "##" é uma '
                  'etapa da sequência de estudos, com um passo por linha '
                  'numerada. O que já existe com o mesmo título fica como '
                  'está.',
                  style: Textos.suave,
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Cores.fundo,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const SelectableText(
                    _exemplo,
                    style: Textos.monoespacado,
                  ),
                ),
                TextField(
                  controller: _texto,
                  autofocus: true,
                  minLines: 8,
                  maxLines: 14,
                  style: Textos.monoespacado,
                  decoration: const InputDecoration(
                    labelText: 'Cole aqui o Markdown',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                if (plano != null && valor.text.trim().isNotEmpty)
                  _Previa(plano),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ValueListenableBuilder(
          valueListenable: _texto,
          builder: (context, valor, _) {
            final plano = roadmap == null
                ? null
                : PlanoDeImportacao(roadmap, lerMarkdown(valor.text));
            return FilledButton(
              onPressed: plano == null || plano.vazio || _importando
                  ? null
                  : () => _importar(plano),
              child: const Text('Importar'),
            );
          },
        ),
      ],
    );
  }
}

class _Previa extends StatelessWidget {
  const _Previa(this.plano);

  /// Para a lista não empurrar os botões para fora da tela.
  static const _maximoDeAvisos = 4;

  final PlanoDeImportacao plano;

  @override
  Widget build(BuildContext context) {
    int n(Nivel nivel) => plano.novosPorNivel[nivel]!;
    final partes = [
      for (final (nivel, um, varios) in [
        (Nivel.objetivo, 'objetivo', 'objetivos'),
        (Nivel.fonte, 'fonte', 'fontes'),
        (Nivel.modulo, 'módulo', 'módulos'),
        (Nivel.microtask, 'microtask', 'microtasks'),
      ])
        if (n(nivel) > 0) quantidade(n(nivel), um, varios),
      if (plano.ligacoes.isNotEmpty)
        quantidade(plano.ligacoes.length, 'ligação', 'ligações'),
      if (plano.etapas.where((e) => e.existente == null).length case final n
          when n > 0)
        quantidade(n, 'etapa', 'etapas'),
      if (plano.etapas.fold(0, (n, e) => n + e.passos.length) case final n
          when n > 0)
        quantidade(n, 'passo da sequência', 'passos da sequência'),
    ];
    final avisos = plano.avisos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          plano.vazio
              ? 'Nada novo para importar.'
              : 'Vai criar: ${partes.join(', ')}.',
          style: Textos.forte,
        ),
        for (final aviso in avisos.take(_maximoDeAvisos))
          Text('$aviso', style: Textos.suave),
        if (avisos.length > _maximoDeAvisos)
          Text(
            'E mais ${quantidade(avisos.length - _maximoDeAvisos, 'aviso', 'avisos')}.',
            style: Textos.suave,
          ),
      ],
    );
  }
}
