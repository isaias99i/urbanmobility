import 'package:flutter/material.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

/// Controla o estado da tela de conta.
class AccountController extends ChangeNotifier {
  /// Cria o controller com o repositório de usuário.
  AccountController({required UserRepository userRepository})
      : _userRepository = userRepository;

  final UserRepository _userRepository;
  User? _user;

  /// Retorna o usuário carregado.
  User? get user => _user;

  /// Carrega os dados mockados do usuário.
  Future<void> load() async {
    _user = await _userRepository.getLoggedUser();
    notifyListeners();
  }
}
