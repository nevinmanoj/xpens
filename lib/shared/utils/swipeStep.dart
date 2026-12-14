import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wraps [child] so a horizontal swipe steps through dates: swiping right
/// calls [onBack] (earlier), swiping left calls [onForward] (later). Pass null
/// for a direction that is not allowed right now. Gives a haptic tick when a
/// step happens.
class SwipeStep extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onForward;
  final Widget child;

  const SwipeStep({
    super.key,
    required this.onBack,
    required this.onForward,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() < 150) return;
        final step = v > 0 ? onBack : onForward;
        if (step == null) return;
        HapticFeedback.selectionClick();
        step();
      },
      child: child,
    );
  }
}

/// Swaps [child] with a slide: [direction] 1 slides the old label out to
/// the right (new one in from the left), -1 the other way, 0 just fades.
/// Give [child] a key that changes with its content.
class SlideSwitcher extends StatelessWidget {
  final int direction;
  final Widget child;
  final AlignmentGeometry alignment;

  const SlideSwitcher({
    super.key,
    required this.direction,
    required this.child,
    this.alignment = Alignment.centerLeft,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        layoutBuilder: (current, previous) => Stack(
          alignment: alignment,
          children: [...previous, if (current != null) current],
        ),
        transitionBuilder: (c, anim) {
          // The outgoing child's animation runs in reverse, so it leaves
          // toward the side opposite to where the incoming one came from.
          final incoming = c.key == child.key;
          final dx = direction.toDouble() * (incoming ? -1 : 1);
          return SlideTransition(
            position:
                Tween(begin: Offset(dx, 0), end: Offset.zero).animate(anim),
            child: FadeTransition(opacity: anim, child: c),
          );
        },
        child: child,
      ),
    );
  }
}
