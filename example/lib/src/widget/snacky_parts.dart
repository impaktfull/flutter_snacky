import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A small button in a snacky, passed as its `trailingWidgetBuilder`.
class SnackyActionButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const SnackyActionButton({
    required this.title,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) => ImpaktfullUiButton(
    type: ImpaktfullUiButtonType.secondaryGrey,
    size: ImpaktfullUiButtonSize.extraSmall,
    title: title,
    onTap: onTap,
  );
}

/// A thin bar under the text of a snacky, passed as its
/// `bottomWidgetBuilder`.
class SnackyProgressBar extends StatelessWidget {
  /// From 0 to 1.
  final double value;

  const SnackyProgressBar({required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    final color = ImpaktfullUiTheme.of(context).colors.accent;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 4,
          color: color.withValues(alpha: 0.18),
          alignment: AlignmentDirectional.centerStart,
          // A height factor too: without one the fill gets a loose height
          // and, without a child, collapses to 0 px.
          child: FractionallySizedBox(
            widthFactor: value.clamp(0, 1),
            heightFactor: 1,
            child: ColoredBox(color: color),
          ),
        ),
      ),
    );
  }
}

/// A [SnackyProgressBar] that empties in [duration]: how long the snacky
/// stays on the screen.
class SnackyCountdownBar extends StatelessWidget {
  final Duration duration;

  /// False in a preview: the bar stays at two thirds.
  final bool animate;

  const SnackyCountdownBar({
    required this.duration,
    this.animate = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!animate) return const SnackyProgressBar(value: 0.66);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: duration,
      builder: (context, value, _) => SnackyProgressBar(value: value),
    );
  }
}
