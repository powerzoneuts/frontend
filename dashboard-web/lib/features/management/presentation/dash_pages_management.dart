import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';
import 'package:uts_powerzone_dashboard/core/data/dash_repository.dart';
import 'package:uts_powerzone_dashboard/core/models/dash_domain_models.dart';
import 'package:uts_powerzone_dashboard/core/utils/csv_sanitizer.dart';
import 'package:uts_powerzone_dashboard/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';
import 'package:uts_powerzone_dashboard/shared/widgets/dash_primitives.dart';

Widget _withMgmtSnapshot(
  WidgetRef ref,
  Widget Function(DashboardSnapshot snap, DashAuthState auth) builder,
) {
  final DashDataState data = ref.watch(dashSnapshotControllerProvider);
  final DashAuthState auth = ref.watch(dashAuthControllerProvider);

  if (data.isLoading && data.snapshot == null) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(48),
        child: CircularProgressIndicator(),
      ),
    );
  }
  if (data.isBackendPending) {
    return DashStatusPanel(
      icon: Icons.cloud_off_outlined,
      tone: DashBadgeTone.warning,
      title: 'Integración institucional pendiente',
      message:
          data.errorMessage ??
          'Este módulo se conectará con Supabase cuando finalice F08-B.',
      actionLabel: 'Reintentar',
      onAction: () =>
          ref.read(dashSnapshotControllerProvider.notifier).refresh(),
    );
  }
  if (data.snapshot == null) {
    return DashStatusPanel(
      icon: Icons.error_outline_rounded,
      tone: DashBadgeTone.error,
      title: 'Sin datos disponibles',
      message: data.errorMessage ?? 'No pudimos cargar la información.',
      actionLabel: 'Reintentar',
      onAction: () =>
          ref.read(dashSnapshotControllerProvider.notifier).refresh(),
    );
  }
  return builder(data.snapshot!, auth);
}

