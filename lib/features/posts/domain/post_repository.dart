import '../../members/domain/profile.dart';
import 'post.dart';

abstract interface class PostRepository {
  /// Annonces visibles par ce profil, épinglées d'abord puis les plus récentes.
  Stream<List<Post>> watchPosts(Profile profile);
}
