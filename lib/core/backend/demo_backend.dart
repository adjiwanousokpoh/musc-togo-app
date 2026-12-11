import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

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

/// Back-end de démonstration, en mémoire, sans réseau.
///
/// Remplace Firebase tant que le projet n'existe pas (T05) et sert aux tests.
/// Il reproduit les règles du serveur (functions/ et firestore.rules) : mêmes
/// profils, mêmes refus, mêmes numéros de membre, carte signée en Ed25519,
/// paiement Mobile Money simulé. Les comptes de démonstration sont ceux de
/// functions/scripts/seed.ts ; le code reçu par e-mail est toujours [demoCode].
class DemoBackend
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
  DemoBackend({
    DateTime Function()? clock,
    this.paymentDelay = const Duration(seconds: 3),
    bool seed = true,
  }) : _clock = clock ?? DateTime.now {
    if (seed) _seed();
  }

  static const demoCode = '123456';
  static const maxCodeAttempts = 3;

  /// Un numéro payeur qui finit par 0000 simule un paiement refusé (solde insuffisant).
  static const failingPayerSuffix = '0000';

  final DateTime Function() _clock;
  final Duration paymentDelay;

  final _changes = StreamController<void>.broadcast(sync: true);
  final _users = <String, AppUser>{};
  final _emailToUid = <String, String>{};
  final _posts = <String, Post>{};
  final _events = <String, ClubEvent>{};
  final _attendees = <String, Set<String>>{};
  final _matches = <String, FootballMatch>{};
  final _payments = <String, Payment>{};
  final _notifications = <String, List<AppNotification>>{};
  final _notificationPrefs = <String, NotificationPreferences>{};
  final _deviceTokens = <String, String>{};
  final _pendingCodes =
      <String, ({String email, int attempts, DateTime expiresAt})>{};
  int _nextMemberSequence = 1;
  int _nextId = 1;
  String? _currentUid;

  /// Cotisation de démonstration (montant FICTIF : la vraie n'est pas fixée, T03).
  int duesAmountXof = 12000;
  int duesPeriodMonths = 12;
  String memberNumberPrefix = 'MUSC';

  late final Future<SimpleKeyPair> _cardKeyPair = Ed25519().newKeyPair();

  /// Clé publique de la démo, pour vérifier ses cartes (remplace celle de la config).
  Future<String> cardPublicKeyBase64() async {
    final publicKey = await (await _cardKeyPair).extractPublicKey();
    return base64Encode(publicKey.bytes);
  }

  void dispose() => _changes.close();

  // ---------------------------------------------------------------- outils

  DateTime get _now => _clock();
  String _newId(String prefix) => '$prefix-${_nextId++}';
  void _notify() => _changes.add(null);

  /// Flux qui émet la valeur actuelle, puis à chaque changement.
  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  AppUser _requireCurrentUser() {
    final uid = _currentUid;
    final user = uid == null ? null : _users[uid];
    if (uid == null)
      throw const BackendException(
        "unauthenticated",
        "Connecte-toi pour continuer.",
      );
    if (user == null)
      throw const BackendException(
        "failed-precondition",
        "Complète ton profil pour continuer.",
      );
    return user;
  }

  Profile get _currentProfile =>
      Profile.of(_currentUid == null ? null : _users[_currentUid]);

  void _requireProfile(bool allowed) {
    if (!allowed)
      throw const BackendException(
        'permission-denied',
        "Tu n'as pas les droits pour cette action.",
      );
  }

  AppUser _requireUser(String uid) =>
      _users[uid] ??
      (throw const BackendException("not-found", "Personne introuvable."));

  // ---------------------------------------------------------------- AuthRepository

  @override
  String? get currentUid => _currentUid;

  @override
  String? get currentEmail =>
      _currentUid == null ? null : _users[_currentUid]?.email ?? _pendingEmail;

  /// Adresse de la dernière connexion par code (compte encore sans profil).
  String? _pendingEmail;

  @override
  Stream<String?> uidChanges() => _watch(() => _currentUid);

  @override
  Future<String> sendCode(String email) async {
    final id = _newId('verif');
    _pendingCodes[id] = (
      email: email,
      attempts: 0,
      expiresAt: _now.add(const Duration(minutes: 5)),
    );
    return id;
  }

  @override
  Future<void> confirmCode({
    required String verificationId,
    required String code,
  }) async {
    final pending = _pendingCodes[verificationId];
    if (pending == null || !_now.isBefore(pending.expiresAt)) {
      _pendingCodes.remove(verificationId);
      throw const BackendException(
        "code-expired",
        "Ce code a expiré. Demande un nouveau code.",
      );
    }
    if (code != demoCode) {
      final attempts = pending.attempts + 1;
      if (attempts >= maxCodeAttempts) {
        _pendingCodes.remove(verificationId);
        throw const BackendException(
          "too-many-attempts",
          "Trop d'essais. Reessaie dans 15 minutes.",
        );
      }
      _pendingCodes[verificationId] = (
        email: pending.email,
        attempts: attempts,
        expiresAt: pending.expiresAt,
      );
      throw const BackendException(
        "invalid-code",
        "Code incorrect. Verifie l'e-mail et reessaie.",
      );
    }
    _pendingCodes.remove(verificationId);
    _pendingEmail = pending.email;
    _currentUid = _emailToUid[pending.email] ??= _newId('uid');
    _notify();
  }

  @override
  Future<void> signOut() async {
    _currentUid = null;
    _notify();
  }

  /// Raccourci des tests : connecte directement un compte de démonstration.
  void signInAs(String uid) {
    _currentUid = uid;
    _notify();
  }

  // ---------------------------------------------------------------- UserRepository

  @override
  Stream<AppUser?> watchUser(String uid) => _watch(() => _users[uid]);

  @override
  Future<void> createProfile({
    required String uid,
    String? email,
    String? phone,
    required ProfileDraft draft,
  }) async {
    if (uid != _currentUid) _requireProfile(false);
    if (_users.containsKey(uid))
      throw const BackendException("already-exists", "Ce profil existe déjà.");
    _users[uid] = AppUser(
      uid: uid,
      email: email ?? '',
      phone: phone,
      firstName: draft.firstName.trim(),
      lastName: draft.lastName.trim(),
      city: draft.city.trim(),
      country: draft.country,
      sex: draft.sex,
      sexVisible: draft.sexVisible,
      birthDate: draft.birthDate,
      birthDateVisible: draft.birthDateVisible,
    );
    if (email != null) _emailToUid[email] = uid;
    _notify();
  }

  @override
  Future<String> uploadAvatar(String uid, Uint8List bytes) async => '';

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
  }) async {
    if (uid != _currentUid) _requireProfile(false);
    final user = _requireUser(uid);
    _users[uid] = user.copyWith(
      firstName: firstName ?? user.firstName,
      lastName: lastName ?? user.lastName,
      city: city ?? user.city,
      country: country ?? user.country,
      photoUrl: photoUrl ?? user.photoUrl,
      sex: sex ?? user.sex,
      sexVisible: sexVisible ?? user.sexVisible,
      birthDate: birthDate ?? user.birthDate,
      birthDateVisible: birthDateVisible ?? user.birthDateVisible,
      profession: profession ?? user.profession,
      bio: bio ?? user.bio,
      whatsappNumber: whatsappNumber ?? user.whatsappNumber,
      professionVisible: professionVisible ?? user.professionVisible,
      whatsappVisible: whatsappVisible ?? user.whatsappVisible,
    );
    _notify();
  }

  @override
  Stream<List<AppUser>> watchAllMembers() => _watch(() {
    return _users.values
        .where((u) => u.membershipStatus == MembershipStatus.member)
        .toList()
      ..sort((a, b) => a.lastName.compareTo(b.lastName));
  });

  // ---------------------------------------------------------------- MembershipRepository

  @override
  Future<void> requestMembership({required bool claimsExistingMember}) async {
    final user = _requireCurrentUser();
    if (user.membershipStatus == MembershipStatus.pending) {
      throw const BackendException(
        "already-exists",
        "Ta demande est déjà en attente de validation.",
      );
    }
    if (user.membershipStatus == MembershipStatus.member) {
      throw const BackendException("already-exists", "Tu es déjà membre.");
    }
    _users[user.uid] = user.copyWith(
      membershipStatus: MembershipStatus.pending,
      membershipRequest: MembershipRequest(
        requestedAt: _now,
        claimsExistingMember: claimsExistingMember,
      ),
      refusalReason: null,
    );
    _notify();
    // Démo : auto-validation après 5 secondes pour tester le parcours.
    Timer(const Duration(seconds: 5), () {
      if (_changes.isClosed) return;
      final u = _users[user.uid];
      if (u == null || u.membershipStatus != MembershipStatus.pending) return;
      final number =
          '$memberNumberPrefix-${_now.toUtc().year}-${(_nextMemberSequence++).toString().padLeft(4, '0')}';
      _users[user.uid] = u.copyWith(
        membershipStatus: MembershipStatus.member,
        memberNumber: number,
        memberSince: _now,
        refusalReason: null,
      );
      _notify();
    });
  }

  @override
  Stream<List<AppUser>> watchPendingRequests() {
    _requireProfile(_currentProfile.canManageClub);
    return _watch(() {
      final pending =
          _users.values
              .where((u) => u.membershipStatus == MembershipStatus.pending)
              .toList()
            ..sort(
              (a, b) => a.membershipRequest!.requestedAt.compareTo(
                b.membershipRequest!.requestedAt,
              ),
            );
      return pending;
    });
  }

  AppUser _requirePending(String uid) {
    _requireProfile(_currentProfile.canManageClub);
    final user = _requireUser(uid);
    if (user.membershipStatus != MembershipStatus.pending) {
      throw const BackendException(
        "failed-precondition",
        "Cette demande a déjà été traitée.",
      );
    }
    return user;
  }

  @override
  Future<String?> approve(String uid) async {
    final user = _requirePending(uid);
    final number =
        user.memberNumber ??
        '$memberNumberPrefix-${_now.toUtc().year}-${(_nextMemberSequence++).toString().padLeft(4, '0')}';
    _users[uid] = user.copyWith(
      membershipStatus: MembershipStatus.member,
      memberNumber: number,
      memberSince: user.memberSince ?? _now,
      refusalReason: null,
    );
    _notify();
    return number;
  }

  @override
  Future<void> refuse(String uid, {required String reason}) async {
    final user = _requirePending(uid);
    if (reason.trim().isEmpty) {
      throw const BackendException(
        "invalid-argument",
        "Indique le motif du refus.",
      );
    }
    _users[uid] = user.copyWith(
      membershipStatus: MembershipStatus.refused,
      refusalReason: reason.trim(),
    );
    _notify();
  }

  @override
  Future<void> revoke(String uid, {required String reason}) async {
    _requireProfile(_currentProfile.canManageClub);
    final user = _requireUser(uid);
    if (user.membershipStatus != MembershipStatus.member) {
      throw const BackendException(
        'failed-precondition',
        "Cette personne n'est pas membre.",
      );
    }
    if (user.role == UserRole.superadmin || user.role == UserRole.president) {
      throw const BackendException(
        "permission-denied",
        "Retire d'abord le role de cette personne.",
      );
    }
    _users[uid] = user.copyWith(
      membershipStatus: MembershipStatus.none,
      role: null,
    );
    _notify();
  }

  @override
  Future<void> setRole(String uid, UserRole? role) async {
    _requireProfile(_currentProfile.canManageRoles);
    if (role == UserRole.superadmin) {
      throw const BackendException(
        "permission-denied",
        "Le rôle de super administrateur ne se donne pas ici.",
      );
    }
    if (role == UserRole.president && _currentProfile != Profile.superadmin) {
      throw const BackendException(
        "permission-denied",
        "Seul le super administrateur nomme le président.",
      );
    }
    if (uid == _currentUid) {
      throw const BackendException(
        "failed-precondition",
        "Tu ne peux pas changer ton propre rôle.",
      );
    }
    final user = _requireUser(uid);
    if (user.membershipStatus != MembershipStatus.member) {
      throw const BackendException(
        "failed-precondition",
        "Un role ne peut etre donne qu'a un membre.",
      );
    }
    if (user.role == UserRole.superadmin ||
        (user.role == UserRole.president &&
            _currentProfile != Profile.superadmin)) {
      throw const BackendException(
        "permission-denied",
        "Tu ne peux pas changer le rôle de cette personne.",
      );
    }
    _users[uid] = user.copyWith(role: role);
    _notify();
  }

  // ---------------------------------------------------------------- MemberCardRepository

  @override
  Future<String> fetchCardToken() async {
    final user = _requireCurrentUser();
    if (user.membershipStatus != MembershipStatus.member ||
        user.memberNumber == null) {
      throw const BackendException(
        "failed-precondition",
        "Ta carte sera disponible une fois ton adhésion validée.",
      );
    }
    final issuedAt = _now.millisecondsSinceEpoch;
    final payload = {
      'v': 1,
      'uid': user.uid,
      'n': user.memberNumber,
      'fn': user.firstName,
      'ln': user.lastName,
      'pu': user.paidUntil?.millisecondsSinceEpoch,
      'iat': issuedAt,
      'exp': issuedAt + const Duration(days: 400).inMilliseconds,
    };
    final body = base64Url
        .encode(utf8.encode(jsonEncode(payload)))
        .replaceAll('=', '');
    final signature = await Ed25519().sign(
      ascii.encode(body),
      keyPair: await _cardKeyPair,
    );
    return '$body.${base64Url.encode(signature.bytes).replaceAll('=', '')}';
  }

  // ---------------------------------------------------------------- PostRepository

  bool _canSee(Audience audience, Profile profile) =>
      audience == Audience.public || profile.canAccessMembersArea;

  @override
  Stream<List<Post>> watchPosts(Profile profile) => _watch(() {
    final posts =
        _posts.values.where((p) => _canSee(p.audience, profile)).toList()
          ..sort((a, b) {
            if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
            return b.publishedAt.compareTo(a.publishedAt);
          });
    return posts;
  });

  @override
  Future<String> createPost(PostInput input) async {
    final user = _requireCurrentUser();
    _requireProfile(_currentProfile.canManageClub);
    _checkPostInput(input);
    final id = 'annonce-${_now.microsecondsSinceEpoch}';
    _posts[id] = Post(
      id: id,
      title: input.title.trim(),
      body: input.body.trim(),
      audience: Audience.members,
      pinned: input.pinned,
      publishedAt: _now,
      authorUid: user.uid,
      eventId: input.eventId,
      type: input.type,
      notifier: input.notifier,
      imageUrl: input.imageUrl,
    );
    if (input.notifier) {
      for (final member in _users.values.where((u) => u.membershipStatus == MembershipStatus.member)) {
        _addNotification(
          member.uid,
          NotificationKind.annonce,
          input.title.trim(),
          input.body.trim(),
          '/annonces/$id',
        );
      }
    }
    _notify();
    return id;
  }

  void _checkPostInput(PostInput input) {
    if (input.title.trim().isEmpty) {
      throw const BackendException('invalid-argument', "Donne un titre à l'annonce.");
    }
  }

  @override
  Stream<PostFeed> watchFeed(Profile profile) => watchPosts(profile).map(PostFeed.new);

  @override
  Stream<Post?> watchPost(String id) => _watch(() {
    final post = _posts[id];
    if (post == null || !_canSee(post.audience, _currentProfile)) return null;
    return post;
  });

  @override
  Future<void> updatePost(String id, PostInput input) async {
    _requireProfile(_currentProfile.canManageClub);
    _checkPostInput(input);
    final post = _posts[id] ??
        (throw const BackendException('not-found', "Cette annonce n'existe plus."));
    _posts[id] = post.copyWith(
      title: input.title.trim(),
      body: input.body.trim(),
      pinned: input.pinned,
      eventId: input.eventId,
      type: input.type,
      imageUrl: input.imageUrl,
      editedAt: _now,
    );
    _notify();
  }

  @override
  Future<void> setPinned(String id, {required bool pinned}) async {
    _requireProfile(_currentProfile.canManageClub);
    final post = _posts[id] ??
        (throw const BackendException('not-found', "Cette annonce n'existe plus."));
    _posts[id] = post.copyWith(pinned: pinned);
    _notify();
  }

  @override
  Future<void> deletePost(String id) async {
    _requireProfile(_currentProfile.canManageClub);
    _posts.remove(id);
    _notify();
  }

  @override
  Future<String> uploadPostImage(Uint8List bytes) async {
    _requireProfile(_currentProfile.canManageClub);
    // Pas de stockage en démo : l'annonce reste sans photo.
    throw const BackendException('unavailable', 'Les photos ne sont pas disponibles en démonstration.');
  }

  // ---------------------------------------------------------------- EventRepository

  @override
  Stream<List<ClubEvent>> watchUpcoming(Profile profile) => _watch(() {
    final events =
        _events.values
            .where(
              (e) => _canSee(e.audience, profile) && e.startsAt.isAfter(_now),
            )
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return events;
  });

  @override
  Stream<List<ClubEvent>> watchPast(Profile profile) => _watch(() {
    final events =
        _events.values
            .where(
              (e) => _canSee(e.audience, profile) && !e.startsAt.isAfter(_now),
            )
            .toList()
          ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
    return events;
  });

  @override
  Stream<List<MyEventEntry>> watchMyEvents(String userId) => _watch(() {
    _requireCurrentUser();
    _requireProfile(
      userId == _currentUid && _currentProfile.canAccessMembersArea,
    );
    final entries = _events.values
        .where((event) => _attendees[event.id]?.contains(userId) ?? false)
        .map(
          (event) => MyEventEntry(
            event: event,
            status:
                _attendeeStatuses[event.id]?[userId] ??
                EventAttendanceStatus.registered,
          ),
        )
        .toList();
    entries.sort((a, b) => b.event.startsAt.compareTo(a.event.startsAt));
    return entries;
  });

  @override
  Stream<bool> watchIsRegistered(String eventId) => _watch(
    () =>
        _currentUid != null &&
        (_attendees[eventId]?.contains(_currentUid) ?? false),
  );

  @override
  Stream<EventAttendeeSummary> watchAttendeeSummary(String eventId) =>
      _watch(() {
        final userIds = _attendees[eventId] ?? <String>{};
        final attendees = userIds
            .map((id) => _users[id])
            .whereType<AppUser>()
            .toList();
        return EventAttendeeSummary(
          count: userIds.length,
          previews: attendees
              .take(3)
              .map(
                (user) => EventAttendeePreview(
                  userId: user.uid,
                  firstName: user.firstName,
                  lastName: user.lastName,
                  photoUrl: user.photoUrl,
                ),
              )
              .toList(),
        );
      });

  @override
  Future<void> register(String eventId) async {
    final user = _requireCurrentUser();
    final event =
        _events[eventId] ??
        (throw const BackendException("not-found", "Evenement introuvable."));
    _requireProfile(_canSee(event.audience, Profile.of(user)));
    if (event.isCancelled) {
      throw const BackendException(
        "failed-precondition",
        "Cet événement est annulé.",
      );
    }
    if (!event.startsAt.isAfter(_now)) {
      throw const BackendException(
        "failed-precondition",
        "Les inscriptions sont fermées pour cet événement.",
      );
    }
    if (!event.isFree) {
      throw const BackendException(
        "failed-precondition",
        "Cet evenement est payant : l'inscription passe par le paiement.",
      );
    }
    final attendees = _attendees.putIfAbsent(eventId, () => <String>{});
    if (event.capacity > 0 &&
        attendees.length >= event.capacity &&
        !attendees.contains(user.uid)) {
      throw const BackendException(
        "resource-exhausted",
        "Il n'y a plus de place pour cet evenement.",
      );
    }
    attendees.add(user.uid);
    _notify();
  }

  @override
  Future<void> unregister(String eventId) async {
    final user = _requireCurrentUser();
    _attendees[eventId]?.remove(user.uid);
    _notify();
  }

  @override
  Stream<List<ClubEvent>> watchAll() => _watch(() {
    _requireProfile(_currentProfile.canManageClub);
    return _events.values.toList()
      ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
  });

  @override
  Stream<List<AppUser>> watchAttendees(String eventId) => _watch(() {
    _requireProfile(_currentProfile.canManageClub);
    final uids = _attendees[eventId] ?? {};
    return _users.values.where((u) => uids.contains(u.uid)).toList();
  });

  final _attendeeStatuses = <String, Map<String, EventAttendanceStatus>>{};

  @override
  Stream<List<AttendeeWithStatus>> watchAttendeesWithStatus(
    String eventId,
  ) => _watch(() {
    _requireProfile(_currentProfile.canManageClub);
    final uids = _attendees[eventId] ?? {};
    final statuses = _attendeeStatuses[eventId] ?? {};
    return _users.values
        .where((u) => uids.contains(u.uid))
        .map(
          (u) => AttendeeWithStatus(
            user: u,
            status: statuses[u.uid] ?? EventAttendanceStatus.registered,
          ),
        )
        .toList();
  });

  @override
  Future<void> setPresence(
    String eventId,
    String userId, {
    required bool present,
  }) async {
    _requireProfile(_currentProfile.canManageClub);
    if (!(_attendees[eventId]?.contains(userId) ?? false)) {
      throw const BackendException(
        "not-found",
        "Cette personne n'est pas inscrite à cet événement.",
      );
    }
    _attendeeStatuses.putIfAbsent(eventId, () => {})[userId] = present
        ? EventAttendanceStatus.present
        : EventAttendanceStatus.registered;
    _notify();
  }

  @override
  Future<void> cancelEvent(String eventId, String reason) async {
    _requireProfile(
      _currentProfile == Profile.president ||
          _currentProfile == Profile.superadmin,
    );
    final event =
        _events[eventId] ??
        (throw const BackendException("not-found", "Evenement introuvable."));
    if (reason.trim().length < 3) {
      throw const BackendException(
        "invalid-argument",
        "Indique le motif de l'annulation.",
      );
    }
    if (event.isCancelled) {
      throw const BackendException(
        "failed-precondition",
        "Cet événement est déjà annulé.",
      );
    }
    _events[eventId] = event.copyWith(
      cancelledAt: _now,
      cancelReason: reason.trim(),
    );
    _notify();
  }

  @override
  Future<int> remindAttendees(String eventId) async {
    _requireProfile(_currentProfile.canManageClub);
    final event =
        _events[eventId] ??
        (throw const BackendException("not-found", "Evenement introuvable."));
    if (event.isCancelled || !event.startsAt.isAfter(_now)) {
      throw const BackendException(
        "failed-precondition",
        "Cet événement n'est plus à venir.",
      );
    }
    final statuses = _attendeeStatuses[eventId] ?? {};
    return (_attendees[eventId] ?? {})
        .where(
          (uid) =>
              (statuses[uid] ?? EventAttendanceStatus.registered) ==
              EventAttendanceStatus.registered,
        )
        .length;
  }

  @override
  Stream<ClubEvent?> watchEvent(String id) => _watch(() => _events[id]);

  @override
  Stream<AttendanceOverview> watchAttendanceOverview() => _watch(() {
    final counts = <String, int>{};
    final mine = <String, EventAttendanceStatus>{};
    _attendees.forEach((eventId, uids) {
      final statuses = _attendeeStatuses[eventId] ?? {};
      for (final uid in uids) {
        final status = statuses[uid] ?? EventAttendanceStatus.registered;
        if (status == EventAttendanceStatus.registered ||
            status == EventAttendanceStatus.present) {
          counts[eventId] = (counts[eventId] ?? 0) + 1;
        }
        if (uid == _currentUid) mine[eventId] = status;
      }
    });
    return AttendanceOverview(counts: counts, mine: mine);
  });

  @override
  Future<String> uploadEventImage(String eventId, Uint8List bytes) async => '';

  @override
  Future<ClubEvent> createEvent(ClubEventInput input) async {
    _requireProfile(_currentProfile.canManageClub);
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final event = ClubEvent(
      id: id,
      title: input.title,
      type: input.type,
      audience: input.audience,
      startsAt: input.startsAt,
      location: input.location,
      description: input.description,
      capacity: input.capacity,
      priceXof: input.priceXof,
    );
    _events[id] = event;
    _notify();
    return event;
  }

  @override
  Future<void> updateEvent(String id, ClubEventInput input) async {
    _requireProfile(_currentProfile.canManageClub);
    final existing = _events[id];
    if (existing == null)
      throw const BackendException("not-found", "Evenement introuvable.");
    final attendeeCount = _attendees[id]?.length ?? 0;
    if (input.capacity > 0 && input.capacity < attendeeCount) {
      throw BackendException(
        "failed-precondition",
        "Il y a déjà $attendeeCount inscrits ; augmente le nombre de places.",
      );
    }
    _events[id] = existing.copyWith(
      title: input.title,
      type: input.type,
      audience: input.audience,
      startsAt: input.startsAt,
      location: input.location,
      description: input.description,
      capacity: input.capacity,
      priceXof: input.priceXof,
    );
    _notify();
  }

  @override
  Future<void> deleteEvent(String id) async {
    _requireProfile(_currentProfile.canManageClub);
    _events.remove(id);
    _attendees.remove(id);
    _notify();
  }

  // ---------------------------------------------------------------- MatchRepository

  @override
  Stream<List<FootballMatch>> watchMatches() => _watch(
    () =>
        _matches.values.toList()
          ..sort((a, b) => a.kickoffAt.compareTo(b.kickoffAt)),
  );

  @override
  Future<void> syncMatches() async {}

  // ---------------------------------------------------------------- PaymentRepository

  @override
  Future<String> initiateDuesPayment({
    required PaymentMethod method,
    required String payerPhone,
  }) async {
    final user = _requireCurrentUser();
    _requireProfile(Profile.of(user).canAccessMembersArea);
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(payerPhone)) {
      throw const BackendException(
        "invalid-argument",
        "Numéro de téléphone invalide (format +228XXXXXXXX).",
      );
    }
    final id = _newId('pay');
    _payments[id] = Payment(
      id: id,
      uid: user.uid,
      amountXof: duesAmountXof,
      method: method,
      payerPhone: payerPhone,
      status: PaymentStatus.pending,
      createdAt: _now,
    );
    _notify();
    Timer(
      paymentDelay,
      () => _completePayment(
        id,
        succeeded: !payerPhone.endsWith(failingPayerSuffix),
      ),
    );
    return id;
  }

  /// Simule la notification de l'agrégateur (webhook) ; idempotent comme le serveur.
  void _completePayment(String id, {required bool succeeded}) {
    final payment = _payments[id];
    if (payment == null ||
        payment.status != PaymentStatus.pending ||
        _changes.isClosed)
      return;
    if (!succeeded) {
      _payments[id] = payment.copyWith(
        status: PaymentStatus.failed,
        failureReason: 'solde_insuffisant',
        completedAt: _now,
      );
    } else {
      final user = _users[payment.uid]!;
      final current = user.paidUntil;
      final start = (current != null && current.isAfter(_now) ? current : _now)
          .toUtc();
      final paidUntil = DateTime.utc(
        start.year,
        start.month + duesPeriodMonths,
        start.day,
        start.hour,
        start.minute,
      );
      _users[user.uid] = user.copyWith(paidUntil: paidUntil);
      _payments[id] = payment.copyWith(
        status: PaymentStatus.succeeded,
        coversUntil: paidUntil,
        completedAt: _now,
      );
    }
    _notify();
  }

  @override
  Stream<Payment?> watchPayment(String paymentId) => _watch(() {
    final payment = _payments[paymentId];
    return payment != null && payment.uid == _currentUid ? payment : null;
  });

  @override
  Stream<List<Payment>> watchMyPayments() => _watch(() {
    final mine = _payments.values.where((p) => p.uid == _currentUid).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return mine;
  });

  @override
  Stream<List<Payment>> watchClubPaymentsSince(DateTime since) => _watch(() {
    final staff = _currentProfile.hasManagementSpace;
    final list = _payments.values
        .where((p) => staff || p.uid == _currentUid)
        .where((p) => p.status == PaymentStatus.succeeded && !p.createdAt.isBefore(since))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  });

  // ---------------------------------------------------------------- NotificationRepository

  /// Ajoute une notification si la personne accepte ce type (préférences).
  void _addNotification(String uid, NotificationKind kind, String title, String body, String? link) {
    final prefs = _notificationPrefs[uid] ?? const NotificationPreferences();
    if (!prefs.allows(kind)) return;
    _notifications.putIfAbsent(uid, () => []).insert(
          0,
          AppNotification(
            id: _newId('notif'),
            kind: kind,
            title: title,
            body: body,
            link: link,
            createdAt: _now,
          ),
        );
  }

  @override
  Stream<List<AppNotification>> watchNotifications() => _watch(() {
    final uid = _currentUid;
    if (uid == null) return const <AppNotification>[];
    return List<AppNotification>.unmodifiable(_notifications[uid] ?? const []);
  });

  @override
  Future<void> markRead(String notificationId) async {
    final list = _notifications[_requireCurrentUser().uid];
    if (list == null) return;
    final i = list.indexWhere((n) => n.id == notificationId);
    if (i >= 0) list[i] = list[i].copyWith(read: true);
    _notify();
  }

  @override
  Future<void> markAllRead() async {
    final list = _notifications[_requireCurrentUser().uid];
    if (list == null) return;
    for (var i = 0; i < list.length; i++) {
      list[i] = list[i].copyWith(read: true);
    }
    _notify();
  }

  @override
  Stream<NotificationPreferences> watchPreferences() => _watch(
        () => _notificationPrefs[_currentUid] ?? const NotificationPreferences(),
      );

  @override
  Future<void> savePreferences(NotificationPreferences preferences) async {
    _notificationPrefs[_requireCurrentUser().uid] = preferences;
    _notify();
  }

  @override
  Future<void> registerDeviceToken(String token, {required String platform}) async {
    _deviceTokens[token] = _requireCurrentUser().uid;
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    _deviceTokens.remove(token);
  }

  // ---------------------------------------------------------------- données de démonstration

  void _seed() {
    final now = _now;
    DateTime days(int n) => now.add(Duration(days: n));
    DateTime birthdayThisYear(int month, int day) =>
        DateTime(now.year, month, day);

    void person(
      String uid,
      String phone,
      String firstName,
      String lastName,
      String city, {
      MembershipStatus status = MembershipStatus.none,
      UserRole? role,
      int? paidInDays,
      bool claims = false,
      Sex? sex,
      DateTime? birthDate,
      bool birthDateVisible = false,
      String? profession,
      String? bio,
      String? whatsappNumber,
      bool professionVisible = true,
      bool whatsappVisible = false,
      int? memberSinceDays,
    }) {
      final isMember = status == MembershipStatus.member;
      _users[uid] = AppUser(
        uid: uid,
        email: '$uid@demo.musctogo.tg',
        phone: phone,
        firstName: firstName,
        lastName: lastName,
        city: city,
        sex: sex,
        birthDate: birthDate,
        birthDateVisible: birthDateVisible,
        profession: profession,
        bio: bio,
        whatsappNumber: whatsappNumber,
        professionVisible: professionVisible,
        whatsappVisible: whatsappVisible,
        membershipStatus: status,
        role: role,
        memberNumber: isMember
            ? '$memberNumberPrefix-${now.toUtc().year}-${(_nextMemberSequence++).toString().padLeft(4, "0")}'
            : null,
        memberSince: isMember ? days(memberSinceDays ?? -300) : null,
        paidUntil: paidInDays == null ? null : days(paidInDays),
        membershipRequest: status == MembershipStatus.pending
            ? MembershipRequest(
                requestedAt: days(-2),
                claimsExistingMember: claims,
              )
            : null,
        refusalReason: status == MembershipStatus.refused
            ? 'Photo de profil non conforme. Merci de mettre une photo visible.'
            : null,
      );
      _emailToUid['$uid@demo.musctogo.tg'] = uid;
    }

    const m = MembershipStatus.member;

    person(
      'superadmin',
      '+22890110001',
      'Kofi',
      'Ametépé',
      'Lomé',
      status: m,
      role: UserRole.superadmin,
      paidInDays: 200,
      memberSinceDays: -730,
      sex: Sex.male,
      birthDate: DateTime(1985, 3, 15),
      birthDateVisible: true,
      profession: 'Entrepreneur',
      bio: 'Président fondateur du MUSC TOGO. Glory Glory Man United !',
      whatsappNumber: '+22890110001',
      whatsappVisible: true,
    );

    person(
      'bureau',
      '+22890220002',
      'Akossiwa',
      'Dossou',
      'Lomé',
      status: m,
      role: UserRole.board,
      paidInDays: 120,
      memberSinceDays: -600,
      sex: Sex.female,
      birthDate: DateTime(1990, 7, 22),
      birthDateVisible: true,
      profession: 'Journaliste',
      bio:
          'Secrétaire du fan club. Je gère les publications et les événements.',
      whatsappNumber: '+22890220002',
      whatsappVisible: true,
    );

    person(
      'tresorier',
      '+22890330003',
      'Messan',
      'Koudjo',
      'Kara',
      status: m,
      role: UserRole.treasurer,
      paidInDays: 30,
      memberSinceDays: -500,
      sex: Sex.male,
      birthDate: DateTime(1988, 11, 5),
      birthDateVisible: true,
      profession: 'Comptable',
      bio: 'Trésorier du MUSC TOGO. Les comptes sont à jour !',
      whatsappNumber: '+22890330003',
      whatsappVisible: true,
    );

    person(
      'membre-a-jour',
      '+22890440004',
      'Kossi',
      'Agbéko',
      'Lomé',
      status: m,
      paidInDays: 90,
      memberSinceDays: -400,
      sex: Sex.male,
      birthDate: DateTime(1995, 6, 12),
      birthDateVisible: true,
      profession: 'Développeur web',
      bio: 'Fan de Man United depuis 2008. Rien ne vaut Old Trafford !',
      whatsappNumber: '+22890440004',
      whatsappVisible: true,
    );

    person(
      'membre-anniv',
      '+22890440014',
      'Edem',
      'Agbodjan',
      'Lomé',
      status: m,
      paidInDays: 60,
      memberSinceDays: -200,
      sex: Sex.male,
      birthDate: birthdayThisYear(now.month, now.day),
      birthDateVisible: true,
      profession: 'Étudiant',
      bio: 'Red Devil depuis toujours.',
      whatsappNumber: '+22890440014',
      whatsappVisible: true,
    );

    person(
      'membre-en-retard',
      '+22890550005',
      'Ama',
      'Mensah',
      'Sokodé',
      status: m,
      paidInDays: -20,
      memberSinceDays: -350,
      sex: Sex.female,
      birthDate: DateTime(1992, 1, 28),
      birthDateVisible: true,
      profession: 'Infirmière',
      bio: 'Supportrice depuis la finale de Moscou 2008.',
      whatsappNumber: '+22890550005',
      whatsappVisible: false,
    );

    person(
      'membre-a-regler',
      '+22890660006',
      'Yao',
      'Kpodar',
      'Kpalimé',
      status: m,
      memberSinceDays: -180,
      sex: Sex.male,
      birthDate: DateTime(1998, 9, 3),
      birthDateVisible: false,
      profession: 'Mécanicien',
    );

    person(
      'membre-kara',
      '+22890660016',
      'Ablavi',
      'Tchala',
      'Kara',
      status: m,
      paidInDays: 150,
      memberSinceDays: -450,
      sex: Sex.female,
      birthDate: DateTime(1993, 4, 17),
      birthDateVisible: true,
      profession: 'Enseignante',
      bio: 'Responsable de la section Kara.',
      whatsappNumber: '+22890660016',
      whatsappVisible: true,
    );

    person(
      'membre-atakpame',
      '+22890660026',
      'Komi',
      'Aholou',
      'Atakpamé',
      status: m,
      paidInDays: 45,
      memberSinceDays: -280,
      sex: Sex.male,
      birthDate: DateTime(2000, 12, 25),
      birthDateVisible: true,
      profession: 'Commerçant',
    );

    person(
      'demande-1',
      '+22890770007',
      'Afi',
      'Lawson',
      'Lomé',
      status: MembershipStatus.pending,
      claims: true,
      sex: Sex.female,
      birthDate: DateTime(1997, 8, 10),
      birthDateVisible: true,
      profession: 'Coiffeuse',
    );

    person(
      'demande-2',
      '+22890880008',
      'Komla',
      'Adjo',
      'Atakpamé',
      status: MembershipStatus.pending,
      sex: Sex.male,
      birthDate: DateTime(1999, 2, 14),
      birthDateVisible: true,
      profession: 'Étudiant',
      bio: 'Fan de Rashford et de Bruno.',
    );

    person(
      'inscrit',
      '+22890990009',
      'Folly',
      'Akakpo',
      'Lomé',
      sex: Sex.male,
      birthDate: DateTime(2001, 5, 20),
    );

    person(
      'refuse',
      '+22890100010',
      'Sena',
      'Dogbé',
      'Lomé',
      status: MembershipStatus.refused,
      sex: Sex.male,
      birthDate: DateTime(1996, 10, 30),
    );

    // Annonces

    for (final post in [
      Post(
        id: 'bienvenue',
        title: 'Bienvenue sur l\'app MUSC TOGO !',
        body:
            'L\'application officielle du fan club des supporters de Manchester United au Togo est enfin disponible. '
            'Retrouvez ici toutes les actualités, les événements et votre carte de membre numérique. '
            'N\'hésitez pas à inviter vos amis supporters à rejoindre le club !',
        audience: Audience.public,
        pinned: true,
        publishedAt: days(0),
        authorUid: 'bureau',
      ),
      Post(
        id: 'ag',
        title: 'Assemblée générale du 28 décembre',
        body:
            'L\'assemblée générale annuelle du MUSC TOGO se tiendra le samedi 28 décembre 2026 à 15h00 '
            'au Hôtel Onomo, Lomé. Ordre du jour : bilan moral, bilan financier, renouvellement du bureau, '
            'projets 2027. La présence de tous les membres est vivement souhaitée.',
        audience: Audience.members,
        pinned: true,
        publishedAt: days(-1),
        authorUid: 'bureau',
      ),
      Post(
        id: 'projection-recap',
        title: 'Retour sur la projection United vs Arsenal',
        body:
            'Plus de 40 supporters réunis au Tropic Bar pour ce choc de Premier League ! '
            'Ambiance de folie, chants et maillots rouges. Merci à tous les présents. '
            'Rendez-vous samedi prochain pour le derby contre City.',
        audience: Audience.public,
        publishedAt: days(-2),
        authorUid: 'bureau',
      ),
      Post(
        id: 'maillots',
        title: 'Commande groupée de maillots 2026/2027',
        body:
            'Le bureau organise une commande groupée de maillots officiels pour la saison 2026/2027. '
            'Prix préférentiel pour les membres : 25 000 FCFA (domicile) et 28 000 FCFA (extérieur). '
            'Inscrivez-vous auprès du trésorier avant le 20 décembre. Paiement à la commande.',
        audience: Audience.members,
        pinned: false,
        publishedAt: days(-3),
        authorUid: 'tresorier',
      ),
      Post(
        id: 'partenariat',
        title: 'Nouveau partenariat avec Tropic Bar',
        body:
            'Le MUSC TOGO a signé un partenariat avec le Tropic Bar de Lomé. '
            'Les membres bénéficient de 10% de réduction sur présentation de leur carte de membre. '
            'C\'est aussi notre lieu officiel de projection à Lomé.',
        audience: Audience.public,
        publishedAt: days(-5),
        authorUid: 'bureau',
      ),
      Post(
        id: 'cotisations-rappel',
        title: 'Rappel : cotisations 2026',
        body:
            'Chers membres, pensez à régler votre cotisation annuelle de 12 000 FCFA. '
            'Vous pouvez payer en espèces auprès de Messan (trésorier) lors des projections '
            'ou aux événements du club. Le paiement Mobile Money arrive bientôt !',
        audience: Audience.members,
        publishedAt: days(-7),
        authorUid: 'tresorier',
      ),
      Post(
        id: 'section-kara',
        title: 'Ouverture de la section Kara',
        body:
            'La section Kara du MUSC TOGO est officiellement ouverte ! '
            'Ablavi Tchala en est la responsable. Les projections se tiendront au Bar Le Plateau. '
            'Supporters de Kara et alentours, rejoignez-nous !',
        audience: Audience.public,
        publishedAt: days(-10),
        authorUid: 'superadmin',
      ),
    ]) {
      _posts[post.id] = post;
    }

    // Matchs (Codex gere ce module)

    for (final match in [
      FootballMatch(
        id: 'm1',
        competition: 'Premier League',
        opponent: 'Manchester City',
        home: true,
        kickoffAt: days(3),
      ),
      FootballMatch(
        id: 'm2',
        competition: 'Premier League',
        opponent: 'Arsenal',
        home: false,
        kickoffAt: days(-4),
        status: MatchStatus.finished,
        goalsFor: 2,
        goalsAgainst: 1,
      ),
      FootballMatch(
        id: 'm3',
        competition: 'Carabao Cup',
        opponent: 'Tottenham',
        home: true,
        kickoffAt: days(10),
      ),
      FootballMatch(
        id: 'm4',
        competition: 'Premier League',
        opponent: 'Chelsea',
        home: false,
        kickoffAt: days(17),
      ),
      FootballMatch(
        id: 'm5',
        competition: 'Premier League',
        opponent: 'Liverpool',
        home: true,
        kickoffAt: days(-11),
        status: MatchStatus.finished,
        goalsFor: 1,
        goalsAgainst: 1,
      ),
      FootballMatch(
        id: 'm6',
        competition: 'FA Cup',
        opponent: 'Everton',
        home: true,
        kickoffAt: days(-18),
        status: MatchStatus.finished,
        goalsFor: 3,
        goalsAgainst: 0,
      ),
    ]) {
      _matches[match.id] = match;
    }

    // Evenements

    for (final event in [
      // ── Passés ────────────────────────────────────────────────────────────
      ClubEvent(
        id: 'projection-aston-villa',
        title: 'Projection : Man United vs Aston Villa',
        type: EventType.screening,
        audience: Audience.members,
        startsAt: days(-25).copyWith(hour: 15, minute: 0),
        location: 'Tropic Bar, Lomé',
        capacity: 60,
        description:
            'Man United se déplace à Villa Park pour ce choc de Premier League. '
            'Venez supporter les Red Devils entre fans. Entrée libre pour les membres.',
      ),
      ClubEvent(
        id: 'reunion-novembre',
        title: 'Réunion mensuelle de novembre',
        type: EventType.meeting,
        audience: Audience.members,
        startsAt: days(-11).copyWith(hour: 15, minute: 0),
        location: 'Siège du club, Lomé',
        capacity: 30,
        description:
            'Point sur les cotisations, bilan des activités du mois et '
            'préparation de l\'assemblée générale de décembre.',
      ),
      ClubEvent(
        id: 'sortie-plage-dec',
        title: 'Sortie plage du club',
        type: EventType.outing,
        audience: Audience.members,
        startsAt: days(-4).copyWith(hour: 9, minute: 0),
        location: 'Plage de Lomé, départ devant le siège',
        capacity: 40,
        description:
            'Journée détente entre supporters : foot sur le sable, repas partagé '
            'et photos du club. Venez avec votre maillot.',
      ),
      // ── Aujourd'hui ───────────────────────────────────────────────────────
      ClubEvent(
        id: 'projection-bournemouth',
        title: 'Projection : Man United vs Bournemouth',
        type: EventType.screening,
        audience: Audience.public,
        startsAt: days(0).copyWith(hour: 20, minute: 0),
        location: 'Tropic Bar, Lomé',
        capacity: 60,
        matchId: 'm1',
        description:
            'Man United reçoit Bournemouth à Old Trafford ce soir. '
            'Entrée libre pour tous, membres et sympathisants bienvenus.',
      ),
      // ── À venir ───────────────────────────────────────────────────────────
      ClubEvent(
        id: 'projection-m1',
        title: 'Projection : Man United vs Manchester City',
        type: EventType.screening,
        audience: Audience.public,
        startsAt: days(3).copyWith(hour: 16, minute: 0),
        location: 'Tropic Bar, Lomé',
        capacity: 60,
        matchId: 'm1',
        description:
            'Derby de Manchester ! Venez nombreux supporter les Red Devils. '
            'Entrée gratuite pour les membres. Réservez votre place.',
      ),
      ClubEvent(
        id: 'sortie-noel',
        title: 'Sortie de Noël du club',
        type: EventType.outing,
        audience: Audience.members,
        startsAt: days(11).copyWith(hour: 9, minute: 0),
        location: 'Cascade de Kpalimé',
        capacity: 25,
        priceXof: 5000,
        description:
            'Sortie entre supporters pour célébrer Noël ! Transport en bus depuis Lomé. '
            'Pique-nique inclus. Inscription auprès du bureau avant le 18 déc.',
      ),
      ClubEvent(
        id: 'ag-annuelle',
        title: 'Assemblée générale annuelle 2026',
        type: EventType.generalAssembly,
        audience: Audience.members,
        startsAt: days(17).copyWith(hour: 15, minute: 0),
        location: 'Hôtel Onomo, Lomé',
        capacity: 100,
        description:
            'Bilan moral et financier, renouvellement du bureau, projets 2027. '
            'Présence obligatoire pour les membres du bureau. Carte de membre requise.',
      ),
    ]) {
      _events[event.id] = event;
    }

    // Paiements (historique)

    _payments['pay-1'] = Payment(
      id: 'pay-1',
      uid: 'membre-a-jour',
      amountXof: 12000,
      method: PaymentMethod.cash,
      status: PaymentStatus.succeeded,
      createdAt: days(-60),
      completedAt: days(-60),
      coversUntil: days(90),
    );
    _payments['pay-2'] = Payment(
      id: 'pay-2',
      uid: 'membre-en-retard',
      amountXof: 12000,
      method: PaymentMethod.cash,
      status: PaymentStatus.succeeded,
      createdAt: days(-385),
      completedAt: days(-385),
      coversUntil: days(-20),
    );
    _payments['pay-3'] = Payment(
      id: 'pay-3',
      uid: 'tresorier',
      amountXof: 12000,
      method: PaymentMethod.cash,
      status: PaymentStatus.succeeded,
      createdAt: days(-30),
      completedAt: days(-30),
      coversUntil: days(30),
    );
    _payments['pay-4'] = Payment(
      id: 'pay-4',
      uid: 'bureau',
      amountXof: 12000,
      method: PaymentMethod.cash,
      status: PaymentStatus.succeeded,
      createdAt: days(-90),
      completedAt: days(-90),
      coversUntil: days(120),
    );
    _payments['pay-5'] = Payment(
      id: 'pay-5',
      uid: 'superadmin',
      amountXof: 12000,
      method: PaymentMethod.cash,
      status: PaymentStatus.succeeded,
      createdAt: days(-30),
      completedAt: days(-30),
      coversUntil: days(200),
    );

    // Inscriptions aux evenements
    _attendees['projection-m1'] = {
      'membre-a-jour',
      'bureau',
      'tresorier',
      'membre-anniv',
    };
    _attendees['sortie-kpalime'] = {'membre-a-jour', 'bureau'};
    _attendees['ag-annuelle'] = {
      'superadmin',
      'bureau',
      'tresorier',
      'membre-a-jour',
      'membre-en-retard',
      'membre-kara',
    };
  }
}