class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, DashAuthState auth) {
      if (!auth.isAdmin) {
        return const DashStatusPanel(
          icon: Icons.lock_outline_rounded,
          tone: DashBadgeTone.error,
          title: 'Solo administradores',
          message: 'Tu rol no tiene permiso para gestionar cuentas y roles.',
        );
      }
      return DashCard(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const <DataColumn>[
              DataColumn(label: Text('Nombre')),
              DataColumn(label: Text('Correo institucional')),
              DataColumn(label: Text('Rol')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: snap.users
                .map(
                  (ManagedUser u) => DataRow(
                    cells: <DataCell>[
                      DataCell(Text(u.fullName)),
                      DataCell(Text(u.email)),
                      DataCell(
                        DashBadge(
                          label: u.role.displayLabel,
                          tone: u.role == DashRole.admin
                              ? DashBadgeTone.wine
                              : DashBadgeTone.info,
                        ),
                      ),
                      DataCell(
                        DashBadge(
                          label: u.isActive ? 'Activo' : 'Suspendido',
                          tone: u.isActive
                              ? DashBadgeTone.success
                              : DashBadgeTone.error,
                        ),
                      ),
                      DataCell(
                        TextButton(
                          onPressed: () => ref
                              .read(dashSnapshotControllerProvider.notifier)
                              .toggleUserActive(u.id),
                          child: Text(u.isActive ? 'Suspender' : 'Reactivar'),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      );
    });
  }
}

class StudentsPage extends ConsumerWidget {
  const StudentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, DashAuthState auth) {
      final List<ManagedUser> trainers = snap.users
          .where((ManagedUser u) => u.role == DashRole.trainer)
          .toList();
      final List<ManagedUser> students = snap.users.where((ManagedUser u) {
        if (u.role != DashRole.student) return false;
        if (auth.isTrainer && u.assignedTrainerId != auth.user?.id) {
          return false;
        }
        return true;
      }).toList();

      return DashCard(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const <DataColumn>[
              DataColumn(label: Text('Estudiante')),
              DataColumn(label: Text('Programa')),
              DataColumn(label: Text('Objetivo declarado')),
              DataColumn(label: Text('Entrenador asignado')),
            ],
            rows: students.map((ManagedUser s) {
              final ManagedUser? trainer = trainers
                  .where((ManagedUser t) => t.id == s.assignedTrainerId)
                  .firstOrNull;
              return DataRow(
                cells: <DataCell>[
                  DataCell(Text(s.fullName)),
                  DataCell(Text(s.program ?? '—')),
                  DataCell(Text(s.surveyGoal ?? '—')),
                  DataCell(
                    auth.isAdmin
                        ? DropdownButton<String>(
                            value: s.assignedTrainerId,
                            items: trainers
                                .map(
                                  (ManagedUser t) => DropdownMenuItem<String>(
                                    value: t.id,
                                    child: Text(t.fullName),
                                  ),
                                )
                                .toList(),
                            onChanged: (String? next) {
                              if (next != null) {
                                ref
                                    .read(
                                      dashSnapshotControllerProvider.notifier,
                                    )
                                    .assignStudentToTrainer(s.id, next);
                              }
                            },
                          )
                        : Text(trainer?.fullName ?? 'Sin asignar'),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      );
    });
  }
}

class ExercisesPage extends ConsumerWidget {
  const ExercisesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, _) {
      return DashCard(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const <DataColumn>[
              DataColumn(label: Text('Ejercicio')),
              DataColumn(label: Text('Grupo muscular')),
              DataColumn(label: Text('Equipamiento')),
              DataColumn(label: Text('Estado')),
            ],
            rows: snap.exercises
                .map(
                  (ExerciseDefinition e) => DataRow(
                    cells: <DataCell>[
                      DataCell(Text(e.name)),
                      DataCell(Text(e.muscleGroup)),
                      DataCell(Text(e.equipment)),
                      DataCell(
                        DashBadge(
                          label: e.isActive ? 'Activo' : 'Inactivo',
                          tone: e.isActive
                              ? DashBadgeTone.success
                              : DashBadgeTone.neutral,
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      );
    });
  }
}

class RoutinesPage extends ConsumerWidget {
  const RoutinesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, DashAuthState auth) {
      final List<ManagedUser> allowedStudents = snap.users
          .where(
            (ManagedUser u) =>
                u.role == DashRole.student &&
                u.assignedTrainerId == auth.user?.id,
          )
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: snap.routines
            .map(
              (RoutineTemplate r) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: DashCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            r.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          DashBadge(
                            label: r.dayLabel,
                            tone: DashBadgeTone.info,
                          ),
                          DashBadge(
                            label: '${r.exercises.length} ejercicios',
                            tone: DashBadgeTone.neutral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(r.objective),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: r.exercises
                            .map(
                              (RoutineExerciseEntry ex) => Chip(
                                label: Text(
                                  '${ex.exerciseName} · ${ex.setsReps}',
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      if (auth.isTrainer &&
                          allowedStudents.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: allowedStudents
                              .map(
                                (ManagedUser s) => OutlinedButton.icon(
                                  onPressed: () => ref
                                      .read(
                                        dashSnapshotControllerProvider.notifier,
                                      )
                                      .assignRoutineToStudent(r.id, s.id),
                                  icon: const Icon(
                                    Icons.person_add_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    r.assignedStudentIds.contains(s.id)
                                        ? 'Asignada a ${s.fullName}'
                                        : 'Asignar a ${s.fullName}',
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      );
    });
  }
}

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, DashAuthState auth) {
      if (!DashPermissions.canViewPrivateProgress(auth.user?.role)) {
        return const DashStatusPanel(
          icon: Icons.privacy_tip_outlined,
          tone: DashBadgeTone.warning,
          title: 'Acceso restringido por privacidad',
          message: 'Los registros físicos privados solo están visibles para el entrenador asignado con autorización aplicable.',
        );
      }

      final Set<String> myStudentIds = snap.users
          .where((ManagedUser u) => u.assignedTrainerId == auth.user?.id)
          .map((ManagedUser u) => u.id)
          .toSet();
      final List<ProgressEntry> entries = snap.progressEntries
          .where((ProgressEntry e) => myStudentIds.contains(e.studentId))
          .toList();

      return DashCard(
        padding: const EdgeInsets.all(12),
        child: entries.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No hay registros físicos en tu ámbito asignado.'),
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const <DataColumn>[
                    DataColumn(label: Text('Fecha')),
                    DataColumn(label: Text('Estudiante')),
                    DataColumn(label: Text('Peso (kg)')),
                    DataColumn(label: Text('Cintura (cm)')),
                    DataColumn(label: Text('Nota')),
                  ],
                  rows: entries.map((ProgressEntry e) {
                    final String studentName =
                        snap.users
                            .where((ManagedUser u) => u.id == e.studentId)
                            .firstOrNull
                            ?.fullName ??
                        e.studentId;
                    return DataRow(
                      cells: <DataCell>[
                        DataCell(
                          Text(
                            SpanishDateFormatter.formatShortDate(e.recordedAt),
                          ),
                        ),
                        DataCell(Text(studentName)),
                        DataCell(Text(e.weightKg.toStringAsFixed(1))),
                        DataCell(Text(e.waistCm?.toStringAsFixed(1) ?? '—')),
                        DataCell(Text(e.note ?? '—')),
                      ],
                    );
                  }).toList(),
                ),
              ),
      );
    });
  }
}

class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _bodyCtrl = TextEditingController();
  String _audience = 'Todos los estudiantes';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DashCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Publicar comunicado (demo)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Título'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bodyCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Mensaje en texto seguro',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    DropdownButton<String>(
                      value: _audience,
                      items: const <DropdownMenuItem<String>>[
                        DropdownMenuItem<String>(
                          value: 'Todos los estudiantes',
                          child: Text('Todos los estudiantes'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Estudiantes asignados',
                          child: Text('Estudiantes asignados'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Estudiantes con reserva hoy',
                          child: Text('Estudiantes con reserva hoy'),
                        ),
                      ],
                      onChanged: (String? v) {
                        if (v != null) setState(() => _audience = v);
                      },
                    ),
                    FilledButton.icon(
                      onPressed: () async {
                        final bool ok = await ref
                            .read(dashSnapshotControllerProvider.notifier)
                            .publishNotice(
                              title: _titleCtrl.text,
                              body: _bodyCtrl.text,
                              audience: _audience,
                            );
                        if (ok) {
                          _titleCtrl.clear();
                          _bodyCtrl.clear();
                        }
                      },
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Publicar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final PublishedNotice n in snap.notices) ...<Widget>[
            DashCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: <Widget>[
                      DashBadge(label: n.audience, tone: DashBadgeTone.info),
                      DashBadge(
                        label: '${n.recipientCount} destinatarios',
                        tone: DashBadgeTone.neutral,
                      ),
                      DashBadge(
                        label: SpanishDateFormatter.formatDateTime(
                          n.publishedAt,
                        ),
                        tone: DashBadgeTone.neutral,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(n.title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(n.body),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      );
    });
  }
}

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  String? _csvPreview;

  @override
  Widget build(BuildContext context) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DashCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Resumen operativo',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Franjas activas: ${snap.slots.where((TimeSlot s) => s.state != SlotState.inactive).length} · '
                  'Reservas totales: ${snap.bookings.length} · '
                  'Asistencias: ${snap.attendances.length}',
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    final String csv = CsvSanitizer.buildCsv(
                      headers: const <String>[
                        'Franja',
                        'Reservas',
                        'Capacidad',
                        'Estado',
                      ],
                      rows: snap.slots
                          .map(
                            (TimeSlot s) => <Object?>[
                              s.timeLabel,
                              s.bookedCount,
                              s.capacity,
                              s.state.name,
                            ],
                          )
                          .toList(),
                    );
                    setState(() => _csvPreview = csv);
                  },
                  icon: const Icon(Icons.download_outlined, size: 18),
                  label: const Text('Generar vista previa CSV'),
                ),
              ],
            ),
          ),
          if (_csvPreview != null) ...<Widget>[
            const SizedBox(height: 16),
            DashCard(
              child: SelectableText(
                _csvPreview!,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ],
      );
    });
  }
}

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  TextEditingController? _capCtrl;
  TextEditingController? _ttlCtrl;
  TextEditingController? _geoCtrl;

  @override
  void dispose() {
    _capCtrl?.dispose();
    _ttlCtrl?.dispose();
    _geoCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _withMgmtSnapshot(ref, (DashboardSnapshot snap, DashAuthState auth) {
      _capCtrl ??= TextEditingController(
        text: snap.settings.maxCapacity.toString(),
      );
      _ttlCtrl ??= TextEditingController(
        text: snap.settings.qrTtlSeconds.toString(),
      );
      _geoCtrl ??= TextEditingController(
        text: snap.settings.geofenceRadiusMeters.toString(),
      );

      return DashCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Parámetros del gimnasio',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(snap.settings.siteLabel),
            const SizedBox(height: 12),
            if (snap.settings.isPlaceholderGeofence)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: DashBadge(
                  label: 'Mapa de geocerca oficial pendiente de configuración',
                  tone: DashBadgeTone.warning,
                  icon: Icons.map_outlined,
                ),
              ),
            SizedBox(
              width: 300,
              child: TextField(
                controller: _capCtrl,
                enabled: auth.isAdmin,
                decoration: const InputDecoration(
                  labelText: 'Aforo máximo (personas)',
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 300,
              child: TextField(
                controller: _ttlCtrl,
                enabled: auth.isAdmin,
                decoration: const InputDecoration(
                  labelText: 'Vigencia del QR (segundos)',
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: 300,
              child: TextField(
                controller: _geoCtrl,
                enabled: auth.isAdmin,
                decoration: const InputDecoration(
                  labelText: 'Radio geocerca referencia (metros)',
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (auth.isAdmin)
              FilledButton.icon(
                onPressed: () {
                  ref
                      .read(dashSnapshotControllerProvider.notifier)
                      .updateSettings(
                        snap.settings.copyWith(
                          maxCapacity:
                              int.tryParse(_capCtrl!.text) ??
                              snap.settings.maxCapacity,
                          qrTtlSeconds:
                              int.tryParse(_ttlCtrl!.text) ??
                              snap.settings.qrTtlSeconds,
                          geofenceRadiusMeters:
                              int.tryParse(_geoCtrl!.text) ??
                              snap.settings.geofenceRadiusMeters,
                        ),
                      );
                },
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Guardar configuración'),
              )
            else
              const Text(
                'Solo los administradores pueden editar la configuración operativa.',
              ),
          ],
        ),
      );
    });
  }
}
