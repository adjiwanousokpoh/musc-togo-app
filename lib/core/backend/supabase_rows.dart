import '../../features/events/domain/club_event.dart';
import '../../features/matches/domain/football_match.dart';
import '../../features/members/domain/app_user.dart';
import '../../features/notifications/domain/app_notification.dart';
import '../../features/payments/domain/payment.dart';
import '../../features/posts/domain/post.dart';
import '../audience.dart';

/// Conversion des lignes de la base Supabase (snake_case, voir
/// supabase/migrations) vers les objets de l'app. Fonctions pures, testées
/// dans test/core/supabase_rows_test.dart.
abstract final class SupabaseRows {
  static DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String).toUtc();

  static T _enum<T extends Enum>(List<T> values, Object? name, T fallback) {
    final camel = (name as String?)?.replaceAllMapped(RegExp(r'_([a-z])'), (m) => m[1]!.toUpperCase());
    return values.firstWhere((v) => v.name == camel, orElse: () => fallback);
  }

  static AppUser user(Map<String, dynamic> row) {
    final requestedAt = _date(row['requested_at']);
    final status = _enum(MembershipStatus.values, row['membership_status'], MembershipStatus.none);
    return AppUser(
      uid: row['id'] as String,
      email: (row['email'] as String?) ?? '',
      phone: row['phone'] as String?,
      firstName: row['first_name'] as String,
      lastName: row['last_name'] as String,
      city: row['city'] as String,
      country: (row['country'] as String?) ?? 'Togo',
      photoUrl: row['photo_url'] as String?,
      sex: row['sex'] == null ? null : _enum(Sex.values, row['sex'], Sex.male),
      sexVisible: (row['sex_visible'] as bool?) ?? false,
      birthDate: row['birth_date'] == null ? null : DateTime.parse(row['birth_date'] as String),
      birthDateVisible: (row['birth_date_visible'] as bool?) ?? false,
      profession: row['profession'] as String?,
      bio: row['bio'] as String?,
      whatsappNumber: row['whatsapp_number'] as String?,
      professionVisible: (row['profession_visible'] as bool?) ?? true,
      whatsappVisible: (row['whatsapp_visible'] as bool?) ?? false,
      membershipStatus: status,
      membershipRequest: requestedAt == null
          ? null
          : MembershipRequest(
              requestedAt: requestedAt,
              claimsExistingMember: (row['claims_existing_member'] as bool?) ?? false,
            ),
      refusalReason: row['refusal_reason'] as String?,
      memberNumber: row['member_number'] as String?,
      memberSince: _date(row['member_since']),
      role: row['role'] == null ? null : _enum(UserRole.values, row['role'], UserRole.treasurer),
      paidUntil: _date(row['paid_until']),
    );
  }

  static Post post(Map<String, dynamic> row) => Post(
        id: row['id'] as String,
        title: row['title'] as String,
        body: (row['body'] as String?) ?? '',
        audience: _enum(Audience.values, row['audience'], Audience.members),
        pinned: (row['pinned'] as bool?) ?? false,
        publishedAt: _date(row['published_at'])!,
        authorUid: row['author_id'] as String,
        imageUrl: row['image_url'] as String?,
        eventId: row['event_id'] as String?,
        type: _enum(AnnouncementType.values, row['type'], AnnouncementType.message),
        notifier: (row['notifier'] as bool?) ?? false,
        editedAt: _date(row['edited_at']),
      );

  static AppNotification notification(Map<String, dynamic> row) => AppNotification(
        id: row['id'] as String,
        kind: notificationKindFrom(row['type']),
        title: row['title'] as String,
        body: (row['body'] as String?) ?? '',
        link: row['link'] as String?,
        read: (row['read'] as bool?) ?? false,
        createdAt: _date(row['created_at'])!,
      );

  static NotificationPreferences notificationPreferences(Map<String, dynamic> row) =>
      NotificationPreferences(
        matches: (row['matches'] as bool?) ?? true,
        events: (row['events'] as bool?) ?? true,
        announcements: (row['announcements'] as bool?) ?? true,
        dues: (row['dues'] as bool?) ?? true,
        birthdays: (row['birthdays'] as bool?) ?? false,
      );

  static ClubEvent event(Map<String, dynamic> row) => ClubEvent(
        id: row['id'] as String,
        title: row['title'] as String,
        type: _eventType(row['type']),
        audience: _enum(Audience.values, row['audience'], Audience.members),
        startsAt: _date(row['starts_at'])!,
        location: (row['location'] as String?) ?? '',
        capacity: (row['capacity'] as int?) ?? 0,
        priceXof: (row['price_xof'] as int?) ?? 0,
        description: row['description'] as String?,
        imageUrl: row['image_url'] as String?,
        matchId: row['match_id'] as String?,
        createdAt: _date(row['created_at']),
        cancelledAt: _date(row['cancelled_at']),
        cancelReason: row['cancel_reason'] as String?,
      );

  static EventType _eventType(Object? value) => switch (value) {
        'general_assembly' || 'generalAssembly' => EventType.generalAssembly,
        'screening' => EventType.screening,
        'outing' => EventType.outing,
        'social' => EventType.social,
        'meeting' => EventType.meeting,
        _ => EventType.meeting,
      };

  static FootballMatch match(Map<String, dynamic> row) {
    if (row.containsKey('opponent')) {
      return FootballMatch(
        id: row['id'] as String,
        competition: row['competition'] as String,
        opponent: row['opponent'] as String,
        home: row['home'] as bool,
        kickoffAt: _date(row['kickoff_at'])!,
        status: _enum(MatchStatus.values, row['status'], MatchStatus.scheduled),
        goalsFor: row['goals_for'] as int?,
        goalsAgainst: row['goals_against'] as int?,
        venue: row['venue'] as String?,
        opponentCrest: row['opponent_crest'] as String?,
      );
    }
    // Ancien schéma (home_team / away_team), gardé pour compatibilité.
    final homeTeam = row['home_team'] as String;
    final awayTeam = row['away_team'] as String;
    final home = homeTeam.toLowerCase().contains('manchester united');
    final homeScore = row['home_score'] as int?;
    final awayScore = row['away_score'] as int?;
    return FootballMatch(
      id: row['id'] as String,
      competition: row['competition'] as String,
      opponent: home ? awayTeam : homeTeam,
      home: home,
      kickoffAt: _date(row['kickoff_at'])!,
      status: _enum(MatchStatus.values, row['status'], MatchStatus.scheduled),
      goalsFor: home ? homeScore : awayScore,
      goalsAgainst: home ? awayScore : homeScore,
      venue: row['venue'] as String?,
    );
  }

  static Payment payment(Map<String, dynamic> row) => Payment(
        id: row['id'] as String,
        uid: row['user_id'] as String,
        amountXof: row['amount_xof'] as int,
        method: _enum(PaymentMethod.values, row['method'], PaymentMethod.cash),
        payerPhone: row['payer_phone'] as String?,
        status: _enum(PaymentStatus.values, row['status'], PaymentStatus.pending),
        createdAt: _date(row['created_at'])!,
        failureReason: row['failure_reason'] as String?,
        coversUntil: _date(row['covers_until']),
        completedAt: _date(row['completed_at']),
      );
}
