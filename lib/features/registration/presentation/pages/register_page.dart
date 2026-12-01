import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../widgets/desktop/registration_desktop_layout.dart';

import '../../../../core/ui/app_widgets.dart';
import '../../data/registration_repository.dart';
import '../../data/registration_email_repository.dart';
import '../controllers/registration_email_controller.dart';
import '../widgets/registration_email_dialog.dart';
import '../../data/registration_availability_repository.dart';
import '../../data/registration_catalog_repository.dart';
import '../../data/registration_postal_repository.dart';
import '../controllers/registration_address_controller.dart';
import '../controllers/registration_catalogs_controller.dart';
import '../controllers/registration_form_controller.dart';
import '../models/registration_step.dart';
import '../steps/address_step.dart';
import '../steps/contact_step.dart';
import '../steps/employment_step.dart';
import '../steps/identity_step.dart';
import '../steps/personal_data_step.dart';
import '../steps/review_step.dart';
import '../steps/security_step.dart';
import '../view_models/registration_view_model.dart';
import '../widgets/registration_layout.dart';
import 'registration_completed_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.repository});

  final RegistrationRepository repository;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final _form = RegistrationFormController(
    availability: RegistrationAvailabilityRepository(widget.repository.client),
  );
  late final _emailVerification = RegistrationEmailController(
    RegistrationEmailRepository(widget.repository.client),
    _form[RegistrationField.email],
    onVerified: (id) => _form.emailVerificationId = id,
  );
  final _scroll = ScrollController();
  late final _model = RegistrationViewModel(widget.repository);
  late final _catalogs = RegistrationCatalogsController(
    RegistrationCatalogRepository(widget.repository.client),
    onSelected: _form.selectCatalog,
  );
  late final RegistrationAddressController _address;
  late final _changes = Listenable.merge([
    _form,
    _model,
    _catalogs,
    _address,
    _emailVerification,
  ]);

  @override
  void initState() {
    super.initState();
    _address = RegistrationAddressController(
      RegistrationPostalRepository(widget.repository.client),
      _form,
      catalogs: _catalogs.repository,
    );
    unawaited(_catalogs.initialize());
  }

  RegistrationStep _step = RegistrationStep.personal;
  bool _editing = false;
  bool _validating = false;

  void _showStep(RegistrationStep step) {
    FocusScope.of(context).unfocus();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _step = step);
  }

  void _revealError(Iterable<RegistrationField> fields) {
    final field = _form.firstError(fields);
    if (field == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _form.key(field).currentContext;
      if (target == null) return;
      _form.focusNode(field).requestFocus();
      Scrollable.ensureVisible(
        target,
        alignment: 0.2,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  void _back() {
    if (_model.busy || _validating) return;
    _model.clearFailure();
    if (_editing) {
      _editing = false;
      _showStep(RegistrationStep.review);
    } else if (_step.index > 0) {
      _showStep(RegistrationStep.values[_step.index - 1]);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<bool> _verifyFields(Iterable<RegistrationField> fields) async {
    final selected = fields.toList();
    if (!_form.validate(selected, includeAvailability: false)) {
      _revealError(selected);
      return false;
    }
    setState(() => _validating = true);
    bool available;
    try {
      available = await _form.verifyAvailability(selected);
    } finally {
      if (mounted) setState(() => _validating = false);
    }
    if (!mounted) return false;
    if (!available || !_form.validate(selected)) {
      _revealError(selected);
      return false;
    }
    if (selected.contains(RegistrationField.email) &&
        !_emailVerification.verified) {
      _emailVerification.requireVerification();
      return false;
    }
    return true;
  }

  Future<void> _verifyEmail() async {
    if (_emailVerification.busy || _validating || _model.busy) return;
    if (!_form.validate([
      RegistrationField.email,
    ], includeAvailability: false)) {
      _revealError([RegistrationField.email]);
      return;
    }
    setState(() => _validating = true);
    bool available;
    try {
      available = await _form.verifyAvailability([RegistrationField.email]);
    } finally {
      if (mounted) setState(() => _validating = false);
    }
    if (!mounted || !available) return;
    FocusScope.of(context).unfocus();
    if (_emailVerification.challenge == null ||
        _emailVerification.resendSeconds == 0) {
      if (!await _emailVerification.send() || !mounted) return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => RegistrationEmailDialog(controller: _emailVerification),
    );
  }

  Future<void> _continue() async {
    if (_model.busy || _validating) return;
    final step = _step;
    if (!await _verifyFields(step.fields) || !mounted || _step != step) return;
    _model.clearFailure();
    if (_editing) {
      _editing = false;
      _showStep(RegistrationStep.review);
    } else if (_step != RegistrationStep.review) {
      _showStep(RegistrationStep.values[_step.index + 1]);
    }
  }

  void _edit(RegistrationStep step) {
    if (_model.busy || _validating) return;
    _model.clearFailure();
    _editing = true;
    _showStep(step);
  }

  Future<void> _submit() async {
    if (_model.busy || _validating || _model.result != null) return;
    if (!_form.validate(RegistrationField.values, includeAvailability: false)) {
      final field = _form.firstError(RegistrationField.values)!;
      _editing = false;
      _showStep(RegistrationStep.forField(field));
      _revealError([field]);
      return;
    }
    if (!await _verifyFields(RegistrationField.values) || !mounted) {
      if (mounted) {
        final field = _form.firstError(RegistrationField.values);
        if (field == null && !_emailVerification.verified) {
          _editing = true;
          _showStep(RegistrationStep.contact);
        }
        if (field != null) {
          _editing = true;
          _showStep(RegistrationStep.forField(field));
          _revealError([field]);
        }
      }
      return;
    }
    FocusScope.of(context).unfocus();
    await _model.submit(_form.request);
    if (!mounted) return;
    if (_model.result != null) {
      _form.clearSecrets();
    } else if (_model.failure case final failure?
        when failure.fields.isNotEmpty) {
      if (failure.fields.containsKey(RegistrationField.email)) {
        _emailVerification.invalidate();
      }
      _form.applyServerErrors(failure.fields);
      final field = _form.firstError(RegistrationField.values)!;
      _editing = true;
      _showStep(RegistrationStep.forField(field));
      _revealError([field]);
    }
  }

  void _exitToLogin() {
    if (_model.busy || _validating) return;
    _editing = false;
    _showStep(RegistrationStep.personal);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  void _signIn() =>
      Navigator.of(context).pop<String>(_form.text(RegistrationField.email));

  @override
  void dispose() {
    _emailVerification.dispose();
    _address.dispose();
    _catalogs.dispose();
    _form.dispose();
    _model.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Widget _footer(bool reviewing) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      FilledButton(
        onPressed: _model.busy || _validating
            ? null
            : reviewing
            ? _submit
            : _continue,
        child: _validating
            ? const Text('Verificando datos…')
            : _model.busy
            ? const _RegistrationProgressLabel()
            : Text(
                reviewing
                    ? 'Crear mi cuenta'
                    : _editing
                    ? 'Volver al resumen'
                    : 'Continuar',
              ),
      ),
      if (_model.failure?.uncertain ?? false)
        TextButton(
          onPressed: _signIn,
          child: const Text('Ir a iniciar sesión'),
        ),
    ],
  );
  Widget _stepFields() => switch (_step) {
    RegistrationStep.personal => PersonalDataStep(form: _form),
    RegistrationStep.identity => IdentityStep(form: _form, catalogs: _catalogs),
    RegistrationStep.contact => ContactStep(
      form: _form,
      emailVerification: _emailVerification,
      onVerifyEmail: _verifyEmail,
    ),
    RegistrationStep.address => AddressStep(form: _form, address: _address),
    RegistrationStep.employment => EmploymentStep(
      form: _form,
      catalogs: _catalogs,
    ),
    RegistrationStep.security => SecurityStep(form: _form),
    RegistrationStep.review => ReviewStep(form: _form, onEdit: _edit),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _changes,
    builder: (context, child) {
      if (_model.result case final registered?) {
        return RegistrationCompletedPage(
          accountEnding: registered.accountEnding,
          initialBalance: registered.money,
          onSignIn: _signIn,
        );
      }
      final reviewing = _step == RegistrationStep.review;
      if (kIsWeb) {
        return PopScope(
          canPop:
              !_model.busy && _step == RegistrationStep.personal && !_editing,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _back();
          },
          child: RegistrationDesktopLayout(
            step: _step,
            footer: _footer(reviewing),
            onBack: _back,
            onSignIn: _exitToLogin,
            busy: _model.busy,
            scroll: _scroll,
            child: AbsorbPointer(
              absorbing: _model.busy,
              child: ExcludeFocus(
                excluding: _model.busy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_model.failure case final failure?) ...[
                      FieldError(failure.message),
                      const SizedBox(height: 20),
                    ],
                    _stepFields(),
                  ],
                ),
              ),
            ),
          ),
        );
      }
      return PopScope(
        canPop: !_model.busy && _step == RegistrationStep.personal && !_editing,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _back();
        },
        child: RegistrationLayout(
          onBack: _back,
          canGoBack: !_model.busy,
          scrollController: _scroll,
          footer: _footer(reviewing),
          child: ExcludeFocus(
            excluding: _model.busy,
            child: AbsorbPointer(
              absorbing: _model.busy,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RegistrationProgress(
                    index: _step.index,
                    total: RegistrationStep.values.length,
                  ),
                  const SizedBox(height: 28),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: PageHeading(_step.title, subtitle: _step.subtitle),
                  ),
                  if (_model.failure case final failure?) ...[
                    const SizedBox(height: 12),
                    FieldError(failure.message),
                  ],
                  const SizedBox(height: 30),
                  AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOut,
                    layoutBuilder: (currentChild, previousChildren) =>
                        currentChild ?? const SizedBox.shrink(),
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: _stepFields(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _RegistrationProgressLabel extends StatelessWidget {
  const _RegistrationProgressLabel();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: 10),
        Flexible(child: Text('Creando cuenta…')),
      ],
    ),
  );
}
