import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/core/audience.dart';
import 'package:musctogo/core/backend/supabase_rows.dart';
import 'package:musctogo/features/events/domain/club_event.dart';
import 'package:musctogo/features/matches/domain/football_match.dart';
import 'package:musctogo/features/members/domain/app_user.dart';
import 'package:musctogo/features/members/domain/profile.dart';
import 'package:musctogo/features/payments/domain/payment.dart';

void main() {
  test('profil : membre président avec demande et cotisation', () {
    final user = SupabaseRows.user({
      'id': 'abc',
      'email': 'kossi@gmail.com',
      'phone': null,
      'first_name': 'Kossi',
      'last_name': 'Agbéko',
      'city': 'Lomé',
      'membership_status': 'member',
      'requested_at': '2026-12-01T10:00:00+00:00',
      'claims_existing_member': true,
      'member_number': 'MUSC-2026-0001',
      'member_since': '2026-12-02T10:00:00+00:00',
      'role': 'president',
      'paid_until': '2027-12-02T10:00:00+00:00',
    });
    expect(user.membershipStatus, MembershipStatus.member);
    expect(user.role, UserRole.president);
    expect(Profile.of(user), Profile.president);
    expect(user.membershipRequest!.claimsExistingMember, isTrue);
    expect(user.paidUntil, DateTime.utc(2027, 12, 2, 10));
  });

  test('profil inscrit par SMS (sans e-mail)', () {
    final user = SupabaseRows.user({
      'id': 'firebase-uid',
      'email': null,
      'phone': '+22890112233',
      'first_name': 'Ama',
      'last_name': 'Mensah',
      'city': 'Sokodé',
      'membership_status': 'none',
    });
    expect(user.email, '');
    expect(Profile.of(user), Profile.registered);
  });

  test('événement : type en snake_case, lieu absent', () {
    final event = SupabaseRows.event({
      'id': 'e1',
      'title': 'AG annuelle',
      'type': 'general_assembly',
      'audience': 'members',
      'starts_at': '2027-01-15T15:00:00Z',
      'location': null,
      'capacity': 0,
      'price_xof': 0,
    });
    expect(event.type, EventType.generalAssembly);
    expect(event.audience, Audience.members);
    expect(event.location, '');
    expect(event.isFree, isTrue);
  });

  test('match et paiement en espèces', () {
    final match = SupabaseRows.match({
      'id': 'm1',
      'competition': 'Premier League',
      'home_team': 'Manchester United',
      'away_team': 'Liverpool',
      'kickoff_at': '2027-01-10T16:30:00Z',
      'status': 'finished',
      'home_score': 2,
      'away_score': 1,
    });
    expect(match.status, MatchStatus.finished);
    expect(match.goalsFor, 2);
    expect(match.opponent, 'Liverpool');
    expect(match.home, isTrue);

    final payment = SupabaseRows.payment({
      'id': 'p1',
      'user_id': 'abc',
      'amount_xof': 12000,
      'method': 'cash',
      'payer_phone': null,
      'status': 'succeeded',
      'created_at': '2026-12-10T09:00:00Z',
      'covers_until': '2027-12-10T09:00:00Z',
    });
    expect(payment.method, PaymentMethod.cash);
    expect(payment.payerPhone, isNull);
  });
}
