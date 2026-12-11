import 'dart:async';
import 'dart:typed_data';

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

  List<Post> _cached(Profile profile) =>
      // Le cache peut contenir des annonces internes : on refiltre selon le profil.
      _cache.posts.where((p) => profile.canAccessMembersArea || p.audience == Audience.public).toList();

  @override
  Stream<List<Post>> watchPosts(Profile profile) => watchFeed(profile).map((feed) => feed.posts);

  @override
  Stream<PostFeed> watchFeed(Profile profile) async* {
    final cached = _cached(profile);
    if (cached.isNotEmpty) yield PostFeed(cached);
    try {
      await for (final posts in _remote.watchPosts(profile)) {
        unawaited(_cache.savePosts(posts));
        yield PostFeed(posts);
      }
    } on Object {
      // Réseau indisponible : on garde l'affichage des annonces gardées.
      if (cached.isEmpty) rethrow;
      yield PostFeed(cached, offline: true);
    }
  }

  @override
  Stream<Post?> watchPost(String id) async* {
    final cached = _cache.posts.where((p) => p.id == id).firstOrNull;
    if (cached != null) yield cached;
    try {
      yield* _remote.watchPost(id);
    } on Object {
      if (cached == null) rethrow;
    }
  }

  @override
  Future<String> createPost(PostInput input) => _remote.createPost(input);

  @override
  Future<void> updatePost(String id, PostInput input) => _remote.updatePost(id, input);

  @override
  Future<void> setPinned(String id, {required bool pinned}) => _remote.setPinned(id, pinned: pinned);

  @override
  Future<void> deletePost(String id) => _remote.deletePost(id);

  @override
  Future<String> uploadPostImage(Uint8List bytes) => _remote.uploadPostImage(bytes);
}
