/// Representa o usuário autenticado no app.
class User {
  /// Cria o usuário com dados mockados.
  const User({
    required this.name,
    required this.role,
    required this.rating,
  });

  /// Nome exibido do usuário.
  final String name;

  /// Tipo de perfil do usuário.
  final String role;

  /// Média de avaliação do usuário.
  final double rating;
}
