import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/club_network_image.dart';
import '../../events/domain/club_event.dart';
import '../../events/presentation/event_ui.dart';
import '../domain/post.dart';
import '../domain/post_repository.dart';

const _ink = Color(0xFF111111);
const _muted = Color(0xFF555555);

final _formEventsProvider = StreamProvider.autoDispose<List<ClubEvent>>(
  (ref) => ref.watch(eventRepositoryProvider).watchUpcoming(ref.watch(profileProvider)),
);

/// Créer ou modifier une annonce (maquettes AnnonceNouvelle,
/// AnnonceDepuisEvenement, AnnonceModifier). Réservé au bureau.
class AnnouncementFormScreen extends ConsumerStatefulWidget {
  const AnnouncementFormScreen({super.key, this.post, this.event});

  /// Annonce à modifier ; null pour une nouvelle annonce.
  final Post? post;

  /// Événement de départ (« Annoncer l'événement ») : titre et message pré-remplis.
  final ClubEvent? event;

  @override
  ConsumerState<AnnouncementFormScreen> createState() => _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState extends ConsumerState<AnnouncementFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late bool _linked;
  ClubEvent? _event;
  String? _eventId;
  String? _imageUrl;
  Uint8List? _photo;
  late bool _pinned;
  bool _notify = true;
  bool _sending = false;

  bool get _editing => widget.post != null;

  @override
  void initState() {
    super.initState();
    final post = widget.post;
    final event = widget.event;
    if (post != null) {
      _title = TextEditingController(text: post.title);
      _body = TextEditingController(text: post.body);
      _linked = post.eventId != null;
      _eventId = post.eventId;
      _imageUrl = post.imageUrl;
      _pinned = post.pinned;
    } else if (event != null) {
      final where = event.location.isEmpty ? '' : ' au ${event.location}';
      final description = (event.description?.isNotEmpty ?? false) ? '\n${event.description}' : '';
      _title = TextEditingController(text: event.title);
      _body = TextEditingController(
        text: "${eventDateTime(event.startsAt)}$where.$description\nDis-nous si tu viens avec « Je viens ».",
      );
      _linked = true;
      _event = event;
      _eventId = event.id;
      _imageUrl = event.imageUrl;
      _pinned = true;
    } else {
      _title = TextEditingController();
      _body = TextEditingController();
      _linked = false;
      _pinned = false;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _valid {
    final title = _title.text.trim();
    if (title.isEmpty || title.length > 200) return false;
    if (_body.text.trim().isEmpty) return false;
    if (_linked && _eventId == null) return false;
    return true;
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) showEventSnack(context, "Impossible d'ouvrir tes photos.", error: true);
    }
  }

