import '../../domain/entities/promo.dart';
import '../../domain/repositories/promo_repository.dart';
import '../mocks/mock_data.dart';

/// Implementação mockada do repositório de promoções.
class MockPromoRepository implements PromoRepository {
  /// Busca as promoções a partir de dados mockados.
  @override
  Future<List<Promo>> getPromos() async {
    return MockData.promos;
  }
}
