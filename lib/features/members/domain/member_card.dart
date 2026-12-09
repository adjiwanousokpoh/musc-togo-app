import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../../payments/domain/dues_status.dart';

/// Contenu d'une carte de membre signée par le serveur (Function
/// `issueMemberCard`, voir functions/src/memberCard.ts pour le format).
class MemberCard {
  const MemberCard({
    required this.uid,
    required this.memberNumber,
    required this.firstName,
    required this.lastName,
    required this.paidUntil,
    required this.issuedAt,
    required this.expiresAt,
    required this.token,
  });

  final String uid;
  final String memberNumber;
  final String firstName;
  final String lastName;
  final DateTime? paidUntil;
  final DateTime issuedAt;
  final DateTime expiresAt;

  /// Jeton complet, affiché dans le QR code et gardé pour l'usage hors connexion.
  final String token;

  String get fullName => '$firstName $lastName';

  /// Statut recalculé au moment voulu (affichage ou scan), même hors connexion.
  DuesStatus duesStatusAt(DateTime now) => duesStatus(paidUntil: paidUntil, now: now);

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}

/// Raison d'un refus au scan.
enum CardRejection { malformed, badSignature, expired }

class CardCheck {
  const CardCheck.valid(MemberCard this.card) : rejection = null;
  const CardCheck.rejected(CardRejection this.rejection) : card = null;

  final MemberCard? card;
  final CardRejection? rejection;

  bool get isValid => card != null;
}

/// Vérifie une carte avec la clé publique du serveur, sans réseau.
class MemberCardVerifier {
  MemberCardVerifier(String publicKeyBase64)
      : _publicKey = SimplePublicKey(base64Decode(publicKeyBase64), type: KeyPairType.ed25519);

  final SimplePublicKey _publicKey;
  static final _ed25519 = Ed25519();

  Future<CardCheck> verify(String token, {required DateTime now}) async {
    final parts = token.split('.');
    if (parts.length != 2) return const CardCheck.rejected(CardRejection.malformed);

    // 1. La signature d'abord : on ne lit pas un contenu non authentifié.
    final List<int> signatureBytes;
    try {
      signatureBytes = base64Url.decode(base64Url.normalize(parts[1]));
    } on FormatException {
      return const CardCheck.rejected(CardRejection.malformed);
    }
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(parts[0])) {
      return const CardCheck.rejected(CardRejection.malformed);
    }
    final ok = await _ed25519.verify(
      ascii.encode(parts[0]),
      signature: Signature(signatureBytes, publicKey: _publicKey),
    );
    if (!ok) return const CardCheck.rejected(CardRejection.badSignature);

    // 2. Puis le contenu.
    try {
      final json =
          jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[0])))) as Map<String, dynamic>;
      if (json['v'] != 1) return const CardCheck.rejected(CardRejection.malformed);
      final card = MemberCard(
        uid: json['uid'] as String,
        memberNumber: json['n'] as String,
        firstName: json['fn'] as String,
        lastName: json['ln'] as String,
        paidUntil: json['pu'] == null ? null : DateTime.fromMillisecondsSinceEpoch(json['pu'] as int, isUtc: true),
        issuedAt: DateTime.fromMillisecondsSinceEpoch(json['iat'] as int, isUtc: true),
        expiresAt: DateTime.fromMillisecondsSinceEpoch(json['exp'] as int, isUtc: true),
        token: token,
      );
      if (card.isExpiredAt(now)) return const CardCheck.rejected(CardRejection.expired);
      return CardCheck.valid(card);
    } on FormatException {
      return const CardCheck.rejected(CardRejection.malformed);
    } on TypeError {
      return const CardCheck.rejected(CardRejection.malformed);
    }
  }
}
