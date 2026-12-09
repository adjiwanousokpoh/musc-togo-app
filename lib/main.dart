import 'app/bootstrap.dart';
import 'app/config.dart';

/// Point d'entrée par défaut (`flutter run` sans -t) : version dev.
Future<void> main() => bootstrap(AppConfig.dev);
