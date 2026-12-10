import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config.dart';
import '../../../app/routes.dart';
import '../../../core/backend/backend_exception.dart';
import '../../../core/backend/demo_backend.dart';
import '../../../core/email.dart';
import '../../../l10n/app_localizations.dart';
import '../application/auth_flow.dart';
import 'auth_widgets.dart';

enum _Channel { email, phone }

/// Saisie de l'identifiant (maquettes « Connexion » et « Inscription 1 ») :
/// e-mail (option principale) ou téléphone, puis envoi du code.
///
/// La connexion par SMS (Firebase) n'est pas encore branchée : le choix
/// « Téléphone » l'indique au lieu d'échouer.
class IdentifierScreen extends ConsumerStatefulWidget {
  const IdentifierScreen({super.key, required this.mode});

  final AuthMode mode;

  @override
  ConsumerState<IdentifierScreen> createState() => _IdentifierScreenState();
}

class _IdentifierScreenState extends ConsumerState<IdentifierScreen> {
  final _email = TextEditingController();
  var _channel = _Channel.email;
  var _loading = false;
  String? _error;

  bool get _signUp => widget.mode == AuthMode.signUp;

  @override
  void initState() {
    super.initState();
    _email.text = ref.read(authFlowProvider).email ?? '';
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final email = Emails.normalize(_email.text);
    if (email == null) {
      setState(() => _error = _email.text.trim().isEmpty ? l10n.authEmailRequired : l10n.authEmailInvalid);
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final flow = ref.read(authFlowProvider.notifier);
      if (ref.read(authFlowProvider).mode != widget.mode) flow.start(widget.mode);
      await flow.sendCode(email);
      if (!mounted) return;
      // En mode démo, bypass la vérification du code e-mail.
      if (ref.read(appConfigProvider).backend == Backend.fake) {
        final next = await flow.confirmCode(DemoBackend.demoCode);
        if (mounted) context.go(next);
        return;
      }
      context.push(_signUp ? Routes.signUpCode : Routes.signInCode);
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = _channel == _Channel.phone;

    return AuthScaffold(
      onBack: () => context.pop(),
      step: _signUp ? 1 : null,
      footer: [
        YellowButton(
          label: l10n.authSendCode,
          icon: Icons.arrow_forward_rounded,
          loading: _loading,
          onPressed: phone ? null : _submit,
        ),
        UnderlinedLink(
          label: _signUp ? l10n.authAlreadyMember : l10n.authNotMemberYet,
          onPressed: () {
            final mode = _signUp ? AuthMode.signIn : AuthMode.signUp;
            ref.read(authFlowProvider.notifier).start(mode);
            context.pushReplacement(_signUp ? Routes.signIn : Routes.signUp);
          },
        ),
      ],
      children: [
        _signUp
            ? TwoLineTitle(l10n.signUpTitleLine1, l10n.signUpTitleLine2)
            : TwoLineTitle(l10n.signInTitleLine1, l10n.signInTitleLine2),
        Lead(_signUp ? l10n.signUpLead : l10n.signInLead),
        const SizedBox(height: 24),
        SegmentedChoice<_Channel>(
          label: l10n.authChannelLabel,
          options: [(_Channel.email, l10n.authChannelEmail), (_Channel.phone, l10n.authChannelPhone)],
          selected: _channel,
          onChanged: (channel) => setState(() {
            _channel = channel;
            _error = null;
          }),
        ),
        const SizedBox(height: 16),
        if (phone)
          BlackCard(
            top: 0,
            child: Text(l10n.authPhoneSoon, style: const TextStyle(fontSize: 14, height: 1.5)),
          )
        else ...[
          FieldLabel(l10n.authEmailLabel),
          const SizedBox(height: 8),
          AutofillGroup(
            child: WhiteField(
              controller: _email,
              hint: l10n.authEmailHint,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              errorText: _error,
            ),
          ),
          Hint(_signUp ? l10n.signUpEmailHint : l10n.signInEmailHint, top: 8),
        ],
      ],
    );
  }
}
