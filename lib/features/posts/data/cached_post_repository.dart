import 'dart:async';

import '../../../core/audience.dart';
import '../../../core/storage/offline_cache.dart';
import '../../members/domain/profile.dart';
import '../domain/post.dart';
import '../domain/post_repository.dart';

/// Annonces avec repli hors connexion : affiche d'abord les dernières annonces
/// gardées sur le téléphone, puis celles du serveur dès qu'elles arrivent, et
/// les garde à leur tour. Sans réseau, les annonces gardées restent affichées.
class CachedPostRepository implements PostRepository {
  CachedPostRepository(this._remote, this._cache);

  final PostRepository _remote;
  final OfflineCache _cache;

  @override
  Stream<List<Post>> watchPosts(Profile profile) async* {
    // Le cache peut contenir des annonces internes : on refiltre selon le profil.
    final cached = _cache.posts.where((p) => profile.canAccessMembersArea || p.audience == Audience.public).toList();
    if (cached.isNotEmpty) yield cached;
    try {
      await for (final posts in _remote.watchPosts(profile)) {
        unawaited(_cache.savePosts(posts));
        yield posts;
      }
    } on Object {
      // Réseau indisponible : on garde l'affichage des annonces gardées.
      if (cached.isEmpty) rethrow;
    }
  }
}
