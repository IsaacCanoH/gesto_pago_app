import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/network/api_client.dart';
import '../core/network/authenticated_api_client.dart';
import '../features/accounts/data/accounts_repository.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/customer_profile_repository.dart';
import '../features/auth/data/models/auth_session.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/view_models/session_view_model.dart';
import '../features/catalog/data/catalog_repository.dart';
import '../features/history/data/history_repository.dart';
import '../features/purchases/data/purchases_repository.dart';
import '../features/registration/data/registration_repository.dart';

import 'desktop/desktop_scope.dart';
import '../core/ui/service_images.dart';
import 'desktop/desktop_theme.dart';
import 'shell.dart';
import 'theme.dart';

class GestoPagoApp extends StatefulWidget {
  const GestoPagoApp({
    super.key,
    this.authRepository,
    this.customerProfileRepository,
    this.catalogRepository,
    this.registrationRepository,
    this.accountsRepository,
    this.historyRepository,
    this.purchasesRepository,
  });
  final AccountsRepository? accountsRepository;
  final HistoryRepository? historyRepository;
  final PurchasesRepository? purchasesRepository;
  final AuthRepository? authRepository;
  final CustomerProfileRepository? customerProfileRepository;
  final CatalogRepository? catalogRepository;
  final RegistrationRepository? registrationRepository;

  @override
  State<GestoPagoApp> createState() => _GestoPagoAppState();
}

class _GestoPagoAppState extends State<GestoPagoApp>
    with WidgetsBindingObserver {
  String? _sessionEmail;
  String? _customerName;
  final _loginNavigator = GlobalKey<NavigatorState>();
  final _navigator = GlobalKey<NavigatorState>();
  final _images = ValueNotifier<Map<String, int>>(const {});
  final _tab = ValueNotifier<int>(0);
  late final client = ApiClient(ApiConfig.baseUrl);
  late final repository =
      widget.authRepository ?? AuthRepository(client, useAuthenticator: true);
  late final registration =
      widget.registrationRepository ?? RegistrationRepository(client);
  late final sessions = SessionViewModel(repository);
  late final authenticated = AuthenticatedApiClient(
    client,
    sessions.tokenForRequest,
    sessions.reject,
  );
  late final profiles =
      widget.customerProfileRepository ??
      CustomerProfileRepository(authenticated);
  late final catalog =
      widget.catalogRepository ?? CatalogRepository(authenticated);
  late final history =
      widget.historyRepository ?? HistoryRepository(authenticated);
  late final accounts =
      widget.accountsRepository ?? AccountsRepository(authenticated);
  late final purchases =
      widget.purchasesRepository ?? PurchasesRepository(authenticated);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null) {
      sessions.setForeground(lifecycle == AppLifecycleState.resumed);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    sessions.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    sessions.dispose();
    _tab.dispose();
    _images.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _selectTab(int index) {
    if (sessions.closing) return;
    _navigator.currentState?.popUntil((route) => route.isFirst);
    _tab.value = index;
  }

  void _startSession(AuthSession session) {
    _tab.value = 0;
    _images.value = const {};
    _customerName = null;
    sessions.start(session);
    final email = _sessionEmail;
    if (email != null) {
      unawaited(_loadCustomerName(email, session.token));
    }
  }

  Future<void> _loadCustomerName(String email, String token) async {
    String? name;
    try {
      name = await profiles.loadName(email, token);
    } on ApiException {
      name = null;
    }
    if (mounted && sessions.initialToken == token) {
      setState(() => _customerName = name);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: sessions,
    builder: (context, child) => MaterialApp(
      key: ValueKey(sessions.current == null ? 'login' : 'session'),
      navigatorKey: sessions.current == null ? _loginNavigator : _navigator,
      title: 'Gesto Pago',
      debugShowCheckedModeBanner: false,
      theme: kIsWeb ? desktopTheme() : gestoPagoTheme(),
      builder: (context, child) {
        if (sessions.current == null) return child!;
        return ServiceImages(
          images: _images,
          child: kIsWeb
              ? DesktopScope(
                  tab: _tab,
                  onSelect: _selectTab,
                  onLogout: sessions.signOut,
                  closing: sessions.closing,
                  customerName: _customerName,
                  logoutError: sessions.logoutError,
                  child: child!,
                )
              : child!,
        );
      },
      home: sessions.current != null
          ? AppShell(
              desktopTab: _tab,
              customerName: _customerName,
              catalogRepository: catalog,
              accountsRepository: accounts,
              historyRepository: history,
              purchasesRepository: purchases,
              token: sessions.initialToken!,
              onExit: () => sessions.clear(),
              onLogout: sessions.signOut,
              closingSession: sessions.closing,
              logoutError: sessions.logoutError,
            )
          : LoginPage(
              repository: repository,
              registrationRepository: registration,
              onEmailVerified: (email) => _sessionEmail = email,
              onSignedIn: _startSession,
              sessionMessage: sessions.notice,
              initialEmail: _sessionEmail ?? '',
            ),
    ),
  );
}
