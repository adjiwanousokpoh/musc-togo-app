import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/features/members/domain/member_card.dart';
import 'package:musctogo/features/payments/domain/dues_status.dart';

/// Vecteur de test partagé avec le serveur (functions/test/memberCard.test.ts) :
/// la carte signée en TypeScript doit être acceptée par l'app.
const publicKey = 'A6EHv/POEL4dcN0Y50vAmWfk1jCbpQ1fHdyGZBJVMbg=';
const token =
    'eyJ2IjoxLCJ1aWQiOiJ1aWQtdGVzdCIsIm4iOiJNVVNDLTIwMjYtMDAwMSIsImZuIjoiS29zc2kiLCJsbiI6IkFnYsOpa28iLCJwdSI6MTc5NjA4MzIwMDAwMCwiaWF0IjoxNzY1MzI0ODAwMDAwLCJleHAiOjE3OTk4ODQ4MDAwMDB9.x-AldGvEztFlyNcUW9htqamZ9yEEXqjw4elOB0kSG2EImh90mDX57-34IXDqI5dAFV-GJ032NooKyyyaC-4qAw';

void main() {
  final verifier = MemberCardVerifier(publicKey);
  final now = DateTime.utc(2026, 12, 10);

  test('accepte la carte signée par le serveur et en lit le contenu', () async {
    final check = await verifier.verify(token, now: now);
    expect(check.isValid, isTrue);
    final card = check.card!;
    expect(card.memberNumber, 'MUSC-2026-0001');
    expect(card.fullName, 'Kossi Agbéko');
    expect(card.paidUntil, DateTime.fromMillisecondsSinceEpoch(1796083200000, isUtc: true));
    // Payée jusqu'au 1er décembre 2026 (pu).
    expect(card.duesStatusAt(DateTime.utc(2026, 11, 20)), DuesStatus.upToDate);
    expect(card.duesStatusAt(now), DuesStatus.late);
  });

  test('refuse une carte modifiée, mal formée, expirée ou signée par une autre clé', () async {
    // Un seul caractère du contenu changé : la signature ne correspond plus.
    final forged = token.replaceRange(20, 21, token[20] == 'A' ? 'B' : 'A');
    expect((await verifier.verify(forged, now: now)).rejection, CardRejection.badSignature);
    expect((await verifier.verify('pas-une-carte', now: now)).rejection, CardRejection.malformed);
    expect((await verifier.verify('%%%.%%%', now: now)).rejection, CardRejection.malformed);
    expect((await verifier.verify(token, now: DateTime.utc(2027, 12, 31))).rejection, CardRejection.expired);

    final other = MemberCardVerifier('K9yu9oLFvsJgkSwurCxzwWyja3JYuWn6bMrXvQgoJNQ=');
    expect((await other.verify(token, now: now)).rejection, CardRejection.badSignature);
  });
}
