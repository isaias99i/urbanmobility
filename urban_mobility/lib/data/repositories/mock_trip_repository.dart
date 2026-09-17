import '../../domain/entities/trip.dart';
import '../../domain/repositories/trip_repository.dart';
import '../mocks/mock_data.dart';

/// Implementação mockada do repositório de viagens.
class MockTripRepository implements TripRepository {
  /// Busca o histórico de viagens a partir de dados mockados.
  @override
  Future<List<Trip>> getTrips() async {
    return MockData.trips;
  }
}
