import 'package:flutter/material.dart';

/// Define uma paleta de cores temática para o app.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Cria a paleta com todas as cores necessárias.
  const AppPalette({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.mapWater,
    required this.mapLand,
    required this.gradientStart,
    required this.border,
    required this.shadow,
    required this.handle,
  });

  /// Paleta clara.
  static const AppPalette light = AppPalette(
    primary: Color(0xFF1F7A8C),
    secondary: Color(0xFFF2B705),
    background: Color(0xFFF6F2EC),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEFF5F2),
    textPrimary: Color(0xFF1B1F24),
    textSecondary: Color(0xFF5C6670),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFED6A5A),
    mapWater: Color(0xFFB9E3E6),
    mapLand: Color(0xFFE8F0E9),
    gradientStart: Color(0xFFF8F4EE),
    border: Color(0xFFE5E0D8),
    shadow: Color(0x22000000),
    handle: Color(0xFFD6D1C8),
  );

  /// Paleta escura.
  static const AppPalette dark = AppPalette(
    primary: Color(0xFF43B3C7),
    secondary: Color(0xFFF2B705),
    background: Color(0xFF0F1216),
    surface: Color(0xFF171C23),
    surfaceMuted: Color(0xFF1E2731),
    textPrimary: Color(0xFFF5F7FA),
    textSecondary: Color(0xFFB8C0CC),
    success: Color(0xFF5AD27A),
    warning: Color(0xFFF7B84B),
    danger: Color(0xFFFF7D6B),
    mapWater: Color(0xFF0D2E33),
    mapLand: Color(0xFF1A2A28),
    gradientStart: Color(0xFF11161B),
    border: Color(0xFF2A323D),
    shadow: Color(0x66000000),
    handle: Color(0xFF3A4350),
  );

  /// Cor principal da marca.
  final Color primary;

  /// Cor secundária para destaques.
  final Color secondary;

  /// Fundo principal do app.
  final Color background;

  /// Superfícies elevadas e cartões.
  final Color surface;

  /// Superfície neutra para blocos internos.
  final Color surfaceMuted;

  /// Texto principal.
  final Color textPrimary;

  /// Texto secundário.
  final Color textSecondary;

  /// Sucesso/Concluído.
  final Color success;

  /// Aviso/Em andamento.
  final Color warning;

  /// Erro/Cancelado.
  final Color danger;

  /// Cor usada no mock de mapa.
  final Color mapWater;

  /// Cor usada no mock de mapa.
  final Color mapLand;

  /// Cor inicial do gradiente de fundo.
  final Color gradientStart;

  /// Cor de bordas sutis.
  final Color border;

  /// Cor padrão para sombras.
  final Color shadow;

  /// Cor da alça de arrasto.
  final Color handle;

  @override
  /// Cria uma cópia da paleta com substituições pontuais.
  AppPalette copyWith({
    Color? primary,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? mapWater,
    Color? mapLand,
    Color? gradientStart,
    Color? border,
    Color? shadow,
    Color? handle,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      mapWater: mapWater ?? this.mapWater,
      mapLand: mapLand ?? this.mapLand,
      gradientStart: gradientStart ?? this.gradientStart,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      handle: handle ?? this.handle,
    );
  }

  @override
  /// Interpola suavemente entre paletas para animações de tema.
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      mapWater: Color.lerp(mapWater, other.mapWater, t)!,
      mapLand: Color.lerp(mapLand, other.mapLand, t)!,
      gradientStart: Color.lerp(gradientStart, other.gradientStart, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      handle: Color.lerp(handle, other.handle, t)!,
    );
  }
}

/// Atalho para acessar a paleta atual do tema.
extension AppPaletteExtension on BuildContext {
  /// Retorna a paleta do tema ativo.
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
