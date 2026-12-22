import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/storage/appearance_preferences_repository.dart';
import 'package:uts_powerzone/core/theme/app_theme.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/training/data/repositories/dev_demo_progress_repository.dart';
import 'package:uts_powerzone/features/training/data/repositories/dev_demo_routines_repository.dart';
import 'package:uts_powerzone/features/training/data/repositories/supabase_progress_repository.dart';
import 'package:uts_powerzone/features/training/data/repositories/supabase_routines_repository.dart';
import 'package:uts_powerzone/features/training/domain/entities/progress_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/routine_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/training_failure.dart';
import 'package:uts_powerzone/features/training/presentation/providers/training_providers.dart';
import 'package:uts_powerzone/features/training/presentation/screens/progress_screen.dart';
import 'package:uts_powerzone/features/training/presentation/screens/routines_screen.dart';
import 'package:uts_powerzone/features/training/presentation/viewmodels/progress_controller.dart';
import 'package:uts_powerzone/features/training/presentation/widgets/weight_evolution_chart.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';

class _MemoryAppearanceRepo implements AppearancePreferencesRepository {
  ThemeMode mode = ThemeMode.dark;
  bool reduced = true;

  @override
  ThemeMode loadThemeMode() => mode;

  @override
  Future<void> saveThemeMode(ThemeMode value) async => mode = value;

  @override
  bool loadReduceTransparency() => reduced;

  @override
  Future<void> saveReduceTransparency(bool value) async => reduced = value;
}

class _FixedDevSimActiveNotifier extends DevSimulationActiveNotifier {
  @override
  bool build() => true;
}

class _AuthorizedAuthController extends AuthController {
  _AuthorizedAuthController(this._now);
  final DateTime _now;

  @override
  AuthState build() => AuthState(
    status: AuthStatus.authorized,
    session: AuthSession(
      userId: 'demo-user-1',
      email: 'camila.torres@correo.uts.edu.co',
      expiresAt: _now.add(const Duration(hours: 2)),
    ),
    user: const AuthUser(
      id: 'demo-user-1',
      email: 'camila.torres@correo.uts.edu.co',
      fullName: 'Camila Torres',
    ),
    roles: const <UserRole>[UserRole.student],
    activeRole: UserRole.student,
    isSimulated: true,
    consentAccepted: true,
    surveyCompleted: true,
  );
}

class _DelayedProgressRepo extends DevDemoProgressRepository {
  _DelayedProgressRepo({required super.nowProvider});

  final Completer<void> gate = Completer<void>();
  int submitCalls = 0;

  @override
  Future<PhysicalProgressRecord> createProgressRecord({
    required String userId,
    required NewProgressRecordInput input,
  }) async {
    submitCalls += 1;
    await gate.future;
    return super.createProgressRecord(userId: userId, input: input);
  }
}

