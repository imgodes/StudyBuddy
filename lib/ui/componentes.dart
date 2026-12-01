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
      border: Border.all(color: selecionado ? Cores.verde : Cores.borda),
      borderRadius: BorderRadius.circular(12),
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
    this.cor = Cores.textoMedio,
    this.menu = false,
  });

  Etiqueta.estado(Estado estado, {super.key, String? texto, this.menu = false})
    : texto = texto ?? estado.rotulo,
      fundo = switch (estado) {
        Estado.emAndamento || Estado.concluido => Cores.verdeClaro,
        Estado.emPausa => Cores.pausa,
        Estado.bloqueado => Cores.bloqueado,
        Estado.disponivel => Cores.cinzaClaro,
      },
      cor = switch (estado) {
        Estado.emAndamento || Estado.concluido => Cores.verdeEscuro,
        Estado.emPausa => Cores.textoPausa,
        Estado.bloqueado || Estado.disponivel => Cores.textoMedio,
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
            style: TextStyle(fontSize: 13, color: cor),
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
      border: Border.all(color: Cores.bordaBloqueado),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      tipo.rotulo,
      style: const TextStyle(
        fontSize: 13,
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
    minHeight: 8,
    borderRadius: BorderRadius.circular(4),
    backgroundColor: Cores.borda,
    color: Cores.verde,
  );
}

/// Duas colunas, que viram uma quando a janela é estreita.
class DuasColunas extends StatelessWidget {
  const DuasColunas({super.key, required this.principal, required this.lado});

  final Widget principal;
  final Widget lado;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, espaco) => espaco.maxWidth >= 780
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: [
              Expanded(child: principal),
              SizedBox(width: 320, child: lado),
            ],
          )
        : Column(spacing: 24, children: [principal, lado]),
  );
}

/// Conteúdo rolável com as margens do protótipo.
class Pagina extends StatelessWidget {
  const Pagina({super.key, required this.filhos});

  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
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
