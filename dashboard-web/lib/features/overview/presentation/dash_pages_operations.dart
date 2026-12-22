import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/providers/dash_providers.dart';
import 'package:uts_powerzone_dashboard/app/router/dash_routes.dart';
import 'package:uts_powerzone_dashboard/app/theme/dash_colors.dart';
import 'package:uts_powerzone_dashboard/core/data/dash_repository.dart';
import 'package:uts_powerzone_dashboard/core/models/dash_domain_models.dart';
import 'package:uts_powerzone_dashboard/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone_dashboard/features/auth/domain/dash_auth_models.dart';
import 'package:uts_powerzone_dashboard/shared/widgets/dash_primitives.dart';

Widget _withSnapshot(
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
      message: data.errorMessage ?? 'El panel está listo para conectarse a Supabase y Microsoft Entra ID cuando se habilite F08-B.',
      actionLabel: 'Reintentar',
      onAction: () =>
          ref.read(dashSnapshotControllerProvider.notifier).refresh(),
    );
  }
  if (data.snapshot == null) {
    return DashStatusPanel(
      icon: Icons.error_outline_rounded,
      tone: DashBadgeTone.error,
      title: 'No pudimos cargar los datos',
      message:
          data.errorMessage ?? 'Ocurrió un error al consultar el servicio.',
      actionLabel: 'Reintentar',
      onAction: () =>
          ref.read(dashSnapshotControllerProvider.notifier).refresh(),
    );
  }
  return builder(data.snapshot!, auth);
}

