import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../domain/app_user.dart';

class PendingRequestsScreen extends ConsumerStatefulWidget {
  const PendingRequestsScreen({super.key});

  @override
  ConsumerState<PendingRequestsScreen> createState() => _PendingRequestsScreenState();
}

class _PendingRequestsScreenState extends ConsumerState<PendingRequestsScreen> {
  final Set<String> _loading = {};

  void _showDetail(BuildContext context, AppUser user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserDetailSheet(
        user: user,
        isLoading: _loading.contains(user.uid),
        onApprove: () { Navigator.pop(context); _approve(user); },
        onRefuse: () { Navigator.pop(context); _refuse(user); },
      ),
    );
  }

  Future<void> _approve(AppUser user) async {
    setState(() => _loading.add(user.uid));
    try {
      final number = await ref.read(membershipRepositoryProvider).approve(user.uid);
      if (!mounted) return;
      _showSnack('${user.firstName} est maintenant membre${number != null ? ' Â· $number' : ''} âœ"', success: true);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _loading.remove(user.uid));
    }
  }

  Future<void> _refuse(AppUser user) async {
    final reason = await _askReason(user);
    if (reason == null || !mounted) return;
    setState(() => _loading.add(user.uid));
    try {
      await ref.read(membershipRepositoryProvider).refuse(user.uid, reason: reason);
      if (!mounted) return;
      _showSnack('Demande de ${user.firstName} refusÃ©e.', success: false);
    } catch (e) {
      if (!mounted) return;
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _loading.remove(user.uid));
    }
  }

  Future<String?> _askReason(AppUser user) async {
    String reason = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Refuser ${user.firstName} ${user.lastName}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Indiquez un motif (obligatoire). Le demandeur le recevra.',
              style: TextStyle(fontSize: 14, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
          const SizedBox(height: 12),
          TextField(
            autofocus: true,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Ex : informations incomplÃ¨tesâ€¦',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            style: const TextStyle(fontSize: 14, fontFamily: MuscFonts.text),
            onChanged: (v) => reason = v.trim(),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          StatefulBuilder(
            builder: (ctx2, setSt) => TextButton(
              onPressed: () {
                if (reason.isEmpty) return;
                Navigator.pop(ctx2, reason);
              },
              child: const Text('Refuser', style: TextStyle(color: Color(0xFFC4161C))),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: MuscFonts.text)),
      backgroundColor: success ? MuscColors.green : MuscColors.redDark,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, color: MuscColors.black),
            alignment: Alignment.center,
            child: const Icon(Icons.arrow_back_rounded, size: 18, color: Colors.white),
          ),
          onPressed: () => context.pop(),
        ),
        title: const Text('Demandes d\'adhÃ©sion',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
        centerTitle: false,
      ),
      body: StreamBuilder<List<AppUser>>(
        stream: ref.watch(membershipRepositoryProvider).watchPendingRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text('Erreur : ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF888888), fontFamily: MuscFonts.text)),
              ),
            );
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return _EmptyState();
          }

          return RefreshIndicator(
            color: MuscColors.red,
            onRefresh: () async {
              ref.invalidate(membershipRepositoryProvider);
              await Future<void>.delayed(const Duration(milliseconds: 600));
            },
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: requests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _RequestCard(
                user: requests[i],
                isLoading: _loading.contains(requests[i].uid),
                onApprove: () => _approve(requests[i]),
                onRefuse: () => _refuse(requests[i]),
                onTap: () => _showDetail(context, requests[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

// â"€â"€â"€ Carte d'une demande

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.user,
    required this.isLoading,
    required this.onApprove,
    required this.onRefuse,
    required this.onTap,
  });

  final AppUser user;
  final bool isLoading;
  final VoidCallback onApprove;
  final VoidCallback onRefuse;
  final VoidCallback onTap;

  String get _initials =>
      '${user.firstName.isNotEmpty ? user.firstName[0] : ''}${user.lastName.isNotEmpty ? user.lastName[0] : ''}'.toUpperCase();

  String get _since {
    final req = user.membershipRequest;
    if (req == null) return '';
    final diff = DateTime.now().difference(req.requestedAt);
    if (diff.inDays == 0) return 'Aujourd\'hui';
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    return DateFormat('d MMM yyyy', 'fr_FR').format(req.requestedAt);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // En-tÃªte : avatar + nom + date
        Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: MuscColors.black,
              image: user.photoUrl != null
                  ? DecorationImage(image: NetworkImage(user.photoUrl!), fit: BoxFit.cover)
                  : null,
            ),
            alignment: Alignment.center,
            child: user.photoUrl == null
                ? Text(_initials, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '${user.firstName} ${user.lastName}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
            ),
            const SizedBox(height: 2),
            Text(_since, style: const TextStyle(fontSize: 13, color: Color(0xFF888888), fontFamily: MuscFonts.text)),
          ])),
          // Badge "dÃ©jÃ  membre" si claims
          if (user.membershipRequest?.claimsExistingMember == true)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFFFF3CD), borderRadius: BorderRadius.circular(8)),
              child: const Text('Ex-membre', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF856404), fontFamily: MuscFonts.text)),
            ),
        ]),
        const SizedBox(height: 12),
        // Infos
        _InfoRow(icon: Icons.email_outlined, label: user.email),
        if (user.city.isNotEmpty) ...[
          const SizedBox(height: 4),
          _InfoRow(icon: Icons.location_on_outlined, label: '${user.city}, ${user.country}'),
        ],
        if (user.phone != null) ...[
          const SizedBox(height: 4),
          _InfoRow(icon: Icons.phone_outlined, label: user.phone!),
        ],
        const SizedBox(height: 16),
        // Boutons
        if (isLoading)
          const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)))
        else
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: onRefuse,
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFDDDDDD), width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: const Text('Refuser', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: onApprove,
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: MuscColors.black,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const Text('Valider', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: MuscFonts.text)),
                ),
              ),
            ),
          ]),
      ]),
    ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 16, color: const Color(0xFF888888)),
      const SizedBox(width: 6),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text), overflow: TextOverflow.ellipsis)),
    ]);
  }
}

