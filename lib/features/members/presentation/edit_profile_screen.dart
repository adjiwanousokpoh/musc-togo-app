import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/backend.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/location_picker.dart';
import '../../../core/widgets/profession_picker.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_widgets.dart';
import '../domain/app_user.dart';

const _whiteBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.dark,
);

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _birth = TextEditingController();
  String? _professionValue;
  final _bio = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  Uint8List? _photo;
  Sex? _sex;
  String _country = 'Togo';
  String? _city;
  bool _saving = false;
  bool _submitted = false;
  bool _initialized = false;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _birth.dispose();
    _bio.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _initFromUser(AppUser user) {
    if (_initialized) return;
    _initialized = true;
    _first.text = user.firstName;
    _last.text = user.lastName;
    _sex = user.sex;
    _country = user.country;
    _city = user.city;
    _email.text = user.email;
    _phone.text = user.phone ?? '';
    _professionValue = user.profession;
    _bio.text = user.bio ?? '';
    _whatsapp.text = user.whatsappNumber ?? '';
    final b = user.birthDate;
    if (b != null) {
      _birth.text = '${_two(b.day)}/${_two(b.month)}/${b.year}';
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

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

  Future<void> _save() async {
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

    setState(() => _saving = true);
    try {
      final uid = ref.read(currentUidProvider).value!;
      final repo = ref.read(userRepositoryProvider);
      String? newPhotoUrl;
      if (_photo != null) {
        newPhotoUrl = await repo.uploadAvatar(uid, _photo!);
      }
      await repo.updateProfile(
            uid,
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            sex: _sex,
            birthDate: birth,
            country: _country,
            city: _city!.trim(),
            profession: _professionValue,
            bio: _bio.text.trim().isEmpty ? null : _bio.text.trim(),
            whatsappNumber: _whatsapp.text.trim().isEmpty ? null : _whatsapp.text.trim(),
            photoUrl: newPhotoUrl,
          );
      if (mounted) {
        showMuscSnack(context, 'Profil enregistré');
        context.pop();
      }
    } catch (e) {
      if (mounted) showMuscSnack(context, 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider).value;
    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: MuscColors.yellow)),
      );
    }
    _initFromUser(user);

    String? required(TextEditingController c) =>
        _submitted && c.text.trim().isEmpty ? l10n.fieldRequired : null;
    final birthError =
        _submitted && _birth.text.isNotEmpty && _parseBirth() == null ? l10n.profileBirthInvalid : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _whiteBars,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(onBack: () => context.pop()),
                      const SizedBox(height: 24),
                      _PhotoEdit(photo: _photo, photoUrl: user.photoUrl, onTap: _pickPhoto),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel(l10n.profileFirstName),
                                const SizedBox(height: 8),
                                _WhiteField(controller: _first, capitalization: TextCapitalization.words, error: required(_first)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel(l10n.profileLastName),
                                const SizedBox(height: 8),
                                _WhiteField(controller: _last, capitalization: TextCapitalization.words, error: required(_last)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _FieldLabel('Sexe'),
                      const SizedBox(height: 8),
                      _SexToggle(
                        selected: _sex,
                        onChanged: (v) => setState(() => _sex = v),
                      ),
                      if (_submitted && _sex == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(l10n.fieldRequired, style: const TextStyle(fontSize: 13, color: Color(0xFFCC3333))),
                        ),
                      const SizedBox(height: 16),

                      _FieldLabel('Date de naissance'),
                      const SizedBox(height: 8),
                      _WhiteField(
                        controller: _birth,
                        hint: 'JJ/MM/AAAA',
                        keyboard: TextInputType.number,
                        formatters: [FilteringTextInputFormatter.digitsOnly, _DateFormatter()],
                        error: birthError,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tu choisis qui la voit dans Confidentialité.',
                        style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
                      ),
                      const SizedBox(height: 16),

                      LocationPicker(
                        countryLabel: l10n.profileCountry,
                        cityLabel: l10n.profileCity,
                        currentCountry: _country,
                        currentCity: _city,
                        onCountryChanged: (c) => setState(() { _country = c; _city = null; }),
                        onCityChanged: (c) => setState(() => _city = c),
                        countryError: _submitted && _country.isEmpty ? l10n.fieldRequired : null,
                        cityError: _submitted && (_city == null || _city!.trim().isEmpty) ? l10n.fieldRequired : null,
                        darkMode: false,
                      ),
                      const SizedBox(height: 16),

                      _FieldLabel('Profession'),
                      const SizedBox(height: 8),
                      ProfessionPicker(
                        value: _professionValue,
                        onChanged: (v) => setState(() => _professionValue = v),
                      ),
                      const SizedBox(height: 16),

                      _FieldLabel('Bio'),
                      const SizedBox(height: 8),
                      _BioField(controller: _bio),
                      const SizedBox(height: 6),
                      const Text(
                        '160 caractères au plus.',
                        style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
                      ),
                      const SizedBox(height: 16),

                      _FieldLabel('Numéro WhatsApp'),
                      const SizedBox(height: 8),
                      _WhiteField(controller: _whatsapp, hint: '+228 XX XX XX XX', keyboard: TextInputType.phone),
                      const SizedBox(height: 6),
                      const Text(
                        "Les membres pourront t'écrire sur WhatsApp si tu l'autorises dans Confidentialité.",
                        style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
                      ),
                      const SizedBox(height: 16),

                      _FieldLabel('Adresse e-mail'),
                      const SizedBox(height: 8),
                      _WhiteField(controller: _email, enabled: false),
                      const SizedBox(height: 16),

                      _FieldLabel('Téléphone'),
                      const SizedBox(height: 8),
                      _LockedPhoneField(controller: _phone),
                      const SizedBox(height: 6),
                      const Text(
                        'Pour changer de numéro, contacte le bureau.',
                        style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF555555)),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                    stops: [0.0, 0.3],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Material(
                  color: MuscColors.yellow,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: _saving ? null : _save,
                    child: SizedBox(
                      height: 56,
                      child: Center(
                        child: _saving
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: MuscColors.black),
                              )
                            : const Text(
                                'Enregistrer',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.black),
                              ),
                      ),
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
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Retour',
          child: Material(
            color: MuscColors.black,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: const SizedBox.square(
                dimension: 48,
                child: Icon(Icons.arrow_back_rounded, color: MuscColors.yellow, size: 22),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'Modifier mon profil',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111111)),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _PhotoEdit extends StatelessWidget {
  const _PhotoEdit({required this.photo, required this.photoUrl, required this.onTap});
  final Uint8List? photo;
  final String? photoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    if (photo != null) {
      image = MemoryImage(photo!);
    } else if (photoUrl != null) {
      image = NetworkImage(photoUrl!);
    }

    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: MuscColors.black,
            boxShadow: const [BoxShadow(color: MuscColors.yellow, blurRadius: 0, spreadRadius: 3)],
            image: image != null ? DecorationImage(image: image, fit: BoxFit.cover) : null,
          ),
          alignment: Alignment.center,
          child: image == null
              ? const Text('Photo', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white))
              : null,
        ),
        const SizedBox(width: 16),
        Material(
          color: MuscColors.black,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: const SizedBox(
              height: 48,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.camera_alt_rounded, color: MuscColors.yellow, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Changer la photo',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF222222)));
}

class _WhiteField extends StatelessWidget {
  const _WhiteField({
    required this.controller,
    this.hint,
    this.keyboard,
    this.capitalization = TextCapitalization.none,
    this.formatters,
    this.error,
    this.enabled = true,
  });
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboard;
  final TextCapitalization capitalization;
  final List<TextInputFormatter>? formatters;
  final String? error;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: error != null
          ? const BorderSide(color: Color(0xFFCC3333), width: 1.5)
          : BorderSide.none,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboard,
          textCapitalization: capitalization,
          inputFormatters: formatters,
          cursorColor: MuscColors.black,
          style: TextStyle(
            fontSize: 16,
            color: enabled ? const Color(0xFF000000) : const Color(0xFF999999),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF6B6B6B)),
            filled: true,
            fillColor: const Color(0xFFEDEDED),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            border: border,
            enabledBorder: border,
            disabledBorder: border,
            focusedBorder: border.copyWith(borderSide: const BorderSide(color: MuscColors.black, width: 1.5)),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(error!, style: const TextStyle(fontSize: 13, color: Color(0xFFCC3333))),
          ),
      ],
    );
  }
}

