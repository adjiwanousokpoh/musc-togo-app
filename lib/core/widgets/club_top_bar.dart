import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/backend.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../features/notifications/presentation/notification_center_screen.dart';
import 'club_logo.dart';
import 'club_network_image.dart';

/// Barre du haut des écrans d'onglet (décision du 11 déc.) : à gauche le logo
/// et « MUSC TOGO » ; à droite la cloche des notifications (rond blanc bordé)
/// et l'avatar (carré arrondi noir, initiales) qui ouvre le profil.
/// [actions] s'insère avant la cloche (ex. bouton + du bureau).
class ClubTopBar extends ConsumerWidget {
  const ClubTopBar({super.key, this.actions = const []});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final unread = ref.watch(unreadNotificationsProvider);
    final first = user?.firstName ?? '';
    final last = user?.lastName ?? '';
    final initials =
        '${first.isNotEmpty ? first[0] : ''}${last.isNotEmpty ? last[0] : ''}'
            .toUpperCase();

    return Padding(
      padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 16, 24, 0),
      child: Row(
        children: [
          const ClubLogo(size: 40),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'MUSC TOGO',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111111),
                fontFamily: MuscFonts.text,
              ),
            ),
          ),
          for (final action in actions) ...[action, const SizedBox(width: 12)],
          Semantics(
            button: true,
            label: unread > 0 ? 'Notifications, $unread non lues' : 'Notifications',
            excludeSemantics: true,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(side: BorderSide(color: Color(0xFFE5E5E5))),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.push(Routes.notifications),
                    child: const SizedBox.square(
                      dimension: 52,
                      child: Icon(Icons.notifications_none_rounded, size: 24, color: Color(0xFF111111)),
                    ),
                  ),
                ),
                if (unread > 0)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: IgnorePointer(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: MuscColors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            label: 'Mon profil',
            child: GestureDetector(
              onTap: () => context.push(Routes.profile),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 52,
                  height: 52,
                  color: MuscColors.black,
                  alignment: Alignment.center,
                  child: user?.photoUrl != null
                      ? ClubNetworkImage(
                          url: user!.photoUrl,
                          width: 52,
                          height: 52,
                          placeholder: _Initials(initials),
                        )
                      : _Initials(initials),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: MuscFonts.text,
          ),
        ),
      );
}