// â"€â"€â"€ Ã‰tat vide

// â"€â"€â"€ Fiche dÃ©tail d'un demandeur (bottom sheet)

class _UserDetailSheet extends StatelessWidget {
  const _UserDetailSheet({
    required this.user,
    required this.isLoading,
    required this.onApprove,
    required this.onRefuse,
  });
  final AppUser user;
  final bool isLoading;
  final VoidCallback onApprove;
  final VoidCallback onRefuse;

  String get _initials =>
      '${user.firstName.isNotEmpty ? user.firstName[0] : ''}${user.lastName.isNotEmpty ? user.lastName[0] : ''}'.toUpperCase();

  Future<void> _openWhatsApp(String number) async {
    final clean = number.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('https://wa.me/$clean');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(controller: controller, padding: const EdgeInsets.fromLTRB(24, 0, 24, 32), children: [
              // Avatar + nom
              Center(child: Column(children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, color: MuscColors.black,
                    image: user.photoUrl != null ? DecorationImage(image: NetworkImage(user.photoUrl!), fit: BoxFit.cover) : null,
                  ),
                  alignment: Alignment.center,
                  child: user.photoUrl == null
                      ? Text(_initials, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text))
                      : null,
                ),
                const SizedBox(height: 12),
                Text('${user.firstName} ${user.lastName}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
                if (user.membershipRequest?.claimsExistingMember == true) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFFFF3CD), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Ancien membre', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF856404), fontFamily: MuscFonts.text)),
                  ),
                ],
              ])),
              const SizedBox(height: 24),
              // Date de demande d'adhÃ©sion
              if (user.membershipRequest != null)
                _DetailTile(
                  icon: Icons.how_to_reg_outlined,
                  label: 'Demande envoyÃ©e le',
                  value: DateFormat('d MMM yyyy Â· HH:mm', 'fr_FR').format(user.membershipRequest!.requestedAt.toLocal()),
                ),
              // Infos dÃ©taillÃ©es
              _DetailTile(icon: Icons.email_outlined, label: 'Email', value: user.email),
              if (user.city.isNotEmpty) _DetailTile(icon: Icons.location_on_outlined, label: 'Ville', value: '${user.city}, ${user.country}'),
              if (user.phone != null) _DetailTile(icon: Icons.phone_outlined, label: 'TÃ©lÃ©phone', value: user.phone!),
              if (user.profession != null && user.professionVisible) _DetailTile(icon: Icons.work_outline_rounded, label: 'Profession', value: user.profession!),
              if (user.sex != null && user.sexVisible) _DetailTile(icon: Icons.person_outline_rounded, label: 'Sexe', value: user.sex == Sex.male ? 'Homme' : 'Femme'),
              if (user.bio != null) ...[
                const SizedBox(height: 16),
                const Text('Bio', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF888888), fontFamily: MuscFonts.text)),
                const SizedBox(height: 6),
                Text(user.bio!, style: const TextStyle(fontSize: 15, color: Color(0xFF111111), height: 1.5, fontFamily: MuscFonts.text)),
              ],
              // WhatsApp
              if (user.whatsappNumber != null) ...[
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () => _openWhatsApp(user.whatsappNumber!),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(color: const Color(0xFF25D366), borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.chat_rounded, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      const Text('Contacter sur WhatsApp', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: MuscFonts.text)),
                    ]),
                  ),
                ),
              ],
              // Boutons Valider / Refuser
              const SizedBox(height: 24),
              if (isLoading)
                const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)))
              else
                Row(children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: onRefuse,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFDDDDDD), width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: const Text('Refuser', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: onApprove,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(color: MuscColors.black, borderRadius: BorderRadius.circular(16)),
                        alignment: Alignment.center,
                        child: const Text('Valider', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white, fontFamily: MuscFonts.text)),
                      ),
                    ),
                  ),
                ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF4F4F4)),
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: const Color(0xFF555555)),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF888888), fontFamily: MuscFonts.text)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
        ]),
      ]),
    );
  }
}

// â"€â"€â"€ Ã‰tat vide

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF0F0F0)),
            alignment: Alignment.center,
            child: const Icon(Icons.how_to_reg_outlined, size: 36, color: Color(0xFFAAAAAA)),
          ),
          const SizedBox(height: 20),
          const Text('Aucune demande en attente',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text)),
          const SizedBox(height: 8),
          const Text('Toutes les demandes ont Ã©tÃ© traitÃ©es.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF888888), fontFamily: MuscFonts.text)),
        ]),
      ),
    );
  }
}
