import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_text_field.dart';
import 'auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authControllerProvider.notifier).register(
          email: _emailController.text,
          password: _passwordController.text,
          displayName: _displayNameController.text,
          username: _usernameController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: LokaSpacing.lg,
              vertical: LokaSpacing.md,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Join LOKA',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: LokaSpacing.xs),
                  Text(
                    'Create your profile and unique LOKA identifier to connect with friends and emergency contacts.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: LokaSpacing.lg),
                  LokaCard(
                    padding: const EdgeInsets.all(LokaSpacing.lg),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (authState.errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(LokaSpacing.sm),
                              decoration: BoxDecoration(
                                color: LokaColors.emergencySoft,
                                borderRadius:
                                    BorderRadius.circular(LokaSpacing.radiusSm),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 18,
                                    color: LokaColors.emergency,
                                  ),
                                  const SizedBox(width: LokaSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      authState.errorMessage!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: LokaColors.emergency,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: LokaSpacing.md),
                          ],
                          LokaTextField(
                            controller: _displayNameController,
                            label: 'Display Name',
                            hintText: 'Alya Pratama',
                            prefixIcon: Icons.badge_outlined,
                            textInputAction: TextInputAction.next,
                            validator: LokaValidators.displayName,
                          ),
                          const SizedBox(height: LokaSpacing.md),
                          LokaTextField(
                            controller: _usernameController,
                            label: 'Username',
                            hintText: 'alya_pratama',
                            prefixIcon: Icons.alternate_email_rounded,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            validator: LokaValidators.username,
                          ),
                          const SizedBox(height: LokaSpacing.md),
                          LokaTextField(
                            controller: _emailController,
                            label: 'Email',
                            hintText: 'you@example.com',
                            prefixIcon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            validator: LokaValidators.email,
                          ),
                          const SizedBox(height: LokaSpacing.md),
                          LokaTextField(
                            controller: _passwordController,
                            label: 'Password',
                            hintText: '8+ chars with letters and numbers',
                            prefixIcon: Icons.lock_outline_rounded,
                            isPassword: true,
                            textInputAction: TextInputAction.next,
                            validator: LokaValidators.password,
                          ),
                          const SizedBox(height: LokaSpacing.md),
                          LokaTextField(
                            controller: _confirmPasswordController,
                            label: 'Confirm Password',
                            hintText: 'Re-enter your password',
                            prefixIcon: Icons.verified_user_outlined,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            validator: (value) => LokaValidators.confirmPassword(
                              value,
                              _passwordController.text,
                            ),
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: LokaSpacing.lg),
                          LokaButton(
                            label: 'Create Account',
                            isLoading: authState.isSubmitting,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: LokaSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed:
                            authState.isSubmitting ? null : () => context.pop(),
                        child: const Text('Sign In'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
