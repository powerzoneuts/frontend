import 'package:uts_powerzone/features/home/domain/entities/student_dashboard_summary.dart';

/// Contrato desacoplado para alimentar el dashboard principal (`S01`) y las
/// vistas de navegacion principal desde datos reales o demostracion DEV.
abstract interface class HomeDashboardRepository {
  Future<StudentDashboardSummary> fetchDashboardSummary({
    required String userId,
    String? goalLabel,
  });
}
