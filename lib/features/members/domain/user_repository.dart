import 'app_user.dart';

/// Profils (`users/{uid}`). L'app ne modifie que les informations personnelles ;
/// statut, rôle et cotisation sont écrits par le serveur.
abstract interface class UserRepository {
  Stream<AppUser?> watchUser(String uid);

  /// Création du profil à l'inscription (parcours §2.4) : toujours « inscrit ».
  Future<void> createProfile({
    required String uid,
    required String email,
    String? phone,
    required String firstName,
    required String lastName,
    required String city,
  });

  Future<void> updateProfile(String uid, {String? firstName, String? lastName, String? city, String? photoUrl});
}

/// Adhésions et rôles : appels aux Cloud Functions.
abstract interface class MembershipRepository {
  /// Parcours §2.5 et §2 bis.
  Future<void> requestMembership({required bool claimsExistingMember});

  /// Bureau : demandes en attente, les plus anciennes d'abord (parcours §3.2).
  Stream<List<AppUser>> watchPendingRequests();

  /// Bureau : valider (renvoie le numéro de membre) ou refuser avec motif.
  Future<String?> approve(String uid);
  Future<void> refuse(String uid, {required String reason});

  /// Bureau : retirer la qualité de membre (parcours §3.7).
  Future<void> revoke(String uid, {required String reason});

  /// Super administrateur : nommer ou retirer un trésorier / membre du bureau.
  Future<void> setRole(String uid, UserRole? role);
}
