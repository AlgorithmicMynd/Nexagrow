import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../core/services/auth_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? redirectTo;
  const LoginScreen({super.key, this.redirectTo});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _forgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Enter your email address first, then tap Forgot Password.'),
            backgroundColor: AppColors.error),
      );
      return;
    }
    try {
      await AuthService.resetPassword(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Password reset email sent! Check your inbox.'),
            backgroundColor: AppColors.success),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  String _parseAuthError(String error) {
    if (error.contains('NotAuthorizedException')) {
      return 'Incorrect email or password. Please try again.';
    } else if (error.contains('UserNotFoundException')) {
      return 'No account found with this email.';
    } else if (error.contains('UserNotConfirmedException')) {
      return 'Please verify your email before logging in.';
    } else if (error.contains('LimitExceededException')) {
      return 'Too many attempts. Please try again later.';
    } else if (error.contains('InvalidParameterException')) {
      return 'Password must be at least 8 characters with numbers/symbols.';
    }
    return 'Login failed. Please check your credentials.';
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    // Perform sign in
    final result = await ref
        .read(authNotifierProvider.notifier)
        .signIn(_emailCtrl.text.trim(), _passwordCtrl.text);

    // Check state AFTER the await
    final state = ref.read(authNotifierProvider);

    if (state.hasError) {
      if (!mounted) return;
      final errorStr = state.error.toString();

      if (errorStr.contains('UserNotConfirmedException')) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Please verify your email before logging in.'),
            backgroundColor: AppColors.warning));
        context.go('/verify-email?email=${_emailCtrl.text.trim()}');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_parseAuthError(errorStr)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } else if (!state.isLoading && result != null) {
      if (!mounted) return;
      
      if (result.isSignedIn) {
        // If fully signed in, redirect
        context.go(widget.redirectTo ?? '/');
      } else {
        // If an additional step is required (e.g. password reset or MFA)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Additional step required: ${result.nextStep.signInStep.name}'),
            backgroundColor: AppColors.warning,
            duration: const Duration(seconds: 4)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/NG.png', height: 40),
                    const SizedBox(width: 12),
                    Image.asset('assets/images/Brand_name.png', height: 40),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(AppStrings.login,
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Text('Welcome back to ${AppStrings.appName}',
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 36),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: AppStrings.email,
                      prefixIcon: Icon(Icons.email_outlined),
                      hintText: 'example@gmail.com'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email address';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: AppStrings.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                        icon: Icon(_obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword)),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 8)
                      return 'Password must be at least 8 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                        onPressed: _forgotPassword,
                        child: const Text(AppStrings.forgotPassword))),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: isLoading ? null : _signIn,
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text(AppStrings.login),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => ref
                          .read(authNotifierProvider.notifier)
                          .signInWithGoogle(),
                  icon: const Icon(Icons.g_mobiledata, size: 24),
                  label: const Text(AppStrings.loginWithGoogle),
                ),
                const SizedBox(height: 24),
                Center(
                    child: TextButton(
                        onPressed: () => context.go('/register'),
                        child: const Text(AppStrings.dontHaveAccount))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
