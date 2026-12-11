import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snacky_example/src/showcase_settings.dart';

/// A snacky drawn in place, without the overlay or the timer: how [snacky]
/// looks with [builder].
///
/// [snacky] has to stay open until it is closed and have no transition, see
/// [SnackyPreview.prepare].
class SnackyPreview extends StatelessWidget {
  /// A controller that is attached to no configurator: the preview never
  /// shows or closes a real snacky.
  static final _controller = SnackyController();

  final Snacky snacky;

  /// The builder to draw [snacky] with. Defaults to the style of the
  /// showcase.
  final SnackyBuilder? builder;

  const SnackyPreview({required this.snacky, this.builder, super.key});

  /// A snacky to preview: open until it is closed, without a transition.
  static Snacky prepare({
    required String title,
    SnackyType type = SnackyType.info,
    String? subtitle,
    bool canBeClosed = false,
    VoidCallback? onTap,
    Widget Function(BuildContext, CancelableSnacky)? trailingWidgetBuilder,
    Widget Function(BuildContext, CancelableSnacky)? bottomWidgetBuilder,
  }) => Snacky(
    title: title,
    type: type,
    subtitle: subtitle,
    canBeClosed: canBeClosed,
    onTap: onTap,
    trailingWidgetBuilder: trailingWidgetBuilder,
    bottomWidgetBuilder: bottomWidgetBuilder,
    openUntillClosed: true,
    transitionDuration: Duration.zero,
    margin: const EdgeInsets.all(8),
  );

  @override
  Widget build(BuildContext context) {
    final builder = this.builder ?? ShowcaseSettings.instance.style.builder;
    return IgnorePointer(
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: KeyedSubtree(
          key: ObjectKey(snacky),
          child: builder.build(
            context,
            const SnackyLayoutConfig(),
            CancelableSnacky(snacky: snacky, onRemove: () {}),
            _controller,
          ),
        ),
      ),
    );
  }
}