  Future<void> _chooseEvent(List<ClubEvent> events) async {
    final chosen = await showModalBottomSheet<ClubEvent>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheet).size.height * .7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Text(
                  'Choisir un événement',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                ),
              ),
              if (events.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Text(
                    "Aucun événement à venir. Crée d'abord l'événement.",
                    style: TextStyle(fontSize: 16, color: _muted, fontFamily: MuscFonts.text),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final e in events)
                        ListTile(
                          minTileHeight: 64,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          leading: _DateBlock(date: e.startsAt, size: 48),
                          title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(eventDateTime(e.startsAt)),
                          trailing: e.id == _eventId ? const Icon(Icons.check_rounded, color: MuscColors.green) : null,
                          onTap: () => Navigator.pop(sheet, e),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _event = chosen;
      _eventId = chosen.id;
      if (_title.text.trim().isEmpty) _title.text = chosen.title;
      if (_photo == null && _imageUrl == null) _imageUrl = chosen.imageUrl;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    final repository = ref.read(postRepositoryProvider);
    try {
      var imageUrl = _imageUrl;
      if (_photo != null) {
        try {
          imageUrl = await repository.uploadPostImage(_photo!);
        } catch (_) {
          if (!mounted) return;
          showEventSnack(context, "La photo n'a pas pu être envoyée. Réessaie ou retire-la.", error: true);
          return;
        }
      }
      final input = PostInput(
        title: _title.text.trim(),
        body: _body.text.trim(),
        pinned: _pinned,
        notifier: !_editing && _notify,
        eventId: _linked ? _eventId : null,
        imageUrl: imageUrl,
      );
      if (_editing) {
        await repository.updatePost(widget.post!.id, input);
      } else {
        await repository.createPost(input);
      }
      if (!mounted) return;
      showEventSnack(
        context,
        _editing
            ? 'Annonce modifiée.'
            : _notify
                ? 'Annonce publiée. Les membres sont prévenus.'
                : 'Annonce publiée.',
      );
      context.pop();
    } catch (error) {
      if (mounted) showEventSnack(context, eventErrorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(_formEventsProvider).value ?? const <ClubEvent>[];
    if (_event == null && _eventId != null) {
      for (final e in events) {
        if (e.id == _eventId) _event = e;
      }
    }
    final headline = _editing
        ? "Modifier l'annonce"
        : widget.event != null
            ? "Annoncer l'événement"
            : 'Nouvelle annonce';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Retour',
                    excludeSemantics: true,
                    child: Material(
                      color: Colors.black,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.pop(),
                        child: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.chevron_left_rounded, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        headline,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  _TypeSwitch(linked: _linked, onChanged: (v) => setState(() => _linked = v)),
                  if (_linked) ...[
                    const SizedBox(height: 20),
                    _EventChoice(
                      event: _event,
                      fromEvent: widget.event != null && _eventId == widget.event!.id,
                      onTap: widget.event != null && !_editing ? null : () => _chooseEvent(events),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _Field(label: 'Titre', controller: _title, maxLength: 200, onChanged: () => setState(() {})),
                  const SizedBox(height: 20),
                  _Field(label: 'Message', controller: _body, maxLines: 6, onChanged: () => setState(() {})),
                  const SizedBox(height: 20),
                  _PhotoField(
                    photo: _photo,
                    imageUrl: _imageUrl,
                    onPick: _pickPhoto,
                    onRemove: () => setState(() {
                      _photo = null;
                      _imageUrl = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                  _SwitchRow(label: 'Épingler en haut', value: _pinned, onChanged: (v) => setState(() => _pinned = v)),
                  if (!_editing)
                    _SwitchRow(
                      label: 'Envoyer une notification',
                      value: _notify,
                      onChanged: (v) => setState(() => _notify = v),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    _editing
                        ? 'Les membres voient « modifiée » sous la date. Aucune nouvelle notification n’est envoyée.'
                        : _linked
                            ? "L'annonce garde un lien vers l'événement : les membres peuvent appuyer sur « Je viens »."
                            : 'Simple message du bureau, visible par tous les membres.',
                    style: const TextStyle(fontSize: 13, height: 1.5, color: _muted, fontFamily: MuscFonts.text),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _valid && !_sending ? _submit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MuscColors.yellow,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: const Color(0xFFE0E0E0),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: _sending
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : Text(
                          _editing ? 'Enregistrer les modifications' : "Publier l'annonce",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text),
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

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.date, this.size = 56});
  final DateTime date;
  final double size;

  @override
  Widget build(BuildContext context) {
    final local = date.toLocal();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: MuscColors.red, borderRadius: BorderRadius.circular(size * .28)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(DateFormat('MMM', 'fr_FR').format(local), style: const TextStyle(fontSize: 12, color: Colors.white, fontFamily: MuscFonts.text)),
          Text('${local.day}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white, fontFamily: MuscFonts.text)),
        ],
      ),
    );
  }
}

class _EventChoice extends StatelessWidget {
  const _EventChoice({required this.event, required this.fromEvent, required this.onTap});
  final ClubEvent? event;
  final bool fromEvent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final e = event;
    return Material(
      color: const Color(0xFFF4F4F4),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (e != null)
                _DateBlock(date: e.startsAt)
              else
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.event_outlined, color: _ink),
                ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e?.title ?? 'Choisir un événement',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      e == null
                          ? 'Parmi les événements à venir'
                          : fromEvent
                              ? "Rempli à partir de l'événement"
                              : eventDateTime(e.startsAt),
                      style: const TextStyle(fontSize: 13, color: _muted, fontFamily: MuscFonts.text),
                    ),
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right_rounded, color: _ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoField extends StatelessWidget {
  const _PhotoField({required this.photo, required this.imageUrl, required this.onPick, required this.onRemove});
  final Uint8List? photo;
  final String? imageUrl;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photo != null || imageUrl != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Photo (facultatif)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF222222), fontFamily: MuscFonts.text)),
        const SizedBox(height: 8),
        if (!hasPhoto)
          Material(
            color: const Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onPick,
              child: const SizedBox(
                height: 96,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, color: _ink),
                      SizedBox(width: 8),
                      Text('Ajouter une photo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink, fontFamily: MuscFonts.text)),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                if (photo != null)
                  Image.memory(photo!, width: double.infinity, height: 180, fit: BoxFit.cover)
                else
                  ClubNetworkImage(url: imageUrl, width: double.infinity, height: 180),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Row(
                    children: [
                      _PhotoAction(icon: Icons.edit_outlined, label: 'Changer la photo', onTap: onPick),
                      const SizedBox(width: 8),
                      _PhotoAction(icon: Icons.close_rounded, label: 'Retirer la photo', onTap: onRemove),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PhotoAction extends StatelessWidget {
  const _PhotoAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: Colors.black.withValues(alpha: .7),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(dimension: 44, child: Icon(icon, color: Colors.white, size: 20)),
          ),
        ),
      );
}

class _TypeSwitch extends StatelessWidget {
  const _TypeSwitch({required this.linked, required this.onChanged});
  final bool linked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(String label, bool selected, bool value) => Expanded(
          child: Semantics(
            selected: selected,
            button: true,
            child: GestureDetector(
              onTap: () => onChanged(value),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: selected ? Colors.black : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected ? MuscColors.yellow : _ink,
                    fontFamily: MuscFonts.text,
                  ),
                ),
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(28)),
      child: Row(
        children: [
          option('Message', !linked, false),
          const SizedBox(width: 8),
          option('Liée à un événement', linked, true),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.controller, required this.onChanged, this.maxLines = 1, this.maxLength});
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final int maxLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF222222), fontFamily: MuscFonts.text)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: maxLines,
            maxLength: maxLength,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => onChanged(),
            style: const TextStyle(fontSize: 16, fontFamily: MuscFonts.text),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFEDEDED),
              counterText: '',
              contentPadding: const EdgeInsets.all(16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
        ],
      );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 16, color: _ink, fontFamily: MuscFonts.text))),
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: Colors.white,
                activeTrackColor: MuscColors.green,
              ),
            ],
          ),
        ),
      );
}
