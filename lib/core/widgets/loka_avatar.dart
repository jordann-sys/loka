import 'package:flutter/material.dart';

import '../../app/theme/loka_colors.dart';

/// Rounded avatar displaying initials or network photo with optional status dot.
class LokaAvatar extends StatelessWidget {
  const LokaAvatar({
    super.key,
    required this.initials,
    this.photoUrl,
    this.size = 44,
    this.statusColor,
    this.backgroundColor = LokaColors.primarySoft,
    this.foregroundColor = LokaColors.primary,
  });

  final String initials;
  final String? photoUrl;
  final double size;
  final Color? statusColor;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final fontSize = size * 0.36;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: backgroundColor,
              border: Border.all(color: LokaColors.surface, width: 2),
              image: photoUrl != null && photoUrl!.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(photoUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: photoUrl == null || photoUrl!.isEmpty
                ? Text(
                    initials,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      color: foregroundColor,
                    ),
                  )
                : null,
          ),
          if (statusColor != null)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: LokaColors.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
