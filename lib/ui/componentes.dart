import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import 'tema.dart';

class Cartao extends StatelessWidget {
  const Cartao({super.key, required this.filhos, this.selecionado = false});

  final List<Widget> filhos;
  final bool selecionado;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Cores.cartao,
      border: Border.all(
        color: selecionado ? Cores.verde : Cores.borda,
        width: selecionado ? 2 : 1,
      ),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: filhos,
    ),
  );
}

/// Estado escrito em texto. A cor só acompanha.
class Etiqueta extends StatelessWidget {
  const Etiqueta(
    this.texto, {
    super.key,
    this.fundo = Cores.cinzaClaro,
    this.cor = Cores.textoNeutro,
    this.menu = false,
  });

  Etiqueta.estado(Estado estado, {super.key, String? texto, this.menu = false})
    : texto = texto ?? estado.rotulo,
      fundo = switch (estado) {
        Estado.emAndamento => Cores.verdeClaro,
        Estado.concluido => Cores.concluido,
        Estado.emPausa => Cores.pausa,
        Estado.bloqueado || Estado.disponivel => Cores.cinzaClaro,
      },
      cor = switch (estado) {
        Estado.emAndamento => Cores.textoAtivo,
        Estado.concluido => Cores.textoConcluido,
        Estado.emPausa => Cores.textoPausa,
        Estado.bloqueado || Estado.disponivel => Cores.textoNeutro,
      };

  const Etiqueta.veioDaSemanaPassada({super.key, this.menu = false})
    : texto = 'Veio da semana passada',
      fundo = Cores.azulClaro,
      cor = Cores.azulEscuro;

  final String texto;
  final Color fundo;
  final Color cor;

  /// Mostra a seta de que há um menu.
  final bool menu;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: fundo,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            texto,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w500,
              color: cor,
            ),
          ),
        ),
        if (menu) Icon(Icons.arrow_drop_down, size: 18, color: cor),
      ],
    ),
  );
}

class EtiquetaDeTipo extends StatelessWidget {
  const EtiquetaDeTipo(this.tipo, {super.key});

  final TipoFonte tipo;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      border: Border.all(color: Cores.contorno),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      tipo.rotulo,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Cores.textoMedio,
      ),
    ),
  );
}

class BarraDeProgresso extends StatelessWidget {
  const BarraDeProgresso(this.valor, {super.key});

  final double valor;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: valor,
    minHeight: 6,
    borderRadius: BorderRadius.circular(4),
    backgroundColor: Cores.trilha,
    color: Cores.verde,
  );
}

/// Duas colunas, que viram uma quando a janela é estreita. Aí o [lado] pode
/// dar lugar a uma versão [ladoCompacto], para não encher a tela.
class DuasColunas extends StatelessWidget {
  const DuasColunas({
    super.key,
    required this.principal,
    required this.lado,
    this.ladoCompacto,
  });

  static const larguraMinima = 780.0;

  final Widget principal;
  final Widget lado;
  final Widget? ladoCompacto;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) => espaco.maxWidth >= larguraMinima
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              Expanded(child: principal),
              SizedBox(width: 320, child: lado),
            ],
          )
        : Column(spacing: 24, children: [principal, ladoCompacto ?? lado]),
  );
}

/// Barrinhas da capacidade: uma por item sugerido.
class Medidor extends StatelessWidget {
  const Medidor({super.key, required this.itens, required this.sugerida});

  final int itens;
  final int sugerida;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (var i = 0; i < sugerida; i++)
          Container(
            width: 20,
            height: 6,
            decoration: BoxDecoration(
              color: i < itens ? Cores.verde : Cores.trilha,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  );
}

/// Linha tracejada horizontal, para um dia livre.
class LinhaTracejada extends StatelessWidget {
  const LinhaTracejada({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 1,
    width: double.infinity,
    child: CustomPaint(painter: _Linha()),
  );
}

class _Linha extends CustomPainter {
  const _Linha();

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()..color = Cores.bordaForte;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, 0.5), Offset(x + 4, 0.5), tinta);
    }
  }

  @override
  bool shouldRepaint(_Linha antigo) => false;
}

/// Uma linha clicável que abre uma lista inteira: título, resumo e seta.
class LinhaQueAbre extends StatelessWidget {
  const LinhaQueAbre(
    this.titulo, {
    super.key,
    required this.resumo,
    required this.aoClicar,
  });

  final String titulo;
  final String resumo;
  final VoidCallback aoClicar;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: aoClicar,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: titulo, style: Textos.forte),
                    TextSpan(
                      text: ' · $resumo',
                      style: const TextStyle(color: Cores.textoSuave),
                    ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Cores.textoSuave),
          ],
        ),
      ),
    ),
  );
}

/// Caixa branca com borda, sem espaço interno, para listas de linhas.
class Caixa extends StatelessWidget {
  const Caixa({super.key, required this.filhos});

  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => Material(
    color: Cores.cartao,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: Cores.borda),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, filho) in filhos.indexed) ...[
          if (i > 0) const Divider(height: 1),
          filho,
        ],
      ],
    ),
  );
}

/// Conteúdo rolável com as margens do protótipo.
class Pagina extends StatelessWidget {
  const Pagina({super.key, required this.filhos});

  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: filhos,
    ),
  );
}

class Cabecalho extends StatelessWidget {
  const Cabecalho(this.titulo, {super.key, this.texto});

  final String titulo;
  final String? texto;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Semantics(header: true, child: Text(titulo, style: Textos.titulo)),
      if (texto case final texto?)
        Text(texto, style: const TextStyle(color: Cores.textoSuave)),
    ],
  );
}

/// Contorno tracejado, para o que está livre, bloqueado ou por criar.
class Tracejado extends StatelessWidget {
  const Tracejado({
    super.key,
    required this.child,
    this.cor = Cores.bordaForte,
    this.raio = 10,
  });

  final Widget child;
  final Color cor;
  final double raio;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: _Contorno(cor, raio), child: child);
}

class _Contorno extends CustomPainter {
  const _Contorno(this.cor, this.raio);

  final Color cor;
  final double raio;

  @override
  void paint(Canvas canvas, Size size) {
    final borda = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      Radius.circular(raio),
    );
    canvas.drawPath(
      tracejar(Path()..addRRect(borda), traco: 4, vao: 3),
      Paint()
        ..color = cor
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Contorno antigo) =>
      antigo.cor != cor || antigo.raio != raio;
}

Path tracejar(Path caminho, {required double traco, required double vao}) {
  final resultado = Path();
  for (final trecho in caminho.computeMetrics()) {
    for (var i = 0.0; i < trecho.length; i += traco + vao) {
      resultado.addPath(trecho.extractPath(i, i + traco), Offset.zero);
    }
  }
  return resultado;
}

class BotaoTracejado extends StatelessWidget {
  const BotaoTracejado(this.texto, {super.key, required this.aoClicar});

  final String texto;
  final VoidCallback aoClicar;

  @override
  Widget build(BuildContext context) => Tracejado(
    cor: Cores.verde,
    raio: 8,
    child: TextButton(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        foregroundColor: Cores.verdeEscuro,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: aoClicar,
      child: Text(texto, style: Textos.forte),
    ),
  );
}
