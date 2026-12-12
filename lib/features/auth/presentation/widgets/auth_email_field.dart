import 'package:flutter/material.dart';

import 'package:cekgizi/core/constants/app_strings.dart';

/// Field email standar untuk Masuk/Daftar: autofill email, keyboard yang
/// tepat, dan error inline dari tema aplikasi.
class AuthEmailField extends StatelessWidget {
  const AuthEmailField({
    super.key,
    required this.controller,
    this.focusNode,
    this.enabled = true,
    this.errorText,
    this.onSubmitted,
    this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool enabled;
  final bool autofocus;
  final String? errorText;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('auth-email-field'),
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      autofocus: autofocus,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: AppStrings.accountLinkEmailLabel,
        hintText: AppStrings.accountLinkEmailHint,
        prefixIcon: const Icon(Icons.mail_outline_rounded),
        errorText: errorText,
      ),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );
  }
}
