import 'package:material_ui/material_ui.dart';

/// Paleta do redesign: neutros esverdeados com um verde de acento. Sem
/// vermelho. As cores "suaves" de estado são a cor base a 15%.
abstract final class Cores {
  static const fundo = Color(0xFFF5F6F5);
  static const lateral = Color(0xFFF5FBF7);
  static const realce = Color(0xFFEFF5F1);
  static const trilha = Color(0xFFDEE4E0);

  /// Fundo de cada campo no roadmap.
  static const faixa = Color(0xFFE9EFEC);
  static const cartao = Color(0xFFFFFFFF);
  static const borda = Color(0xFFDFE4E1);
  static const bordaForte = Color(0xFFBFC9C4);
  static const contorno = Color(0xFF6F7976);
  static const texto = Color(0xFF171D1B);
  static const textoMedio = Color(0xFF3F4946);
  static const textoSuave = Color(0xFF3F4946);
  static const verde = Color(0xFF066B5B);
  static const verdeEscuro = Color(0xFF005144);
  static const verdeClaro = Color(0xFFCDE8E0);
  static const textoAtivo = Color(0xFF334B45);
  static const concluido = Color(0x262E9E6A);
  static const textoConcluido = Color(0xFF006D44);
  static const azulClaro = Color(0x264A78C2);
  static const azulEscuro = Color(0xFF2C5EA6);
  static const cinzaClaro = Color(0x269E9E9E);
  static const textoNeutro = Color(0xFF5E5E5F);
  static const bloqueado = Color(0xFFF5F6F5);
  static const bordaBloqueado = Color(0xFF8F938F);
  static const pausa = Color(0x26E08A3C);
  static const bordaPausa = Color(0xFFE08A3C);
  static const textoPausa = Color(0xFF904D00);
}

abstract final class Textos {
  static const titulo = TextStyle(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w600,
  );
  static const tituloCartao = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w600,
  );
  static const forte = TextStyle(fontWeight: FontWeight.w600);
  static const medio = TextStyle(fontWeight: FontWeight.w500);
  static const suave = TextStyle(fontSize: 13, color: Cores.textoSuave);
  static const legenda = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    color: Cores.textoSuave,
  );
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
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFA0F2DE),
    onPrimaryContainer: Cores.verdeEscuro,
    secondary: Cores.textoAtivo,
    secondaryContainer: Cores.verdeClaro,
    onSecondaryContainer: Cores.textoAtivo,
    surface: Cores.cartao,
    onSurface: Cores.texto,
    onSurfaceVariant: Cores.textoMedio,
    surfaceContainer: Color(0xFFE9EFEC),
    surfaceContainerHigh: Color(0xFFE3EAE6),
    error: Cores.textoPausa,
    errorContainer: Cores.pausa,
    outline: Cores.contorno,
    outlineVariant: Cores.bordaForte,
  );
  const pilula = StadiumBorder();
  const tamanho = Size(0, 44);
  const padding = EdgeInsets.symmetric(horizontal: 20);
  return ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: Cores.fundo,
    textTheme: ThemeData.light().textTheme
        .apply(bodyColor: Cores.texto, displayColor: Cores.texto)
        .copyWith(
          bodyMedium: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: Cores.texto,
          ),
        ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: tamanho,
        padding: padding,
        shape: pilula,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: tamanho,
        padding: padding,
        shape: pilula,
        foregroundColor: Cores.verde,
        backgroundColor: Cores.cartao,
        side: const BorderSide(color: Cores.contorno),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: pilula),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: Cores.textoMedio),
    ),
    chipTheme: const ChipThemeData(shape: pilula),
    popupMenuTheme: const PopupMenuThemeData(
      color: Cores.cartao,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Cores.borda, space: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: Cores.cartao,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
