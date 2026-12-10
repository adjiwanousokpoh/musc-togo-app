import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/features/members/domain/app_user.dart';
import 'package:musctogo/features/members/domain/profile.dart';

AppUser user({MembershipStatus status = MembershipStatus.none, UserRole? role}) => AppUser(
      uid: 'u',
      firstName: 'A',
      lastName: 'B',
      email: 'test@demo.musctogo.tg',
      city: 'Lomé',
      membershipStatus: status,
      role: role,
    );

void main() {
  test('déduit le profil du parcours à partir du compte', () {
    expect(Profile.of(null), Profile.visitor);
    expect(Profile.of(user()), Profile.registered);
    expect(Profile.of(user(status: MembershipStatus.pending)), Profile.registered);
    expect(Profile.of(user(status: MembershipStatus.refused)), Profile.registered);
    expect(Profile.of(user(status: MembershipStatus.member)), Profile.member);
    expect(Profile.of(user(status: MembershipStatus.member, role: UserRole.treasurer)), Profile.treasurer);
    expect(Profile.of(user(status: MembershipStatus.member, role: UserRole.board)), Profile.board);
    expect(Profile.of(user(status: MembershipStatus.member, role: UserRole.superadmin)), Profile.superadmin);
  });

  test("un rôle sans qualité de membre ne donne aucun droit", () {
    expect(Profile.of(user(role: UserRole.board)), Profile.registered);
  });

  test('droits par profil (parcours, tableau des profils)', () {
    expect(Profile.registered.canAccessMembersArea, isFalse);
    expect(Profile.registered.canRequestMembership, isTrue);
    expect(Profile.member.canAccessMembersArea, isTrue);
    expect(Profile.member.hasManagementSpace, isFalse);
    expect(Profile.treasurer.canManageTreasury, isTrue);
    expect(Profile.treasurer.canManageClub, isFalse);
    expect(Profile.board.canManageClub, isTrue);
    expect(Profile.board.canManageTreasury, isFalse);
    expect(Profile.board.canManageRoles, isFalse);
    expect(Profile.president.canManageClub, isTrue);
    expect(Profile.president.canManageRoles, isTrue);
    expect(Profile.president.canManageTreasury, isFalse);
    expect(Profile.superadmin.canManageRoles, isTrue);
    expect(Profile.superadmin.canManageTreasury, isTrue);
    expect(Profile.superadmin.canManageClub, isTrue);
  });
}
