import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backend/demo_backend.dart';
import '../core/storage/offline_cache.dart';
import '../core/storage/preferences.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/events/domain/event_repository.dart';
import '../features/matches/domain/match_repository.dart';
import '../features/members/data/member_card_service.dart';
import '../features/members/domain/app_user.dart';
import '../features/members/domain/member_card.dart';
import '../features/members/domain/member_card_repository.dart';
import '../features/members/domain/profile.dart';
import '../features/members/domain/user_repository.dart';
import '../features/payments/domain/payment_repository.dart';
import '../features/posts/data/cached_post_repository.dart';
import '../features/posts/domain/post_repository.dart';
import 'config.dart';

// Point unique de branchement des données. Les écrans ne lisent que ces
// providers (jamais Firebase directement, règle du guide technique).
//
// Aujourd'hui : back-end de démonstration (Backend.fake). À la tâche T05, les
// providers ci-dessous choisiront l'implémentation Firebase selon
// AppConfig.backend, sans changement dans les écrans.

final demoBackendProvider = Provider<DemoBackend>((ref) {
  final backend = DemoBackend();
  ref.onDispose(backend.dispose);
  return backend;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) => ref.watch(demoBackendProvider));
final userRepositoryProvider = Provider<UserRepository>((ref) => ref.watch(demoBackendProvider));
final membershipRepositoryProvider = Provider<MembershipRepository>((ref) => ref.watch(demoBackendProvider));
final memberCardRepositoryProvider = Provider<MemberCardRepository>((ref) => ref.watch(demoBackendProvider));
final eventRepositoryProvider = Provider<EventRepository>((ref) => ref.watch(demoBackendProvider));
final matchRepositoryProvider = Provider<MatchRepository>((ref) => ref.watch(demoBackendProvider));
final paymentRepositoryProvider = Provider<PaymentRepository>((ref) => ref.watch(demoBackendProvider));

final offlineCacheProvider = Provider<OfflineCache>((ref) => OfflineCache(ref.watch(sharedPreferencesProvider)));

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => CachedPostRepository(ref.watch(demoBackendProvider), ref.watch(offlineCacheProvider)),
);

/// Vérification des cartes : avec la démo, sa propre clé ; sinon celle de la configuration.
final memberCardVerifierProvider = FutureProvider<MemberCardVerifier>((ref) async {
  final config = ref.watch(appConfigProvider);
  final key = config.backend == Backend.fake
      ? await ref.watch(demoBackendProvider).cardPublicKeyBase64()
      : config.memberCardPublicKeyBase64;
  return MemberCardVerifier(key);
});

final memberCardServiceProvider = FutureProvider<MemberCardService>((ref) async => MemberCardService(
      ref.watch(memberCardRepositoryProvider),
      ref.watch(offlineCacheProvider),
      await ref.watch(memberCardVerifierProvider.future),
    ));

// ---------------------------------------------------------------- session

/// Identifiant de la personne connectée (null = visiteur).
final currentUidProvider = StreamProvider<String?>((ref) => ref.watch(authRepositoryProvider).uidChanges());

/// Profil complet de la personne connectée (null = visiteur, ou compte sans profil créé).
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(currentUidProvider).value;
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(uid);
});

/// Profil du parcours utilisateur, pour adapter les écrans.
final profileProvider = Provider<Profile>((ref) => Profile.of(ref.watch(currentUserProvider).value));
