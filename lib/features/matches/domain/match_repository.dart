import 'football_match.dart';

abstract interface class MatchRepository {
  /// Prochains matchs et derniers résultats, du plus ancien au plus récent.
  Stream<List<FootballMatch>> watchMatches();

  /// Demande au serveur de rafraîchir les matchs depuis sa source externe.
  Future<void> syncMatches();
}
