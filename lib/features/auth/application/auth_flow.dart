import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../members/domain/app_user.dart';
import '../../members/domain/user_repository.dart';

/// D'où vient la personne : « Se connecter » ou « Créer un compte ».
enum AuthMode { signIn, signUp }

/// Ce qui a été saisi pendant l'entrée dans l'app (parcours §1.5 et §2),
/// gardé d'un écran à l'autre.
class AuthFlowState {
  const AuthFlowState({this.mode = AuthMode.signUp, this.email, this.verificationId, this.draft});

  final AuthMode mode;
  final String? email;
  final String? verificationId;

  /// Profil saisi à l'étape 3, envoyé à l'étape 4 avec la demande.
  final ProfileDraft? draft;

  AuthFlowState copyWith({AuthMode? mode, String? email, String? verificationId, ProfileDraft? draft}) =>
      AuthFlowState(
        mode: mode ?? this.mode,
        email: email ?? this.email,
        verificationId: verificationId ?? this.verificationId,
        draft: draft ?? this.draft,
      );
}

class AuthFlow extends Notifier<AuthFlowState> {
  @override
  AuthFlowState build() => const AuthFlowState();

  void start(AuthMode mode) => state = AuthFlowState(mode: mode);

  /// Envoie le code et retient l'adresse.
  Future<void> sendCode(String email) async {
    final id = await ref.read(authRepositoryProvider).sendCode(email);
    state = state.copyWith(email: email, verificationId: id);
  }

  Future<void> resendCode() async {
    final email = state.email;
    if (email != null) await sendCode(email);
  }

  /// Vérifie le code ; renvoie l'écran suivant (voir [routeAfterCode]).
  Future<String> confirmCode(String code) async {
    final auth = ref.read(authRepositoryProvider);
    await auth.confirmCode(verificationId: state.verificationId!, code: code);
    final uid = auth.currentUid!;
    final user = await ref.read(userRepositoryProvider).watchUser(uid).first;
    return routeAfterCode(user);
  }

  void saveDraft(ProfileDraft draft) => state = state.copyWith(draft: draft);

  /// Étape 4 : crée le profil (s'il n'existe pas encore) puis envoie la
  /// demande d'adhésion. L'inscription est la demande d'adhésion.
  Future<void> submitApplication() async {
    final auth = ref.read(authRepositoryProvider);
    final uid = auth.currentUid!;
    final users = ref.read(userRepositoryProvider);
    final existing = await users.watchUser(uid).first;
    if (existing == null) {
      await users.createProfile(uid: uid, email: auth.currentEmail ?? state.email, draft: state.draft!);
    }
    await ref.read(membershipRepositoryProvider).requestMembership(claimsExistingMember: false);
  }
}

final authFlowProvider = NotifierProvider<AuthFlow, AuthFlowState>(AuthFlow.new);

/// Après le code (parcours §1.5, tableau de routage) :
/// - pas encore de profil → création du profil (même depuis « Se connecter ») ;
/// - membre validé → l'app complète ;
/// - demande en attente, refusée, ou pas encore envoyée → profil seul.
String routeAfterCode(AppUser? user) {
  if (user == null) return Routes.signUpProfile;
  if (user.membershipStatus == MembershipStatus.member) return Routes.home;
  return Routes.myProfile;
}
