import 'package:flutter/material.dart';

import 'package:cekgizi/core/theme/app_motion.dart';

/// Wadah branch untuk `StatefulShellRoute`: semua tab tetap hidup di
/// belakang layar, sedangkan tab aktif masuk dengan fade + geser 10dp.
///
/// Branch nonaktif dibungkus [Offstage] dan [TickerMode] agar state, posisi
/// gulir, serta navigator internalnya tetap terjaga tetapi tidak ikut
/// dirender/berdetak. Saat "kurangi animasi" aktif, tab aktif langsung tampil
/// pada keadaan akhir.
class MotionBranchContainer extends StatelessWidget {
  const MotionBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.normal);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var index = 0; index < children.length; index++)
          Offstage(
            key: ValueKey('motion-branch-$index'),
            offstage: index != currentIndex,
            child: TickerMode(
              enabled: index == currentIndex,
              child: _ActiveBranchMotion(
                active: index == currentIndex,
                duration: duration,
                child: children[index],
              ),
            ),
          ),
      ],
    );
  }
}

class _ActiveBranchMotion extends StatefulWidget {
  const _ActiveBranchMotion({
    required this.active,
    required this.duration,
    required this.child,
  });

  final bool active;
  final Duration duration;
  final Widget child;

  @override
  State<_ActiveBranchMotion> createState() => _ActiveBranchMotionState();
}

class _ActiveBranchMotionState extends State<_ActiveBranchMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: widget.duration == Duration.zero ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    if (widget.active && widget.duration > Duration.zero) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _ActiveBranchMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (_controller.isAnimating && widget.duration == Duration.zero) {
      _controller.value = 1;
      return;
    }
    if (widget.active && !oldWidget.active) {
      if (widget.duration == Duration.zero) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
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
      child: widget.child,
      builder: (context, child) {
        final t = AppMotion.easeOutCubic.transform(_controller.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}
