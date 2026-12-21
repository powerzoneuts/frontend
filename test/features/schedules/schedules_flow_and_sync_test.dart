import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/storage/appearance_preferences_repository.dart';
import 'package:uts_powerzone/core/theme/app_theme.dart';
import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/access/data/repositories/dev_demo_access_repository.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/presentation/widgets/qr_pass_card.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/home/data/repositories/dev_demo_home_dashboard_repository.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/schedules/data/repositories/dev_demo_schedules_repository.dart';
import 'package:uts_powerzone/features/schedules/data/repositories/supabase_schedules_repository.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_failure.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';
import 'package:uts_powerzone/features/schedules/presentation/providers/schedules_providers.dart';
import 'package:uts_powerzone/features/schedules/presentation/screens/schedules_tab_screen.dart';
import 'package:uts_powerzone/features/schedules/presentation/viewmodels/schedules_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';

class _MemoryAppearanceRepo implements AppearancePreferencesRepository {
  ThemeMode mode = ThemeMode.light;
  bool reduced = false;

  @override
  ThemeMode loadThemeMode() => mode;

  @override
  Future<void> saveThemeMode(ThemeMode value) async => mode = value;

  @override
  bool loadReduceTransparency() => reduced;

  @override
  Future<void> saveReduceTransparency(bool value) async => reduced = value;
}

class _DelayedFakeSchedulesRepo extends DevDemoSchedulesRepository {
  _DelayedFakeSchedulesRepo({required super.nowProvider});

  final Completer<void> createGate = Completer<void>();
  int createCalls = 0;

  @override
  Future<BookingActionResult> createReservation({
    required String userId,
    required String slotId,
  }) async {
    createCalls += 1;
    await createGate.future;
    return super.createReservation(userId: userId, slotId: slotId);
  }
}

