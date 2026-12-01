import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../tema.dart';
import 'layout_roadmap.dart';

/// Desenha trilhas, setas de requisito e linhas tracejadas de relacionado.
class PintorLigacoes extends CustomPainter {
  PintorLigacoes(this.layout, {required this.estiloTexto});

  final LayoutRoadmap layout;
  final TextStyle estiloTexto;

  static const _cor = Cores.textoSuave;

  @override
  void paint(Canvas canvas, Size size) {
    final fundo = Paint()..color = Cores.trilha;
    for (final trilha in layout.trilhas) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(trilha.area, const Radius.circular(12)),
        fundo,
      );
    }
    final linha = Paint()
      ..color = _cor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final Ligacao(:aresta, :pontos) in layout.ligacoes) {
      final caminho = Path()..addPolygon(pontos, false);
      if (aresta.tipo == TipoAresta.requisito) {
        canvas.drawPath(caminho, linha);
        _ponta(canvas, pontos.last);
      } else {
        canvas.drawPath(tracejar(caminho, traco: 6, vao: 6), linha);
      }
    }
    // Os rótulos vêm por último, para nenhuma linha passar por cima.
    for (final Ligacao(:aresta, :pontos) in layout.ligacoes) {
      if (aresta.tipo == TipoAresta.relacionado) _rotulo(canvas, pontos);
    }
  }

  /// Toda seta chega ao nó pela esquerda.
  void _ponta(Canvas canvas, Offset fim) => canvas.drawPath(
    Path()
      ..moveTo(fim.dx, fim.dy)
      ..relativeLineTo(-9, -5)
      ..relativeLineTo(0, 10)
      ..close(),
    Paint()..color = _cor,
  );

  /// Linha reta: ao lado do meio. Com curvas: sobre o maior trecho horizontal,
  /// que sempre passa por um vão livre entre linhas.
  void _rotulo(Canvas canvas, List<Offset> pontos) {
    final texto = TextPainter(
      text: TextSpan(text: 'relacionado', style: estiloTexto),
      textDirection: TextDirection.ltr,
    )..layout();
    if (pontos.length == 2) {
      final meio = (pontos.first + pontos.last) / 2;
      texto.paint(canvas, meio + Offset(6, -texto.height / 2));
    } else {
      var (a, b) = (Offset.zero, Offset.zero);
      for (var i = 0; i < pontos.length - 1; i++) {
        final (inicio, fim) = (pontos[i], pontos[i + 1]);
        if (inicio.dy == fim.dy && (fim - inicio).distance > (b - a).distance) {
          (a, b) = (inicio, fim);
        }
      }
      final origem = (a + b) / 2 - Offset(texto.width / 2, texto.height / 2);
      canvas.drawRect(
        (origem & texto.size).inflate(3),
        Paint()..color = Cores.trilha,
      );
      texto.paint(canvas, origem);
    }
    texto.dispose();
  }

  @override
  bool shouldRepaint(PintorLigacoes antigo) =>
      antigo.layout != layout || antigo.estiloTexto != estiloTexto;
}
