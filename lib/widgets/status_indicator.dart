import 'package:flutter/material.dart';
import '../providers/location_provider.dart';
import '../utils/constants.dart';

class StatusIndicator extends StatelessWidget {
  final TrackingState state;

  const StatusIndicator({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state == TrackingState.idle) return const SizedBox.shrink();

    final color = _getColor();
    final label = _getLabel();
    final icon = _getIcon();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated dot
            _PulsingDot(color: color),
            const SizedBox(width: 10),
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColor() {
    switch (state) {
      case TrackingState.tracking:
        return AppColors.primary;
      case TrackingState.approaching:
        return AppColors.warning;
      case TrackingState.arrived:
        return AppColors.danger;
      default:
        return AppColors.textMuted;
    }
  }

  String _getLabel() {
    switch (state) {
      case TrackingState.tracking:
        return 'TRACKING';
      case TrackingState.approaching:
        return 'APPROACHING';
      case TrackingState.arrived:
        return 'ARRIVED';
      default:
        return '';
    }
  }

  IconData _getIcon() {
    switch (state) {
      case TrackingState.tracking:
        return Icons.navigation_rounded;
      case TrackingState.approaching:
        return Icons.warning_amber_rounded;
      case TrackingState.arrived:
        return Icons.alarm_on_rounded;
      default:
        return Icons.circle;
    }
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;

  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: _animation.value),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _animation.value * 0.5),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}
