import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/auth_service.dart';

// Stream of Amplify auth hub events — triggers reactive rebuilds on sign-in/out
final authHubProvider = StreamProvider<AuthHubEvent>((ref) {
  return AuthService.authHubEvents;
});

// Current Amplify user — rebuilds whenever auth state changes
final currentUserProvider = FutureProvider<AuthUser?>((ref) async {
  ref.watch(authHubProvider);
  return AuthService.currentUser;
});

// Whether the user is signed in — rebuilds whenever auth state changes
final isAuthenticatedProvider = FutureProvider<bool>((ref) async {
  ref.watch(authHubProvider);
  return AuthService.isAuthenticated;
});

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier() : super(const AsyncValue.data(null));

  Future<SignInResult?> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final result = await AuthService.signInWithEmail(email, password);
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String phoneNumber,
    required String birthdate,
    required String gender,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async => AuthService.signUpWithEmail(
          email: email,
          password: password,
          name: name,
          phoneNumber: phoneNumber,
          birthdate: birthdate,
          gender: gender,
        ));
  }

  Future<void> confirmSignUp(String email, String code) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
        () async => AuthService.confirmSignUp(email, code));
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async => AuthService.signInWithGoogle());
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async => AuthService.signOut());
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>(
        (ref) => AuthNotifier());
