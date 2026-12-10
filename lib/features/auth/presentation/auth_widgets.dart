import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

// Briques communes aux écrans d'entrée (maquettes Claude Design :
// Connexion, Inscription 1 à 4, Profil seul) : fond rouge profond, bouton
// retour noir rond, barre d'étapes jaune, champs blancs, bouton jaune.

const _systemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.light,
);

/// Écran rouge pleine page, marges de la maquette (48 / 24 / 32).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.children,
    this.footer = const [],
    this.onBack,
    this.step,
    this.scrollable = true,
  });

  final List<Widget> children;

  /// Boutons collés en bas de l'écran.
  final List<Widget> footer;

  /// Bouton retour (absent si null).
  final VoidCallback? onBack;

  /// Étape d'inscription (1 à 4), affichée à côté du bouton retour.
  final int? step;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final header = (onBack != null || step != null)
        ? Row(
            children: [
              if (onBack != null) BlackBackButton(onPressed: onBack!),
              if (step != null) ...[
                const SizedBox(width: 16),
                Expanded(child: StepBar(step: step!)),
                const SizedBox(width: 16),
                Text('${step!} sur 4', style: const TextStyle(fontSize: 13, color: Color(0xE6FFFFFF))),
              ],
            ],
          )
        : null;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [?header, ...children],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _systemBars,
      child: Scaffold(
        backgroundColor: MuscColors.redDark,
        body: DefaultTextStyle.merge(
          style: const TextStyle(color: MuscColors.white),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: scrollable ? SingleChildScrollView(child: content) : content),
                  if (footer.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    for (final (i, button) in footer.indexed) ...[
                      if (i > 0) const SizedBox(height: 8),
                      button,
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton retour : rond noir 48 px, flèche jaune.
class BlackBackButton extends StatelessWidget {
  const BlackBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Retour',
      child: Material(
        color: MuscColors.black,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const SizedBox.square(
            dimension: 48,
            child: Icon(Icons.arrow_back_rounded, color: MuscColors.yellow, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Barre d'étapes de l'inscription : les étapes faites et en cours en jaune.
class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.step, this.count = 4});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Étape $step sur $count',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 1; i <= count; i++) ...[
              if (i > 1) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step ? MuscColors.yellow : const Color(0x80FFFFFF),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Titre sur deux lignes : la première fine, la seconde grasse.
class TwoLineTitle extends StatelessWidget {
  const TwoLineTitle(this.line1, this.line2, {super.key, this.top = 32});

  final String line1;
  final String line2;
  final double top;

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(fontSize: 32, height: 1.15, letterSpacing: -0.5, color: MuscColors.white);
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Semantics(
        header: true,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: line1, style: base.copyWith(fontWeight: FontWeight.w300)),
              const TextSpan(text: '\n'),
              TextSpan(text: line2, style: base.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Paragraphe d'introduction sous le titre.
class Lead extends StatelessWidget {
  const Lead(this.text, {super.key, this.bold});

  final String text;

  /// Partie mise en gras à la fin (adresse e-mail, par exemple).
  final String? bold;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 16, height: 1.5, color: Color(0xE0FFFFFF));
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: text),
            if (bold != null)
              TextSpan(
                text: bold,
                style: const TextStyle(fontWeight: FontWeight.w700, color: MuscColors.white),
              ),
          ],
        ),
      ),
    );
  }
}

/// Petit texte d'aide (13 px).
class Hint extends StatelessWidget {
  const Hint(this.text, {super.key, this.top = 0});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top),
        child: Text(text, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xD1FFFFFF))),
      );
}

/// Libellé de champ (13 px gras).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xE6FFFFFF)));
}

/// Champ blanc arrondi, 56 px.
class WhiteField extends StatelessWidget {
  const WhiteField({
    super.key,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.onSubmitted,
    this.textInputAction,
    this.errorText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  /// Message d'erreur affiché sous le champ (maquette « Erreur sous un champ »).
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: errorText == null ? BorderSide.none : const BorderSide(color: MuscColors.yellow, width: 2),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          onSubmitted: onSubmitted,
          onChanged: onChanged,
          textInputAction: textInputAction,
          cursorColor: MuscColors.redDark,
          style: const TextStyle(fontSize: 16, color: MuscColors.black),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF6B6B6B)),
            filled: true,
            fillColor: MuscColors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: MuscColors.yellow, width: 2),
            ),
          ),
        ),
        if (errorText != null) InlineError(errorText!),
      ],
    );
  }
}

/// Message d'erreur sur fond rouge : pastille jaune et texte blanc.
class InlineError extends StatelessWidget {
  const InlineError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(Icons.error_rounded, color: MuscColors.yellow, size: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w600, color: MuscColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton principal jaune, 56 px, texte noir gras ; roue de chargement pendant l'attente.
class YellowButton extends StatelessWidget {
  const YellowButton({super.key, required this.label, required this.onPressed, this.loading = false, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: Material(
        color: MuscColors.yellow,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: enabled ? onPressed : null,
          child: SizedBox(
            height: 56,
            child: Center(
              child: loading
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: MuscColors.black),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: MuscColors.black),
                        ),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(icon, color: MuscColors.black, size: 20),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lien souligné blanc, 48 px de haut.
class UnderlinedLink extends StatelessWidget {
  const UnderlinedLink({super.key, required this.label, required this.onPressed, this.alignStart = false});

  final String label;
  final VoidCallback? onPressed;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignStart ? Alignment.centerLeft : Alignment.center,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 48,
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: MuscColors.white,
                decoration: TextDecoration.underline,
                decorationColor: MuscColors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Choix à deux options (E-mail / Téléphone, Homme / Femme) : l'option
/// choisie en jaune.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.label,
  });

  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Row(
        children: [
          for (final (i, (value, text)) in options.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                child: Material(
                  color: value == selected ? MuscColors.yellow : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: value == selected
                        ? BorderSide.none
                        : const BorderSide(color: Color(0xB3FFFFFF), width: 1.5),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onChanged(value),
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          text,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: value == selected ? FontWeight.w700 : FontWeight.w400,
                            color: value == selected ? MuscColors.black : MuscColors.white,
                          ),
                        ),
                      ),
                    ),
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

/// Interrupteur de la maquette : jaune avec pastille noire quand activé.
class SmallSwitch extends StatelessWidget {
  const SmallSwitch({super.key, required this.value, required this.onChanged, required this.label});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xE6FFFFFF))),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 40,
                height: 24,
                padding: const EdgeInsets.all(2),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value ? MuscColors.yellow : const Color(0x59FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value ? MuscColors.black : MuscColors.white,
                    shape: BoxShape.circle,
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

/// Carte noire arrondie (statut de la demande).
class BlackCard extends StatelessWidget {
  const BlackCard({super.key, required this.child, this.top = 24});

  final Widget child;
  final double top;

  @override
  Widget build(BuildContext context) => Container(
        margin: EdgeInsets.only(top: top),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: MuscColors.black, borderRadius: BorderRadius.circular(20)),
        child: child,
      );
}

/// Message bref en bas de l'écran (erreur réseau, par exemple).
void showMuscSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: MuscColors.white, fontWeight: FontWeight.w600)),
        backgroundColor: MuscColors.black,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
