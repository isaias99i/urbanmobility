import '../entities/promo.dart';

/// Contrato para recuperar promoções e cupons.
abstract class PromoRepository {
  /// Retorna a lista mockada de promoções.
  Future<List<Promo>> getPromos();
}
