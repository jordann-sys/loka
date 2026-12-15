import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/loka_colors.dart';
import '../../../app/theme/loka_spacing.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/route_paths.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/loka_badge.dart';
import '../../../core/widgets/loka_button.dart';
import '../../../core/widgets/loka_card.dart';
import '../../../core/widgets/loka_text_field.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authControllerProvider.notifier).signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: LokaSpacing.lg,
              vertical: LokaSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: LokaColors.primary,
                          borderRadius:
                              BorderRadius.circular(LokaSpacing.radiusMd),
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: LokaSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              AppConstants.tagline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: LokaSpacing.xs),
                      const LokaBadge(
                        label: 'Phase 1',
                        tone: LokaBadgeTone.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: LokaSpacing.xl),
                  Text(
                    'Welcome back',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: LokaSpacing.xs),
                  Text(
                    'Sign in to share live locations with trusted circles and manage safety preferences.',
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
                            _FeedbackBanner(
                              message: authState.errorMessage!,
                              isError: true,
                            ),
                            const SizedBox(height: LokaSpacing.md),
                          ],
                          if (authState.infoMessage != null) ...[
                            _FeedbackBanner(
                              message: authState.infoMessage!,
                              isError: false,
                            ),
                            const SizedBox(height: LokaSpacing.md),
                          ],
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
                            hintText: 'Minimum 8 characters',
                            prefixIcon: Icons.lock_outline_rounded,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            validator: LokaValidators.password,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: LokaSpacing.xs),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: authState.isSubmitting
                                  ? null
                                  : () {
                                      ref
                                          .read(authControllerProvider.notifier)
                                          .clearMessages();
                                      context.push(RoutePaths.forgotPassword);
                                    },
                              child: const Text('Forgot password?'),
                            ),
                          ),
                          const SizedBox(height: LokaSpacing.sm),
                          LokaButton(
                            label: 'Sign In',
                            isLoading: authState.isSubmitting,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: LokaSpacing.xs),
                          LokaButton(
                            label: 'Preview Demo UI',
                            variant: LokaButtonVariant.secondary,
                            icon: Icons.play_circle_outline_rounded,
                            isLoading: authState.isSubmitting,
                            onPressed: () => ref
                                .read(authControllerProvider.notifier)
                                .signInDemo(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: LokaSpacing.lg),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'New to LOKA?',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: authState.isSubmitting
                            ? null
                            : () {
                                ref
                                    .read(authControllerProvider.notifier)
                                    .clearMessages();
                                context.push(RoutePaths.register);
                              },
                        child: const Text('Create an account'),
                      ),
                    ],
                  ),
                  const SizedBox(height: LokaSpacing.sm),
                  Text(
                    'Local session mode active until Firebase Auth is connected in Phase 2.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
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

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final bg = isError ? LokaColors.emergencySoft : LokaColors.successSoft;
    final fg = isError ? LokaColors.emergency : LokaColors.success;

    return Container(
      padding: const EdgeInsets.all(LokaSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LokaSpacing.radiusSm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: LokaSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
