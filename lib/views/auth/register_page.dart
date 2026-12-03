import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import 'auth_form.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() => _isLoading = true);
    final appState = context.read<AppStateProvider>();
    final email = _emailController.text;
    final password = _passwordController.text;
    final error = await appState.register(_nameController.text, email, password) ??
        await appState.login(email, password);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _isLoading = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: AuthForm(
        title: 'Create your account',
        error: _error,
        isLoading: _isLoading,
        action: 'Create account',
        onSubmit: _handleRegister,
        fields: [
          AuthField(label: 'Name', controller: _nameController, autofillHint: AutofillHints.name),
          AuthField(
            label: 'Email',
            controller: _emailController,
            autofillHint: AutofillHints.email,
            keyboardType: TextInputType.emailAddress,
          ),
          AuthField(
            label: 'Password',
            helper: 'At least 6 characters',
            controller: _passwordController,
            autofillHint: AutofillHints.newPassword,
            isPassword: true,
            onSubmit: _handleRegister,
          ),
        ],
      ),
    );
  }
}