void main() {
  final DateTime fixedNow = DateTime(2026, 12, 21, 10, 0);

  group('Supabase fail-closed & PROD isolation', () {
    test(
      'routines and progress Supabase repos fail closed with pending',
      () async {
        const SupabaseRoutinesRepository rRepo = SupabaseRoutinesRepository(
          client: null,
        );
        const SupabaseProgressRepository pRepo = SupabaseProgressRepository(
          client: null,
        );
        expect(rRepo.isSimulated, isFalse);
        expect(pRepo.isSimulated, isFalse);

        await expectLater(
          rRepo.fetchDailyRoutine(userId: 'u1'),
          throwsA(
            isA<TrainingServiceUnavailableFailure>().having(
              (TrainingServiceUnavailableFailure f) => f.isBackendPending,
              'isBackendPending',
              isTrue,
            ),
          ),
        );
        await expectLater(
          pRepo.fetchProgressOverview(userId: 'u1'),
          throwsA(isA<TrainingServiceUnavailableFailure>()),
        );
        await expectLater(
          pRepo.createProgressRecord(
            userId: 'u1',
            input: NewProgressRecordInput(recordedAt: fixedNow, weightKg: 64.0),
          ),
          throwsA(isA<TrainingServiceUnavailableFailure>()),
        );
      },
    );

    test('PROD never exposes demo routine or progress repositories', () {
      final AppConfig prod = AppConfig.prod();
      expect(prod.demoRoutineScenarioCode, isEmpty);
      expect(prod.demoProgressScenarioCode, isEmpty);

      final ProviderContainer container = ProviderContainer(
        overrides: [appConfigProvider.overrideWithValue(prod)],
      );
      addTearDown(container.dispose);

      expect(container.read(devDemoRoutinesRepositoryProvider), isNull);
      expect(container.read(devDemoProgressRepositoryProvider), isNull);
      expect(
        container.read(routinesRepositoryProvider),
        isA<SupabaseRoutinesRepository>(),
      );
      expect(
        container.read(progressRepositoryProvider),
        isA<SupabaseProgressRepository>(),
      );
    });
  });

  group('DevDemoRoutinesRepository scenarios', () {
    test('returns assigned, updated, restDay, notAssigned, emptyPlan, networkError', () async {
      final DevDemoRoutinesRepository repo = DevDemoRoutinesRepository(
        nowProvider: () => fixedNow,
      );

      final DailyRoutinePlan assigned = await repo.fetchDailyRoutine(
        userId: 'u1',
      );
      expect(assigned.status, RoutineDayStatus.assigned);
      expect(assigned.exercises, isNotEmpty);

      repo.setScenario(DevRoutineScenario.updated);
      final DailyRoutinePlan updated = await repo.fetchDailyRoutine(
        userId: 'u1',
      );
      expect(updated.wasRecentlyUpdated, isTrue);

      repo.setScenario(DevRoutineScenario.restDay);
      expect(
        (await repo.fetchDailyRoutine(userId: 'u1')).status,
        RoutineDayStatus.restDay,
      );

      repo.setScenario(DevRoutineScenario.notAssigned);
      expect(
        (await repo.fetchDailyRoutine(userId: 'u1')).status,
        RoutineDayStatus.notAssigned,
      );

      repo.setScenario(DevRoutineScenario.emptyPlan);
      expect(
        (await repo.fetchDailyRoutine(userId: 'u1')).status,
        RoutineDayStatus.emptyPlan,
      );

      repo.setScenario(DevRoutineScenario.networkError);
      await expectLater(
        repo.fetchDailyRoutine(userId: 'u1'),
        throwsA(isA<TrainingNetworkFailure>()),
      );
    });
  });

  group('Progress repository, filter & controller safety', () {
    test('filters records chronologically and separates sessions from weight count', () async {
      final DevDemoProgressRepository repo = DevDemoProgressRepository(
        nowProvider: () => fixedNow,
        completedSessionsCount: 3,
      );
      final ProgressOverviewSnapshot snap = await repo.fetchProgressOverview(
        userId: 'u1',
      );
      expect(snap.records.length, 4);
      expect(snap.completedSessionsCount, 3);

      final List<PhysicalProgressRecord> d30 = snap.filterChronological(
        ProgressPeriodFilter.last30Days,
        fixedNow,
      );
      expect(d30.length, 3);
      expect(d30.first.recordedAt.isBefore(d30.last.recordedAt), isTrue);

      await repo.createProgressRecord(
        userId: 'u1',
        input: NewProgressRecordInput(recordedAt: fixedNow, weightKg: 64.0),
      );
      final ProgressOverviewSnapshot after = await repo.fetchProgressOverview(
        userId: 'u1',
      );
      expect(after.records.length, 5);
      // Sessions count must NOT increment because of a weight record.
      expect(after.completedSessionsCount, 3);
    });

    test(
      'preserves draft on save error and prevents duplicate submits',
      () async {
        final DevDemoProgressRepository failRepo = DevDemoProgressRepository(
          initialScenario: DevProgressScenario.saveError,
          nowProvider: () => fixedNow,
        );
        final ProviderContainer failContainer = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(AppConfig.devDemo()),
            authControllerProvider.overrideWith(
              () => _AuthorizedAuthController(fixedNow),
            ),
            trainingClockProvider.overrideWithValue(() => fixedNow),
            progressRepositoryProvider.overrideWithValue(failRepo),
          ],
        );
        addTearDown(failContainer.dispose);
        final ProviderSubscription<ProgressUiState> subFail = failContainer
            .listen(progressControllerProvider, (_, _) {});
        addTearDown(subFail.close);

        final ProgressController failCtrl = failContainer.read(
          progressControllerProvider.notifier,
        );
        failCtrl.updateDraft(weightText: '64,3', noteText: 'Nota borrador');
        final bool ok = await failCtrl.submitRecord(
          NewProgressRecordInput(
            recordedAt: fixedNow,
            weightKg: 64.3,
            note: 'Nota borrador',
          ),
        );
        expect(ok, isFalse);
        expect(
          failContainer.read(progressControllerProvider).draft.weightText,
          '64,3',
        );
        expect(
          failContainer.read(progressControllerProvider).submitFailure,
          isA<TrainingNetworkFailure>(),
        );

        // Duplicate submit guard.
        final _DelayedProgressRepo delayedRepo = _DelayedProgressRepo(
          nowProvider: () => fixedNow,
        );
        final ProviderContainer delayedContainer = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(AppConfig.devDemo()),
            authControllerProvider.overrideWith(
              () => _AuthorizedAuthController(fixedNow),
            ),
            trainingClockProvider.overrideWithValue(() => fixedNow),
            progressRepositoryProvider.overrideWithValue(delayedRepo),
          ],
        );
        addTearDown(delayedContainer.dispose);
        final ProviderSubscription<ProgressUiState> subDelayed =
            delayedContainer.listen(progressControllerProvider, (_, _) {});
        addTearDown(subDelayed.close);

        final ProgressController dCtrl = delayedContainer.read(
          progressControllerProvider.notifier,
        );
        final Future<bool> f1 = dCtrl.submitRecord(
          NewProgressRecordInput(recordedAt: fixedNow, weightKg: 64.0),
        );
        final Future<bool> f2 = dCtrl.submitRecord(
          NewProgressRecordInput(recordedAt: fixedNow, weightKg: 64.0),
        );
        expect(await f2, isFalse);
        expect(delayedRepo.submitCalls, 1);
        delayedRepo.gate.complete();
        expect(await f1, isTrue);
      },
    );
  });

  group('UI, chart & accessibility checks', () {
    testWidgets(
      'WeightEvolutionChart handles empty, single and multiple points',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: WeightEvolutionChart(
                records: const <PhysicalProgressRecord>[],
                referenceNow: fixedNow,
              ),
            ),
          ),
        );
        expect(
          find.textContaining('Sin datos en este periodo'),
          findsOneWidget,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: WeightEvolutionChart(
                records: <PhysicalProgressRecord>[
                  PhysicalProgressRecord(
                    recordId: '1',
                    recordedAt: fixedNow,
                    weightKg: 64.5,
                  ),
                ],
                referenceNow: fixedNow,
              ),
            ),
          ),
        );
        expect(find.textContaining('Registro único: 64.5 kg.'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: WeightEvolutionChart(
                records: <PhysicalProgressRecord>[
                  PhysicalProgressRecord(
                    recordId: '1',
                    recordedAt: fixedNow.subtract(const Duration(days: 5)),
                    weightKg: 65.0,
                  ),
                  PhysicalProgressRecord(
                    recordId: '2',
                    recordedAt: fixedNow,
                    weightKg: 64.2,
                  ),
                ],
                referenceNow: fixedNow,
              ),
            ),
          ),
        );
        expect(find.textContaining('64.2 — 65.0 kg.'), findsOneWidget);
      },
    );

    testWidgets(
      'RoutinesScreen and ProgressScreen render at 360x640 1.6x dark',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final _MemoryAppearanceRepo appearanceRepo = _MemoryAppearanceRepo();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(AppConfig.devDemo()),
              appearancePreferencesRepositoryProvider.overrideWithValue(
                appearanceRepo,
              ),
              devSimulationActiveProvider.overrideWith(
                () => _FixedDevSimActiveNotifier(),
              ),
              authControllerProvider.overrideWith(
                () => _AuthorizedAuthController(fixedNow),
              ),
              trainingClockProvider.overrideWithValue(() => fixedNow),
            ],
            child: MaterialApp(
              locale: const Locale('es', 'CO'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: ThemeMode.dark,
              home: const MediaQuery(
                data: MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.6),
                  disableAnimations: true,
                ),
                child: RoutinesScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Mi rutina'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(AppConfig.devDemo()),
              appearancePreferencesRepositoryProvider.overrideWithValue(
                appearanceRepo,
              ),
              devSimulationActiveProvider.overrideWith(
                () => _FixedDevSimActiveNotifier(),
              ),
              authControllerProvider.overrideWith(
                () => _AuthorizedAuthController(fixedNow),
              ),
              trainingClockProvider.overrideWithValue(() => fixedNow),
            ],
            child: MaterialApp(
              locale: const Locale('es', 'CO'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: ThemeMode.dark,
              home: const MediaQuery(
                data: MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.6),
                  disableAnimations: true,
                ),
                child: ProgressScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Mi progreso'), findsOneWidget);
        expect(find.text('Registrar progreso'), findsOneWidget);
      },
    );
  });
}
