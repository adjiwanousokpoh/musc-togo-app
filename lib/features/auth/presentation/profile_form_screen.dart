import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/location_picker.dart';
import '../../../l10n/app_localizations.dart';
import '../../members/domain/app_user.dart';
import '../../members/domain/user_repository.dart';
import '../application/auth_flow.dart';
import 'auth_widgets.dart';

/// Inscription, étape 3 : photo, nom, sexe, date de naissance, pays, ville.
class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _birth = TextEditingController();
  Uint8List? _photo;
  Sex? _sex;
  String _country = 'Togo';
  String? _city;
  var _sexVisible = false;
  var _birthVisible = true;
  var _submitted = false;

  @override
  void initState() {
    super.initState();
    final d = ref.read(authFlowProvider).draft;
    if (d != null) {
      _first.text = d.firstName;
      _last.text = d.lastName;
      _city = d.city.isNotEmpty ? d.city : null;
      _country = d.country.isNotEmpty ? d.country : 'Togo';
      _photo = d.photo;
      _sex = d.sex;
      _sexVisible = d.sexVisible;
      _birthVisible = d.birthDateVisible;
      final b = d.birthDate;
      if (b != null) {
        _birth.text = '${_two(b.day)}/${_two(b.month)}/${b.year}';
      }
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _birth.dispose();
    super.dispose();
  }

  DateTime? _parseBirth() {
    final parts = _birth.text.split('/');
    if (parts.length != 3 || parts[2].length != 4) return null;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return null;
    final date = DateTime(y, m, d);
    if (date.day != d || date.month != m) return null;
    final now = DateTime.now();
    if (y < now.year - 110 || y > now.year - 10) return null;
    return date;
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _photo = bytes);
    } on PlatformException {
      if (mounted) showMuscSnack(context, AppLocalizations.of(context).profilePhotoError);
    }
  }

  void _continue() {
    setState(() => _submitted = true);
    final birth = _birth.text.isEmpty ? null : _parseBirth();
    if (_first.text.trim().isEmpty ||
        _last.text.trim().isEmpty ||
        _country.isEmpty ||
        (_city == null || _city!.trim().isEmpty) ||
        _sex == null ||
        (_birth.text.isNotEmpty && birth == null)) {
      return;
    }
    ref.read(authFlowProvider.notifier).saveDraft(
          ProfileDraft(
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            city: _city!.trim(),
            country: _country,
            sex: _sex,
            sexVisible: _sexVisible,
            birthDate: birth,
            birthDateVisible: _birthVisible,
            photo: _photo,
          ),
        );
    context.push(Routes.signUpRules);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(TextEditingController c) => _submitted && c.text.trim().isEmpty ? l10n.fieldRequired : null;
    final birthError = _submitted && _birth.text.isNotEmpty && _parseBirth() == null ? l10n.profileBirthInvalid : null;

    return AuthScaffold(
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.welcome),
      step: 3,
      footer: [YellowButton(label: l10n.commonContinue, onPressed: _continue)],
      children: [
        TwoLineTitle(l10n.profileTitleLine1, l10n.profileTitleLine2),
        Lead(l10n.profileLead),
        const SizedBox(height: 24),
        Center(child: _PhotoPicker(photo: _photo, onTap: _pickPhoto, label: l10n.profileAddPhoto)),
        const SizedBox(height: 24),
        FieldLabel(l10n.profileFirstName),
        const SizedBox(height: 8),
        WhiteField(
          controller: _first,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
          textInputAction: TextInputAction.next,
          errorText: required(_first),
        ),
        const SizedBox(height: 16),
        FieldLabel(l10n.profileLastName),
        const SizedBox(height: 8),
        WhiteField(
          controller: _last,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.familyName],
          textInputAction: TextInputAction.next,
          errorText: required(_last),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: FieldLabel(l10n.profileSex)),
            SmallSwitch(
              value: _sexVisible,
              label: l10n.profileVisible,
              onChanged: (v) => setState(() => _sexVisible = v),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedChoice<Sex>(
          label: l10n.profileSex,
          options: [(Sex.male, l10n.profileSexMale), (Sex.female, l10n.profileSexFemale)],
          selected: _sex,
          onChanged: (v) => setState(() => _sex = v),
        ),
        if (_submitted && _sex == null) InlineError(l10n.fieldRequired),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: FieldLabel(l10n.profileBirthDate)),
            SmallSwitch(
              value: _birthVisible,
              label: l10n.profileBirthVisible,
              onChanged: (v) => setState(() => _birthVisible = v),
            ),
          ],
        ),
        const SizedBox(height: 8),
        WhiteField(
          controller: _birth,
          hint: l10n.profileBirthHint,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, _DateFormatter()],
          textInputAction: TextInputAction.next,
          errorText: birthError,
        ),
        const SizedBox(height: 16),
        LocationPicker(
          countryLabel: l10n.profileCountry,
          cityLabel: l10n.profileCity,
          currentCountry: _country,
          currentCity: _city,
          onCountryChanged: (country) {
            setState(() {
              _country = country;
              _city = null;
            });
          },
          onCityChanged: (city) {
            setState(() => _city = city);
          },
          countryError: _submitted && _country.isEmpty ? l10n.fieldRequired : null,
          cityError: _submitted && (_city == null || _city!.trim().isEmpty) ? l10n.fieldRequired : null,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _DateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.length > 8 ? newValue.text.substring(0, 8) : newValue.text;
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) b.write('/');
      b.write(digits[i]);
    }
    final text = b.toString();
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({required this.photo, required this.onTap, required this.label});

  final Uint8List? photo;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x33FFFFFF),
                border: Border.all(color: MuscColors.yellow, width: 3),
                image: photo == null ? null : DecorationImage(image: MemoryImage(photo!), fit: BoxFit.cover),
              ),
              child: photo == null
                  ? const Icon(Icons.add_a_photo_rounded, color: MuscColors.white, size: 32)
                  : null,
            ),
            const SizedBox(height: 8),
            ExcludeSemantics(
              child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xE6FFFFFF))),
            ),
          ],
        ),
      ),
    );
  }
}