class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withSnapshot(ref, (DashboardSnapshot snap, DashAuthState auth) {
      final DashColorTheme c = context.dashColors;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (snap.isDemo) ...<Widget>[
            const Align(
              alignment: Alignment.centerLeft,
              child: DashBadge(
                label: 'Datos ficticios de demostración (sin conexión a móvil)',
                tone: DashBadgeTone.info,
                icon: Icons.visibility_outlined,
              ),
            ),
            const SizedBox(height: 16),
          ],
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double w = constraints.maxWidth;
              final int cols = w >= 860 ? 4 : (w >= 480 ? 2 : 1);
              final double cardWidth = (w - (16 * (cols - 1))) / cols;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: <Widget>[
                  SizedBox(
                    width: cardWidth,
                    child: DashKpiCard(
                      label: 'Personas presentes',
                      value:
                          '${snap.openAttendanceCount} / ${snap.settings.maxCapacity}',
                      subtitle: 'Aforo físico en sala',
                      icon: Icons.groups_rounded,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: DashKpiCard(
                      label: 'Ocupación física',
                      value: '${snap.occupancyPercent.toStringAsFixed(0)} %',
                      subtitle: 'Distinto a cupos de franja',
                      icon: Icons.pie_chart_outline_rounded,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: DashKpiCard(
                      label: 'Reservas del día',
                      value: '${snap.activeBookingsCount}',
                      subtitle: 'Confirmadas o atendidas',
                      icon: Icons.event_available_outlined,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: DashKpiCard(
                      label: 'Asistencias registradas',
                      value: '${snap.attendances.length}',
                      subtitle:
                          'Actualizado ${SpanishDateFormatter.formatTime(snap.lastUpdatedAt)}',
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          DashCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Ocupación por franja (reservas)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(DashRoutes.schedules),
                      child: const Text('Ver franjas'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (final TimeSlot slot in snap.slots) ...<Widget>[
                  Row(
                    children: <Widget>[
                      SizedBox(
                        width: 170,
                        child: Text(
                          slot.timeLabel,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            minHeight: 10,
                            value: slot.capacity > 0
                                ? (slot.bookedCount / slot.capacity).clamp(
                                    0.0,
                                    1.0,
                                  )
                                : 0,
                            backgroundColor: c.surfaceSubtle,
                            color: slot.state == SlotState.full
                                ? c.error
                                : c.brandHighlight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 72,
                        child: Text(
                          '${slot.bookedCount}/${slot.capacity}',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => context.go(DashRoutes.attendance),
                icon: const Icon(Icons.groups_outlined, size: 18),
                label: const Text('Ver presentes'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go(DashRoutes.notices),
                icon: const Icon(Icons.campaign_outlined, size: 18),
                label: const Text('Publicar comunicado'),
              ),
              if (auth.isAdmin)
                OutlinedButton.icon(
                  onPressed: () => context.go(DashRoutes.users),
                  icon: const Icon(Icons.manage_accounts_outlined, size: 18),
                  label: const Text('Gestionar usuarios'),
                ),
            ],
          ),
        ],
      );
    });
  }
}

class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  String _query = '';
  bool _onlyOpen = false;

  @override
  Widget build(BuildContext context) {
    return _withSnapshot(ref, (DashboardSnapshot snap, _) {
      final List<AttendanceRecord> rows = snap.attendances.where((
        AttendanceRecord a,
      ) {
        if (_onlyOpen && !a.isOpen) return false;
        if (_query.isNotEmpty &&
            !a.studentName.toLowerCase().contains(_query.toLowerCase())) {
          return false;
        }
        return true;
      }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DashCard(
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 280,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Buscar estudiante',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (String v) => setState(() => _query = v),
                  ),
                ),
                FilterChip(
                  label: const Text('Solo sesiones abiertas'),
                  selected: _onlyOpen,
                  onSelected: (bool v) => setState(() => _onlyOpen = v),
                ),
                DashBadge(
                  label: '${rows.length} registros',
                  tone: DashBadgeTone.neutral,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          DashCard(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const <DataColumn>[
                  DataColumn(label: Text('Estudiante')),
                  DataColumn(label: Text('Franja')),
                  DataColumn(label: Text('Entrada')),
                  DataColumn(label: Text('Salida')),
                  DataColumn(label: Text('Duración')),
                  DataColumn(label: Text('Estado')),
                ],
                rows: rows
                    .map(
                      (AttendanceRecord a) => DataRow(
                        cells: <DataCell>[
                          DataCell(Text(a.studentName)),
                          DataCell(Text(a.slotLabel)),
                          DataCell(
                            Text(SpanishDateFormatter.formatTime(a.checkInAt)),
                          ),
                          DataCell(
                            Text(
                              a.checkOutAt == null
                                  ? '—'
                                  : SpanishDateFormatter.formatTime(
                                      a.checkOutAt!,
                                    ),
                            ),
                          ),
                          DataCell(
                            Text(
                              a.durationMinutes == null
                                  ? '—'
                                  : '${a.durationMinutes} min',
                            ),
                          ),
                          DataCell(
                            DashBadge(
                              label: a.isOpen
                                  ? 'Abierta'
                                  : (a.manualEntry ? 'Manual' : 'Finalizada'),
                              tone: a.isOpen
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
          ),
        ],
      );
    });
  }
}

class SchedulesPage extends ConsumerWidget {
  const SchedulesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withSnapshot(ref, (DashboardSnapshot snap, DashAuthState auth) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Franjas del día',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (auth.isAdmin)
                FilledButton.icon(
                  onPressed: () => _openCreateSlotDialog(context, ref),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Nueva franja'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          DashCard(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const <DataColumn>[
                  DataColumn(label: Text('Horario')),
                  DataColumn(label: Text('Reservas / Cupo')),
                  DataColumn(label: Text('Estado')),
                  DataColumn(label: Text('Acciones')),
                ],
                rows: snap.slots
                    .map(
                      (TimeSlot s) => DataRow(
                        cells: <DataCell>[
                          DataCell(Text(s.timeLabel)),
                          DataCell(Text('${s.bookedCount} / ${s.capacity}')),
                          DataCell(
                            DashBadge(
                              label: switch (s.state) {
                                SlotState.active => 'Activa',
                                SlotState.full => 'Llena',
                                SlotState.inactive => 'Inactiva',
                              },
                              tone: switch (s.state) {
                                SlotState.active => DashBadgeTone.success,
                                SlotState.full => DashBadgeTone.warning,
                                SlotState.inactive => DashBadgeTone.neutral,
                              },
                            ),
                          ),
                          DataCell(
                            auth.isAdmin
                                ? TextButton(
                                    onPressed: () => ref
                                        .read(
                                          dashSnapshotControllerProvider
                                              .notifier,
                                        )
                                        .toggleSlotActive(s.id),
                                    child: Text(
                                      s.state == SlotState.inactive
                                          ? 'Activar'
                                          : 'Desactivar',
                                    ),
                                  )
                                : const Text('Solo consulta'),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      );
    });
  }

  Future<void> _openCreateSlotDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final TextEditingController startCtrl = TextEditingController(text: '20');
    final TextEditingController endCtrl = TextEditingController(text: '21');
    final TextEditingController capCtrl = TextEditingController(text: '25');
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Crear franja horaria'),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: startCtrl,
                decoration: const InputDecoration(
                  labelText: 'Hora inicio (0-23)',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: endCtrl,
                decoration: const InputDecoration(labelText: 'Hora fin (0-23)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: capCtrl,
                decoration: const InputDecoration(labelText: 'Cupo máximo'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(dashSnapshotControllerProvider.notifier)
          .createSlot(
            date: DateTime.now(),
            startHour: int.tryParse(startCtrl.text) ?? 20,
            endHour: int.tryParse(endCtrl.text) ?? 21,
            capacity: int.tryParse(capCtrl.text) ?? 25,
          );
    }
    startCtrl.dispose();
    endCtrl.dispose();
    capCtrl.dispose();
  }
}

class BookingsPage extends ConsumerWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _withSnapshot(ref, (DashboardSnapshot snap, _) {
      return DashCard(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const <DataColumn>[
              DataColumn(label: Text('Estudiante')),
              DataColumn(label: Text('Franja')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: snap.bookings
                .map(
                  (BookingRecord b) => DataRow(
                    cells: <DataCell>[
                      DataCell(Text(b.studentName)),
                      DataCell(Text(b.slotLabel)),
                      DataCell(
                        DashBadge(
                          label: switch (b.state) {
                            BookingState.confirmed => 'Confirmada',
                            BookingState.attended => 'Asistida',
                            BookingState.cancelled => 'Cancelada',
                            BookingState.noShow => 'Inasistencia',
                          },
                          tone: switch (b.state) {
                            BookingState.confirmed => DashBadgeTone.info,
                            BookingState.attended => DashBadgeTone.success,
                            BookingState.cancelled => DashBadgeTone.error,
                            BookingState.noShow => DashBadgeTone.warning,
                          },
                        ),
                      ),
                      DataCell(
                        b.state == BookingState.confirmed
                            ? Row(
                                children: <Widget>[
                                  TextButton(
                                    onPressed: () => ref
                                        .read(
                                          dashSnapshotControllerProvider
                                              .notifier,
                                        )
                                        .registerManualAttendance(
                                          b.id,
                                          'Registro manual desde panel web (demo)',
                                        ),
                                    child: const Text('Marcar asistencia'),
                                  ),
                                  TextButton(
                                    onPressed: () => ref
                                        .read(
                                          dashSnapshotControllerProvider
                                              .notifier,
                                        )
                                        .cancelBooking(
                                          b.id,
                                          'Cancelación operativa (demo)',
                                        ),
                                    child: const Text('Cancelar'),
                                  ),
                                ],
                              )
                            : const Text('—'),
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
