import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../members/domain/profile.dart';
import '../domain/club_event.dart';
import 'event_ui.dart';

/// Menu ⋯ du détail d'un événement (maquettes EvenementOptions*) :
/// membre et trésorier = partager, agenda ; bureau = + gérer, annonce ;
/// présidence et super admin = + annuler.
Future<void> showEventOptions(
  BuildContext context,
  WidgetRef ref,
  ClubEvent event,
) {
  final profile = ref.read(profileProvider);
  final upcoming = !event.isCancelled &&
      event.startsAt.isAfter(DateTime.now());

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6D6D6),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ),
                if (profile.index > Profile.member.index) ...[
                  const SizedBox(width: 8),
                  _RoleBadge(profile: profile),
                ],
              ],
            ),
            const SizedBox(height: 8),
            _OptionTile(
              icon: Icons.ios_share_rounded,
              title: "Partager l'événement",
              subtitle: 'WhatsApp, SMS ou copier le texte',
              onTap: () {
                Navigator.pop(sheetContext);
                _showShareChoices(context, event);
              },
            ),
            _OptionTile(
              icon: Icons.event_available_outlined,
              title: 'Ajouter à mon agenda',
              subtitle: 'Ouvre ton agenda avec la date et le lieu',
              onTap: () {
                Navigator.pop(sheetContext);
                _addToCalendar(context, event);
              },
            ),
            if (profile.canManageClub) ...[
              _OptionTile(
                icon: Icons.settings_outlined,
                title: "Gérer l'événement",
                subtitle: 'Inscrits, appel, modifier',
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.push(Routes.eventManage, extra: event);
                },
              ),
              if (!event.isCancelled)
                _OptionTile(
                  icon: Icons.campaign_outlined,
                  title: 'Publier une annonce',
                  subtitle: 'Pré-remplie avec cet événement',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push(Routes.eventAnnouncement, extra: event);
                  },
                ),
            ],
            if (profile.canCancelEvents && upcoming)
              _OptionTile(
                icon: Icons.block_rounded,
                title: "Annuler l'événement",
                subtitle: 'Motif demandé, inscrits prévenus',
                danger: true,
                onTap: () {
                  Navigator.pop(sheetContext);
                  confirmEventCancellation(context, ref, event);
                },
              ),
            const SizedBox(height: 12),
            SizedBox(
              height: 52,
              child: TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFF4F4F4),
                  foregroundColor: const Color(0xFF111111),
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Fermer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Fenêtre d'annulation avec motif obligatoire. Renvoie true si annulé.
Future<bool> confirmEventCancellation(
  BuildContext context,
  WidgetRef ref,
  ClubEvent event,
) async {
  final reason = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => _CancelSheet(event: event),
  );
  if (reason == null || !context.mounted) return false;
  try {
    await ref.read(eventRepositoryProvider).cancelEvent(event.id, reason);
    if (context.mounted) {
      showEventSnack(context, 'Événement annulé. Les inscrits sont prévenus.');
    }
    return true;
  } catch (error) {
    if (context.mounted) {
      showEventSnack(context, eventErrorMessage(error), error: true);
    }
    return false;
  }
}

String _shareText(ClubEvent event) {
  final where = event.location.isEmpty ? '' : ' · ${event.location}';
  return '${event.title}\n${eventDateTime(event.startsAt)}$where\n'
      'Rejoins les supporters du MUSC TOGO !';
}

Future<void> _showShareChoices(BuildContext context, ClubEvent event) {
  final text = _shareText(event);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Partager l'événement",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
            const SizedBox(height: 8),
            _OptionTile(
              icon: Icons.chat_outlined,
              title: 'WhatsApp',
              subtitle: 'Envoyer à un contact ou un groupe',
              onTap: () async {
                Navigator.pop(sheetContext);
                final ok = await launchUrl(
                  Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'),
                  mode: LaunchMode.externalApplication,
                );
                if (!ok && context.mounted) {
                  showEventSnack(context, "WhatsApp n'a pas pu s'ouvrir.", error: true);
                }
              },
            ),
            _OptionTile(
              icon: Icons.sms_outlined,
              title: 'SMS',
              subtitle: 'Ouvrir tes messages',
              onTap: () async {
                Navigator.pop(sheetContext);
                final ok = await launchUrl(
                  Uri.parse('sms:?body=${Uri.encodeComponent(text)}'),
                );
                if (!ok && context.mounted) {
                  showEventSnack(context, "Les messages n'ont pas pu s'ouvrir.", error: true);
                }
              },
            ),
            _OptionTile(
              icon: Icons.copy_rounded,
              title: 'Copier le texte',
              subtitle: 'À coller où tu veux',
              onTap: () async {
                Navigator.pop(sheetContext);
                await Clipboard.setData(ClipboardData(text: text));
                if (context.mounted) showEventSnack(context, 'Texte copié.');
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _addToCalendar(BuildContext context, ClubEvent event) async {
  final format = DateFormat("yyyyMMdd'T'HHmmss'Z'");
  final start = event.startsAt.toUtc();
  final end = start.add(const Duration(hours: 2));
  final uri = Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': event.title,
    'dates': '${format.format(start)}/${format.format(end)}',
    'location': event.location,
    'details': event.description ?? '',
  });
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    showEventSnack(context, "L'agenda n'a pas pu s'ouvrir.", error: true);
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final label = switch (profile) {
      Profile.treasurer => 'Trésorier',
      Profile.board => 'Bureau',
      Profile.president => 'Présidence',
      Profile.superadmin => 'Super admin',
      _ => 'Membre',
    };
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: MuscColors.yellow,
          fontFamily: MuscFonts.text,
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? MuscColors.red : const Color(0xFF111111);
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFEDEDED))),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFF4F4F4),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color,
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF555555),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CancelSheet extends StatefulWidget {
  const _CancelSheet({required this.event});
  final ClubEvent event;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = _controller.text.trim().length >= 3;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Annuler cet événement ?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '« ${widget.event.title} » restera visible, barré, avec ton motif. '
              'Les inscrits reçoivent une notification.',
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Color(0xFF555555),
                fontFamily: MuscFonts.text,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Motif',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF222222),
                fontFamily: MuscFonts.text,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: 300,
              maxLines: 3,
              minLines: 2,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 16, fontFamily: MuscFonts.text),
              decoration: InputDecoration(
                hintText: 'Ex. : pluie annoncée, une nouvelle date sera proposée.',
                filled: true,
                fillColor: const Color(0xFFEDEDED),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: valid
                    ? () => Navigator.pop(context, _controller.text.trim())
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MuscColors.redDark,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE0E0E0),
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: const Text(
                  "Annuler l'événement",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Garder l’événement',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
