import 'dart:typed_data';

import '../../members/domain/profile.dart';
import 'post.dart';

/// Liste des annonces, avec l'indication « hors connexion » quand elle vient
/// des annonces gardées sur le téléphone (maquette AnnoncesHorsLigne).
class PostFeed {
  const PostFeed(this.posts, {this.offline = false});

  final List<Post> posts;
  final bool offline;
}

abstract interface class PostRepository {
  /// Annonces visibles par ce profil, épinglées d'abord puis les plus récentes.
  Stream<List<Post>> watchPosts(Profile profile);

  /// Comme [watchPosts], en signalant si l'on affiche la version gardée
  /// sur le téléphone faute de réseau.
  Stream<PostFeed> watchFeed(Profile profile);

  /// Une annonce à jour (null si elle a été supprimée ou n'est pas visible).
  Stream<Post?> watchPost(String id);

  /// Publier une annonce (bureau) ; renvoie son identifiant. Avec
  /// [PostInput.notifier], les membres reçoivent une notification
  /// (déclencheur côté base).
  Future<String> createPost(PostInput input);

  /// Modifier le texte, la photo, le lien ou l'épinglage (bureau). Aucune
  /// nouvelle notification n'est envoyée.
  Future<void> updatePost(String id, PostInput input);

  /// Épingler en haut, ou retirer l'épingle (bureau).
  Future<void> setPinned(String id, {required bool pinned});

  /// Supprimer définitivement (bureau).
  Future<void> deletePost(String id);

  /// Dépose la photo d'une annonce (JPEG) et renvoie son adresse publique.
  Future<String> uploadPostImage(Uint8List bytes);
}

class PostInput {
  const PostInput({
    required this.title,
    required this.body,
    this.pinned = false,
    this.notifier = false,
    this.eventId,
    this.imageUrl,
  });

  final String title;
  final String body;
  final bool pinned;
  final bool notifier;

  /// Lien vers l'événement : l'annonce est alors de type « evenement ».
  final String? eventId;

  /// Photo facultative (déjà déposée avec [PostRepository.uploadPostImage]).
  final String? imageUrl;

  AnnouncementType get type =>
      eventId == null ? AnnouncementType.message : AnnouncementType.evenement;
}
