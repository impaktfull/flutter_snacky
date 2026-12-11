import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:snacky_example/src/widget/code_block.dart';
import 'package:snacky_example/src/widget/showcase_page.dart';

/// The queue of the controller: one snacky at a time, in order.
class QueueScreen extends StatefulWidget {
  const QueueScreen({super.key});

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  static const _types = [
    SnackyType.success,
    SnackyType.info,
    SnackyType.warning,
    SnackyType.branded,
    SnackyType.error,
  ];

  final _controller = SnackyController.instance;
  final _log = <String>[];
  var _count = 0;

  @override
  void initState() {
    super.initState();
    _controller.activeSnacky.addListener(_onActiveSnackyChanged);
  }

  @override
  void dispose() {
    _controller.activeSnacky.removeListener(_onActiveSnackyChanged);
    super.dispose();
  }

  void _onActiveSnackyChanged() {
    // Null for a moment between two snackies, also when more are queued.
    final active = _controller.activeSnacky.value;
    if (active == null) return;
    _addLog('Showing "${active.snacky.title}"');
  }

  void _addLog(String message) {
    if (!mounted) return;
    setState(() {
      _log.insert(0, message);
      if (_log.length > 8) _log.removeLast();
    });
  }

  void _queue(int amount) {
    for (var i = 0; i < amount; i++) {
      _count++;
      final number = _count;
      _addLog('Queued "Snacky #$number"');
      _controller.showMessage(
        (context) => Snacky(
          title: 'Snacky #$number',
          subtitle: 'Shown for 2 seconds, then the next one.',
          type: _types[number % _types.length],
          showDuration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return ShowcasePage(
      title: 'One at a time, in order',
      subtitle: 'Show as many snackies as you like: the controller queues them and shows them one after the other, so they never pile up.',
      children: [
        ShowcaseGrid(
          minChildWidth: 400,
          children: [
            ShowcaseCard(
              title: 'Fill the queue',
              subtitle: 'Every snacky waits for the one before it.',
              child: ImpaktfullUiAutoLayout.vertical(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ImpaktfullUiButton(
                    type: ImpaktfullUiButtonType.primary,
                    title: 'Queue 3 snackies',
                    leadingAsset: const ImpaktfullUiAsset.icon(
                      PhosphorIcons.queue,
                    ),
                    onTap: () => _queue(3),
                  ),
                  ImpaktfullUiButton(
                    type: ImpaktfullUiButtonType.secondary,
                    title: 'Queue 1 more',
                    onTap: () => _queue(1),
                  ),
                  const ImpaktfullUiDivider(),
                  ImpaktfullUiButton(
                    type: ImpaktfullUiButtonType.secondaryGrey,
                    title: 'Skip to the next one',
                    onTap: () {
                      _controller.cancelActiveSnacky();
                      _addLog('cancelActiveSnacky()');
                    },
                  ),
                  ImpaktfullUiButton(
                    type: ImpaktfullUiButtonType.destructiveSecondary,
                    title: 'Clear the queue',
                    onTap: () {
                      _controller.cancelAll();
                      _addLog('cancelAll()');
                    },
                  ),
                ],
              ),
            ),
            ShowcaseCard(
              title: 'What the controller does',
              subtitle: 'Live, from SnackyController.activeSnacky.',
              child: ImpaktfullUiAutoLayout.vertical(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_log.isEmpty) ...[
                    Text(
                      'Queue a few snackies to see them go by.',
                      style: theme.textStyles.onCard.text.small.copyWith(
                        color: theme.colors.tertiary,
                      ),
                    ),
                  ],
                  for (final (index, entry) in _log.indexed) ...[
                    Opacity(
                      opacity: 1 - index * 0.1,
                      child: Text(
                        entry,
                        style: theme.textStyles.onCard.text.small.copyWith(
                          fontFamily: 'GeistMono',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const ShowcaseCard(
          title: 'The controller',
          subtitle: 'SnackyController.instance is set up by SnackyConfiguratorWidget. Create your own controllers for a second configurator.',
          child: CodeBlock(
            code: '''final controller = SnackyController.instance;

controller.showMessage((context) => const Snacky(title: 'First'));
controller.showMessage((context) => const Snacky(title: 'Second'));

controller.activeSnacky; // a ValueNotifier with the snacky on the screen
controller.cancelActiveSnacky(); // closes it, the next one follows
controller.cancelAll(); // closes it and empties the queue''',
          ),
        ),
      ],
    );
  }
}
