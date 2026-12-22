import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/core/theme/app_theme.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_session.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_user.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/providers/auth_providers.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/features/home/data/repositories/dev_demo_home_dashboard_repository.dart';
import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';
import 'package:uts_powerzone/features/notifications/data/repositories/dev_demo_notifications_repository.dart';
import 'package:uts_powerzone/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_failure.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/domain/services/notification_permission_service.dart';
import 'package:uts_powerzone/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:uts_powerzone/features/notifications/presentation/screens/notices_tab_screen.dart';
import 'package:uts_powerzone/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:uts_powerzone/features/notifications/presentation/viewmodels/notices_controller.dart';
import 'package:uts_powerzone/features/notifications/presentation/viewmodels/notification_preferences_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';

class _FakePermissionService implements NotificationPermissionService {
  _FakePermissionService(this.status);

  SystemNotificationPermissionStatus status;
  int requestCalls = 0;
  int settingsCalls = 0;

  @override
  Future<SystemNotificationPermissionStatus> checkStatus() async => status;

  @override
  Future<SystemNotificationPermissionStatus> requestPermission() async {
    requestCalls += 1;
    return status;
  }

  @override
  Future<bool> openSystemSettings() async {
    settingsCalls += 1;
    return true;
  }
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
      phone: '3000000001',
    ),
    roles: const <UserRole>[UserRole.student],
    activeRole: UserRole.student,
    isSimulated: true,
    consentAccepted: true,
    surveyCompleted: true,
  );
}

