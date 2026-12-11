import 'payment.dart';

abstract interface class PaymentRepository {
  /// Lance le paiement de la cotisation (montant fixé par le serveur) ;
  /// renvoie l'identifiant du paiement, à suivre avec [watchPayment].
  Future<String> initiateDuesPayment({required PaymentMethod method, required String payerPhone});

  /// Suit un paiement jusqu'à sa confirmation par l'agrégateur (parcours §4.6–4.8).
  Stream<Payment?> watchPayment(String paymentId);

  /// Historique des paiements de la personne connectée, du plus récent au plus ancien.
  Stream<List<Payment>> watchMyPayments();

  /// Paiements réussis de tout le club depuis [since] (trésorerie et bureau
  /// seulement : la règle RLS limite les autres profils à leurs paiements).
  Stream<List<Payment>> watchClubPaymentsSince(DateTime since);
}
