import 'app/bootstrap.dart';
import 'app/config.dart';

/// Version dev : flutter run --flavor dev -t lib/main_dev.dart
Future<void> main() => bootstrap(AppConfig.dev);
