import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show ValueKey;

import '../features/auth/application/auth_flow.dart';
import '../features/auth/presentation/code_screen.dart';
import '../features/auth/presentation/identifier_screen.dart';
import '../features/auth/presentation/profile_form_screen.dart';
import '../features/auth/presentation/request_sent_screen.dart';
import '../features/auth/presentation/rules_screen.dart';
import '../features/events/presentation/events_screen.dart';
import '../features/events/domain/club_event.dart';
import '../features/events/presentation/event_by_id_screen.dart';
import '../features/events/presentation/event_detail_screen.dart';
import '../features/events/presentation/event_form_screen.dart';
import '../features/events/presentation/event_manage_screen.dart';
import '../features/events/presentation/my_events_screen.dart';
import '../features/matches/domain/football_match.dart';
import '../features/matches/presentation/match_detail_screen.dart';
import '../features/matches/presentation/matches_screen.dart';
import '../features/members/domain/app_user.dart';
import '../features/members/presentation/birthdays_screen.dart';
import '../features/members/presentation/community_screen.dart';
import '../features/members/presentation/edit_profile_screen.dart';
import '../features/members/presentation/help_screen.dart';
import '../features/members/presentation/home_gate.dart';
import '../features/members/presentation/main_shell.dart';
import '../features/members/presentation/member_card_screen.dart';
import '../features/members/presentation/member_detail_screen.dart';
import '../features/members/presentation/notifications_screen.dart';
import '../features/members/presentation/privacy_screen.dart';
import '../features/members/presentation/profile_only_screen.dart';
import '../features/members/presentation/profile_screen.dart';
import '../features/notifications/presentation/notification_center_screen.dart';
import '../features/posts/domain/post.dart';
import '../features/posts/presentation/announcement_detail_screen.dart';
import '../features/posts/presentation/announcement_form_screen.dart';
import '../features/posts/presentation/news_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  GoRoute page(String path, GoRouterWidgetBuilder builder) => GoRoute(path: path, builder: builder);

  final router = GoRouter(
    initialLocation: Routes.splash,
    routes: [
      page(Routes.splash, (_, _) => const SplashScreen()),
      page(Routes.onboarding, (_, _) => const OnboardingScreen()),
      page(Routes.welcome, (_, _) => const WelcomeScreen()),
      page(Routes.signUp, (_, _) => const IdentifierScreen(mode: AuthMode.signUp)),
      page(Routes.signUpCode, (_, _) => const CodeScreen()),
      page(Routes.signUpProfile, (_, _) => const ProfileFormScreen()),
      page(Routes.signUpRules, (_, _) => const RulesScreen()),
      page(Routes.signUpSent, (_, _) => const RequestSentScreen()),
      page(Routes.signIn, (_, _) => const IdentifierScreen(mode: AuthMode.signIn)),
      page(Routes.signInCode, (_, _) => const CodeScreen()),
      page(Routes.myProfile, (_, _) => const ProfileOnlyScreen()),
      page(Routes.signUpRulesResend, (_, _) => const RulesScreen(resend: true)),
      page(Routes.profile, (_, _) => const ProfileScreen()),
      page(Routes.editProfile, (_, _) => const EditProfileScreen()),
      page(Routes.privacy, (_, _) => const PrivacyScreen()),
      page(Routes.helpContact, (_, _) => const HelpScreen()),
      page(Routes.notificationSettings, (_, _) => const NotificationsScreen()),
      page(Routes.notifications, (_, _) => const NotificationCenterScreen()),
      GoRoute(
        path: Routes.announcementNew,
        builder: (_, state) => AnnouncementFormScreen(event: state.extra as ClubEvent?),
      ),
      GoRoute(
        path: Routes.announcementEdit,
        builder: (_, state) => AnnouncementFormScreen(post: state.extra! as Post),
      ),
      GoRoute(
        path: '/annonces/:postId',
        builder: (_, state) => AnnouncementDetailScreen(
          postId: state.pathParameters['postId']!,
          initial: state.extra is Post ? state.extra! as Post : null,
        ),
      ),
      page(Routes.memberCard, (_, _) => const MemberCardScreen()),
      page(Routes.birthdays, (_, _) => const BirthdaysScreen()),
      GoRoute(
        path: Routes.memberDetail,
        builder: (_, state) => MemberDetailScreen(member: state.extra! as AppUser),
      ),
      GoRoute(
        path: Routes.matchDetail,
        builder: (_, state) => MatchDetailScreen(match: state.extra! as FootballMatch),
      ),
      GoRoute(
        path: Routes.eventDetail,
        builder: (_, state) => EventDetailScreen(event: state.extra! as ClubEvent),
      ),
      GoRoute(
        path: Routes.eventForm,
        builder: (_, state) => EventFormScreen(event: state.extra as ClubEvent?),
      ),
      GoRoute(
        path: Routes.eventManage,
        builder: (_, state) => EventManageScreen(event: state.extra! as ClubEvent),
      ),
      GoRoute(
        path: Routes.eventAnnouncement,
        builder: (_, state) => AnnouncementFormScreen(event: state.extra! as ClubEvent),
      ),
      GoRoute(
        path: Routes.myEvents,
        builder: (_, __) => const MyEventsScreen(),
      ),
      GoRoute(
        path: '/evenements/:eventId',
        builder: (_, state) => EventByIdScreen(eventId: state.pathParameters['eventId']!),
      ),
      ShellRoute(
        builder: (_, state, child) => MainShell(child: child),
        routes: [
          page(Routes.home, (_, _) => const HomeGate()),
          page(Routes.news, (_, _) => const NewsScreen()),
          page(Routes.matches, (_, _) => const MatchesScreen()),
          page(Routes.events, (_, _) => const EventsScreen()),
          page(Routes.community, (_, state) {
            final tab = state.uri.queryParameters['onglet'];
            return CommunityScreen(
              key: ValueKey('communaute-$tab'),
              initialTab: tab == CommunityScreen.adhesionsTab ? 3 : 0,
            );
          }),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