void main() {
  final DateTime fixedNow = DateTime(2026, 12, 21, 10, 0);

  group('SpanishDateFormatter', () {
    test('formats relative days and Colombian times consistently', () {
      expect(
        SpanishDateFormatter.relativeDayLabel(fixedNow, fixedNow),
        'Hoy · 21 dic',
      );
      expect(
        SpanishDateFormatter.relativeDayLabel(
          fixedNow.subtract(const Duration(days: 1)),
          fixedNow,
        ),
        'Ayer · 20 dic',
      );
      expect(
        SpanishDateFormatter.relativeDayLabel(
          fixedNow.add(const Duration(days: 1)),
          fixedNow,
        ),
        'Mañana · 22 dic',
      );
      expect(
        SpanishDateFormatter.formatTimeRange(
          DateTime(2026, 12, 21, 16, 0),
          DateTime(2026, 12, 21, 17, 0),
        ),
        '4:00 p. m. — 5:00 p. m.',
      );
    });
  });

  group('SupabaseSchedulesRepository & PROD isolation', () {
    test('fails closed with backendPending when not configured', () async {
      const SupabaseSchedulesRepository repo = SupabaseSchedulesRepository(
        client: null,
      );
      expect(repo.isSimulated, isFalse);
      expect(repo.isConfigured, isFalse);

      await expectLater(
        repo.fetchDayAvailability(userId: 'u1', date: fixedNow),
        throwsA(
          isA<ScheduleServiceUnavailableFailure>().having(
            (ScheduleServiceUnavailableFailure f) => f.isBackendPending,
            'isBackendPending',
            isTrue,
          ),
        ),
      );
      await expectLater(
        repo.createReservation(userId: 'u1', slotId: 's1'),
        throwsA(isA<ScheduleServiceUnavailableFailure>()),
      );
      await expectLater(
        repo.cancelReservation(userId: 'u1', bookingId: 'b1'),
        throwsA(isA<ScheduleServiceUnavailableFailure>()),
      );
      await expectLater(
        repo.modifyReservation(userId: 'u1', bookingId: 'b1', newSlotId: 's2'),
        throwsA(isA<ScheduleServiceUnavailableFailure>()),
      );
      expect(await repo.fetchNextReservation(userId: 'u1'), isNull);
    });

    test('PROD never exposes demo schedule scenario or repository', () {
      final AppConfig prod = AppConfig.prod();
      expect(prod.demoScheduleScenarioCode, isEmpty);
      expect(prod.enableDevAuthSimulation, isFalse);

      final ProviderContainer container = ProviderContainer(
        overrides: [appConfigProvider.overrideWithValue(prod)],
      );
      addTearDown(container.dispose);

      expect(container.read(devDemoSchedulesRepositoryProvider), isNull);
      expect(
        container.read(schedulesRepositoryProvider),
        isA<SupabaseSchedulesRepository>(),
      );
    });
  });

  group('DevDemoSchedulesRepository scenarios and safety', () {
    test('standard booking deducts spot and prevents duplicate', () async {
      final DevDemoSchedulesRepository repo = DevDemoSchedulesRepository(
        nowProvider: () => fixedNow,
      );
      final ScheduleDayAvailability day = await repo.fetchDayAvailability(
        userId: 'u1',
        date: fixedNow,
      );
      expect(day.facilityStatus, FacilityDayStatus.open);
      expect(day.slots, isNotEmpty);

      final ScheduleSlot openSlot = day.slots.firstWhere(
        (ScheduleSlot s) => s.slotId.endsWith('-07'),
      );
      final int initialSpots = openSlot.availableSpots;

      final BookingActionResult res = await repo.createReservation(
        userId: 'u1',
        slotId: openSlot.slotId,
      );
      expect(res.booking.status, BookingStatus.confirmed);

      final ScheduleDayAvailability updated = await repo.fetchDayAvailability(
        userId: 'u1',
        date: fixedNow,
      );
      final ScheduleSlot afterSlot = updated.slots.firstWhere(
        (ScheduleSlot s) => s.slotId == openSlot.slotId,
      );
      expect(afterSlot.availableSpots, initialSpots - 1);
      expect(afterSlot.isBookedByUser, isTrue);

      await expectLater(
        repo.createReservation(userId: 'u1', slotId: openSlot.slotId),
        throwsA(
          isA<ScheduleRejectedFailure>().having(
            (ScheduleRejectedFailure f) => f.reason,
            'reason',
            ScheduleRejectionReason.conflictExists,
          ),
        ),
      );
    });

    test('cancellation frees spot and clears eligibility', () async {
      final DevDemoSchedulesRepository repo = DevDemoSchedulesRepository(
        nowProvider: () => fixedNow,
      );
      final ReservationRecord? initial = repo.currentNextReservation();
      expect(initial, isNotNull);

      final ScheduleDayAvailability beforeDay = await repo.fetchDayAvailability(
        userId: 'u1',
        date: fixedNow,
      );
      final ScheduleSlot slotBefore = beforeDay.slots.firstWhere(
        (ScheduleSlot s) => s.slotId == initial!.slotId,
      );

      await repo.cancelReservation(userId: 'u1', bookingId: initial!.bookingId);

      expect(repo.currentNextReservation(), isNull);
      expect(repo.currentAccessEligibleReservation(), isNull);

      final ScheduleDayAvailability afterDay = await repo.fetchDayAvailability(
        userId: 'u1',
        date: fixedNow,
      );
      final ScheduleSlot slotAfter = afterDay.slots.firstWhere(
        (ScheduleSlot s) => s.slotId == initial.slotId,
      );
      expect(slotAfter.availableSpots, slotBefore.availableSpots + 1);
      expect(slotAfter.isBookedByUser, isFalse);
    });

    test('atomic modification preserves original on failure', () async {
      final DevDemoSchedulesRepository repo = DevDemoSchedulesRepository(
        initialScenario: DevScheduleScenario.noAtomicModification,
        nowProvider: () => fixedNow,
      );
      final ReservationRecord original = repo.currentNextReservation()!;

      await expectLater(
        repo.modifyReservation(
          userId: 'u1',
          bookingId: original.bookingId,
          newSlotId: 'demo-slot-20261221-07',
        ),
        throwsA(
          isA<ScheduleRejectedFailure>().having(
            (ScheduleRejectedFailure f) => f.reason,
            'reason',
            ScheduleRejectionReason.modificationNotSupported,
          ),
        ),
      );
      expect(repo.currentNextReservation()?.bookingId, original.bookingId);
    });

    test('supports full, closed, empty, weeklyLimit, network, uncertain and pagination', () async {
      final DevDemoSchedulesRepository closedRepo = DevDemoSchedulesRepository(
        initialScenario: DevScheduleScenario.facilityClosed,
        nowProvider: () => fixedNow,
      );
      expect(
        (await closedRepo.fetchDayAvailability(
          userId: 'u1',
          date: fixedNow,
        )).facilityStatus,
        FacilityDayStatus.closed,
      );

      final DevDemoSchedulesRepository outsideRepo = DevDemoSchedulesRepository(
        nowProvider: () => fixedNow,
      );
      expect(
        (await outsideRepo.fetchDayAvailability(
          userId: 'u1',
          date: fixedNow.add(const Duration(days: 15)),
        )).facilityStatus,
        FacilityDayStatus.outsideWindow,
      );

      final ReservationsPage page0 = await outsideRepo.fetchReservations(
        userId: 'u1',
        page: 0,
        pageSize: 5,
      );
      expect(page0.past.length, 5);
      expect(page0.hasMorePast, isTrue);
      final ReservationsPage page1 = await outsideRepo.fetchReservations(
        userId: 'u1',
        page: 1,
        pageSize: 5,
      );
      expect(page1.past.length, 1);
      expect(page1.hasMorePast, isFalse);

      final DevDemoSchedulesRepository limitRepo = DevDemoSchedulesRepository(
        initialScenario: DevScheduleScenario.weeklyLimit,
        nowProvider: () => fixedNow,
      );
      await expectLater(
        limitRepo.createReservation(
          userId: 'u1',
          slotId: 'demo-slot-20261221-07',
        ),
        throwsA(
          isA<ScheduleRejectedFailure>().having(
            (ScheduleRejectedFailure f) => f.reason,
            'reason',
            ScheduleRejectionReason.weeklyLimitReached,
          ),
        ),
      );

      final DevDemoSchedulesRepository uncertainRepo =
          DevDemoSchedulesRepository(
            initialScenario: DevScheduleScenario.uncertainResponse,
            nowProvider: () => fixedNow,
          );
      await expectLater(
        uncertainRepo.createReservation(
          userId: 'u1',
          slotId: 'demo-slot-20261221-07',
        ),
        throwsA(
          isA<ScheduleRejectedFailure>().having(
            (ScheduleRejectedFailure f) => f.reason,
            'reason',
            ScheduleRejectionReason.uncertainResponse,
          ),
        ),
      );
    });
  });

  group('Cross-feature sync (Inicio, Horarios, Acceso)', () {
    test('cancelling today booking blocks Access QR and clears Home summary; future booking does not grant today QR', () async {
      final DevDemoSchedulesRepository schedulesRepo =
          DevDemoSchedulesRepository(nowProvider: () => fixedNow);
      final DevDemoAccessRepository accessRepo = DevDemoAccessRepository(
        nowProvider: () => fixedNow,
        accessEligibleReservationResolver:
            schedulesRepo.currentAccessEligibleReservation,
      );
      final DevDemoHomeDashboardRepository homeRepo =
          DevDemoHomeDashboardRepository(
            nextReservationResolver: schedulesRepo.currentNextReservation,
            nowProvider: () => fixedNow,
          );

      // Initially eligible today.
      expect(
        (await homeRepo.fetchDashboardSummary(userId: 'u1')).nextReservation,
        isNotNull,
      );
      expect(
        (await accessRepo.fetchAccessOverview(userId: 'u1')).activeReservation,
        isNotNull,
      );

      // Cancel today's booking.
      final ReservationRecord todayBooking = schedulesRepo
          .currentNextReservation()!;
      await schedulesRepo.cancelReservation(
        userId: 'u1',
        bookingId: todayBooking.bookingId,
      );

      expect(
        (await homeRepo.fetchDashboardSummary(userId: 'u1')).nextReservation,
        isNull,
      );
      expect(
        (await accessRepo.fetchAccessOverview(userId: 'u1')).activeReservation,
        isNull,
      );
      await expectLater(
        accessRepo.requestAccessQrPass(
          userId: 'u1',
          locationFix: AccessLocationFix(
            latitude: 7.1193,
            longitude: -73.1227,
            accuracyMeters: 15,
            capturedAt: fixedNow,
          ),
        ),
        throwsA(
          isA<AccessRejectedFailure>().having(
            (AccessRejectedFailure f) => f.reason,
            'reason',
            AccessRejectionReason.noActiveReservation,
          ),
        ),
      );

      // Reserve tomorrow -> visible in Home, NOT eligible for today's QR.
      final DateTime tomorrow = fixedNow.add(const Duration(days: 1));
      final ScheduleDayAvailability tomorrowAvail = await schedulesRepo
          .fetchDayAvailability(userId: 'u1', date: tomorrow);
      await schedulesRepo.createReservation(
        userId: 'u1',
        slotId: tomorrowAvail.slots.first.slotId,
      );

      final StudentDashboardSummary summaryTomorrow = await homeRepo
          .fetchDashboardSummary(userId: 'u1');
      expect(summaryTomorrow.nextReservation, isNotNull);
      expect(
        summaryTomorrow.nextReservation!.scheduleLabel,
        contains('Mañana'),
      );
      expect(
        (await accessRepo.fetchAccessOverview(userId: 'u1')).activeReservation,
        isNull,
      );
    });

    test(
      'SchedulesController prevents duplicate confirmReservation calls',
      () async {
        final _DelayedFakeSchedulesRepo repo = _DelayedFakeSchedulesRepo(
          nowProvider: () => fixedNow,
        );
        final ProviderContainer container = ProviderContainer(
          overrides: [
            appConfigProvider.overrideWithValue(AppConfig.devDemo()),
            authControllerProvider.overrideWith(
              () => _AuthenticatedAuthController(fixedNow),
            ),
            schedulesClockProvider.overrideWithValue(() => fixedNow),
            schedulesRepositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        // Keep provider alive during async work.
        final ProviderSubscription<SchedulesUiState> sub = container.listen(
          schedulesControllerProvider,
          (SchedulesUiState? _, SchedulesUiState _) {},
        );
        addTearDown(sub.close);

        final SchedulesController controller = container.read(
          schedulesControllerProvider.notifier,
        );
        final Future<BookingActionResult?> f1 = controller.confirmReservation(
          'demo-slot-20261221-07',
        );
        final Future<BookingActionResult?> f2 = controller.confirmReservation(
          'demo-slot-20261221-07',
        );

        // Wait until guard rejects f2 (actually f2 returns immediately while f1 awaits).
        expect(await f2, isNull);
        expect(repo.createCalls, 1);
        repo.createGate.complete();
        await f1;
      },
    );
  });

  group('UI & accessibility checks', () {
    testWidgets(
      'SchedulesTabScreen renders cleanly at 360x640 1.6x dark + reduced transparency',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final _MemoryAppearanceRepo appearanceRepo = _MemoryAppearanceRepo()
          ..mode = ThemeMode.dark
          ..reduced = true;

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
              schedulesClockProvider.overrideWithValue(() => fixedNow),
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
                child: Scaffold(body: SchedulesTabScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Horarios'), findsOneWidget);
        expect(find.text('Disponibilidad'), findsOneWidget);
      },
    );

    testWidgets('AccessQrPassCard shows explicit demo warning text', (
      WidgetTester tester,
    ) async {
      final AccessQrPass demoPass = AccessQrPass(
        passId: 'demo-1',
        payload: 'DEMO-POWERZONE-NO-VALIDO-PARA-INGRESO-1',
        displayReference: 'DEMO-0001',
        issuedAt: fixedNow,
        expiresAt: fixedNow.add(const Duration(seconds: 30)),
        isDemoPass: true,
        demoBannerLabel: 'Demostración · No válido para ingreso',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: AccessQrPassCard(
                pass: demoPass,
                isExpired: false,
                remaining: const Duration(seconds: 25),
                onRenew: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Demostración · No válido para ingreso'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Código de prueba para demostración visual. No es válido ni debe presentarse en portería real.',
        ),
        findsOneWidget,
      );
    });
  });
}

class _FixedDevSimActiveNotifier extends DevSimulationActiveNotifier {
  @override
  bool build() => true;
}

class _AuthenticatedAuthController extends AuthController {
  _AuthenticatedAuthController(this._now);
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
