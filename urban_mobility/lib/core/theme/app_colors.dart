import 'package:flutter/material.dart';

/// Centraliza a paleta de cores do aplicativo.
class AppColors {
  /// Previne instância direta da classe de cores.
  AppColors._();

  /// Cor principal da marca.
  static const Color primary = Color(0xFF1F7A8C);

  /// Cor secundária para destaques.
  static const Color secondary = Color(0xFFF2B705);

  /// Fundo principal do app.
  static const Color background = Color(0xFFF6F2EC);

  /// Superfícies elevadas e cartões.
  static const Color surface = Color(0xFFFFFFFF);

  /// Texto principal.
  static const Color textPrimary = Color(0xFF1B1F24);

  /// Texto secundário.
  static const Color textSecondary = Color(0xFF5C6670);

  /// Sucesso/Concluído.
  static const Color success = Color(0xFF2E7D32);

  /// Aviso/Em andamento.
  static const Color warning = Color(0xFFF59E0B);

  /// Erro/Cancelado.
  static const Color danger = Color(0xFFED6A5A);

  /// Cor usada no mock de mapa.
  static const Color mapWater = Color(0xFFB9E3E6);

  /// Cor usada no mock de mapa.
  static const Color mapLand = Color(0xFFE8F0E9);
}
