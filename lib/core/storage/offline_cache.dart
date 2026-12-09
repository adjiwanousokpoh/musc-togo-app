import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/posts/domain/post.dart';

/// Données gardées sur le téléphone pour l'usage hors connexion (exigence
/// « Hors connexion » : carte de membre et dernières annonces consultables
/// sans réseau ; parcours §5.2 et §12).
class OfflineCache {
  OfflineCache(this._prefs);

  final SharedPreferences _prefs;

  static const _cardKey = 'offline.member_card_token';
  static const _postsKey = 'offline.posts';

  /// Nombre d'annonces gardées (les plus importantes en premier).
  static const maxPosts = 20;

  String? get memberCardToken => _prefs.getString(_cardKey);

  Future<void> saveMemberCardToken(String token) => _prefs.setString(_cardKey, token);

  List<Post> get posts {
    final raw = _prefs.getString(_postsKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((json) => Post.fromJson(json as Map<String, dynamic>))
          .toList();
    } on Object {
      // Cache abîmé ou format ancien : on repart de zéro.
      return const [];
    }
  }

  Future<void> savePosts(List<Post> posts) =>
      _prefs.setString(_postsKey, jsonEncode(posts.take(maxPosts).map((p) => p.toJson()).toList()));

  /// À la déconnexion : rien de personnel ne reste sur le téléphone.
  Future<void> clearPersonalData() async {
    await _prefs.remove(_cardKey);
    await _prefs.remove(_postsKey);
  }
}