class _BioField extends StatelessWidget {
  const _BioField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: controller,
      maxLines: 4,
      maxLength: 160,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
      buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
      cursorColor: MuscColors.black,
      style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
      decoration: InputDecoration(
        hintText: 'Quelques mots sur toi...',
        hintStyle: const TextStyle(color: Color(0xFF6B6B6B)),
        filled: true,
        fillColor: const Color(0xFFEDEDED),
        contentPadding: const EdgeInsets.all(16),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: const BorderSide(color: MuscColors.black, width: 1.5)),
      ),
    );
  }
}

class _SexToggle extends StatelessWidget {
  const _SexToggle({required this.selected, required this.onChanged});
  final Sex? selected;
  final ValueChanged<Sex> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _SexOption(label: 'Homme', value: Sex.male, selected: selected, onTap: onChanged),
        const SizedBox(width: 8),
        _SexOption(label: 'Femme', value: Sex.female, selected: selected, onTap: onChanged),
      ],
    );
  }
}

class _SexOption extends StatelessWidget {
  const _SexOption({required this.label, required this.value, required this.selected, required this.onTap});
  final String label;
  final Sex value;
  final Sex? selected;
  final ValueChanged<Sex> onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return Expanded(
      child: Material(
        color: isSelected ? MuscColors.yellow : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isSelected ? BorderSide.none : const BorderSide(color: Color(0x38000000), width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onTap(value),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected ? MuscColors.black : const Color(0xFF111111),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LockedPhoneField extends StatelessWidget {
  const _LockedPhoneField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEDED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              controller.text.isEmpty ? '—' : controller.text,
              style: const TextStyle(fontSize: 16, color: Color(0xFF999999)),
            ),
          ),
          const Icon(Icons.lock_outline_rounded, size: 20, color: Color(0xFF555555)),
        ],
      ),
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
