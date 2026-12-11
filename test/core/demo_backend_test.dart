import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/core/backend/backend_exception.dart';
import 'package:musctogo/core/backend/demo_backend.dart';
import 'package:musctogo/features/events/domain/event_repository.dart';
import 'package:musctogo/features/members/domain/app_user.dart';
import 'package:musctogo/features/members/domain/member_card.dart';
import 'package:musctogo/features/members/domain/profile.dart';
import 'package:musctogo/features/members/domain/user_repository.dart';
import 'package:musctogo/features/payments/domain/payment.dart';

Matcher throwsBackend(String code) =>
    throwsA(isA<BackendException>().having((e) => e.code, 'code', code));

void main() {
  late DemoBackend backend;
  final now = DateTime.utc(2026, 12, 10, 12);

  setUp(() => backend = DemoBackend(clock: () => now, paymentDelay: Duration.zero));
  tearDown(() => backend.dispose());

  group('connexion par SMS (M1-01)', () {
    test('le bon code connecte le compte lié au numéro', () async {
      final id = await backend.sendCode('membre-a-jour@demo.musctogo.tg');
      await backend.confirmCode(verificationId: id, code: DemoBackend.demoCode);
      expect(backend.currentUid, 'membre-a-jour');
    });

    test('un nouveau numéro donne un compte sans profil', () async {
      final id = await backend.sendCode('edem@gmail.com');
      await backend.confirmCode(verificationId: id, code: DemoBackend.demoCode);
      expect(backend.currentUid, isNotNull);
      expect(await backend.watchUser(backend.currentUid!).first, isNull);
    });

    test('3 essais faux bloquent la vérification', () async {
      final id = await backend.sendCode('membre-a-jour@demo.musctogo.tg');
      await expectLater(backend.confirmCode(verificationId: id, code: '000000'), throwsBackend('invalid-code'));
      await expectLater(backend.confirmCode(verificationId: id, code: '000000'), throwsBackend('invalid-code'));
      await expectLater(backend.confirmCode(verificationId: id, code: '000000'), throwsBackend('too-many-attempts'));
      await expectLater(
        backend.confirmCode(verificationId: id, code: DemoBackend.demoCode),
        throwsBackend('code-expired'),
      );
    });
  });

  group('inscription et adhésion (parcours §2, §3)', () {
    test('un nouveau compte devient inscrit, demande, puis est validé par le bureau', () async {
      final id = await backend.sendCode('edem@gmail.com');
      await backend.confirmCode(verificationId: id, code: DemoBackend.demoCode);
      final uid = backend.currentUid!;
      await backend.createProfile(
        uid: uid,
        email: 'edem@gmail.com',
        draft: const ProfileDraft(firstName: 'Edem', lastName: 'K', city: 'Lomé'),
      );
      expect(Profile.of(await backend.watchUser(uid).first), Profile.registered);

      await backend.requestMembership(claimsExistingMember: false);
      await expectLater(backend.requestMembership(claimsExistingMember: false), throwsBackend('already-exists'));

      backend.signInAs('bureau');
      expect((await backend.watchPendingRequests().first).map((u) => u.uid), contains(uid));
      final number = await backend.approve(uid);

      expect(number, matches(RegExp(r'^MUSC-2026-\d{4}$'))); // numéro qui suit les membres de démonstration
      final user = await backend.watchUser(uid).first;
      expect(user!.membershipStatus, MembershipStatus.member);
      expect(Profile.of(user), Profile.member);
    });

    test('seuls le bureau et le super admin valident ; un refus exige un motif', () async {
      backend.signInAs('tresorier');
      await expectLater(backend.approve('demande-1'), throwsBackend('permission-denied'));
      backend.signInAs('bureau');
      await expectLater(backend.refuse('demande-1', reason: ' '), throwsBackend('invalid-argument'));
      await backend.refuse('demande-1', reason: 'Doublon');
      expect((await backend.watchUser('demande-1').first)!.refusalReason, 'Doublon');
    });

    test('seul le super administrateur nomme un trésorier, parmi les membres', () async {
      backend.signInAs('bureau');
      await expectLater(backend.setRole('membre-a-jour', UserRole.treasurer), throwsBackend('permission-denied'));
      backend.signInAs('superadmin');
      await expectLater(backend.setRole('inscrit', UserRole.board), throwsBackend('failed-precondition'));
      await backend.setRole('membre-a-jour', UserRole.treasurer);
      expect(Profile.of(await backend.watchUser('membre-a-jour').first), Profile.treasurer);
    });
  });

  group('annonces et événements', () {
    test('un inscrit ne voit que le public, un membre voit aussi les annonces internes', () async {
      final publicOnly = await backend.watchPosts(Profile.registered).first;
      final all = await backend.watchPosts(Profile.member).first;
      expect(publicOnly.map((p) => p.id), isNot(contains('ag')));
      expect(all.map((p) => p.id), contains('ag'));
      expect(all.first.pinned, isTrue);
    });

    test('inscription à un événement gratuit, pas à un payant', () async {
      backend.signInAs('inscrit');
      await backend.register('projection-m1');
      expect(await backend.watchIsRegistered('projection-m1').first, isTrue);
      await backend.unregister('projection-m1');
      expect(await backend.watchIsRegistered('projection-m1').first, isFalse);

      backend.signInAs('membre-a-jour');
      await expectLater(backend.register('sortie-noel'), throwsBackend('failed-precondition'));
    });

    test('pointage, relance et annulation suivent les rôles', () async {
      backend.signInAs('membre-a-jour');
      await backend.register('projection-m1');
      await expectLater(
        backend.setPresence('projection-m1', 'membre-a-jour', present: true),
        throwsBackend('permission-denied'),
      );

      backend.signInAs('bureau');
      expect(await backend.remindAttendees('projection-m1'), greaterThanOrEqualTo(1));
      await backend.setPresence('projection-m1', 'membre-a-jour', present: true);
      final pointes = await backend.watchAttendeesWithStatus('projection-m1').first;
      expect(
        pointes.firstWhere((a) => a.user.uid == 'membre-a-jour').status,
        EventAttendanceStatus.present,
      );
      // L'annulation est réservée à la présidente et au super admin.
      await expectLater(backend.cancelEvent('projection-m1', 'Pluie'), throwsBackend('permission-denied'));

      backend.signInAs('superadmin');
      await expectLater(backend.cancelEvent('projection-m1', ' '), throwsBackend('invalid-argument'));
      await backend.cancelEvent('projection-m1', 'Match reporté');
      final annule = await backend.watchEvent('projection-m1').first;
      expect(annule!.isCancelled, isTrue);
      expect(annule.cancelReason, 'Match reporté');

      backend.signInAs('inscrit');
      await expectLater(backend.register('projection-m1'), throwsBackend('failed-precondition'));
    });
  });

  group('cotisation (parcours §4)', () {
    test('un paiement réussi prolonge la cotisation', () async {
      backend.signInAs('membre-a-regler');
      final id = await backend.initiateDuesPayment(method: PaymentMethod.tmoney, payerPhone: '+22890000006');
      expect((await backend.watchPayment(id).first)!.status, PaymentStatus.pending);

      await Future<void>.delayed(Duration.zero);
      final payment = (await backend.watchPayment(id).first)!;
      expect(payment.status, PaymentStatus.succeeded);
      expect((await backend.watchUser('membre-a-regler').first)!.paidUntil, DateTime.utc(2027, 12, 10, 12));
    });

    test('un paiement refusé ne change rien', () async {
      backend.signInAs('membre-a-regler');
      final id = await backend.initiateDuesPayment(method: PaymentMethod.moov, payerPhone: '+22899990000');
      await Future<void>.delayed(Duration.zero);
      expect((await backend.watchPayment(id).first)!.status, PaymentStatus.failed);
      expect((await backend.watchUser('membre-a-regler').first)!.paidUntil, isNull);
    });

    test('réservé aux membres', () async {
      backend.signInAs('inscrit');
      await expectLater(
        backend.initiateDuesPayment(method: PaymentMethod.tmoney, payerPhone: '+22890000009'),
        throwsBackend('permission-denied'),
      );
    });
  });

  test('la carte délivrée par la démo se vérifie avec sa clé publique', () async {
    backend.signInAs('membre-a-jour');
    final token = await backend.fetchCardToken();
    final check = await MemberCardVerifier(await backend.cardPublicKeyBase64()).verify(token, now: now);
    expect(check.card!.memberNumber, startsWith('MUSC-2026-'));

    backend.signInAs('inscrit');
    await expectLater(backend.fetchCardToken(), throwsBackend('failed-precondition'));
  });
}
