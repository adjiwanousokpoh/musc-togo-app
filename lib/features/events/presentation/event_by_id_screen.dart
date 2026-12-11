import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import 'event_detail_screen.dart';
import 'event_ui.dart';

/// Détail d'un événement ouvert par son identifiant (lien d'une notification
/// ou d'une annonce) : charge l'événement puis affiche le détail habituel.
class EventByIdScreen extends ConsumerWidget {
  const EventByIdScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(eventLiveProvider(eventId));
    final event = async.value;
    if (event != null) return EventDetailScreen(event: event);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RoundIconButton(
                icon: Icons.chevron_left_rounded,
                label: 'Retour',
                onTap: () => context.canPop() ? context.pop() : context.go(Routes.events),
              ),
              const Spacer(),
              Center(
                child: async.isLoading
                    ? const CircularProgressIndicator(color: MuscColors.red)
                    : const Text(
                        "Cet événement n'existe plus.",
                        style: TextStyle(fontSize: 16, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                      ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
