import 'package:uts_powerzone/app/bootstrap.dart';
import 'package:uts_powerzone/core/config/app_config.dart';

Future<void> main() async {
  await bootstrap(AppConfig.prod());
}
