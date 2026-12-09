import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Indique si une personne est connectée sur ce téléphone.
///
/// Provisoire : renvoie toujours `false` tant que la connexion par SMS
/// (Firebase Auth, tâche T10) n'est pas branchée. Le reste de l'app ne lit
/// que ce provider : brancher Firebase ici suffira.
final isSignedInProvider = Provider<bool>((ref) => false);
