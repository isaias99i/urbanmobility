import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/promo.dart';
import '../../domain/entities/trip.dart';
import '../../domain/entities/user.dart';

/// Centraliza dados mockados usados nos repositórios.
class MockData {
  /// Previne instância direta da classe de mocks.
  MockData._();

  /// Usuário logado simulado.
  static const User loggedUser = User(
    name: 'João Pereira',
    role: 'Passageiro',
    rating: 4.8,
  );

  /// Lista mockada de viagens recentes.
  static const List<Trip> trips = [
    Trip(
      origin: 'Av. Paulista, 1200',
      destination: 'Parque Ibirapuera',
      dateTimeLabel: 'Hoje, 18:35',
      status: 'Concluída',
      priceLabel: 'R\$ 24,90',
    ),
    Trip(
      origin: 'Rua Augusta, 220',
      destination: 'Shopping Frei Caneca',
      dateTimeLabel: 'Ontem, 21:10',
      status: 'Cancelada',
      priceLabel: 'R\$ 0,00',
    ),
    Trip(
      origin: 'Metrô Vila Madalena',
      destination: 'Estação Pinheiros',
      dateTimeLabel: '19 Jan, 07:40',
      status: 'Em andamento',
      priceLabel: 'R\$ 18,50',
    ),
  ];

  /// Lista mockada de promoções e banners.
  static final List<Promo> promos = [
    Promo(
      title: 'Cupons',
      subtitle: 'Até 30% OFF nas próximas viagens',
      badge: 'Economize',
      accentColor: AppColors.secondary,
    ),
    Promo(
      title: 'Anúncios',
      subtitle: 'Destaques da cidade e eventos',
      badge: 'Novidades',
      accentColor: const Color(0xFF8AC6D1),
    ),
    Promo(
      title: 'Promoções',
      subtitle: 'Tarifa especial no horário de pico',
      badge: 'Imperdível',
      accentColor: const Color(0xFFED6A5A),
    ),
  ];
}
