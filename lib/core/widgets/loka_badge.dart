import 'package:flutter/material.dart';

import '../../app/theme/loka_colors.dart';
import '../../app/theme/loka_spacing.dart';

enum LokaBadgeTone { primary, success, warning, emergency, neutral }

/// Compact semantic status pill used across LOKA cards and headers.
class LokaBadge extends StatelessWidget {
  const LokaBadge({
    super.key,
    required this.label,
    this.tone = LokaBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final LokaBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      LokaBadgeTone.primary => (LokaColors.primarySoft, LokaColors.primary),
      LokaBadgeTone.success => (LokaColors.successSoft, LokaColors.success),
      LokaBadgeTone.warning => (LokaColors.warningSoft, LokaColors.warning),
      LokaBadgeTone.emergency =>
        (LokaColors.emergencySoft, LokaColors.emergency),
      LokaBadgeTone.neutral =>
        (LokaColors.surfaceMuted, LokaColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: LokaSpacing.sm,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LokaSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
