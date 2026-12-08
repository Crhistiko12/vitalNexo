import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../viewmodel/auth_viewmodel.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.onSubmit,
    required this.onForgotPassword,
    required this.onContinueAsGuest,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;
  final VoidCallback onContinueAsGuest;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Widget build(BuildContext context) {
    final AuthViewModel viewModel = context.watch<AuthViewModel>();
    final bool isLoading = viewModel.isLoading;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: emailController,
            labelText: AppConstants.emailLabel,
            hintText: AppConstants.emailHint,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            enabled: !isLoading,
            prefixIcon: Icons.alternate_email_rounded,
            onChanged: viewModel.onEmailChanged,
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: passwordController,
            labelText: AppConstants.passwordLabel,
            hintText: AppConstants.passwordHint,
            obscureText: viewModel.obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            enabled: !isLoading,
            prefixIcon: Icons.lock_outline_rounded,
            onChanged: viewModel.onPasswordChanged,
            onToggleObscure: viewModel.togglePasswordVisibility,
            onFieldSubmitted: (_) => onSubmit(),
            validator: _validatePassword,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: isLoading ? null : onForgotPassword,
              child: const Text(AppConstants.forgotPassword),
            ),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: AppConstants.loginButton,
            isLoading: isLoading,
            onPressed: onSubmit,
            semanticsLabel: AppConstants.loginButton,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  AppConstants.orDivider,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.warmGray),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 24),
          SecondaryButton(
            label: AppConstants.continueAsGuest,
            icon: Icons.person_outline_rounded,
            onPressed: isLoading ? null : onContinueAsGuest,
            semanticsLabel: AppConstants.continueAsGuest,
          ),
        ],
      ),
    );
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';

    if (email.isEmpty) {
      return AppConstants.emailRequired;
    }
    if (!_emailPattern.hasMatch(email)) {
      return AppConstants.emailInvalid;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';

    if (password.isEmpty) {
      return AppConstants.passwordRequired;
    }
    if (password.length < 6) {
      return AppConstants.passwordTooShort;
    }
    return null;
  }
}
