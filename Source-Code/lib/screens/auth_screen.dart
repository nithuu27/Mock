import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../widgets/mealmatrix_brand.dart';

enum AuthMode { login, register, forgot, verify, reset }

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authService,
    required this.onAuthenticated,
  });

  final AuthService authService;
  final ValueChanged<AuthSession> onAuthenticated;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  final _codeController = TextEditingController();
  AuthMode _mode = AuthMode.login;
  bool _passwordVisible = false;
  bool _confirmationVisible = false;
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String get _title {
    switch (_mode) {
      case AuthMode.login:
        return 'Welcome back';
      case AuthMode.register:
        return 'Create admin account';
      case AuthMode.forgot:
        return 'Reset your password';
      case AuthMode.verify:
        return 'Verify account';
      case AuthMode.reset:
        return 'Choose a new password';
    }
  }

  void _setMode(AuthMode mode) {
    setState(() {
      _mode = mode;
      _message = null;
      _codeController.clear();
      _passwordController.clear();
      _confirmationController.clear();
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      switch (_mode) {
        case AuthMode.login:
          final session = await widget.authService.login(
            email: _emailController.text,
            password: _passwordController.text,
          );
          widget.onAuthenticated(session);
        case AuthMode.register:
          final code = await widget.authService.register(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            confirmation: _confirmationController.text,
          );
          setState(() {
            _mode = AuthMode.verify;
            _message =
                'Demo verification code: $code\nEnter it below to activate your account.';
          });
        case AuthMode.forgot:
          final code =
              await widget.authService.requestPasswordReset(_emailController.text);
          setState(() {
            _mode = AuthMode.reset;
            _codeController.text = code;
            _message =
                'Demo reset code: $code\nThis code expires in 15 minutes.';
          });
        case AuthMode.verify:
          await widget.authService.verifyAccount(
            email: _emailController.text,
            code: _codeController.text,
          );
          setState(() {
            _mode = AuthMode.login;
            _message = 'Account verified. Sign in to continue.';
            _passwordController.clear();
            _codeController.clear();
          });
        case AuthMode.reset:
          await widget.authService.resetPassword(
            email: _emailController.text,
            code: _codeController.text,
            password: _passwordController.text,
            confirmation: _confirmationController.text,
          );
          setState(() {
            _mode = AuthMode.login;
            _message = 'Password updated. Sign in with your new password.';
            _passwordController.clear();
            _confirmationController.clear();
            _codeController.clear();
          });
      }
    } on AuthException catch (error) {
      setState(() => _message = error.message);
    } catch (_) {
      setState(() => _message =
          'Unable to complete the request. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _actionLabel() {
    switch (_mode) {
      case AuthMode.login:
        return 'Sign in';
      case AuthMode.register:
        return 'Create account';
      case AuthMode.forgot:
        return 'Send reset code';
      case AuthMode.verify:
        return 'Verify account';
      case AuthMode.reset:
        return 'Update password';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final strength = AuthService.passwordStrength(_passwordController.text);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const MealMatrixBrand(
                      iconSize: 42,
                      titleSize: 26,
                      showTagline: false,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Plan together. Eat better. Waste less.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 24),
                    if (_mode == AuthMode.register)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final name = value?.trim() ?? '';
                            if (name.length < 2) {
                              return 'Enter your full name.';
                            }
                            if (name.length > 60) {
                              return 'Name must be 60 characters or fewer.';
                            }
                            return null;
                          },
                        ),
                      ),
                    if (_mode != AuthMode.verify && _mode != AuthMode.reset)
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Email address',
                          prefixIcon: Icon(Icons.email_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          try {
                            AuthService.validateEmail(value ?? '');
                            return null;
                          } on AuthException catch (error) {
                            return error.message;
                          }
                        },
                      ),
                    if (_mode == AuthMode.verify || _mode == AuthMode.reset)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              (value?.trim().isEmpty ?? true)
                                  ? 'Enter your email address.'
                                  : null,
                        ),
                      ),
                    if (_mode == AuthMode.verify ||
                        _mode == AuthMode.reset)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: TextFormField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(
                            labelText: '6-digit code',
                            prefixIcon: Icon(Icons.pin_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value?.length == 6
                                  ? null
                                  : 'Enter the 6-digit code.',
                        ),
                      ),
                    if (_mode == AuthMode.login ||
                        _mode == AuthMode.register ||
                        _mode == AuthMode.reset)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _passwordController,
                              obscureText: !_passwordVisible,
                              autofillHints: const [AutofillHints.password],
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon:
                                    const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  tooltip: _passwordVisible
                                      ? 'Hide password'
                                      : 'Show password',
                                  onPressed: () => setState(() =>
                                      _passwordVisible =
                                          !_passwordVisible),
                                  icon: Icon(_passwordVisible
                                      ? Icons.visibility_off
                                      : Icons.visibility),
                                ),
                              ),
                              validator: (value) {
                                if (_mode == AuthMode.login) {
                                  return (value?.isEmpty ?? true)
                                      ? 'Enter your password.'
                                      : null;
                                }
                                try {
                                  AuthService.validatePassword(value ?? '');
                                  return null;
                                } on AuthException catch (error) {
                                  return error.message;
                                }
                              },
                            ),
                            if (_mode != AuthMode.login) ...[
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: strength / 4,
                                minHeight: 6,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Password strength: ${['Weak', 'Weak', 'Fair', 'Good', 'Strong'][strength]}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (_mode == AuthMode.register ||
                        _mode == AuthMode.reset)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: TextFormField(
                          controller: _confirmationController,
                          obscureText: !_confirmationVisible,
                          decoration: InputDecoration(
                            labelText: 'Confirm password',
                            prefixIcon: const Icon(Icons.lock_reset),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() =>
                                  _confirmationVisible =
                                      !_confirmationVisible),
                              icon: Icon(_confirmationVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                            ),
                          ),
                          validator: (value) =>
                              value == _passwordController.text
                                  ? null
                                  : 'Passwords do not match.',
                        ),
                      ),
                    if (_message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _message!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_actionLabel()),
                      ),
                    ),
                    if (_mode == AuthMode.login)
                      TextButton(
                        onPressed: () => _setMode(AuthMode.forgot),
                        child: const Text('Forgot password?'),
                      ),
                    if (_mode == AuthMode.login)
                      TextButton(
                        onPressed: () => _setMode(AuthMode.register),
                        child: const Text('Create an admin account'),
                      ),
                    if (_mode != AuthMode.login)
                      TextButton(
                        onPressed: () => _setMode(AuthMode.login),
                        child: const Text('Back to sign in'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
