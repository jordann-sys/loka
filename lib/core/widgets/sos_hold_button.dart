import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/loka_colors.dart';
import '../../app/theme/loka_spacing.dart';
import '../constants/app_constants.dart';

/// Press-and-hold SOS trigger with accidental-release cancellation.
class SosHoldButton extends StatefulWidget {
  const SosHoldButton({
    super.key,
    required this.onTriggered,
    this.holdDuration = AppConstants.sosHoldDuration,
    this.enabled = true,
  });

  final VoidCallback onTriggered;
  final Duration holdDuration;
  final bool enabled;

  @override
  State<SosHoldButton> createState() => _SosHoldButtonState();
}

class _SosHoldButtonState extends State<SosHoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.holdDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_triggered) {
          _triggered = true;
          HapticFeedback.heavyImpact();
          widget.onTriggered();
          _controller.reset();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startHold() {
    if (!widget.enabled) return;
    _triggered = false;
    HapticFeedback.mediumImpact();
    _controller.forward(from: 0);
  }

  void _cancelHold() {
    if (_controller.isAnimating && !_triggered) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _startHold(),
      onLongPressEnd: (_) => _cancelHold(),
      onLongPressCancel: _cancelHold,
      onTapDown: (_) => _startHold(),
      onTapUp: (_) => _cancelHold(),
      onTapCancel: _cancelHold,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          final isHolding = progress > 0;
          final scale = 1.0 - (progress * 0.04);

          return Transform.scale(
            scale: scale,
            child: Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: LokaColors.emergencySoft,
                boxShadow: [
                  BoxShadow(
                    color: LokaColors.emergency.withValues(
                      alpha: isHolding ? 0.34 : 0.18,
                    ),
                    blurRadius: isHolding ? 32 : 20,
                    spreadRadius: isHolding ? 4 : 0,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 162,
                    height: 162,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      backgroundColor:
                          LokaColors.emergency.withValues(alpha: 0.16),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        LokaColors.emergency,
                      ),
                    ),
                  ),
                  Container(
                    width: 138,
                    height: 138,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFF5964),
                          LokaColors.emergency,
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(LokaSpacing.md),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.sos_rounded,
                          size: 38,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isHolding ? 'KEEP HOLDING' : 'HOLD FOR SOS',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
