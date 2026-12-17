// matrixsphere/apps/shop_sphere/lib/navigations/app_router.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'package:matrix_sphere/navigations/app_navigator.dart';
import 'package:matrix_sphere/navigations/app_routes.dart';
import 'package:matrix_sphere/navigations/context_navigation.dart';
import 'package:matrix_sphere/navigations/refresh_stream.dart';
import 'package:matrix_sphere/navigations/shell_route.dart';
import 'app_branches.dart';
import 'auth_routes.dart';
import 'fullscreen_routes.dart';
import 'package:shop_sphere/navigations/shop_role_guard.dart';


final Logger logger = Logger();
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class _ShopAccessNotifier extends ChangeNotifier {
  final ShopRoleGuard _guard;

  String? _checkedUid;
  bool? _isAllowed;
  bool _isChecking = false;
  String? _rejectMessage;

  _ShopAccessNotifier({ShopRoleGuard? guard})
      : _guard = guard ?? ShopRoleGuard();

  bool? allowanceFor(String uid) => _checkedUid == uid ? _isAllowed : null;
  bool isCheckingFor(String uid) => _isChecking && _checkedUid == uid;
  String? get rejectMessage => _rejectMessage;

  void reset() {
    final hadState = _checkedUid != null ||
        _isAllowed != null ||
        _isChecking ||
        _rejectMessage != null;
    _checkedUid = null;
    _isAllowed = null;
    _isChecking = false;
    _rejectMessage = null;
    if (hadState) notifyListeners();
  }

  Future<void> verify(String uid) async {
    if (_isChecking && _checkedUid == uid) return;
    _isChecking = true;
    _checkedUid = uid;
    _rejectMessage = null;

    try {
      final allowed = await _guard.verifyShopAccess(
        onRejected: (msg) {
          _rejectMessage = msg;
          logger.w('Akses toko ditolak untuk $uid: $msg');
        },
      );
      _isAllowed = allowed;
    } catch (e, stack) {
      logger.e(
        'Gagal memverifikasi akses toko: $e',
        error: e,
        stackTrace: stack,
      );
      _isAllowed = false;
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }
}

final _ShopAccessNotifier _shopAccessNotifier = _ShopAccessNotifier();

String? consumeShopRejectMessage() {
  final msg = _shopAccessNotifier._rejectMessage;
  _shopAccessNotifier._rejectMessage = null;
  return msg;
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  debugLogDiagnostics: true,
  navigatorKey: rootNavigatorKey,
  refreshListenable: Listenable.merge([
    RefreshStream(FirebaseAuth.instance.authStateChanges()),
    _shopAccessNotifier,
  ]),
  redirect: (BuildContext context, GoRouterState state) {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final String location = state.matchedLocation;
    final bool isAuthRoute = location == AppRoutes.login ||
        location == AppRoutes.loginOption ||
        location == AppRoutes.userRegistration;

    logger.i(
      '--- SHOP REDIRECT --- LoggedIn: ${currentUser != null} | Location: $location',
    );

    if (currentUser == null) {
      _shopAccessNotifier.reset();
      return null;
    }

    final String uid = currentUser.uid;
    final bool? allowed = _shopAccessNotifier.allowanceFor(uid);
    logger.i('ShopAccess for $uid -> allowed: $allowed');

    if (allowed == null) {
      if (!_shopAccessNotifier.isCheckingFor(uid)) {
        _shopAccessNotifier.verify(uid);
      }
      return null;
    }

    if (!allowed) {
      if (location != AppRoutes.userRegistration) {
        return AppRoutes.userRegistration;
      }
      return null;
    }

    if (isAuthRoute) {
      return AppRoutes.home;
    }

    return null;
  },
  errorBuilder: (BuildContext context, GoRouterState state) {
    return Scaffold(
      appBar: AppBar(title: const Text('Halaman Tidak Ditemukan')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Oops! Terjadi kesalahan navigasi.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Path yang error: ${state.uri.toString()}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => context.goToHome(),
                child: const Text('Kembali ke Home'),
              ),
            ],
          ),
        ),
      ),
    );
  },
  routes: [
    ...authRoutes(rootNavigatorKey: rootNavigatorKey),
    shellRoute(
      shellBuilder: (context, state, navigationShell) {
        return AppNavigator(navigationShell: navigationShell);
      },
      branches: appBranches,
    ),
    ...shopFullScreen(rootNavigatorKey: rootNavigatorKey),
    //...fullScreen(rootNavigatorKey: rootNavigatorKey),
  ],
);