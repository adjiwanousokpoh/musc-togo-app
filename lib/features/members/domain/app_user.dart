import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

/// Statut d'adhésion (parcours utilisateur) : un compte créé n'est pas un membre.
enum MembershipStatus {
  /// Inscrit, sans demande (ou redevenu inscrit après un retrait).
  none,

  /// Demande d'adhésion en attente de validation par le bureau.
  pending,

  /// Membre validé.
  member,

  /// Demande refusée (motif dans [AppUser.refusalReason]) ; peut redemander.
  refused,
}

/// Rôles, en plus de la qualité de membre (un seul par personne). Le président
/// et le super administrateur les attribuent (décision du 10 déc.).
enum UserRole { treasurer, board, president, superadmin }

/// Sexe (maquette Inscription 3 ; options provisoires, MCD §5).
enum Sex { male, female }

@freezed
abstract class MembershipRequest with _$MembershipRequest {
  const factory MembershipRequest({
    required DateTime requestedAt,
    required bool claimsExistingMember,
  }) = _MembershipRequest;

  factory MembershipRequest.fromJson(Map<String, dynamic> json) => _$MembershipRequestFromJson(json);
}

/// Profil d'une personne (table Supabase `profiles`).
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String uid,
    required String firstName,
    required String lastName,
    required String email,
    required String city,
    @Default('Togo') String country,

    /// Contact facultatif (la connexion se fait par e-mail).
    String? phone,
    String? photoUrl,
    Sex? sex,

    /// La personne a choisi d'afficher son sexe sur son profil.
    @Default(false) bool sexVisible,
    DateTime? birthDate,

    /// Anniversaire (jour et mois seulement) visible des membres.
    @Default(false) bool birthDateVisible,
    String? profession,
    String? bio,
    String? whatsappNumber,
    @Default(true) bool professionVisible,
    @Default(false) bool whatsappVisible,
    @Default(MembershipStatus.none) MembershipStatus membershipStatus,
    MembershipRequest? membershipRequest,
    String? refusalReason,
    String? memberNumber,
    DateTime? memberSince,
    UserRole? role,
    DateTime? paidUntil,
  }) = _AppUser;

  const AppUser._();

  factory AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);

  String get fullName => '$firstName $lastName';
}
