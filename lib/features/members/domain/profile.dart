import 'app_user.dart';

/// Profils du parcours utilisateur, du plus limité au plus large. Une seule
/// app : les écrans s'adaptent au profil.
///
/// L'app s'en sert pour afficher ou masquer ; les vrais contrôles sont faits
/// par le serveur (règles RLS et fonctions de la base Supabase).
enum Profile {
  visitor,
  registered,
  member,
  treasurer,
  board,
  president,
  superadmin;

  /// Profil d'une personne : `null` = pas connectée (visiteur).
  static Profile of(AppUser? user) {
    if (user == null) return Profile.visitor;
    if (user.membershipStatus != MembershipStatus.member) return Profile.registered;
    return switch (user.role) {
      UserRole.superadmin => Profile.superadmin,
      UserRole.board => Profile.board,
      UserRole.president => Profile.president,
      UserRole.treasurer => Profile.treasurer,
      null => Profile.member,
    };
  }

  bool get hasAccount => this != Profile.visitor;

  /// Carte, cotisation, annonces internes, événements réservés (parcours §2.7).
  bool get canAccessMembersArea => index >= Profile.member.index;

  /// Demander l'adhésion : un inscrit seulement (le statut précis se lit dans AppUser).
  bool get canRequestMembership => this == Profile.registered;

  /// Espace Gestion → Trésorerie (parcours §10).
  bool get canManageTreasury => this == Profile.treasurer || this == Profile.superadmin;

  /// Valider les adhésions, publier, créer des événements, gérer les membres (parcours §11).
  bool get canManageClub => this == Profile.board || this == Profile.president || this == Profile.superadmin;

  /// Nommer ou retirer les rôles (décision du 10 déc. : président et super admin).
  bool get canManageRoles => this == Profile.president || this == Profile.superadmin;

  /// Annuler un événement (décision du 11 déc. : présidence et super admin).
  bool get canCancelEvents => this == Profile.president || this == Profile.superadmin;

  /// Accès à l'espace Gestion.
  bool get hasManagementSpace => canManageTreasury || canManageClub;
}
