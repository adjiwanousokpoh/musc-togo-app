import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/audience.dart';

part 'post.freezed.dart';
part 'post.g.dart';

/// Type d'annonce : message simple du bureau, ou annonce liée à un événement.
enum AnnouncementType {
  message,
  evenement,
}

/// Annonce du bureau (parcours §6, collection `annonces`).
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
    /// Événement auquel l'annonce est liée, le cas échéant.
    String? eventId,
    /// Type de l'annonce (message ou annonce d'événement).
    @Default(AnnouncementType.message) AnnouncementType type,
    /// Notifier les membres par push à la publication.
    @Default(false) bool notifier,
    /// Date de la dernière modification du texte ou de la photo : les
    /// membres voient « modifiée » sous la date (maquette AnnonceModifier).
    DateTime? editedAt,
  }) = _Post;

  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
}
