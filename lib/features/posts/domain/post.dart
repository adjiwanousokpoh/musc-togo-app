import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/audience.dart';

part 'post.freezed.dart';
part 'post.g.dart';

/// Annonce ou actualité du bureau (parcours §6, collection `posts`).
@freezed
abstract class Post with _$Post {
  const factory Post({
    required String id,
    required String title,
    required String body,
    required Audience audience,
    @Default(false) bool pinned,
    required DateTime publishedAt,
    required String authorUid,
    String? imageUrl,
  }) = _Post;

  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
}
