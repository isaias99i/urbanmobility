import 'package:flutter/material.dart';

import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_repository.dart';

/// Controla o estado da tela de atividade.
class ActivityController extends ChangeNotifier {
  /// Cria o controller com o repositório de viagens.
  ActivityController({required TripRepository tripRepository})
      : _tripRepository = tripRepository;

  final TripRepository _tripRepository;
  List<Trip> _trips = [];

  /// Retorna o histórico de viagens.
  List<Trip> get trips => _trips;

  /// Carrega as viagens mockadas.
  Future<void> load() async {
    _trips = await _tripRepository.getTrips();
    notifyListeners();
  }
}
