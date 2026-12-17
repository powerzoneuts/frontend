import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Confirmacion de finalizacion del onboarding institucional.
class OnboardingCompleteScreen extends ConsumerWidget {
  const OnboardingCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return PzScaffold(
      scrollable: true,
      appBar: const PzTopBar(showBrand: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PzStatusView(
            kind: PzStatusKind.success,
            title: l10n.onboardingCompleteTitle,
            message: l10n.onboardingCompleteSubtitle,
            primaryActionLabel: l10n.onboardingContinueHomeCta,
            onPrimaryAction: () => context.go(AppRoutes.home),
          ),
        ],
      ),
    );
  }
}
