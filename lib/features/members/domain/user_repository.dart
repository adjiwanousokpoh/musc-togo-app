import 'dart:typed_data';

import 'app_user.dart';

/// Informations saisies à l'inscription (étape 3), envoyées à l'étape 4.
class ProfileDraft {
  const ProfileDraft({
    required this.firstName,
    required this.lastName,
    required this.city,
    this.country = 'Togo',
    this.sex,
    this.sexVisible = false,
    this.birthDate,
    this.birthDateVisible = true,
    this.photo,
  });

  final String firstName;
  final String lastName;
  final String city;
  final String country;
  final Sex? sex;
  final bool sexVisible;
  final DateTime? birthDate;
  final bool birthDateVisible;

  /// Photo choisie (JPEG), envoyée avec le profil.
  final Uint8List? photo;
}

/// Profils (`users/{uid}`). L'app ne modifie que les informations personnelles ;
/// statut, rôle et cotisation sont écrits par le serveur.
abstract interface class UserRepository {
  Stream<AppUser?> watchUser(String uid);

  Stream<List<AppUser>> watchAllMembers();

  /// Création du profil à l'inscription (parcours §2.4) : toujours « inscrit ».
  /// [email] ou [phone] : l'identifiant du compte de connexion.
  Future<void> createProfile({required String uid, String? email, String? phone, required ProfileDraft draft});

  /// Upload la photo de profil et retourne la nouvelle URL publique.
  Future<String> uploadAvatar(String uid, Uint8List bytes);

  Future<void> updateProfile(
    String uid, {
    String? firstName,
    String? lastName,
    String? city,
    String? country,
    String? photoUrl,
    Sex? sex,
    bool? sexVisible,
    DateTime? birthDate,
    bool? birthDateVisible,
    String? profession,
    String? bio,
    String? whatsappNumber,
    bool? professionVisible,
    bool? whatsappVisible,
  });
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
