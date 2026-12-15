import 'package:flutter/material.dart';

import '../../app/theme/loka_colors.dart';
import '../../app/theme/loka_spacing.dart';

/// Elevated, subtly bordered surface container following LOKA's minimalist style.
class LokaCard extends StatelessWidget {
  const LokaCard({
    super.key,
    required this.child,
    this.padding = LokaSpacing.cardPadding,
    this.backgroundColor = LokaColors.surface,
    this.borderColor = LokaColors.border,
    this.onTap,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback? onTap;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(LokaSpacing.radiusLg);
    final content = Padding(padding: padding, child: child);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated ? LokaSpacing.cardShadow : null,
      ),
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: borderColor, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: content,
              ),
      ),
    );
  }
}
