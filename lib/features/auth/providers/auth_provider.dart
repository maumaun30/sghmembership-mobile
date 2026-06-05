import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_storage.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({required this.status, this.memberName});

  final AuthStatus status;
  final String? memberName;

  const AuthState.unknown() : status = AuthStatus.unknown, memberName = null;

  AuthState copyWith({AuthStatus? status, String? memberName}) =>
      AuthState(status: status ?? this.status, memberName: memberName ?? this.memberName);
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _bootstrap();
    return const AuthState.unknown();
  }

  Future<void> _bootstrap() async {
    final hasToken = await SecureStorage.instance.hasToken();
    state = AuthState(
      status: hasToken ? AuthStatus.authenticated : AuthStatus.unauthenticated,
    );
  }

  /// Called after a successful OTP verification.
  void onAuthenticated(String? memberName) {
    state = AuthState(status: AuthStatus.authenticated, memberName: memberName);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Triggered by the Dio 401 hook — forces a return to sign-in.
  Future<void> forceSignOut() async {
    await SecureStorage.instance.clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
