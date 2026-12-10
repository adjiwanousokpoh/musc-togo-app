import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment.freezed.dart';
part 'payment.g.dart';

/// V1 : espèces enregistrées par le trésorier. V2 : Mobile Money.
enum PaymentMethod { cash, tmoney, moov }

enum PaymentStatus { pending, succeeded, failed }

/// Paiement de cotisation (parcours §4, collection `payments`, écrite par le serveur seulement).
@freezed
abstract class Payment with _$Payment {
  const factory Payment({
    required String id,
    required String uid,
    required int amountXof,
    required PaymentMethod method,
    String? payerPhone,
    required PaymentStatus status,
    required DateTime createdAt,
    String? failureReason,
    DateTime? coversUntil,
    DateTime? completedAt,
  }) = _Payment;

  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);
}
