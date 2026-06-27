import 'dart:async';
import 'package:amplify_flutter/amplify_flutter.dart';

class AuthService {
  static Future<SignInResult> signInWithEmail(String email, String password) =>
      Amplify.Auth.signIn(
          username: email.toLowerCase().trim(), password: password);

  static Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phoneNumber,
    required String birthdate,
    required String gender,
  }) =>
      Amplify.Auth.signUp(
        username: email.toLowerCase().trim(),
        password: password,
        options: SignUpOptions(userAttributes: {
          CognitoUserAttributeKey.email: email.toLowerCase().trim(),
          CognitoUserAttributeKey.name: name,
          CognitoUserAttributeKey.phoneNumber: phoneNumber,
          CognitoUserAttributeKey.birthdate: birthdate,
          CognitoUserAttributeKey.gender: gender,
        }),
      );

  static Future<SignUpResult> confirmSignUp(String email, String code) =>
      Amplify.Auth.confirmSignUp(
          username: email.toLowerCase().trim(), confirmationCode: code);

  static Future<SignInResult> signInWithGoogle() =>
      Amplify.Auth.signInWithWebUI(provider: AuthProvider.google);

  static Future<SignOutResult> signOut() => Amplify.Auth.signOut();

  static Future<void> resetPassword(String email) =>
      Amplify.Auth.resetPassword(username: email.toLowerCase().trim());

  static Future<AuthUser?> get currentUser async {
    try {
      return await Amplify.Auth.getCurrentUser();
    } on AuthException {
      return null;
    }
  }

  static Future<bool> get isAuthenticated async {
    try {
      final session = await Amplify.Auth.fetchAuthSession();
      return session.isSignedIn;
    } catch (_) {
      return false;
    }
  }

  static Stream<AuthHubEvent> get authHubEvents {
    final controller = StreamController<AuthHubEvent>.broadcast();
    Amplify.Hub.listen(HubChannel.Auth, (event) {
      if (!controller.isClosed) {
        controller.add(event);
      }
    });
    return controller.stream;
  }

  /// Returns the email of the current user (Cognito uses email as username).
  static Future<String?> getCurrentUserEmail() async {
    try {
      final user = await Amplify.Auth.getCurrentUser();
      return user.username;
    } on AuthException {
      return null;
    }
  }
}
