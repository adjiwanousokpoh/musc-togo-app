import 'app/bootstrap.dart';
import 'app/config.dart';

/// Variante de transition : données en ligne, avec les réglages de dev.
/// flutter run --flavor online -t lib/main_online.dart
Future<void> main() => bootstrap(AppConfig.onlineDev);
