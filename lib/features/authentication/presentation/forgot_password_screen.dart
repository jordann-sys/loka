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

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(_emailController.text);
    if (ok && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reset Password'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LokaSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: LokaCard(
                padding: const EdgeInsets.all(LokaSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Recover access',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: LokaSpacing.xs),
                      Text(
                        'Enter the email linked to your LOKA account. Once Firebase Auth is configured in Phase 2, a reset link will be sent directly to your inbox.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: LokaSpacing.lg),
                      if (authState.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(LokaSpacing.sm),
                          decoration: BoxDecoration(
                            color: LokaColors.emergencySoft,
                            borderRadius:
                                BorderRadius.circular(LokaSpacing.radiusSm),
                          ),
                          child: Text(
                            authState.errorMessage!,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: LokaColors.emergency,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ),
                        const SizedBox(height: LokaSpacing.md),
                      ],
                      LokaTextField(
                        controller: _emailController,
                        label: 'Account Email',
                        hintText: 'you@example.com',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autocorrect: false,
                        validator: LokaValidators.email,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: LokaSpacing.lg),
                      LokaButton(
                        label: 'Verify Email',
                        isLoading: authState.isSubmitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
