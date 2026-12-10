import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musctogo/app/app.dart';
import 'package:musctogo/app/config.dart';
import 'package:musctogo/app/routes.dart';
import 'package:musctogo/core/storage/preferences.dart';
import 'package:musctogo/features/auth/domain/auth_state.dart';
import 'package:musctogo/features/onboarding/presentation/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  bool signedIn = false,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(AppConfig.dev),
        sharedPreferencesProvider.overrideWithValue(instance),
        isSignedInProvider.overrideWithValue(signedIn),
      ],
      child: const MuscTogoApp(),
    ),
  );
}

Future<void> waitForSplash(WidgetTester tester) async {
  await tester.pump(SplashScreen.displayDuration);
  await tester.pumpAndSettle();
}

void main() {
  group('routeAfterSplash (parcours §1.4)', () {
    test('connecté → accueil, même au premier lancement', () {
      expect(routeAfterSplash(isSignedIn: true, hasSeenOnboarding: false), Routes.home);
      expect(routeAfterSplash(isSignedIn: true, hasSeenOnboarding: true), Routes.home);
    });

    test('premier lancement non connecté → slides', () {
      expect(routeAfterSplash(isSignedIn: false, hasSeenOnboarding: false), Routes.onboarding);
    });

    test('lancements suivants non connecté → bienvenue, sans slides', () {
      expect(routeAfterSplash(isSignedIn: false, hasSeenOnboarding: true), Routes.welcome);
    });
  });

  testWidgets('premier lancement : splash, 4 slides, puis bienvenue', (tester) async {
    await pumpApp(tester);
    expect(find.bySemanticsLabel('Logo MUSC TOGO'), findsOneWidget);

    await waitForSplash(tester);
    expect(find.text('Bienvenue dans'), findsOneWidget);
    expect(find.textContaining('MUSC TOGO', findRichText: true), findsWidgets);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('plus rien !', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.text('Créer mon compte'), findsOneWidget);
    expect(find.text("J'ai déjà un compte"), findsOneWidget);
  });

  testWidgets('« Passer » mène à la dernière slide, puis à l\'écran de bienvenue, sans remontrer les slides',
      (tester) async {
    await pumpApp(tester);
    await waitForSplash(tester);

    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.text('Commencer'), findsOneWidget);

    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.text('Créer mon compte'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_seen'), isTrue);
  });

  testWidgets('lancement suivant : splash puis bienvenue, sans slides', (tester) async {
    await pumpApp(tester, prefs: {'onboarding_seen': true});
    await waitForSplash(tester);

    expect(find.text('Passer'), findsNothing);
    expect(find.text('Créer mon compte'), findsOneWidget);
  });

  testWidgets('marquée connectée sans session : l\'accueil renvoie à la bienvenue', (tester) async {
    await pumpApp(tester, signedIn: true);
    await waitForSplash(tester);

    expect(find.text('Créer mon compte'), findsOneWidget);
  });
}
