import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import 'estado/providers.dart';
import 'importar_markdown.dart';
import 'tema.dart';

Future<void> exportarMarkdown(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const _DialogoExportar(),
);

class _DialogoExportar extends ConsumerStatefulWidget {
  const _DialogoExportar();

  @override
  ConsumerState<_DialogoExportar> createState() => _DialogoExportarState();
}

class _DialogoExportarState extends ConsumerState<_DialogoExportar> {
  bool _copiado = false;

  Future<void> _copiar(String texto) async {
    await Clipboard.setData(ClipboardData(text: texto));
    if (mounted) setState(() => _copiado = true);
  }

  @override
  Widget build(BuildContext context) {
    final roadmap = ref.watch(roadmapProvider).value;
    final texto = roadmap == null ? '' : escreverMarkdown(roadmap);
    return AlertDialog(
      title: const Text('Exportar Markdown'),
      scrollable: true,
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            if (texto.isEmpty)
              const Text('Ainda não há nada no roadmap para exportar.')
            else ...[
              const Text(
                'Todos os objetivos, fontes, módulos e microtasks, com o que '
                'já foi concluído, as notas, os links e as ligações. Copie e '
                'cole em "Importar Markdown" no outro computador. As semanas '
                'planejadas e o andamento de quem não terminou ficam aqui.',
                style: Textos.suave,
              ),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 320),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Cores.fundo,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(texto, style: Textos.monoespacado),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (_copiado)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Text('Copiado.', style: Textos.suave),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
        FilledButton(
          onPressed: texto.isEmpty ? null : () => _copiar(texto),
          child: const Text('Copiar'),
        ),
      ],
    );
  }
}

/// Um botão só para importar e exportar, para caber no cabeçalho.
class BotaoMarkdown extends StatelessWidget {
  const BotaoMarkdown({super.key});

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        onPressed: () => importarMarkdown(context),
        child: const Text('Importar Markdown'),
      ),
      MenuItemButton(
        onPressed: () => exportarMarkdown(context),
        child: const Text('Exportar Markdown'),
      ),
    ],
    builder: (context, menu, _) => IconButton.outlined(
      tooltip: 'Importar ou exportar',
      style: IconButton.styleFrom(
        minimumSize: const Size.square(44),
        side: const BorderSide(color: Cores.bordaForte),
      ),
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      icon: const Icon(Icons.more_horiz),
    ),
  );
}