void main() {
  final DateTime fixedNow = DateTime(2026, 12, 21, 10, 0);

  group('SupabaseNotificationsRepository & PROD isolation', () {
    test('fails closed with backendPending when not configured', () async {
      const SupabaseNotificationsRepository repo =
          SupabaseNotificationsRepository(client: null);
      expect(repo.isSimulated, isFalse);
      expect(repo.isConfigured, isFalse);

      await expectLater(
        repo.fetchNotices(userId: 'u1'),
        throwsA(
          isA<NotificationServiceUnavailableFailure>().having(
            (NotificationServiceUnavailableFailure f) => f.isBackendPending,
            'isBackendPending',
            isTrue,
          ),
        ),
      );
      await expectLater(
        repo.markAsRead(userId: 'u1', noticeId: 'n1'),
        throwsA(isA<NotificationServiceUnavailableFailure>()),
      );
      await expectLater(
        repo.fetchPreferences(userId: 'u1'),
        throwsA(isA<NotificationServiceUnavailableFailure>()),
      );
      await expectLater(
        repo.updatePreference(
          userId: 'u1',
          category: NoticeCategory.reminder,
          enabled: false,
        ),
        throwsA(isA<NotificationServiceUnavailableFailure>()),
      );
    });

    test('PROD never exposes demo notifications repository', () {
      final AppConfig prod = AppConfig.prod();
      expect(prod.demoNotificationScenarioCode, isEmpty);

      final ProviderContainer container = ProviderContainer(
        overrides: [appConfigProvider.overrideWithValue(prod)],
      );
      addTearDown(container.dispose);

      expect(container.read(devDemoNotificationsRepositoryProvider), isNull);
      expect(
        container.read(notificationsRepositoryProvider),
        isA<SupabaseNotificationsRepository>(),
      );
    });
  });

  group('NoticeTargetRoute whitelist & deduplication', () {
    test(
      'rejects arbitrary payload keys and only allows safe internal routes',
      () {
        expect(
          NoticeTargetRoute.fromPayloadKey('schedules'),
          NoticeTargetRoute.schedules,
        );
        expect(
          NoticeTargetRoute.fromPayloadKey('access'),
          NoticeTargetRoute.access,
        );
        expect(
          NoticeTargetRoute.fromPayloadKey('routines'),
          NoticeTargetRoute.routines,
        );
        expect(
          NoticeTargetRoute.fromPayloadKey('https://evil.example/phish'),
          NoticeTargetRoute.none,
        );
        expect(
          NoticeTargetRoute.fromPayloadKey('/admin/delete'),
          NoticeTargetRoute.none,
        );
      },
    );

    test(
      'deduplicates notices by ID and keeps shared Home unread counter in sync',
      () async {
        final DevDemoNotificationsRepository repo =
            DevDemoNotificationsRepository(nowProvider: () => fixedNow);
        final DevDemoHomeDashboardRepository homeRepo =
            DevDemoHomeDashboardRepository(
              unreadNoticesCountResolver: repo.currentUnreadCount,
              noticePreviewsResolver: repo.currentPreviews,
              nowProvider: () => fixedNow,
            );

        final NoticesPage page0 = await repo.fetchNotices(
          userId: 'u1',
          page: 0,
          pageSize: 5,
        );
        expect(page0.items.length, 5);
        expect(page0.hasMore, isTrue);
        expect(page0.unreadCount, 2);

        // Adding duplicate ID must not increase count.
        repo.addNoticeIfAbsent(page0.items.first);
        expect(repo.currentUnreadCount(), 2);

        // Reading one updates both notices repo and Home summary.
        final int afterRead = await repo.markAsRead(
          userId: 'u1',
          noticeId: 'demo-notice-1',
        );
        expect(afterRead, 1);

        final StudentDashboardSummary summary = await homeRepo
            .fetchDashboardSummary(userId: 'u1');
        expect(summary.unreadNoticesCount, 1);
      },
    );
  });

  group('Error handling & device permission separation', () {
    test('failed markAsRead does not decrement unread counter', () async {
      final DevDemoNotificationsRepository repo =
          DevDemoNotificationsRepository(
            initialScenario: DevNotificationScenario.readError,
            nowProvider: () => fixedNow,
          );
      expect(repo.currentUnreadCount(), 2);

      await expectLater(
        repo.markAsRead(userId: 'u1', noticeId: 'demo-notice-1'),
        throwsA(isA<NotificationNetworkFailure>()),
      );
      expect(repo.currentUnreadCount(), 2);
    });

    test('locked institutional preference cannot be toggled off; denied permission keeps in-app inbox usable', () async {
      final DevDemoNotificationsRepository repo =
          DevDemoNotificationsRepository(nowProvider: () => fixedNow);
      await expectLater(
        repo.updatePreference(
          userId: 'u1',
          category: NoticeCategory.institutional,
          enabled: false,
        ),
        throwsA(isA<NotificationValidationFailure>()),
      );

      final _FakePermissionService permService = _FakePermissionService(
        SystemNotificationPermissionStatus.denied,
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          appConfigProvider.overrideWithValue(AppConfig.devDemo()),
          authControllerProvider.overrideWith(
            () => _AuthorizedAuthController(fixedNow),
          ),
          notificationsRepositoryProvider.overrideWithValue(repo),
          notificationPermissionServiceProvider.overrideWithValue(permService),
        ],
      );
      addTearDown(container.dispose);

      final ProviderSubscription<NotificationPreferencesUiState> prefSub =
          container.listen(
            notificationPreferencesControllerProvider,
            (_, _) {},
          );
      final ProviderSubscription<NoticesUiState> noticeSub = container.listen(
        noticesControllerProvider,
        (_, _) {},
      );
      addTearDown(prefSub.close);
      addTearDown(noticeSub.close);

      await container
          .read(notificationPreferencesControllerProvider.notifier)
          .load();
      await container.read(noticesControllerProvider.notifier).refresh();

      expect(
        container
            .read(notificationPreferencesControllerProvider)
            .permissionStatus,
        SystemNotificationPermissionStatus.denied,
      );
      expect(container.read(noticesControllerProvider).items, isNotEmpty);
    });
  });

  group('UI & accessibility checks', () {
    testWidgets(
      'NoticesTabScreen and NotificationPreferencesScreen render cleanly at 360x640 1.6x dark',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final _FakePermissionService perm = _FakePermissionService(
          SystemNotificationPermissionStatus.notRequested,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(AppConfig.devDemo()),
              devSimulationActiveProvider.overrideWith(
                () => _FixedDevSimActiveNotifier(),
              ),
              authControllerProvider.overrideWith(
                () => _AuthorizedAuthController(fixedNow),
              ),
              notificationsClockProvider.overrideWithValue(() => fixedNow),
              notificationPermissionServiceProvider.overrideWithValue(perm),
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
                child: Scaffold(body: NoticesTabScreen()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Avisos'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appConfigProvider.overrideWithValue(AppConfig.devDemo()),
              devSimulationActiveProvider.overrideWith(
                () => _FixedDevSimActiveNotifier(),
              ),
              authControllerProvider.overrideWith(
                () => _AuthorizedAuthController(fixedNow),
              ),
              notificationsClockProvider.overrideWithValue(() => fixedNow),
              notificationPermissionServiceProvider.overrideWithValue(perm),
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
                child: NotificationPreferencesScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Preferencias de avisos'), findsOneWidget);
        expect(find.text('Permitir notificaciones'), findsOneWidget);
      },
    );
  });
}
