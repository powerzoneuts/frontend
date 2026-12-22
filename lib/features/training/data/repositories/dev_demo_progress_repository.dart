import 'package:uts_powerzone/features/training/domain/entities/progress_models.dart';
import 'package:uts_powerzone/features/training/domain/entities/training_failure.dart';
import 'package:uts_powerzone/features/training/domain/repositories/progress_repository.dart';

/// Escenarios ficticios de progreso fisico exclusivos de `DEV Demo` y pruebas.
enum DevProgressScenario {
  multiple('multiple'),
  single('single'),
  empty('empty'),
  networkError('network_error'),
  saveError('save_error');

  const DevProgressScenario(this.code);
  final String code;

  static DevProgressScenario fromCode(String? code) {
    final String normalized = (code ?? '').trim().toLowerCase();
    return DevProgressScenario.values.firstWhere(
      (DevProgressScenario s) => s.code == normalized,
      orElse: () => DevProgressScenario.multiple,
    );
  }
}

/// Repositorio en memoria de progreso fisico exclusivo de `DEV Demo`.
class DevDemoProgressRepository implements ProgressRepository {
  DevDemoProgressRepository({
    DevProgressScenario initialScenario = DevProgressScenario.multiple,
    DateTime Function()? nowProvider,
    this.completedSessionsCount = 3,
  }) : _scenario = initialScenario,
       _now = nowProvider ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _now;
  final int completedSessionsCount;
  DevProgressScenario _scenario;
  int _counter = 10;
  late List<PhysicalProgressRecord> _records;

  DevProgressScenario get scenario => _scenario;

  void setScenario(DevProgressScenario next) {
    _scenario = next;
    _seed();
  }

  void _seed() {
    final DateTime now = _now();
    switch (_scenario) {
      case DevProgressScenario.empty:
        _records = <PhysicalProgressRecord>[];
      case DevProgressScenario.single:
        _records = <PhysicalProgressRecord>[
          PhysicalProgressRecord(
            recordId: 'demo-prog-1',
            recordedAt: now.subtract(const Duration(days: 2)),
            weightKg: 64.5,
            waistCm: 76.0,
            note: 'Registro inicial de demostración.',
            isDemoData: true,
          ),
        ];
      case DevProgressScenario.multiple:
      case DevProgressScenario.networkError:
      case DevProgressScenario.saveError:
        _records = <PhysicalProgressRecord>[
          PhysicalProgressRecord(
            recordId: 'demo-prog-1',
            recordedAt: now.subtract(const Duration(days: 42)),
            weightKg: 65.8,
            waistCm: 77.5,
            note: 'Medición referencial de ejemplo.',
            isDemoData: true,
          ),
          PhysicalProgressRecord(
            recordId: 'demo-prog-2',
            recordedAt: now.subtract(const Duration(days: 24)),
            weightKg: 65.1,
            waistCm: 76.8,
            isDemoData: true,
          ),
          PhysicalProgressRecord(
            recordId: 'demo-prog-3',
            recordedAt: now.subtract(const Duration(days: 12)),
            weightKg: 64.6,
            waistCm: 76.2,
            isDemoData: true,
          ),
          PhysicalProgressRecord(
            recordId: 'demo-prog-4',
            recordedAt: now.subtract(const Duration(days: 2)),
            weightKg: 64.2,
            waistCm: 75.9,
            note: 'Registro reciente (demo).',
            isDemoData: true,
          ),
        ];
    }
  }

  @override
  bool get isConfigured => true;

  @override
  bool get isSimulated => true;

  @override
  Future<ProgressOverviewSnapshot> fetchProgressOverview({
    required String userId,
  }) async {
    if (_scenario == DevProgressScenario.networkError) {
      throw const TrainingNetworkFailure(
        message:
            'No pudimos consultar tu historial de progreso en este momento.',
      );
    }
    return ProgressOverviewSnapshot(
      records: List<PhysicalProgressRecord>.unmodifiable(_records),
      completedSessionsCount: completedSessionsCount,
      isDemoData: true,
    );
  }

  @override
  Future<PhysicalProgressRecord> createProgressRecord({
    required String userId,
    required NewProgressRecordInput input,
  }) async {
    if (_scenario == DevProgressScenario.saveError ||
        _scenario == DevProgressScenario.networkError) {
      throw const TrainingNetworkFailure(
        message: 'No pudimos guardar el registro en este momento. Tus datos siguen en el formulario para reintentar.',
      );
    }
    _counter += 1;
    final PhysicalProgressRecord record = PhysicalProgressRecord(
      recordId: 'demo-prog-$_counter',
      recordedAt: input.recordedAt,
      weightKg: input.weightKg,
      waistCm: input.waistCm,
      hipCm: input.hipCm,
      note: input.note,
      isDemoData: true,
    );
    _records.add(record);
    return record;
  }
}
