import '../entities/user.dart';

/// Contrato para obter dados do usuário logado.
abstract class UserRepository {
  /// Retorna o usuário mockado logado.
  Future<User> getLoggedUser();
}
