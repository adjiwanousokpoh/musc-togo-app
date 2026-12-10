import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

const _professions = [
  'Agent commercial',
  'Agent de sécurité',
  'Agriculteur',
  'Architecte',
  'Artisan',
  'Artiste',
  'Avocat',
  'Banquier',
  'Boucher',
  'Boulanger',
  'Chauffeur',
  'Chef cuisinier',
  'Coiffeur / Coiffeuse',
  'Commerçant',
  'Comptable',
  'Consultant',
  'Couturier / Couturière',
  'Dentiste',
  'Designer',
  'Douanier',
  'Électricien',
  'Employé de bureau',
  'Enseignant',
  'Entrepreneur',
  'Étudiant',
  'Fonctionnaire',
  'Gendarme',
  'Graphiste',
  'Importateur / Exportateur',
  'Infirmier / Infirmière',
  'Informaticien',
  'Ingénieur',
  'Journaliste',
  'Juriste',
  'Libraire',
  'Logisticien',
  'Maçon',
  'Manager',
  'Mécanicien',
  'Médecin',
  'Menuisier',
  'Militaire',
  'Notaire',
  'Opticien',
  'Pasteur',
  'Pâtissier',
  'Pharmacien',
  'Photographe',
  'Pilote',
  'Plombier',
  'Policier',
  'Professeur',
  'Retraité',
  'Sage-femme',
  'Sans emploi',
  'Secrétaire',
  'Serveur / Serveuse',
  'Soudeur',
  'Sportif professionnel',
  'Technicien',
  'Vétérinaire',
  'Autre',
];

class ProfessionPicker extends StatefulWidget {
  const ProfessionPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  State<ProfessionPicker> createState() => _ProfessionPickerState();
}

class _ProfessionPickerState extends State<ProfessionPicker> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openSheet(context),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFEDEDED),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.value ?? 'Choisir une profession',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: MuscFonts.text,
                  color: widget.value != null ? Colors.black : const Color(0xFF6B6B6B),
                ),
              ),
            ),
            const Icon(Icons.expand_more_rounded, size: 24, color: Color(0xFF555555)),
          ],
        ),
      ),
    );
  }

  void _openSheet(BuildContext context) {
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ProfessionSheet(selected: widget.value),
    ).then((result) {
      if (result != null) widget.onChanged(result);
    });
  }
}

class _ProfessionSheet extends StatefulWidget {
  const _ProfessionSheet({this.selected});
  final String? selected;

  @override
  State<_ProfessionSheet> createState() => _ProfessionSheetState();
}

class _ProfessionSheetState extends State<_ProfessionSheet> {
  final _search = TextEditingController();
  List<String> _filtered = _professions;

  @override
  void initState() {
    super.initState();
    _search.addListener(_filter);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _filter() {
    final q = _search.text.toLowerCase().trim();
    setState(() {
      _filtered = q.isEmpty
          ? _professions
          : _professions.where((p) => p.toLowerCase().contains(q)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.75;
    return SizedBox(
      height: height,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFDDDDDD),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Profession',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, fontFamily: MuscFonts.text),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEDEDED),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, size: 20, color: Color(0xFF555555)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      style: const TextStyle(fontSize: 16, fontFamily: MuscFonts.text),
                      decoration: const InputDecoration(
                        hintText: 'Rechercher…',
                        hintStyle: TextStyle(color: Color(0xFF6B6B6B)),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Aucun résultat pour « ${_search.text} »',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filtered.length,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemBuilder: (context, i) {
                      final item = _filtered[i];
                      final isSelected = item == widget.selected;
                      return InkWell(
                        onTap: () => Navigator.of(context).pop(item),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                    color: const Color(0xFF111111),
                                    fontFamily: MuscFonts.text,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_rounded, size: 20, color: MuscColors.green),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
