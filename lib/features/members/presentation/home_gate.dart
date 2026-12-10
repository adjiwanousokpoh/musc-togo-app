import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../domain/app_user.dart';
import 'dashboard_screen.dart';

/// /accueil : réservé aux membres. Les autres sont renvoyés vers le bon écran.
class HomeGate extends ConsumerWidget {
  const HomeGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    final user = ref.watch(currentUserProvider);
    if (uid.isLoading || user.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final String? redirect;
    if (uid.value == null) {
      redirect = Routes.welcome;
    } else if (user.value == null) {
      redirect = Routes.signUpProfile;
    } else if (user.value!.membershipStatus != MembershipStatus.member) {
      redirect = Routes.myProfile;
    } else {
      redirect = null;
    }
    if (redirect != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(redirect!);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const DashboardScreen();
  }
}
