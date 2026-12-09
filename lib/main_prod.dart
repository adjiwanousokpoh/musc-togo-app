import 'app/bootstrap.dart';
import 'app/config.dart';

/// Version prod (Play Store) : flutter build appbundle --flavor prod -t lib/main_prod.dart
Future<void> main() => bootstrap(AppConfig.prod);
