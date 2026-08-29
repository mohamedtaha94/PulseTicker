import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/extensions/build_context_extensions.dart';
import '../../core/theme/pulse_spacing.dart';
import '../../domain/models/connection_status.dart';
import '../cubit/connection/connection_cubit.dart';

/// The persistent status pill shown in the ticker list app bar — never
/// hides the connection state, only changes its color/label/animation.
class ConnectionStatusChip extends StatelessWidget {
  const ConnectionStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectionCubit, ConnectionStatus>(
      builder: (context, status) {
        final colors = context.pulseColors;
        final (label, dotColor) = switch (status) {
          ConnectionStatus.connected => (
            context.l10n.statusLive,
            colors.statusLive,
          ),
          ConnectionStatus.reconnecting => (
            context.l10n.statusReconnecting,
            colors.statusReconnecting,
          ),
          ConnectionStatus.offline => (
            context.l10n.statusOffline,
            colors.statusOffline,
          ),
        };
        return Container(
          padding: const EdgeInsets.only(left: 8, right: 10, top: 5, bottom: 5),
          decoration: BoxDecoration(
            color: colors.surface2,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatusDot(
                color: dotColor,
                blinking: status == ConnectionStatus.reconnecting,
              ),
              const SizedBox(width: PulseSpacing.xs + 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusDot extends StatefulWidget {
  const _StatusDot({required this.color, required this.blinking});

  final Color color;
  final bool blinking;

  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    if (widget.blinking) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _StatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.blinking && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.blinking) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Opacity(
        opacity: widget.blinking ? 1 - (_controller.value * 0.7) : 1,
        child: Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
