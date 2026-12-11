import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/core/audience.dart';
import 'package:musctogo/core/backend/demo_backend.dart';
import 'package:musctogo/core/storage/offline_cache.dart';
import 'package:musctogo/features/members/data/member_card_service.dart';
import 'package:musctogo/features/members/domain/member_card.dart';
import 'package:musctogo/features/members/domain/member_card_repository.dart';
import 'package:musctogo/features/members/domain/profile.dart';
import 'package:musctogo/features/posts/data/cached_post_repository.dart';
import 'package:musctogo/features/posts/domain/post.dart';
import 'package:musctogo/features/posts/domain/post_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serveur injoignable (mode avion).
class OfflineRepository implements PostRepository, MemberCardRepository {
  @override
  Stream<List<Post>> watchPosts(Profile profile) => Stream.error(Exception('pas de réseau'));

  @override
  Future<String> fetchCardToken() => Future.error(Exception('pas de réseau'));

  static Future<T> _offline<T>() => Future<T>.error(Exception('pas de réseau'));

  @override
  Stream<PostFeed> watchFeed(Profile profile) => Stream.error(Exception('pas de réseau'));

  @override
  Stream<Post?> watchPost(String id) => Stream.error(Exception('pas de réseau'));

  @override
  Future<String> createPost(PostInput input) => _offline();

  @override
  Future<void> updatePost(String id, PostInput input) => _offline();

  @override
  Future<void> setPinned(String id, {required bool pinned}) => _offline();

  @override
  Future<void> deletePost(String id) => _offline();

  @override
  Future<String> uploadPostImage(Uint8List bytes) => _offline();
}

void main() {
  late OfflineCache cache;
  final now = DateTime.utc(2026, 12, 10, 12);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cache = OfflineCache(await SharedPreferences.getInstance());
  });

  group('annonces hors connexion', () {
    test('garde les annonces reçues, puis les affiche sans réseau', () async {
      final backend = DemoBackend(clock: () => now);
      final online = CachedPostRepository(backend, cache);
      final received = await online.watchPosts(Profile.member).first;
      await Future<void>.delayed(Duration.zero);

      final offline = CachedPostRepository(OfflineRepository(), cache);
      expect((await offline.watchPosts(Profile.member).first).map((p) => p.id), received.map((p) => p.id));
      backend.dispose();
    });

    test('ne montre pas les annonces internes gardées à un inscrit', () async {
      await cache.savePosts([
        Post(id: 'pub', title: 'A', body: '', audience: Audience.public, publishedAt: now, authorUid: 'b'),
        Post(id: 'int', title: 'B', body: '', audience: Audience.members, publishedAt: now, authorUid: 'b'),
      ]);
      final offline = CachedPostRepository(OfflineRepository(), cache);
      expect((await offline.watchPosts(Profile.registered).first).map((p) => p.id), ['pub']);
    });

    test('sans cache ni réseau, signale l’erreur', () async {
      final offline = CachedPostRepository(OfflineRepository(), cache);
      expect(offline.watchPosts(Profile.member).first, throwsException);
    });
  });

  group('carte de membre hors connexion', () {
    test('garde la carte reçue et la ressort sans réseau', () async {
      final backend = DemoBackend(clock: () => now)..signInAs('membre-a-jour');
      final verifier = MemberCardVerifier(await backend.cardPublicKeyBase64());

      final online = await MemberCardService(backend, cache, verifier).loadCard(now: now);
      expect(online, isNotNull);

      final offline = await MemberCardService(OfflineRepository(), cache, verifier).loadCard(now: now);
      expect(offline!.memberNumber, online!.memberNumber);
      backend.dispose();
    });

    test('sans carte gardée ni réseau : pas de carte', () async {
      final verifier = MemberCardVerifier(await DemoBackend(seed: false).cardPublicKeyBase64());
      expect(await MemberCardService(OfflineRepository(), cache, verifier).loadCard(now: now), isNull);
    });
  });
}
