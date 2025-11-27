import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:vibration/vibration.dart';

/// Simple haptic/vibration helper which falls back to Flutter's HapticFeedback
/// if the device has no vibrator or the `vibration` package is unavailable.
class DuoHaptics {
  DuoHaptics._();

  static Future<void> light() async {
    try {
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: 30);
      } else {
        HapticFeedback.lightImpact();
      }
    } catch (_) {
      HapticFeedback.lightImpact();
    }
  }

  static Future<void> medium() async {
    try {
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: 50);
      } else {
        HapticFeedback.mediumImpact();
      }
    } catch (_) {
      HapticFeedback.mediumImpact();
    }
  }

  static Future<void> heavy() async {
    try {
      if (await Vibration.hasVibrator()) {
        // a heavier pattern
        Vibration.vibrate(duration: 80);
      } else {
        HapticFeedback.heavyImpact();
      }
    } catch (_) {
      HapticFeedback.heavyImpact();
    }
  }
}

/// A widget that wraps any child and plays a Duolingo-style bounce animation
/// and optional haptic feedback when tapped.
class DuoBounce extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final int tapVibrationDurationMs;
  final Duration duration;

  const DuoBounce({
    Key? key,
    required this.child,
    this.onTap,
    this.tapVibrationDurationMs = 40,
    this.duration = const Duration(milliseconds: 220),
  }) : super(key: key);

  @override
  State<DuoBounce> createState() => _DuoBounceState();
}

class _DuoBounceState extends State<DuoBounce>
    with SingleTickerProviderStateMixin {
  bool _playing = false;

  Future<void> _handleTap() async {
    if (_playing) return;
    setState(() => _playing = true);

    // trigger haptic in parallel
    DuoHaptics.light();

    // play animation by restarting state so .animate will run
    await Future.delayed(widget.duration);

    widget.onTap?.call();
    setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    // We use flutter_animate chain to produce a quick scale up then back.
    final anim = widget.child.animate(delay: Duration.zero);

    final played = _playing
        ? anim
              .scale(
                begin: Offset(1, 1),
                end: Offset(1.12, 1.12),
                duration: widget.duration * 0.45,
                curve: Curves.easeOut,
              )
              .then()
              .scale(
                begin: Offset(1.12, 1.12),
                end: Offset(1, 1),
                duration: widget.duration * 0.55,
                curve: Curves.bounceOut,
              )
        : anim;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.translucent,
      child: played,
    );
  }
}

/// Correct answer celebration: green flash, icon/lottie, bounce + medium haptic.
class DuoCorrect extends StatefulWidget {
  final Widget? child; // if provided, we'll animate the child
  final String? lottieAsset; // provide either child or lottieAsset
  final Duration duration;

  const DuoCorrect({
    Key? key,
    this.child,
    this.lottieAsset,
    this.duration = const Duration(milliseconds: 800),
  }) : super(key: key);

  @override
  State<DuoCorrect> createState() => _DuoCorrectState();
}

class _DuoCorrectState extends State<DuoCorrect> {
  @override
  void initState() {
    super.initState();
    DuoHaptics.medium();
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.lottieAsset != null
        ? Lottie.asset(widget.lottieAsset!, repeat: false)
        : (widget.child ??
              const Icon(Icons.check_circle, size: 80, color: Colors.white));

    return Center(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade600,
          borderRadius: BorderRadius.circular(16),
        ),
        child: content
            .animate()
            .fadeIn(duration: 200.ms)
            .scale(
              begin: Offset(0.9, 0.9),
              end: Offset(1.08, 1.08),
              duration: 300.ms,
              curve: Curves.easeOut,
            )
            .then()
            .scale(end: Offset(1, 1), duration: 300.ms),
      ),
    );
  }
}

/// Incorrect answer widget: red shake + light haptic.
class DuoIncorrect extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const DuoIncorrect({
    Key? key,
    required this.child,
    this.duration = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  State<DuoIncorrect> createState() => _DuoIncorrectState();
}

class _DuoIncorrectState extends State<DuoIncorrect> {
  @override
  void initState() {
    super.initState();
    DuoHaptics.light();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child
        .animate()
        .shake(duration: widget.duration.inMilliseconds.ms)
        .then()
        .tint(color: Colors.red.shade400);
  }
}

/// Helper to play a Lottie asset with an optional haptic trigger.
class DuoLottie extends StatelessWidget {
  final String asset;
  final bool playHaptic;
  final VoidCallback? onLoaded;

  const DuoLottie({
    Key? key,
    required this.asset,
    this.playHaptic = true,
    this.onLoaded,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      asset,
      onLoaded: (composition) {
        if (playHaptic) DuoHaptics.medium();
        onLoaded?.call();
      },
      repeat: false,
    );
  }
}
