import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

/// The frame that the login and register pages share.
class AuthForm extends StatelessWidget {
  final String title;
  final String? error;
  final bool isLoading;
  final String action;
  final VoidCallback onSubmit;
  final List<Widget> fields;
  final Widget? footer;

  const AuthForm({
    super.key,
    required this.title,
    required this.error,
    required this.isLoading,
    required this.action,
    required this.onSubmit,
    required this.fields,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The moon sits right of centre in its icon box; this lines it up with the title.
                  Transform.translate(
                    offset: const Offset(-9, 0),
                    child: const Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(Icons.nightlight_round, color: AppColors.accentGold, size: 44),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(header: true, child: Text(title, style: text.headlineMedium)),
                  const SizedBox(height: 28),
                  for (final field in fields) ...[field, const SizedBox(height: 20)],
                  if (error != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(error!, style: text.bodyMedium!.copyWith(color: AppColors.danger)),
                    ),
                    const SizedBox(height: 20),
                  ],
                  FilledButton(
                    onPressed: isLoading ? null : onSubmit,
                    child: isLoading
                        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(action),
                  ),
                  if (footer != null) ...[const SizedBox(height: 12), footer!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthField extends StatefulWidget {
  final String label;
  final String? helper;
  final TextEditingController controller;
  final String autofillHint;
  final TextInputType? keyboardType;
  final bool isPassword;

  /// Set on the last field, so that Enter sends the form.
  final VoidCallback? onSubmit;

  const AuthField({
    super.key,
    required this.label,
    this.helper,
    required this.controller,
    required this.autofillHint,
    this.keyboardType,
    this.isPassword = false,
    this.onSubmit,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  late bool _obscure = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      keyboardType: widget.keyboardType,
      autofillHints: [widget.autofillHint],
      textInputAction: widget.onSubmit == null ? TextInputAction.next : TextInputAction.done,
      onSubmitted: widget.onSubmit == null ? null : (_) => widget.onSubmit!(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
    );
  }
}
