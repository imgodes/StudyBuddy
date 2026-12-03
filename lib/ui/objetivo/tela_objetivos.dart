import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogo_item.dart';
import '../estado/navegacao.dart';
import '../estado/providers.dart';
import '../importar_markdown.dart';
import '../tema.dart';
import '../textos.dart';

class TelaObjetivos extends ConsumerWidget {
  const TelaObjetivos(this.roadmap, {super.key});

  final Roadmap roadmap;

  Future<void> _novo(BuildContext context, WidgetRef ref) async {
    final navegacao = ref.read(navegacaoProvider.notifier);
    final acoes = ref.read(acoesProvider);
    final titulo = await pedirTitulo(
      context,
      titulo: 'Novo objetivo',
      dica: 'O que você quer alcançar?',
    );
    if (titulo == null) return;
    final objetivo = await acoes.criarObjetivo(titulo);
    navegacao.ir(VerObjetivo(objetivo.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Pagina(
    filhos: [
      const Cabecalho(
        'Objetivos',
        texto: 'O que você quer alcançar, no seu ritmo.',
      ),
      for (final objetivo in roadmap.objetivos)
        Material(
          color: Cores.cartao,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Cores.borda),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => ref
                .read(navegacaoProvider.notifier)
                .ir(VerObjetivo(objetivo.id)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(objetivo.titulo, style: Textos.forte),
                      ),
                      Text(
                        [
                          roadmap.status(objetivo.id).rotulo,
                          ?textoDaContagem(roadmap, objetivo.id),
                          porcentagem(roadmap.progresso(objetivo.id)),
                        ].join(', '),
                        style: Textos.suave,
                      ),
                      MenuEditar(item: objetivo, roadmap: roadmap),
                    ],
                  ),
                  BarraDeProgresso(roadmap.progresso(objetivo.id)),
                ],
              ),
            ),
          ),
        ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          BotaoTracejado(
            '+ Novo objetivo',
            aoClicar: () => _novo(context, ref),
          ),
          OutlinedButton(
            onPressed: () => importarMarkdown(context),
            child: const Text('Importar Markdown'),
          ),
        ],
      ),
    ],
  );
}
