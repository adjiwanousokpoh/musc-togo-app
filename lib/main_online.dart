import 'app/bootstrap.dart';
import 'app/config.dart';

/// Variante de transition : donnÃ©es en ligne, avec les rÃ©glages de dev.
/// flutter run --flavor online -t lib/main_online.dart
Future<void> main() => bootstrap(AppConfig.onlineDev);
