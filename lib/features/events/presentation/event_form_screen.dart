import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../../core/audience.dart';
import '../../../core/widgets/club_network_image.dart';
import '../domain/club_event.dart';
import '../domain/event_repository.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.event});
  final ClubEvent? event;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _location;
  late final TextEditingController _description;
  late final TextEditingController _capacity;
  late final TextEditingController _price;
  late EventType _type;
  late Audience _audience;
  late DateTime _startsAt;
  Uint8List? _coverPhoto;
  bool _collecte = false;
  bool _featured = true;
  bool _notifyMembers = true;
  bool _saving = false;

  bool get _editing => widget.event != null;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _title = TextEditingController(text: event?.title ?? '');
    _location = TextEditingController(text: event?.location ?? '');
    _description = TextEditingController(text: event?.description ?? '');
    _capacity = TextEditingController(text: event == null || event.capacity == 0 ? '' : '${event.capacity}');
    _price = TextEditingController(text: event == null || event.priceXof == 0 ? '' : '${event.priceXof}');
    _type = event?.type ?? EventType.meeting;
    _audience = event?.audience ?? Audience.members;
    _startsAt = event?.startsAt ?? DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    _capacity.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickCoverPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _coverPhoto = bytes);
    } on PlatformException catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'accéder à la galerie.')),
        );
      }
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startsAt.isBefore(DateTime.now()) ? DateTime.now() : _startsAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      locale: const Locale('fr'),
    );
    if (date == null || !mounted) return;
    setState(() {
      _startsAt = DateTime(date.year, date.month, date.day, _startsAt.hour, _startsAt.minute);
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_startsAt));
    if (time != null && mounted) {
      setState(() {
        _startsAt = DateTime(_startsAt.year, _startsAt.month, _startsAt.day, time.hour, time.minute);
      });
    }
  }

  Future<void> _save({bool asDraft = false}) async {
    if (!_formKey.currentState!.validate()) return;
    if (!_editing && !_startsAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisis une date à venir.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(eventRepositoryProvider);
      if (_editing) {
        // Pour une édition : upload image d'abord si nouvelle photo choisie.
        String? imageUrl = widget.event?.imageUrl;
        if (_coverPhoto != null) {
          imageUrl = await repo.uploadEventImage(widget.event!.id, _coverPhoto!);
        }
        await repo.updateEvent(
          widget.event!.id,
          ClubEventInput(
            title: _title.text.trim(),
            type: _type,
            audience: _audience,
            startsAt: _startsAt,
            location: _location.text.trim(),
            description: _description.text.trim().isEmpty ? null : _description.text.trim(),
            imageUrl: imageUrl,
            capacity: int.tryParse(_capacity.text.trim()) ?? 0,
            priceXof: int.tryParse(_price.text.trim()) ?? 0,
          ),
        );
      } else {
        // Création : créer l'événement puis uploader la photo avec son vrai ID.
        final event = await repo.createEvent(ClubEventInput(
          title: _title.text.trim(),
          type: _type,
          audience: _audience,
          startsAt: _startsAt,
          location: _location.text.trim(),
          description: _description.text.trim().isEmpty ? null : _description.text.trim(),
          capacity: int.tryParse(_capacity.text.trim()) ?? 0,
          priceXof: int.tryParse(_price.text.trim()) ?? 0,
        ));
        if (_coverPhoto != null) {
          final imageUrl = await repo.uploadEventImage(event.id, _coverPhoto!);
          await repo.updateEvent(
            event.id,
            ClubEventInput(
              title: event.title,
              type: event.type,
              audience: event.audience,
              startsAt: event.startsAt,
              location: event.location,
              description: event.description,
              imageUrl: imageUrl,
              capacity: event.capacity,
              priceXof: event.priceXof,
            ),
          );
        }
      }
      if (!mounted) return;
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            asDraft ? 'Brouillon enregistré.' : (_editing ? 'Événement mis à jour.' : 'Événement publié.'),
          ),
          backgroundColor: MuscColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error, stack) {
      debugPrint('[SAVE_EVENT] ${error.runtimeType}: $error\n$stack');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${error.runtimeType}: $error'),
          backgroundColor: MuscColors.redDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('d MMM.', 'fr_FR').format(_startsAt);
    final timeLabel = DateFormat('HH:mm').format(_startsAt);
    const typeLabels = {
      EventType.screening: 'Projection',
      EventType.outing: 'Sortie',
      EventType.meeting: 'Réunion',
      EventType.generalAssembly: 'Autre',
    };

    return Scaffold(
      backgroundColor: Colors.white,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
                      child: const Icon(Icons.close, color: Colors.white, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _editing ? 'Modifier l\'événement' : 'Nouvel événement',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: MuscFonts.text,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cover photo area
                  GestureDetector(
                    onTap: _pickCoverPhoto,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_coverPhoto != null)
                            SizedBox(
                              height: 300,
                              width: double.infinity,
                              child: Image.memory(_coverPhoto!, fit: BoxFit.cover),
                            )
                          else
                            ClubNetworkImage(
                              url: widget.event?.imageUrl,
                              width: double.infinity,
                              height: 300,
                              placeholder: Container(
                                width: double.infinity,
                                height: 300,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF1F4),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(color: const Color(0xFFCFCFCF), width: 2),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                                      child: const Icon(Icons.image_outlined, color: Color(0xFF111111), size: 28),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Ajouter une photo de couverture',
                                      style: TextStyle(fontSize: 14, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // Overlay "Modifier" si une image est déjà présente
                          if (_coverPhoto != null || widget.event?.imageUrl != null)
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.edit, color: Colors.white, size: 14),
                                    SizedBox(width: 4),
                                    Text('Modifier', style: TextStyle(color: Colors.white, fontSize: 12, fontFamily: MuscFonts.text)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Titre
                  _FormLabel('Titre'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _title,
                    maxLength: 200,
                    decoration: _inputDecoration(hint: 'Nom de l\'événement'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Le titre est obligatoire.' : null,
                    style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                  ),
                  const SizedBox(height: 16),

                  // Type
                  _FormLabel('Type'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: typeLabels.entries.map((entry) {
                      final selected = _type == entry.key;
                      return GestureDetector(
                        onTap: () => setState(() => _type = entry.key),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: selected ? Colors.black : const Color(0xFFF1F1F1),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            entry.value,
                            style: TextStyle(
                              fontSize: 16,
                              color: selected ? Colors.white : const Color(0xFF111111),
                              fontFamily: MuscFonts.text,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Date / Heure
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FormLabel('Date'),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: _pickDate,
                              child: _ValueField(label: dateLabel),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FormLabel('Heure'),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: _pickTime,
                              child: _ValueField(label: timeLabel),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Lieu
                  _FormLabel('Lieu'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _location,
                    decoration: _inputDecoration(hint: 'Adresse ou description du lieu'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Le lieu est obligatoire.' : null,
                    style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  _FormLabel('Description'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _description,
                    minLines: 2,
                    maxLines: 5,
                    decoration: _inputDecoration(hint: 'Ce que les membres doivent savoir'),
                    style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
                  ),
                  const SizedBox(height: 16),

                  // Toggles
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F4F4),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        _ToggleRow(
                          title: 'Ajouter une collecte',
                          subtitle: 'Objectif : 100 000 F',
                          value: _collecte,
                          onChanged: (v) => setState(() => _collecte = v),
                        ),
                        _ToggleRow(
                          title: 'Mettre à la une',
                          subtitle: 'En haut de la page Événements',
                          value: _featured,
                          onChanged: (v) => setState(() => _featured = v),
                        ),
                        _ToggleRow(
                          title: 'Prévenir les membres',
                          subtitle: 'Notification à la publication',
                          value: _notifyMembers,
                          onChanged: (v) => setState(() => _notifyMembers = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Publier
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saving ? null : () => _save(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MuscColors.yellow,
                        foregroundColor: Colors.black,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                            )
                          : Text(
                              _editing ? 'Enregistrer les modifications' : 'Publier',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: MuscFonts.text,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: _saving ? null : () => _save(asDraft: true),
                      child: const Text(
                        'Enregistrer en brouillon',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF111111),
                          decoration: TextDecoration.underline,
                          fontFamily: MuscFonts.text,
                        ),
                      ),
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

  static InputDecoration _inputDecoration({required String hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF6B6B6B), fontFamily: MuscFonts.text),
    filled: true,
    fillColor: const Color(0xFFF4F4F4),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    counterText: '',
  );
}

class _FormLabel extends StatelessWidget {
  const _FormLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: Color(0xFF222222),
      fontFamily: MuscFonts.text,
    ),
  );
}

class _ValueField extends StatelessWidget {
  const _ValueField({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: const TextStyle(fontSize: 16, color: Color(0xFF111111), fontFamily: MuscFonts.text),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.title, required this.subtitle, required this.value, required this.onChanged});
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111),
                    fontFamily: MuscFonts.text,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: Colors.black,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFBDBDBD),
          ),
        ],
      ),
    );
  }
}
