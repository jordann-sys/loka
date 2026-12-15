import 'package:flutter/material.dart';

import '../../app/theme/loka_colors.dart';
import '../../app/theme/loka_spacing.dart';

enum LokaButtonVariant { primary, secondary, emergency, ghost }

/// Consistent rounded action button supporting loading state and variants.
class LokaButton extends StatelessWidget {
  const LokaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LokaButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final LokaButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    final (bg, fg, borderColor) = switch (variant) {
      LokaButtonVariant.primary =>
        (LokaColors.primary, LokaColors.textOnPrimary, Colors.transparent),
      LokaButtonVariant.secondary =>
        (LokaColors.primarySoft, LokaColors.primary, Colors.transparent),
      LokaButtonVariant.emergency =>
        (LokaColors.emergency, LokaColors.textOnPrimary, Colors.transparent),
      LokaButtonVariant.ghost =>
        (LokaColors.surface, LokaColors.textPrimary, LokaColors.border),
    };

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: LokaSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: fg,
                      ),
                ),
              ),
            ],
          );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: 52,
      child: ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withValues(alpha: 0.55),
          disabledForegroundColor: fg.withValues(alpha: 0.75),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: LokaSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
            side: BorderSide(color: borderColor),
          ),
        ),
        child: child,
      ),
    );
  }
}
