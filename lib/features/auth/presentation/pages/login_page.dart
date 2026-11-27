import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/app_widgets.dart';
import '../../../../core/ui/desktop/desktop_icons.dart';
import '../../../registration/data/registration_repository.dart';
import '../../../registration/presentation/pages/register_page.dart';
import '../../data/auth_repository.dart';
import '../../data/models/auth_session.dart';
import '../view_models/login_view_model.dart';
import '../widgets/auth_page_layout.dart';
import 'two_factor_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.repository,
    required this.registrationRepository,
    required this.onSignedIn,
    this.sessionMessage,
    this.onEmailVerified,
  });
  final AuthRepository repository;
  final RegistrationRepository registrationRepository;
  final ValueChanged<AuthSession> onSignedIn;
  final String? sessionMessage;
  final ValueChanged<String>? onEmailVerified;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  late final model = LoginViewModel(widget.repository);
  bool showPassword = false;

  static final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  String? validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Ingresa tu correo electrónico.';
    if (!emailPattern.hasMatch(text)) {
      return 'Ingresa un correo electrónico válido.';
    }
    return null;
  }

  Future<void> submit() async {
    if (model.busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final submittedEmail = email.text.trim();
    final challenge = await model.signIn(submittedEmail, password.text);
    if (!mounted || challenge == null) return;

    password.clear();
    final session = await Navigator.of(context).push<AuthSession>(
      MaterialPageRoute(
        builder: (_) =>
            TwoFactorPage(repository: widget.repository, challenge: challenge),
      ),
    );
    if (mounted && session != null) {
      widget.onEmailVerified?.call(submittedEmail);
      widget.onSignedIn(session);
    }
  }

  Future<void> _register() async {
    final registeredEmail = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => RegisterPage(repository: widget.registrationRepository),
      ),
    );
    if (!mounted || registeredEmail == null) return;
    email.text = registeredEmail;
    password.clear();
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthPageLayout(
    showBrandName: true,
    alignWithSignIn: true,
    title: 'Bienvenido',
    subtitle: 'Inicia sesión para continuar',
    child: ListenableBuilder(
      listenable: model,
      builder: (context, child) => AutofillGroup(
        child: Form(
          key: form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: email,
                enabled: !model.busy,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(
                    kIsWeb ? DesktopIcons.mail : Icons.person_outline,
                  ),
                ),
                errorBuilder: (context, error) => FieldError(error),
                validator: validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: password,
                enabled: !model.busy,
                obscureText: !showPassword,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => submit(),
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(
                    kIsWeb ? DesktopIcons.lock : Icons.lock_outline,
                  ),
                  suffixIcon: IconButton(
                    tooltip: showPassword
                        ? 'Ocultar contraseña'
                        : 'Mostrar contraseña',
                    onPressed: model.busy
                        ? null
                        : () => setState(() => showPassword = !showPassword),
                    icon: Icon(
                      kIsWeb
                          ? (showPassword
                                ? DesktopIcons.eyeOff
                                : DesktopIcons.eye)
                          : (showPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined),
                    ),
                  ),
                ),
                errorBuilder: (context, error) => FieldError(error),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Ingresa tu contraseña.'
                    : null,
              ),
              if (model.error ?? widget.sessionMessage case final message?)
                FieldError(message),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: model.busy ? null : submit,
                child: model.busy
                    ? Semantics(
                        liveRegion: true,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 10),
                            Flexible(child: Text('Iniciando sesión…')),
                          ],
                        ),
                      )
                    : const Text('Iniciar sesión'),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('¿No tienes una cuenta?'),
                  TextButton(
                    onPressed: model.busy ? null : _register,
                    child: const Text('Regístrate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
