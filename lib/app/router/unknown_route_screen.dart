import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/pz_error_state.dart';
import 'package:uts_powerzone/shared/widgets/pz_primary_button.dart';
import 'package:uts_powerzone/shared/widgets/pz_scaffold.dart';
import 'package:uts_powerzone/shared/widgets/pz_text.dart';

/// Pantalla de respaldo para rutas desconocidas o no habilitadas.
class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({required this.location, super.key});

  final String location;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return PzScaffold(
      scrollable: true,
      appBar: AppBar(title: Text(l10n.unknownRouteTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: AppSpacing.s16),
          PzErrorState(
            title: l10n.unknownRouteTitle,
            message: l10n.unknownRouteMessage,
            icon: Icons.alt_route_rounded,
          ),
          const SizedBox(height: AppSpacing.s12),
          PzText(location, variant: PzTextVariant.metadata),
          const SizedBox(height: AppSpacing.s24),
          PzPrimaryButton(
            label: l10n.unknownRouteAction,
            icon: Icons.home_outlined,
            onPressed: () => context.go(AppRoutes.welcome),
          ),
        ],
      ),
    );
  }
}
