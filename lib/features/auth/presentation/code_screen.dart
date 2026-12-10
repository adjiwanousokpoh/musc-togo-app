import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/backend/backend_exception.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_flow.dart';
import 'auth_widgets.dart';

/// Saisie du code à 6 chiffres (maquettes « Connexion : code »,
/// « Inscription 2 », « Code incorrect »). Vérifié tout seul au 6e chiffre ;
/// 3 essais, puis attente ; nouveau code possible après 60 s.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key});

  static const maxAttempts = 5; // TODO: remettre à 3 avant la mise en prod (augmenté à 5 pour les tests)
  static const resendDelay = Duration(seconds: 60);

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _ticker;
  late DateTime _resendAt;
  var _now = DateTime.now();
  var _attempts = 0;
  var _checking = false;
  var _locked = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendAt = DateTime.now().add(CodeScreen.resendDelay);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      if (!_now.isBefore(_resendAt)) _ticker?.cancel();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _onChanged(String value) async {
    setState(() => _error = null);
    if (value.length == 6 && !_checking && !_locked) await _verify(value);
  }

  Future<void> _verify(String code) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _checking = true);
    try {
      final next = await ref.read(authFlowProvider.notifier).confirmCode(code);
      if (mounted) context.go(next);
    } on BackendException catch (e) {
      if (!mounted) return;
      _controller.clear();
      setState(() {
        switch (e.code) {
          case 'invalid-code':
            _attempts++;
            final left = CodeScreen.maxAttempts - _attempts;
            if (left <= 0) {
              _locked = true;
              _error = l10n.authCodeTooManyAttempts;
            } else {
              _error = l10n.authCodeIncorrect(left);
            }
          case 'too-many-attempts':
            _locked = true;
            _error = e.message;
          default:
            _error = e.message;
        }
      });
      HapticFeedback.mediumImpact();
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(authFlowProvider.notifier).resendCode();
      if (!mounted) return;
      _controller.clear();
      setState(() {
        _attempts = 0;
        _locked = false;
        _error = null;
      });
      _startResendTimer();
      showMuscSnack(context, l10n.authCodeResent);
    } on BackendException catch (e) {
      if (mounted) showMuscSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final flow = ref.watch(authFlowProvider);
    final signUp = flow.mode == AuthMode.signUp;
    final remaining = _resendAt.difference(_now);
    final canResend = remaining <= Duration.zero;
    final seconds = remaining.inSeconds.clamp(0, 59).toString().padLeft(2, '0');

    return AuthScaffold(
      onBack: () => context.pop(),
      step: signUp ? 2 : null,
      footer: [
        if (canResend)
          UnderlinedLink(label: l10n.authResendCode, onPressed: _resend)
        else
          SizedBox(
            height: 48,
            child: Center(
              child: Text(
                l10n.authResendIn('${remaining.inMinutes}:$seconds'),
                style: const TextStyle(fontSize: 16, color: Color(0xE0FFFFFF)),
              ),
            ),
          ),
      ],
      children: [
        TwoLineTitle(l10n.authCodeTitleLine1, l10n.authCodeTitleLine2),
        Lead(l10n.authCodeSentTo, bold: flow.email ?? ''),
        UnderlinedLink(label: l10n.authChangeEmail, onPressed: () => context.pop(), alignStart: true),
        const SizedBox(height: 24),
        _CodeBoxes(
          controller: _controller,
          focusNode: _focus,
          enabled: !_locked && !_checking,
          onChanged: _onChanged,
          semanticsLabel: l10n.authCodeFieldLabel,
        ),
        if (_checking)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Center(
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: MuscColors.yellow),
              ),
            ),
          ),
        if (_error != null) InlineError(_error!),
        Hint(l10n.authCodeHint, top: 16),
      ],
    );
  }
}

/// Six cases blanches ; un champ invisible reçoit la saisie (et le
/// remplissage automatique du code).
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onChanged,
    required this.semanticsLabel,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Champ réel, transparent, par-dessus les cases.
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: 6,
              showCursor: false,
              enableInteractiveSelection: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: onChanged,
              decoration: const InputDecoration(counterText: '', border: InputBorder.none),
            ),
          ),
        ),
        IgnorePointer(
          child: Semantics(
            label: semanticsLabel,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 6; i++)
                    Container(
                      width: 48,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: MuscColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: i == value.text.length && enabled
                            ? Border.all(color: MuscColors.yellow, width: 3)
                            : null,
                      ),
                      child: Text(
                        i < value.text.length ? value.text[i] : '',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: MuscColors.black),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
