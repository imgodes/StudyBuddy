import 'package:material_ui/material_ui.dart';

/// Paleta dos protótipos: neutros com um verde de acento. Sem vermelho.
abstract final class Cores {
  static const fundo = Color(0xFFF5F4EF);
  static const lateral = Color(0xFFEDEBE4);
  static const trilha = Color(0xFFEAE8E0);
  static const cartao = Color(0xFFFFFFFF);
  static const borda = Color(0xFFDAD7CC);
  static const bordaForte = Color(0xFFB9B6A9);
  static const texto = Color(0xFF1D2320);
  static const textoMedio = Color(0xFF3F4743);
  static const textoSuave = Color(0xFF5C645F);
  static const verde = Color(0xFF2E6B5A);
  static const verdeEscuro = Color(0xFF1F5445);
  static const verdeClaro = Color(0xFFDCEBE5);
  static const azulClaro = Color(0xFFDFE7F2);
  static const azulEscuro = Color(0xFF2A4570);
  static const cinzaClaro = Color(0xFFE7E6E1);
  static const bloqueado = Color(0xFFECEBE6);
  static const bordaBloqueado = Color(0xFF8F938F);
  static const pausa = Color(0xFFF3E8CC);
  static const bordaPausa = Color(0xFFB08A2E);
  static const textoPausa = Color(0xFF4F3A0B);
}

abstract final class Textos {
  static const titulo = TextStyle(
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w600,
  );
  static const forte = TextStyle(fontWeight: FontWeight.w600);
  static const suave = TextStyle(fontSize: 13, color: Cores.textoSuave);
  static const pequeno = TextStyle(fontSize: 13);

  /// Para Markdown. A primeira que existir no sistema: macOS, Windows, Linux.
  static const monoespacado = TextStyle(
    fontFamily: 'Menlo',
    fontFamilyFallback: ['Consolas', 'DejaVu Sans Mono', 'monospace'],
    fontSize: 13,
    height: 1.5,
  );
}

ThemeData criarTema() {
  const esquema = ColorScheme.light(
    primary: Cores.verde,
    secondary: Cores.verdeEscuro,
    secondaryContainer: Cores.verdeClaro,
    onSecondaryContainer: Cores.verdeEscuro,
    surface: Cores.cartao,
    onSurface: Cores.texto,
    error: Cores.textoPausa,
    errorContainer: Cores.pausa,
    outline: Cores.bordaForte,
  );
  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  const tamanho = Size(0, 44);
  const padding = EdgeInsets.symmetric(horizontal: 16);
  return ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: Cores.fundo,
    textTheme: ThemeData.light().textTheme
        .apply(bodyColor: Cores.texto, displayColor: Cores.texto)
        .copyWith(
          bodyMedium: const TextStyle(
            fontSize: 14,
            height: 1.45,
            color: Cores.texto,
          ),
        ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: tamanho,
        padding: padding,
        shape: forma,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: tamanho,
        padding: padding,
        shape: forma,
        foregroundColor: Cores.texto,
        backgroundColor: Cores.cartao,
        side: const BorderSide(color: Cores.bordaForte),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Cores.cartao,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
