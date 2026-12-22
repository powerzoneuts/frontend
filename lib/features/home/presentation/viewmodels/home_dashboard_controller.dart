import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/home/data/repositories/dev_demo_home_dashboard_repository.dart';
import 'package:uts_powerzone/features/home/data/repositories/supabase_home_dashboard_repository.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/home/domain/repositories/home_dashboard_repository.dart';
import 'package:uts_powerzone/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:uts_powerzone/features/onboarding/presentation/viewmodels/onboarding_controller.dart';
import 'package:uts_powerzone/features/schedules/presentation/providers/schedules_providers.dart';
import 'package:uts_powerzone/features/training/presentation/providers/training_providers.dart';

final Provider<HomeDashboardRepository> homeDashboardRepositoryProvider =
    Provider<HomeDashboardRepository>((Ref ref) {
      final AppConfig config = ref.watch(appConfigProvider);
      final bool simActive =
          config.enableDevAuthSimulation &&
          ref.watch(devSimulationActiveProvider);

      if (simActive) {
        final demoSchedules = ref.watch(devDemoSchedulesRepositoryProvider);
        final demoRoutines = ref.watch(devDemoRoutinesRepositoryProvider);
        final demoNotices = ref.watch(devDemoNotificationsRepositoryProvider);
        final clock = ref.watch(schedulesClockProvider);
        return DevDemoHomeDashboardRepository(
          nextReservationResolver: demoSchedules?.currentNextReservation,
          routineTitleResolver: demoRoutines?.currentCardTitle,
          unreadNoticesCountResolver: demoNotices?.currentUnreadCount,
          noticePreviewsResolver: demoNotices?.currentPreviews,
          nowProvider: clock,
        );
      }

      final sb.SupabaseClient? client = ref.watch(supabaseClientProvider);
      return SupabaseHomeDashboardRepository(client: client);
    });

/// Provee el resumen reactivo del dashboard S01 para el usuario autenticado.
final FutureProvider<StudentDashboardSummary> homeDashboardSummaryProvider =
    FutureProvider<StudentDashboardSummary>((Ref ref) async {
      ref.watch(demoSchedulesRevisionProvider);
      ref.watch(noticesRevisionProvider);
      final HomeDashboardRepository repository = ref.watch(
        homeDashboardRepositoryProvider,
      );
      final AuthState authState = ref.watch(authControllerProvider);
      final String? goalLabel = ref
          .watch(onboardingControllerProvider)
          .draft
          .selectedGoal
          ?.label;

      final String userId =
          authState.user?.id ?? authState.session?.userId ?? '';
      return repository.fetchDashboardSummary(
        userId: userId,
        goalLabel: goalLabel,
      );
    });
