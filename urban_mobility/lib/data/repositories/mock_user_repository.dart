import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../mocks/mock_data.dart';

/// Implementação mockada do repositório de usuário.
class MockUserRepository implements UserRepository {
  /// Busca o usuário logado a partir de dados mockados.
  @override
  Future<User> getLoggedUser() async {
    return MockData.loggedUser;
  }
}
