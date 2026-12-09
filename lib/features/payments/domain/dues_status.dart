/// Statut de cotisation d'un membre (parcours §3.6, §4, §9).
enum DuesStatus {
  /// Jamais payé depuis la validation de l'adhésion.
  toPay,

  /// Payé jusqu'à une date pas encore passée.
  upToDate,

  /// Échéance dépassée.
  late,
}

/// Calcule le statut à partir de la date de fin de cotisation. Utilisé par
/// l'accueil, la carte de membre et le scanner (hors connexion : la carte
/// contient la date, le statut est recalculé au moment du scan).
DuesStatus duesStatus({required DateTime? paidUntil, required DateTime now}) {
  if (paidUntil == null) return DuesStatus.toPay;
  return now.isBefore(paidUntil) ? DuesStatus.upToDate : DuesStatus.late;
}

/// Nombre de jours avant l'échéance (négatif si dépassée), pour les rappels
/// « Votre cotisation arrive à échéance le … » (parcours §9.1).
int? daysUntilDue({required DateTime? paidUntil, required DateTime now}) {
  if (paidUntil == null) return null;
  return paidUntil.difference(now).inHours ~/ 24;
}
