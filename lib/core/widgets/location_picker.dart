import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../location_data.dart';

/// Sélecteur pays + ville côte à côte (deux boutons qui ouvrent des bottom sheets).
/// Conforme aux maquettes InscriptionPays et InscriptionVille.
class LocationPicker extends StatelessWidget {
  const LocationPicker({
    super.key,
    required this.onCountryChanged,
    required this.onCityChanged,
    this.currentCountry,
    this.currentCity,
    this.countryError,
    this.cityError,
    this.countryLabel = 'Pays',
    this.cityLabel = 'Ville',
    this.darkMode = true,
  });

  final ValueChanged<String> onCountryChanged;
  final ValueChanged<String?> onCityChanged;
  final String? currentCountry;
  final String? currentCity;
  final String? countryError;
  final String? cityError;
  final String countryLabel;
  final String cityLabel;

  /// Labels blancs (fond rouge) ou noirs (fond blanc).
  final bool darkMode;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _PickerField(
            label: countryLabel,
            value: currentCountry ?? 'Choisir',
            error: countryError,
            darkMode: darkMode,
            onTap: () => _openCountrySheet(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PickerField(
            label: cityLabel,
            value: currentCity ?? 'Choisir',
            error: cityError,
            darkMode: darkMode,
            onTap: () => _openCitySheet(context),
          ),
        ),
      ],
    );
  }

  Future<void> _openCountrySheet(BuildContext context) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CountrySheet(selected: currentCountry),
    );
    if (result != null) {
      onCountryChanged(result);
      if (result != currentCountry) onCityChanged(null);
    }
  }

  Future<void> _openCitySheet(BuildContext context) async {
    final country = currentCountry ?? 'Togo';
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CitySheet(country: country, selected: currentCity),
    );
    if (result != null) {
      onCityChanged(result);
    }
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.onTap,
    this.error,
    this.darkMode = true,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final String? error;
  final bool darkMode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: darkMode ? const Color(0xE6FFFFFF) : const Color(0xFF222222),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: darkMode ? MuscColors.white : const Color(0xFFEDEDED),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      color: value == 'Choisir'
                          ? const Color(0xFF6B6B6B)
                          : MuscColors.black,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down,
                    color: MuscColors.black, size: 24),
              ],
            ),
          ),
        ),
        if (error != null) _InlineError(error!, darkMode: darkMode),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError(this.text, {this.darkMode = true});
  final String text;
  final bool darkMode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(Icons.error_rounded,
                color: darkMode ? MuscColors.yellow : const Color(0xFFCC3333), size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: darkMode ? MuscColors.white : const Color(0xFFCC3333),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet : choix du pays (maquette InscriptionPays)
// ---------------------------------------------------------------------------
class _CountrySheet extends StatefulWidget {
  const _CountrySheet({this.selected});
  final String? selected;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  final _ctrl = TextEditingController();
  List<Country> _filtered = LocationData.countries;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onSearch);
  }

  void _onSearch() {
    setState(() => _filtered = LocationData.search(_ctrl.text));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.85;
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCFCFCF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Choisis ton pays',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111)),
                  ),
                ),
                _CloseButton(onTap: () => Navigator.pop(context)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: _SearchBar(
              controller: _ctrl,
              hint: 'Rechercher',
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _filtered.length,
              itemBuilder: (context, i) {
                final c = _filtered[i];
                final isSelected = c.name == widget.selected;
                return _CountryTile(
                  country: c,
                  query: _ctrl.text,
                  isSelected: isSelected,
                  onTap: () => Navigator.pop(context, c.name),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryTile extends StatelessWidget {
  const _CountryTile({
    required this.country,
    required this.query,
    required this.isSelected,
    required this.onTap,
  });

  final Country country;
  final String query;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFEDEDED))),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEDEDED),
              ),
              alignment: Alignment.center,
              child: Text(
                country.code,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _highlightedName(country.name, query)),
            if (isSelected)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: MuscColors.green,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _highlightedName(String name, String query) {
    if (query.isEmpty) {
      return Text(name,
          style: const TextStyle(fontSize: 16, color: Color(0xFF111111)));
    }
    final lower = name.toLowerCase();
    final qLower = query.toLowerCase();
    final idx = lower.indexOf(qLower);
    if (idx < 0) {
      return Text(name,
          style: const TextStyle(fontSize: 16, color: Color(0xFF111111)));
    }
    final before = name.substring(0, idx);
    final match = name.substring(idx, idx + query.length);
    final after = name.substring(idx + query.length);
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 16, color: Color(0xFF111111)),
        children: [
          TextSpan(text: before),
          TextSpan(
            text: match,
            style: const TextStyle(
              backgroundColor: MuscColors.yellow,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet : choix de la ville (maquette InscriptionVille)
// ---------------------------------------------------------------------------
class _CitySheet extends StatefulWidget {
  const _CitySheet({required this.country, this.selected});
  final String country;
  final String? selected;

  @override
  State<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends State<_CitySheet> {
  final _ctrl = TextEditingController();
  final _customCtrl = TextEditingController();
  var _showCustom = false;
  List<String> _cities = [];
  List<String> _filtered = [];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onSearch);
    LocationData.citiesFor(widget.country).then((cities) {
      if (!mounted) return;
      setState(() {
        _cities = cities;
        _filtered = LocationData.searchCities(cities, _ctrl.text);
        _loading = false;
      });
    }, onError: (_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  void _onSearch() {
    setState(() => _filtered = LocationData.searchCities(_cities, _ctrl.text));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.85;
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCFCFCF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Choisis ta ville',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111111)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.country,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF555555)),
                      ),
                    ],
                  ),
                ),
                _CloseButton(onTap: () => Navigator.pop(context)),
              ],
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_cities.isNotEmpty && !_showCustom) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: _SearchBar(controller: _ctrl, hint: 'Rechercher parmi ${_cities.length} villes'),
            ),
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Aucune ville trouvée. Utilise « Ma ville n\'est pas dans la liste ».',
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Color(0xFF555555))),
                      ),
                    )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _filtered.length,
                itemBuilder: (context, i) {
                  final city = _filtered[i];
                  final isSelected = city == widget.selected;
                  return _CityTile(
                    city: city,
                    isSelected: isSelected,
                    onTap: () => Navigator.pop(context, city),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: GestureDetector(
                onTap: () => setState(() => _showCustom = true),
                child: Row(
                  children: [
                    Text(
                      'Ma ville n\'est pas dans la liste',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MuscColors.red),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, color: MuscColors.red, size: 20),
                  ],
                ),
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Text(
                _cities.isEmpty
                    ? 'Saisis le nom de ta ville :'
                    : 'Saisis le nom de ta ville :',
                style: const TextStyle(
                    fontSize: 16, color: Color(0xFF111111)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                controller: _customCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(fontSize: 16, color: Color(0xFF111111)),
                decoration: InputDecoration(
                  hintText: 'Ex : Lomé',
                  hintStyle: const TextStyle(color: Color(0xFF6B6B6B)),
                  filled: true,
                  fillColor: const Color(0xFFEDEDED),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                height: 56,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final v = _customCtrl.text.trim();
                    if (v.isNotEmpty) Navigator.pop(context, v);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MuscColors.yellow,
                    foregroundColor: MuscColors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28)),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('Valider'),
                ),
              ),
            ),
            if (_cities.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: GestureDetector(
                  onTap: () => setState(() => _showCustom = false),
                  child: Text(
                    'Revenir à la liste',
                    style: TextStyle(
                      fontSize: 16,
                      color: MuscColors.red,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _CityTile extends StatelessWidget {
  const _CityTile({
    required this.city,
    required this.isSelected,
    required this.onTap,
  });

  final String city;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFEDEDED))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                city,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: const Color(0xFF111111),
                ),
              ),
            ),
            if (isSelected)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: MuscColors.green,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets partagés entre les deux sheets
// ---------------------------------------------------------------------------
class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFEDEDED),
        ),
        child: const Icon(Icons.close, color: Color(0xFF111111), size: 20),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.hint});
  final TextEditingController controller;
  final String hint;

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
          const Icon(Icons.search, color: Color(0xFF555555), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Color(0xFF6B6B6B)),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
