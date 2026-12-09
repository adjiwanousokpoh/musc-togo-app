import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend.dart';

/// Indique si une personne est connectée sur ce téléphone, au moment où le
/// splash screen décide de l'écran suivant (parcours §1.4).
final isSignedInProvider = Provider<bool>((ref) => ref.watch(authRepositoryProvider).currentUid != null);
