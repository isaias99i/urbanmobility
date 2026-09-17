import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../data/repositories/mock_user_repository.dart';
import '../../controllers/account_controller.dart';
import '../../widgets/action_tile.dart';
import '../../widgets/rating_row.dart';
import '../../widgets/section_header.dart';
import '../../widgets/user_card.dart';

/// Tela de perfil e configurações do usuário.
class AccountScreen extends StatefulWidget {
  /// Cria a tela de conta.
  const AccountScreen({super.key});

  @override
  /// Cria o estado responsável pela tela.
  State<AccountScreen> createState() => _AccountScreenState();
}

/// Estado da tela de conta com dados mockados.
class _AccountScreenState extends State<AccountScreen> {
  late final AccountController _controller;

  @override
  /// Inicializa o controller e carrega dados do usuário.
  void initState() {
    // Inicializa o controller e carrega dados do usuário.
    super.initState();
    _controller = AccountController(
      userRepository: MockUserRepository(),
    )..load();
  }

  @override
  /// Libera o controller ao sair da tela.
  void dispose() {
    // Libera o controller ao sair da tela.
    _controller.dispose();
    super.dispose();
  }

  @override
  /// Constrói a UI da tela de conta.
  Widget build(BuildContext context) {
    // Atualiza a UI sempre que o controller mudar.
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final user = _controller.user;
        final palette = context.palette;
        final colorScheme = Theme.of(context).colorScheme;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),
              Text(
                'Conta',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Gerencie sua experiência e preferências.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (user != null) UserCard(user: user),
              const SizedBox(height: AppSpacing.md),
              if (user != null)
                Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: palette.secondary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    RatingRow(rating: user.rating),
                  ],
                ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Aparência'),
              const SizedBox(height: AppSpacing.md),
              AnimatedBuilder(
                animation: ThemeModeController.instance,
                builder: (context, _) {
                  final current = ThemeModeController.instance.themeMode;
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: palette.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tema',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('Sistema'),
                              icon: Icon(Icons.settings_suggest_rounded),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Claro'),
                              icon: Icon(Icons.light_mode_rounded),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Escuro'),
                              icon: Icon(Icons.dark_mode_rounded),
                            ),
                          ],
                          selected: {current},
                          onSelectionChanged: (selection) {
                            // Atualiza e persiste o tema escolhido pelo usuário.
                            final next = selection.first;
                            ThemeModeController.instance.setThemeMode(next);
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Dica: “Sistema” acompanha o modo escuro/claro do aparelho.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: palette.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Acesso rápido'),
              const SizedBox(height: AppSpacing.md),
              const ActionTile(
                icon: Icons.history_rounded,
                title: 'Histórico de viagens',
                subtitle: 'Veja detalhes das últimas viagens',
              ),
              const SizedBox(height: AppSpacing.md),
              const ActionTile(
                icon: Icons.reviews_rounded,
                title: 'Avaliações',
                subtitle: 'Sua média e feedbacks recentes',
              ),
              const SizedBox(height: AppSpacing.md),
              const ActionTile(
                icon: Icons.report_problem_rounded,
                title: 'Reclamações',
                subtitle: 'Central de ajuda e suporte',
              ),
              const SizedBox(height: AppSpacing.md),
              const ActionTile(
                icon: Icons.notifications_active_rounded,
                title: 'Notificações',
                subtitle: 'Alertas e novidades personalizadas',
              ),
              const SizedBox(height: AppSpacing.md),
              const ActionTile(
                icon: Icons.local_offer_rounded,
                title: 'Cupons',
                subtitle: 'Descontos ativos e campanhas',
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Pagamentos'),
              const SizedBox(height: AppSpacing.md),
              const ActionTile(
                icon: Icons.qr_code_2_rounded,
                title: 'Pix',
                subtitle: 'Chave cadastrada para corridas',
              ),
              const SizedBox(height: AppSpacing.md),
              const ActionTile(
                icon: Icons.credit_card_rounded,
                title: 'Cartão',
                subtitle: 'Visa •••• 2041',
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Login rápido'),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.business_center_rounded),
                      label: const Text('Microsoft'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.surface,
                        foregroundColor: palette.textPrimary,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: palette.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.g_mobiledata_rounded),
                      label: const Text('Google'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        );
      },
    );
  }
}
