import '../entities/trip.dart';

/// Contrato para recuperar o histórico de viagens.
abstract class TripRepository {
  /// Retorna a lista mockada de viagens.
  Future<List<Trip>> getTrips();
}
