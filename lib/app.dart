import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'bloc/auth_bloc.dart';
import 'data/auth_repository.dart';
import 'go_router_refresh_stream.dart';

class WalletApp extends StatefulWidget {
  const WalletApp({super.key, required this.repository});
  final AuthRepository repository;

  @override
  State<WalletApp> createState() => _WalletAppState();
}

class _WalletAppState extends State<WalletApp> {
  late final AuthBloc _authBloc;
  late final GoRouterRefreshStream _refresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(widget.repository)..add(const AuthStarted());
    _refresh = GoRouterRefreshStream(_authBloc.stream);
    _router = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _refresh,
      redirect: (context, state) => _redirect(_authBloc.state, state.matchedLocation),
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          name: AppRoutes.splashName,
          builder: (_, __) => const SplashPage(),
        ),
        GoRoute(
          name: AppRoutes.loginName,
          path: AppRoutes.login,
          builder: (_, __) => const LoginPage(registering: false),
        ),
        GoRoute(
          name: AppRoutes.registerName,
          path: AppRoutes.register,
          builder: (_, __) => const LoginPage(registering: true),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => WalletShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: AppRoutes.homeName,
                  path: AppRoutes.home,
                  builder: (_, __) => const WalletHome(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: AppRoutes.profileName,
                  path: AppRoutes.profile,
                  builder: (_, __) => const ProfilePage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          name: AppRoutes.movementDetailName,
          path: AppRoutes.movementDetail,
          builder: (_, state) => MovementDetailPage(
            id: state.pathParameters['id'] ?? '',
          ),
        ),
      ],
      errorBuilder: (_, state) => RouteErrorPage(
        error: state.error?.toString() ?? 'La ruta solicitada no existe.',
      ),
    );
  }

  String? _redirect(AuthState auth, String location) {
    final isSplash = location == AppRoutes.splash;
    final isAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;

    if (auth is AuthInitial) {
      return isSplash ? null : AppRoutes.splash;
    }
    if (auth is AuthLoading) return null;
    if (auth is AuthAuthenticated) {
      return (isSplash || isAuthPage) ? AppRoutes.home : null;
    }
    if (auth is AuthUnauthenticated) {
      return isAuthPage ? null : AppRoutes.login;
    }
    return null;
  }

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepositoryProvider<AuthRepository>.value(
        value: widget.repository,
        child: BlocProvider<AuthBloc>.value(
          value: _authBloc,
          child: MaterialApp.router(
            title: 'Wallet UNSAAC',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xff7b2638),
              ),
              useMaterial3: true,
            ),
            routerConfig: _router,
          ),
        ),
      );
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 36,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Wallet UNSAAC',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 12),
            Text(
              'Preparando tu sesión...',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.registering});
  final bool registering;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    setState(() => error = null);
    if (!email.text.trim().contains('@')) {
      setState(() => error = 'Ingresa un correo válido.');
      return;
    }
    if (password.text.length < 6) {
      setState(() => error = 'La contraseña debe tener al menos 6 caracteres.');
      return;
    }
    final bloc = context.read<AuthBloc>();
    if (widget.registering) {
      bloc.add(AuthRegisterRequested(email.text.trim(), password.text));
    } else {
      bloc.add(AuthLoginRequested(email.text.trim(), password.text));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: BlocListener<AuthBloc, AuthState>(
                    listener: (context, state) {
                      if (state is AuthUnauthenticated && state.message != null) {
                        setState(() => error = state.message);
                      }
                    },
                    child: BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        final busy = state is AuthLoading;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Icon(
                              Icons.account_balance_wallet,
                              color: Color(0xff7b2638),
                              size: 58,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Wallet UNSAAC',
                              style: Theme.of(context).textTheme.headlineMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.registering ? 'Crear cuenta' : 'Inicia sesión',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            TextField(
                              controller: email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Correo electrónico',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.email),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: password,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Contraseña (mínimo 6 caracteres)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.lock),
                              ),
                            ),
                            if (error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  error!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: busy ? null : submit,
                              child: busy
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      widget.registering
                                          ? 'Registrarme'
                                          : 'Ingresar',
                                    ),
                            ),
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => context.pushNamed(
                                        widget.registering
                                            ? AppRoutes.loginName
                                            : AppRoutes.registerName,
                                      ),
                              child: Text(
                                widget.registering
                                    ? 'Ya tengo cuenta · Inicia sesión'
                                    : 'Crear una cuenta nueva',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class WalletShell extends StatelessWidget {
  const WalletShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet_rounded),
              label: 'Billetera',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Perfil',
            ),
          ],
        ),
      );
}

class WalletHome extends StatelessWidget {
  const WalletHome({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final user = state is AuthAuthenticated ? state.user : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet UNSAAC')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo disponible'),
                  const SizedBox(height: 6),
                  Text(
                    'S/ 1,250.00',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text('Bienvenido, ${user?.label ?? 'Estudiante UNSAAC'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Movimientos recientes',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.south_west_rounded),
              ),
              title: const Text('Sueldo de prácticas'),
              subtitle: const Text('Ingreso · tx-001'),
              trailing: const Text('+ S/ 1,250.00'),
              onTap: () => context.pushNamed(
                AppRoutes.movementDetailName,
                pathParameters: {'id': 'tx-001'},
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final user = state is AuthAuthenticated ? state.user : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Perfil',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    child: Text(
                      user?.initial ?? '?',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Estudiante UNSAAC',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(user?.email ?? 'Sesión no disponible'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            key: const Key('profile_logout'),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cerrar sesión'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}

class MovementDetailPage extends StatelessWidget {
  const MovementDetailPage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final isDemo = id == 'tx-001';
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detalle del movimiento',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isDemo ? 'Sueldo de prácticas' : 'Movimiento $id',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text('Identificador: $id'),
              const SizedBox(height: 8),
              Text('Ruta: /movement/$id'),
              const SizedBox(height: 20),
              FilledButton.tonal(
                onPressed: () => context.pop(),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RouteErrorPage extends StatelessWidget {
  const RouteErrorPage({super.key, required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ruta no encontrada')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.explore_off_outlined, size: 64, color: scheme.error),
                const SizedBox(height: 16),
                Text(
                  'No pudimos abrir esta pantalla',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'La dirección no existe o ya no está disponible. '
                  'Puedes volver al inicio de la billetera.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  error,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('route_error_home'),
                  onPressed: () => context.go(AppRoutes.home),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Volver al inicio'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go(AppRoutes.login),
                  child: const Text('Ir al acceso'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
