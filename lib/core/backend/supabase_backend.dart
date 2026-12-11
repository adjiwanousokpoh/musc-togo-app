import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../features/events/domain/club_event.dart';
import '../../features/events/domain/event_repository.dart';
import '../../features/matches/domain/football_match.dart';
import '../../features/matches/domain/match_repository.dart';
import '../../features/members/domain/app_user.dart';
import '../../features/members/domain/member_card_repository.dart';
import '../../features/members/domain/profile.dart';
import '../../features/members/domain/user_repository.dart';
import '../../features/notifications/domain/app_notification.dart';
import '../../features/notifications/domain/notification_repository.dart';
import '../../features/payments/domain/payment.dart';
import '../../features/payments/domain/payment_repository.dart';
import '../../features/posts/domain/post.dart';
import '../../features/posts/domain/post_repository.dart';
import '../audience.dart';
import 'backend_exception.dart';
import 'supabase_rows.dart';

/// Back-end réel : projet Supabase (base PostgreSQL + règles RLS, fonctions
/// SQL, Edge Functions). Mêmes interfaces que [DemoBackend] : les écrans ne
/// voient pas la différence.
///
/// Les droits sont vérifiés par la base ; l'app ne fait qu'afficher.
class SupabaseBackend
    implements
        AuthRepository,
        UserRepository,
        MembershipRepository,
        MemberCardRepository,
        PostRepository,
        EventRepository,
        MatchRepository,
        PaymentRepository,
        NotificationRepository {
  SupabaseBackend(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  // ---------------------------------------------------------------- erreurs

  /// Traduit les erreurs Supabase en [BackendException] (message en français).
  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on BackendException {
      rethrow;
    } on AuthException catch (e) {
      throw _authError(e);
    } on PostgrestException catch (e) {
      throw _dbError(e);
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map &&
          details['code'] is String &&
          details['message'] is String) {
        throw BackendException(
          details['code'] as String,
          details['message'] as String,
        );
      }
      throw const BackendException(
        "unavailable",
        "Le serveur ne répond pas. Réessaie plus tard.",
      );
    } on StorageException catch (e) {
      debugPrint(
        '[STORAGE] statusCode=${e.statusCode} message=${e.message} error=${e.error}',
      );
      throw BackendException(
        "storage-error",
        e.message.isNotEmpty
            ? e.message
            : "Impossible d'envoyer l'image. Vérifie ta connexion.",
      );
    } catch (e, stack) {
      debugPrint('[GUARD_UNKNOWN] ${e.runtimeType}: $e\n$stack');
      rethrow;
    }
  }

  static BackendException _authError(AuthException e) {
    final code = e.code ?? '';
    if (code == 'otp_expired' || e.message.toLowerCase().contains('expired')) {
      return const BackendException(
        "code-expired",
        "Ce code est incorrect ou a expiré. Demande un nouveau code.",
      );
    }
    if (code.contains('rate_limit') || e.statusCode == '429') {
      return const BackendException(
        "too-many-attempts",
        "Trop d'essais. Reessaie dans quelques minutes.",
      );
    }
    if (code == 'email_address_invalid' || code == 'validation_failed') {
      return const BackendException(
        "invalid-argument",
        "Adresse e-mail invalide.",
      );
    }
    return const BackendException(
      "unavailable",
      "Connexion impossible pour le moment. Réessaie plus tard.",
    );
  }

  /// Codes posés par les fonctions SQL (supabase/migrations) : 42501 droits,
  /// 22023 donnée invalide, P0002 introuvable, P0001 + hint pour le reste.
  static BackendException _dbError(PostgrestException e) {
    final code = switch (e.code) {
      '42501' => 'permission-denied',
      '28000' => 'unauthenticated',
      '22023' || '23514' => 'invalid-argument',
      'P0002' => 'not-found',
      '23505' => 'already-exists',
      'P0001' => e.hint ?? 'failed-precondition',
      _ => 'unavailable',
    };
    final readable =
        e.code != null &&
        (e.code!.startsWith('P') || e.code == '22023' || e.code == '28000');
    final message = readable
        ? e.message
        : switch (code) {
            'permission-denied' => "Tu n'as pas le droit de faire cela.",
            'already-exists' =>
              'Cette information est déjà utilisée par un autre compte.',
            'invalid-argument' => 'Une information saisie est invalide.',
            _ => 'Le serveur ne répond pas. Réessaie plus tard.',
          };
    return BackendException(code, message);
  }

  /// Flux d'une requête en direct (Realtime) avec erreurs traduites.
  static Stream<T> _live<T>(Stream<T> source) => source.handleError((Object e) {
    if (e is PostgrestException) throw _dbError(e);
    throw const BackendException(
      "unavailable",
      "Connexion au serveur perdue. Nouvel essai…",
    );
  });

  // ---------------------------------------------------------------- AuthRepository

  @override
  String? get currentUid => _auth.currentUser?.id;

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Stream<String?> uidChanges() async* {
    yield currentUid;
    yield* _auth.onAuthStateChange
        .map((state) => state.session?.user.id)
        .distinct();
  }

  /// L'identifiant de vérification est l'adresse e-mail elle-même.
  @override
  Future<String> sendCode(String email) => _guard(() async {
    await _auth.signInWithOtp(email: email, shouldCreateUser: true);
    return email;
  });

  @override
  Future<void> confirmCode({
    required String verificationId,
    required String code,
  }) async {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw const BackendException(
        "invalid-code",
        "Le code contient 6 chiffres.",
      );
    }
    try {
      await _auth.verifyOTP(
        email: verificationId,
        token: code,
        type: OtpType.email,
      );
    } on AuthException catch (e) {
      // Supabase ne distingue pas un code faux d'un code expiré.
      final error = _authError(e);
      if (error.code == 'code-expired')
        throw const BackendException("invalid-code", "Code incorrect.");
      throw error;
    }
  }

  @override
  Future<void> signOut() => _guard(() => _auth.signOut());

  // ---------------------------------------------------------------- UserRepository

  @override
  Stream<AppUser?> watchUser(String uid) => _live(
    _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', uid)
        .map((rows) => rows.isEmpty ? null : SupabaseRows.user(rows.first)),
  );

  @override
  Future<void> createProfile({
    required String uid,
    String? email,
    String? phone,
    required ProfileDraft draft,
  }) => _guard(() async {
    String? photoUrl;
    if (draft.photo != null) {
      // Dossier « avatars/<id>/ » : seule la personne peut y écrire (règles Storage).
      final path = '$uid/avatar-${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _client.storage
          .from('avatars')
          .uploadBinary(
            path,
            draft.photo!,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );
      photoUrl = _client.storage.from('avatars').getPublicUrl(path);
    }
    final birth = draft.birthDate;
    await _client.from('profiles').insert({
      'id': uid,
      'email': ?email,
      'phone': ?phone,
      'first_name': draft.firstName.trim(),
      'last_name': draft.lastName.trim(),
      'city': draft.city.trim(),
      'country': draft.country,
      'photo_url': ?photoUrl,
      'sex': ?draft.sex?.name,
      'sex_visible': draft.sexVisible,
      'birth_date': ?(birth == null
          ? null
          : '${birth.year.toString().padLeft(4, '0')}-${birth.month.toString().padLeft(2, '0')}-${birth.day.toString().padLeft(2, '0')}'),
      'birth_date_visible': draft.birthDateVisible,
    });
  });

  @override
  Future<String> uploadAvatar(String uid, Uint8List bytes) => _guard(() async {
    final path = '$uid/avatar.jpg';
    await _client.storage
        .from('avatars')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
          ),
        );
    return _client.storage.from('avatars').getPublicUrl(path);
  });

  @override
  Future<void> updateProfile(
    String uid, {
    String? firstName,
    String? lastName,
    String? city,
    String? country,
    String? photoUrl,
    Sex? sex,
    bool? sexVisible,
    DateTime? birthDate,
    bool? birthDateVisible,
    String? profession,
    String? bio,
    String? whatsappNumber,
    bool? professionVisible,
    bool? whatsappVisible,
  }) {
    final changes = {
      'first_name': ?firstName?.trim(),
      'last_name': ?lastName?.trim(),
      'city': ?city?.trim(),
      'country': ?country,
      'photo_url': ?photoUrl,
      'sex': ?sex?.name,
      'sex_visible': ?sexVisible,
      'birth_date': ?(birthDate == null
          ? null
          : '${birthDate.year.toString().padLeft(4, '0')}-${birthDate.month.toString().padLeft(2, '0')}-${birthDate.day.toString().padLeft(2, '0')}'),
      'birth_date_visible': ?birthDateVisible,
      'profession': ?profession,
      'bio': ?bio,
      'whatsapp_number': ?whatsappNumber,
      'profession_visible': ?professionVisible,
      'whatsapp_visible': ?whatsappVisible,
    };
    if (changes.isEmpty) return Future.value();
    return _guard(() => _client.from('profiles').update(changes).eq('id', uid));
  }

  @override
  Stream<List<AppUser>> watchAllMembers() => _live(
    _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('membership_status', 'member')
        .order('last_name')
        .map((rows) => rows.map(SupabaseRows.user).toList()),
  );

  // ---------------------------------------------------------------- MembershipRepository

  @override
  Future<void> requestMembership({required bool claimsExistingMember}) =>
      _guard(
        () => _client.rpc(
          'request_membership',
          // L'écran de demande fait accepter le règlement avant d'appeler.
          params: {
            'claims_existing_member': claimsExistingMember,
            'accept_rules': true,
          },
        ),
      );

  @override
  Stream<List<AppUser>> watchPendingRequests() => _live(
    _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('membership_status', 'pending')
        .map((rows) {
          final users = rows.map(SupabaseRows.user).toList()
            ..sort(
              (a, b) => a.membershipRequest!.requestedAt.compareTo(
                b.membershipRequest!.requestedAt,
              ),
            );
          return users;
        }),
  );

  @override
  Future<String?> approve(String uid) => _guard(
    () async => await _client.rpc(
      'review_membership',
      params: {'target': uid, 'decision': 'approve'},
    ) as String?,
  );

  @override
  Future<void> refuse(String uid, {required String reason}) => _guard(
    () => _client.rpc(
      'review_membership',
      params: {'target': uid, 'decision': 'refuse', 'reason': reason},
    ),
  );

  @override
  Future<void> revoke(String uid, {required String reason}) => _guard(
    () => _client.rpc(
      'revoke_membership',
      params: {'target': uid, 'reason': reason},
    ),
  );

  @override
  Future<void> setRole(String uid, UserRole? role) => _guard(
    () => _client.rpc(
      'set_user_role',
      params: {'target': uid, 'new_role': role?.name},
    ),
  );

  // ---------------------------------------------------------------- MemberCardRepository

  @override
  Future<String> fetchCardToken() => _guard(() async {
    final response = await _client.functions.invoke('issue-member-card');
    return (response.data as Map)['token'] as String;
  });

  // ---------------------------------------------------------------- PostRepository

  @override
  Stream<List<Post>> watchPosts(Profile profile) => _live(
    _client.from('annonces').stream(primaryKey: ['id']).map((rows) {
      final posts =
          rows
              .map(SupabaseRows.post)
              .where(
                (p) =>
                    p.audience == Audience.public ||
                    profile.canAccessMembersArea,
              )
              .toList()
            ..sort((a, b) {
              if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
              return b.publishedAt.compareTo(a.publishedAt);
            });
      return posts;
    }),
  );

  @override
  Stream<PostFeed> watchFeed(Profile profile) =>
      watchPosts(profile).map(PostFeed.new);

  @override
  Stream<Post?> watchPost(String id) => _live(
    _client
        .from('annonces')
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((rows) => rows.isEmpty ? null : SupabaseRows.post(rows.first)),
  );

  @override
  Future<String> createPost(PostInput input) => _guard(() async {
    final rows = await _client.from('annonces').insert({
      'title': input.title.trim(),
      'body': input.body.trim(),
      'audience': Audience.members.name,
      'pinned': input.pinned,
      'notifier': input.notifier,
      'type': input.type.name,
      'event_id': input.eventId,
      'image_url': input.imageUrl,
    }).select('id');
    return rows.first['id'] as String;
  });

  @override
  Future<void> updatePost(String id, PostInput input) => _guard(() async {
    final rows = await _client
        .from('annonces')
        .update({
          'title': input.title.trim(),
          'body': input.body.trim(),
          'pinned': input.pinned,
          'type': input.type.name,
          'event_id': input.eventId,
          'image_url': input.imageUrl,
          'edited_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .select('id');
    if (rows.isEmpty) {
      throw const BackendException('not-found', "Cette annonce n'existe plus.");
    }
  });

  @override
  Future<void> setPinned(String id, {required bool pinned}) => _guard(() async {
    await _client.from('annonces').update({'pinned': pinned}).eq('id', id);
  });

  @override
  Future<void> deletePost(String id) => _guard(() async {
    await _client.from('annonces').delete().eq('id', id);
  });

  @override
  Future<String> uploadPostImage(Uint8List bytes) => _guard(() async {
    final path = '${currentUid ?? 'bureau'}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _client.storage.from('posts').uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
    );
    return _client.storage.from('posts').getPublicUrl(path);
  });

  // ---------------------------------------------------------------- EventRepository

  @override
  Stream<List<ClubEvent>> watchUpcoming(Profile profile) => _live(
    _client
        .from('events')
        .stream(primaryKey: ['id'])
        .gte(
          'starts_at',
          DateTime.now()
              .toUtc()
              .subtract(const Duration(hours: 6))
              .toIso8601String(),
        )
        .order('starts_at', ascending: true)
        .map(
          (rows) => rows
              .map(SupabaseRows.event)
              .where(
                (e) =>
                    e.audience == Audience.public ||
                    profile.canAccessMembersArea,
              )
              .toList(),
        ),
  );

  @override
  Stream<List<ClubEvent>> watchPast(Profile profile) => _live(
    _client
        .from('events')
        .stream(primaryKey: ['id'])
        .lt(
          'starts_at',
          DateTime.now()
              .toUtc()
              .subtract(const Duration(hours: 6))
              .toIso8601String(),
        )
        .order('starts_at', ascending: false)
        .map(
          (rows) => rows
              .map(SupabaseRows.event)
              .where(
                (e) =>
                    e.audience == Audience.public ||
                    profile.canAccessMembersArea,
              )
              .toList(),
        ),
  );

  @override
  Stream<List<MyEventEntry>> watchMyEvents(String userId) => _live(
    _client
        .from('event_attendees')
        .stream(primaryKey: ['event_id', 'user_id'])
        .eq('user_id', userId)
        .asyncMap((_) async {
          final rows = await _client
              .from('event_attendees')
              .select('status, events!inner(*)')
              .eq('user_id', userId);
          final entries = rows.map((row) {
            final eventRow = Map<String, dynamic>.from(row['events'] as Map);
            final status = EventAttendanceStatus.values.firstWhere(
              (value) => value.name == row['status'],
              orElse: () => EventAttendanceStatus.registered,
            );
            return MyEventEntry(
              event: SupabaseRows.event(eventRow),
              status: status,
            );
          }).toList();
          entries.sort((a, b) => b.event.startsAt.compareTo(a.event.startsAt));
          return entries;
        }),
  );

  @override
  Stream<bool> watchIsRegistered(String eventId) {
    final uid = currentUid;
    if (uid == null) return Stream.value(false);
    return _live(
      _client
          .from('event_attendees')
          .stream(primaryKey: ['event_id', 'user_id'])
          .eq('event_id', eventId)
          .map((rows) => rows.any((r) => r['user_id'] == uid)),
    );
  }

  @override
  Stream<EventAttendeeSummary> watchAttendeeSummary(String eventId) {
    if (currentUid == null)
      return Stream.value(const EventAttendeeSummary.empty());
    return _live(
      _client
          .from('event_attendees')
          .stream(primaryKey: ['event_id', 'user_id'])
          .eq('event_id', eventId)
          .asyncMap((_) async {
            final raw = await _client.rpc(
              'event_attendee_summary',
              params: {'p_event_id': eventId},
            );
            if (raw is! Map) return const EventAttendeeSummary.empty();
            final row = Map<String, dynamic>.from(raw);
            final attendees = (row['attendees'] as List? ?? const [])
                .map((item) => Map<String, dynamic>.from(item as Map))
                .map(
                  (item) => EventAttendeePreview(
                    userId: item['user_id'] as String,
                    firstName: item['first_name'] as String,
                    lastName: item['last_name'] as String,
                    photoUrl: item['photo_url'] as String?,
                  ),
                )
                .toList();
            final count = row['count'];
            return EventAttendeeSummary(
              count: count is int
                  ? count
                  : int.tryParse('$count') ?? attendees.length,
              previews: attendees,
            );
          }),
    );
  }

  @override
  Future<void> register(String eventId) => _guard(() async {
    final uid = currentUid;
    if (uid == null)
      throw const BackendException("unauthenticated", "Connecte-toi d'abord.");
    await _client.from('event_attendees').insert({
      'event_id': eventId,
      'user_id': uid,
    });
  });

  @override
  Future<void> unregister(String eventId) => _guard(() async {
    final uid = currentUid;
    if (uid == null)
      throw const BackendException("unauthenticated", "Connecte-toi d'abord.");
    await _client
        .from("event_attendees")
        .delete()
        .eq("event_id", eventId)
        .eq("user_id", uid);
  });

  @override
  Stream<List<ClubEvent>> watchAll() => _live(
    _client
        .from("events")
        .stream(primaryKey: ["id"])
        .order("starts_at", ascending: false)
        .map((rows) => rows.map(SupabaseRows.event).toList()),
  );

  @override
  Stream<List<AppUser>> watchAttendees(String eventId) => _live(
    _client
        .from("event_attendees")
        .stream(primaryKey: ["event_id", "user_id"])
        .eq("event_id", eventId)
        .asyncMap((rows) async {
          final ids = rows.map((row) => row['user_id'] as String).toSet();
          if (ids.isEmpty) return <AppUser>[];
          final data = await _client.rpc('list_all_members');
          return (data as List)
              .map(
                (row) =>
                    SupabaseRows.user(Map<String, dynamic>.from(row as Map)),
              )
              .where((user) => ids.contains(user.uid))
              .toList();
        }),
  );

  @override
  Stream<List<AttendeeWithStatus>> watchAttendeesWithStatus(
    String eventId,
  ) => _live(
    _client
        .from("event_attendees")
        .stream(primaryKey: ["event_id", "user_id"])
        .eq("event_id", eventId)
        .asyncMap((rows) async {
          if (rows.isEmpty) return <AttendeeWithStatus>[];
          final ids = rows.map((row) => row['user_id'] as String).toSet();
          final statusByUid = {
            for (final row in rows)
              row['user_id'] as String: row['status'] as String? ?? 'registered',
          };
          final data = await _client.rpc('list_all_members');
          final users = (data as List)
              .map(
                (row) =>
                    SupabaseRows.user(Map<String, dynamic>.from(row as Map)),
              )
              .where((user) => ids.contains(user.uid))
              .toList();
          return users.map((user) {
            final s = statusByUid[user.uid] ?? 'registered';
            final status = switch (s) {
              'present' => EventAttendanceStatus.present,
              'absent' => EventAttendanceStatus.absent,
              'waiting' => EventAttendanceStatus.waiting,
              _ => EventAttendanceStatus.registered,
            };
            return AttendeeWithStatus(user: user, status: status);
          }).toList();
        }),
  );

  @override
  Future<void> setPresence(
    String eventId,
    String userId, {
    required bool present,
  }) => _guard(() async {
    await _client.rpc(
      'set_event_attendance',
      params: {
        'p_event_id': eventId,
        'p_user_id': userId,
        'p_present': present,
      },
    );
  });

  @override
  Future<void> cancelEvent(String eventId, String reason) => _guard(() async {
    await _client.rpc(
      'cancel_event',
      params: {'p_event_id': eventId, 'p_reason': reason},
    );
  });

  @override
  Future<int> remindAttendees(String eventId) => _guard(() async {
    final sent = await _client.rpc(
      'remind_event_attendees',
      params: {'p_event_id': eventId},
    );
    return (sent as num?)?.toInt() ?? 0;
  });

  @override
  Stream<ClubEvent?> watchEvent(String id) => _live(
    _client
        .from('events')
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((rows) => rows.isEmpty ? null : SupabaseRows.event(rows.first)),
  );

  @override
  Stream<AttendanceOverview> watchAttendanceOverview() => _live(
    _client
        .from('event_attendees')
        .stream(primaryKey: ['event_id', 'user_id'])
        .map((rows) {
          final uid = currentUid;
          final counts = <String, int>{};
          final mine = <String, EventAttendanceStatus>{};
          for (final row in rows) {
            final eventId = row['event_id'] as String;
            final status = attendanceStatusFrom(row['status']);
            if (status == EventAttendanceStatus.registered ||
                status == EventAttendanceStatus.present) {
              counts[eventId] = (counts[eventId] ?? 0) + 1;
            }
            if (row['user_id'] == uid) mine[eventId] = status;
          }
          return AttendanceOverview(counts: counts, mine: mine);
        }),
  );

  @override
  Future<String> uploadEventImage(String eventId, Uint8List bytes) =>
      _guard(() async {
        final path = '$eventId/cover.jpg';
        await _client.storage
            .from('events')
            .uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(
                contentType: 'image/jpeg',
                upsert: true,
              ),
            );
        return _client.storage.from('events').getPublicUrl(path);
      });

  @override
  Future<ClubEvent> createEvent(ClubEventInput input) => _guard(() async {
    final rows = await _client.from("events").insert(input.toRow()).select();
    return SupabaseRows.event(rows.first);
  });

  @override
  Future<void> updateEvent(String eventId, ClubEventInput input) =>
      _guard(() async {
        final rows = await _client
            .from("events")
            .update(input.toRow())
            .eq("id", eventId)
            .select('id');
        if (rows.isEmpty)
          throw const BackendException(
            'not-found',
            'Cet événement n’existe plus.',
          );
      });

  @override
  Future<void> deleteEvent(String eventId) => _guard(() async {
    final rows = await _client
        .from("events")
        .delete()
        .eq("id", eventId)
        .select('id');
    if (rows.isEmpty)
      throw const BackendException('not-found', 'Cet événement n’existe plus.');
  });

  // ---------------------------------------------------------------- MatchRepository

  @override
  Stream<List<FootballMatch>> watchMatches() => _live(
    _client
        .from('matches')
        .stream(primaryKey: ['id'])
        .order('kickoff_at', ascending: true)
        .map((rows) => rows.map(SupabaseRows.match).toList()),
  );

  @override
  Future<void> syncMatches() => _guard(() async {
    await _client.functions.invoke('sync-matches');
  });

  // ---------------------------------------------------------------- PaymentRepository

  /// Mobile Money arrive en V2 (décision du 9 déc.) : en V1, le trésorier
  /// enregistre les cotisations payées en espèces.
  @override
  Future<String> initiateDuesPayment({
    required PaymentMethod method,
    required String payerPhone,
  }) => Future.error(
    const BackendException(
      'unavailable',
      'Le paiement Mobile Money arrive bientôt. En attendant, règle ta cotisation auprès du trésorier.',
    ),
  );

  @override
  Stream<Payment?> watchPayment(String paymentId) => _live(
    _client
        .from('payments')
        .stream(primaryKey: ['id'])
        .eq('id', paymentId)
        .map((rows) => rows.isEmpty ? null : SupabaseRows.payment(rows.first)),
  );

  @override
  Stream<List<Payment>> watchMyPayments() {
    final uid = currentUid;
    if (uid == null) return Stream.value(const []);
    return _live(
      _client
          .from('payments')
          .stream(primaryKey: ['id'])
          .eq('user_id', uid)
          .order('created_at', ascending: false)
          .map((rows) => rows.map(SupabaseRows.payment).toList()),
    );
  }

  @override
  Stream<List<Payment>> watchClubPaymentsSince(DateTime since) => _live(
        _client
            .from('payments')
            .stream(primaryKey: ['id'])
            .gte('created_at', since.toUtc().toIso8601String())
            .order('created_at', ascending: false)
            .map(
              (rows) => rows
                  .map(SupabaseRows.payment)
                  .where((p) => p.status == PaymentStatus.succeeded)
                  .toList(),
            ),
      );

  // ---------------------------------------------------------------- NotificationRepository

  @override
  Stream<List<AppNotification>> watchNotifications() {
    final uid = currentUid;
    if (uid == null) return Stream.value(const []);
    return _live(
      _client
          .from('notifications')
          .stream(primaryKey: ['id'])
          .eq('user_id', uid)
          .order('created_at', ascending: false)
          .limit(100)
          .map((rows) => rows.map(SupabaseRows.notification).toList()),
    );
  }

  @override
  Future<void> markRead(String notificationId) => _guard(() async {
    await _client.rpc('mark_notification_read', params: {'notification_id': notificationId});
  });

  @override
  Future<void> markAllRead() => _guard(() async {
    await _client.rpc('mark_all_notifications_read');
  });

  @override
  Stream<NotificationPreferences> watchPreferences() {
    final uid = currentUid;
    if (uid == null) return Stream.value(const NotificationPreferences());
    return _live(
      _client
          .from('notification_preferences')
          .stream(primaryKey: ['user_id'])
          .eq('user_id', uid)
          .map((rows) => rows.isEmpty
              ? const NotificationPreferences()
              : SupabaseRows.notificationPreferences(rows.first)),
    );
  }

  @override
  Future<void> savePreferences(NotificationPreferences preferences) => _guard(() async {
    final uid = currentUid;
    if (uid == null) {
      throw const BackendException('unauthenticated', 'Connecte-toi pour régler tes notifications.');
    }
    await _client.from('notification_preferences').upsert({
      'user_id': uid,
      'matches': preferences.matches,
      'events': preferences.events,
      'announcements': preferences.announcements,
      'dues': preferences.dues,
      'birthdays': preferences.birthdays,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  });

  @override
  Future<void> registerDeviceToken(String token, {required String platform}) => _guard(() async {
    await _client.rpc('register_device_token', params: {'p_token': token, 'p_platform': platform});
  });

  @override
  Future<void> unregisterDeviceToken(String token) => _guard(() async {
    await _client.rpc('unregister_device_token', params: {'p_token': token});
  });
}
