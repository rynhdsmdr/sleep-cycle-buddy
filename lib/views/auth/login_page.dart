import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import 'auth_form.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() => _isLoading = true);
    final error = await context.read<AppStateProvider>().login(
      _emailController.text,
      _passwordController.text,
    );
    // A successful login has already replaced this page.
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthForm(
        title: 'Log in to SleepCycle Buddy',
        error: _error,
        isLoading: _isLoading,
        action: 'Log in',
        onSubmit: _handleLogin,
        fields: [
          AuthField(
            label: 'Email',
            controller: _emailController,
            autofillHint: AutofillHints.email,
            keyboardType: TextInputType.emailAddress,
          ),
          AuthField(
            label: 'Password',
            controller: _passwordController,
            autofillHint: AutofillHints.password,
            isPassword: true,
            onSubmit: _handleLogin,
          ),
        ],
        footer: TextButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
          child: const Text('Create an account'),
        ),
      ),
    );
  }
}
