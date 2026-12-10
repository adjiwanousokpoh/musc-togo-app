import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../../core/audience.dart';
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

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startsAt.isBefore(DateTime.now()) ? DateTime.now() : _startsAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      locale: const Locale('fr'),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_startsAt));
    if (time != null && mounted) {
      setState(() => _startsAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_editing && !_startsAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choisis une date à venir.')));
      return;
    }
    setState(() => _saving = true);
    final input = ClubEventInput(
      title: _title.text.trim(),
      type: _type,
      audience: _audience,
      startsAt: _startsAt,
      location: _location.text.trim(),
      description: _description.text.trim().isEmpty ? null : _description.text.trim(),
      capacity: int.tryParse(_capacity.text.trim()) ?? 0,
      priceXof: int.tryParse(_price.text.trim()) ?? 0,
    );
    try {
      if (_editing) {
        await ref.read(eventRepositoryProvider).updateEvent(widget.event!.id, input);
      } else {
        await ref.read(eventRepositoryProvider).createEvent(input);
      }
      if (!mounted) return;
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_editing ? 'Événement mis à jour.' : 'Événement créé.'),
          backgroundColor: MuscColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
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
    final dateLabel = DateFormat('EEEE d MMMM yyyy · HH:mm', 'fr_FR').format(_startsAt);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_editing ? 'Modifier l’événement' : 'Nouvel événement'),
        backgroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 200,
              decoration: const InputDecoration(labelText: 'Titre', border: OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty ? 'Le titre est obligatoire.' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<EventType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type d’événement', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: EventType.screening, child: Text('Projection')),
                DropdownMenuItem(value: EventType.outing, child: Text('Sortie')),
                DropdownMenuItem(value: EventType.meeting, child: Text('Réunion')),
                DropdownMenuItem(value: EventType.generalAssembly, child: Text('Assemblée générale')),
                DropdownMenuItem(value: EventType.social, child: Text('Action sociale')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Audience>(
              initialValue: _audience,
              decoration: const InputDecoration(labelText: 'Visible par', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: Audience.members, child: Text('Membres')),
                DropdownMenuItem(value: Audience.public, child: Text('Public')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _audience = value);
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDateTime,
              icon: const Icon(Icons.calendar_month_rounded),
              label: Text(dateLabel[0].toUpperCase() + dateLabel.substring(1)),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Lieu', border: OutlineInputBorder()),
              validator: (value) => value == null || value.trim().isEmpty ? 'Le lieu est obligatoire.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description (facultative)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _capacity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Places (0 = illimité)', border: OutlineInputBorder()),
                    validator: _nonNegativeInteger,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prix FCFA (0 = gratuit)',
                      border: OutlineInputBorder(),
                    ),
                    validator: _nonNegativeInteger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: MuscColors.yellow,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(54),
              ),
              child: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_editing ? 'Enregistrer les modifications' : 'Créer l’événement'),
            ),
          ],
        ),
      ),
    );
  }

  String? _nonNegativeInteger(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = int.tryParse(value.trim());
    return number == null || number < 0 ? 'Indique un nombre positif ou zéro.' : null;
  }
}
