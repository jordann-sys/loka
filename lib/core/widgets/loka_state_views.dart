import 'package:flutter/material.dart';

import '../../app/theme/loka_colors.dart';
import '../../app/theme/loka_spacing.dart';
import 'loka_button.dart';
import 'loka_card.dart';

/// Standard loading indicator view for screens and cards.
class LokaLoadingView extends StatelessWidget {
  const LokaLoadingView({
    super.key,
    this.message = 'Loading...',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LokaSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              strokeWidth: 2.8,
              color: LokaColors.primary,
            ),
            const SizedBox(height: LokaSpacing.md),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Designed empty state view with optional primary CTA.
class LokaEmptyView extends StatelessWidget {
  const LokaEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
    this.accentColor = LokaColors.primary,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return LokaCard(
      padding: const EdgeInsets.all(LokaSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: accentColor),
          ),
          const SizedBox(height: LokaSpacing.md),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: LokaSpacing.xs),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: LokaSpacing.lg),
            LokaButton(
              label: actionLabel!,
              onPressed: onAction,
              isFullWidth: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Recoverable error state card with retry callback.
class LokaErrorView extends StatelessWidget {
  const LokaErrorView({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return LokaCard(
      borderColor: LokaColors.emergency.withValues(alpha: 0.3),
      padding: const EdgeInsets.all(LokaSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: LokaColors.emergencySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: LokaColors.emergency,
              size: 28,
            ),
          ),
          const SizedBox(height: LokaSpacing.md),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: LokaSpacing.xs),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: LokaSpacing.lg),
            LokaButton(
              label: 'Try Again',
              onPressed: onRetry,
              variant: LokaButtonVariant.secondary,
              isFullWidth: false,
            ),
          ],
        ],
      ),
    );
  }
}
