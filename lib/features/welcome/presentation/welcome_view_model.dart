import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/constants/app_constants.dart';

/// Estado de presentacion para la bienvenida provisional de Fase 00.
@immutable
class WelcomeViewState {
  const WelcomeViewState({
    required this.environmentCode,
    required this.proposalCode,
    required this.enableDesignPreview,
  });

  final String environmentCode;
  final String proposalCode;
  final bool enableDesignPreview;
}

/// ViewModel de la pantalla de bienvenida tecnica provisional.
class WelcomeViewModel extends Notifier<WelcomeViewState> {
  @override
  WelcomeViewState build() {
    final AppConfig config = ref.watch(appConfigProvider);
    return WelcomeViewState(
      environmentCode: config.environment.code,
      proposalCode: AppConstants.proposalCode,
      enableDesignPreview: config.enableDesignPreview,
    );
  }
}

final NotifierProvider<WelcomeViewModel, WelcomeViewState>
welcomeViewModelProvider = NotifierProvider<WelcomeViewModel, WelcomeViewState>(
  WelcomeViewModel.new,
);
