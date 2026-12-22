import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/config/dash_config.dart';
import 'package:uts_powerzone_dashboard/app/dash_app.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';

void main() {
  const String role = String.fromEnvironment(
    'PZ_DEMO_ROLE',
    defaultValue: 'admin',
  );
  runApp(
    ProviderScope(
      overrides: [
        dashConfigProvider.overrideWithValue(
          DashConfig.devDemo(demoRoleCode: role),
        ),
      ],
      child: const DashApp(),
    ),
  );
}
