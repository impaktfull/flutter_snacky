import 'dart:async';

import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:snacky_example/src/widget/showcase_page.dart';
import 'package:snacky_example/src/widget/snacky_parts.dart';

SnackyController get _snacky => SnackyController.instance;

/// Snacky in the situations an app runs into every day.
class DemosScreen extends StatelessWidget {
  const DemosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShowcasePage(
      title: 'Made for real apps',
      subtitle: 'Confirm a save, undo a delete, follow an upload, survive a lost connection. Try each of them: the snackies follow the style you picked.',
      children: [
        ShowcaseGrid(
          minChildWidth: 340,
          children: [
            _SaveDemo(),
            _UndoDemo(),
            _UploadDemo(),
            _OfflineDemo(),
            _RetryDemo(),
            _MessageDemo(),
          ],
        ),
      ],
    );
  }
}

/// A form that confirms a save, or says what is wrong.
class _SaveDemo extends StatefulWidget {
  const _SaveDemo();

  @override
  State<_SaveDemo> createState() => _SaveDemoState();
}

class _SaveDemoState extends State<_SaveDemo> {
  var _name = 'Ada Lovelace';

  @override
  Widget build(BuildContext context) {
    return ShowcaseCard(
      title: 'Confirm a save',
      subtitle: 'A success when it worked, an error that says what to fix.',
      child: ImpaktfullUiAutoLayout.vertical(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImpaktfullUiInputField(
            label: 'Display name',
            placeholder: 'Clear it to see the error',
            value: _name,
            onChanged: (value) => setState(() => _name = value),
          ),
          ImpaktfullUiButton(
            type: ImpaktfullUiButtonType.primary,
            title: 'Save changes',
            onAsyncTap: _save,
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _name.trim();
    if (name.isEmpty) {
      _snacky.showMessage(
        (context) => const Snacky(
          title: 'A display name is required',
          subtitle: 'Others see it next to your messages.',
          type: SnackyType.error,
        ),
      );
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 700));
    _snacky.showMessage(
      (context) => Snacky(
        title: 'Profile saved',
        subtitle: 'You are now known as $name.',
        type: SnackyType.success,
      ),
    );
  }
}

/// A list with an undo after a delete.
class _UndoDemo extends StatefulWidget {
  const _UndoDemo();

  @override
  State<_UndoDemo> createState() => _UndoDemoState();
}

class _UndoDemoState extends State<_UndoDemo> {
  static const _allTasks = [
    'Book the venue',
    'Send the invitations',
    'Order the snacks',
  ];

  final _tasks = [..._allTasks];

  @override
  Widget build(BuildContext context) {
    return ShowcaseCard(
      title: 'Undo a delete',
      subtitle: 'A button in the snacky with trailingWidgetBuilder.',
      child: ImpaktfullUiAutoLayout.vertical(
        spacing: 4,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final task in _tasks) ...[
            ImpaktfullUiSimpleListItem(
              title: task,
              trailingWidgetBuilder: (context) => ImpaktfullUiIconButton(
                onTap: () => _delete(task),
                asset: const ImpaktfullUiAsset.icon(PhosphorIcons.trash),
                tooltip: 'Delete',
              ),
            ),
          ],
          if (_tasks.isEmpty) ...[
            ImpaktfullUiButton(
              type: ImpaktfullUiButtonType.secondary,
              title: 'Bring them all back',
              onTap: () => setState(
                () => _tasks
                  ..clear()
                  ..addAll(_allTasks),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _delete(String task) {
    final index = _tasks.indexOf(task);
    setState(() => _tasks.remove(task));
    _snacky.showMessage(
      (context) => Snacky(
        title: 'Task deleted',
        subtitle: task,
        type: SnackyType.info,
        trailingWidgetBuilder: (context, cancelableSnacky) =>
            SnackyActionButton(
              title: 'Undo',
              onTap: () {
                cancelableSnacky.cancel();
                if (!mounted || _tasks.contains(task)) return;
                setState(
                  () => _tasks.insert(index.clamp(0, _tasks.length), task),
                );
              },
            ),
      ),
    );
  }
}

/// A snacky that follows an upload and makes way for the result.
class _UploadDemo extends StatefulWidget {
  const _UploadDemo();

  @override
  State<_UploadDemo> createState() => _UploadDemoState();
}

class _UploadDemoState extends State<_UploadDemo> {
  final _progress = ValueNotifier<double>(0);
  Timer? _timer;

  bool get _isUploading => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShowcaseCard(
      title: 'Follow an upload',
      subtitle:
          'Open until it is closed, with live progress in bottomWidgetBuilder.',
      child: ImpaktfullUiButton(
        type: ImpaktfullUiButtonType.primary,
        title: _isUploading ? 'Uploading…' : 'Upload 12 photos',
        leadingAsset: const ImpaktfullUiAsset.icon(PhosphorIcons.uploadSimple),
        onTap: _isUploading ? null : _upload,
      ),
    );
  }

  void _upload() {
    _progress.value = 0;
    final snacky = Snacky(
      title: 'Uploading 12 photos',
      subtitle: 'You can keep using the app.',
      type: SnackyType.branded,
      openUntillClosed: true,
      bottomWidgetBuilder: (context, cancelableSnacky) =>
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, value, _) => SnackyProgressBar(value: value),
          ),
    );
    _snacky.showMessage((context) => snacky);
    setState(() {
      _timer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
        _progress.value += 0.015;
        if (_progress.value < 1) return;
        timer.cancel();
        if (_snacky.activeSnacky.value?.snacky == snacky) {
          _snacky.cancelActiveSnacky();
        }
        _snacky.showMessage(
          (context) => const Snacky(
            title: 'Upload complete',
            subtitle: '12 photos were added to your album.',
            type: SnackyType.success,
          ),
        );
        if (mounted) setState(() => _timer = null);
      });
    });
  }
}

/// A snacky that stays while the app is offline.
class _OfflineDemo extends StatefulWidget {
  const _OfflineDemo();

  @override
  State<_OfflineDemo> createState() => _OfflineDemoState();
}

class _OfflineDemoState extends State<_OfflineDemo> {
  var _isOnline = true;
  Snacky? _offlineSnacky;

  @override
  Widget build(BuildContext context) {
    return ShowcaseCard(
      title: 'Lose the connection',
      subtitle: 'Stays until the connection is back, then makes way.',
      child: ImpaktfullUiSwitchListItem(
        title: 'Wi-Fi',
        subtitle: _isOnline ? 'Connected' : 'Not connected',
        leading: ImpaktfullUiAsset.icon(
          _isOnline ? PhosphorIcons.wifiHigh : PhosphorIcons.wifiSlash,
        ),
        value: _isOnline,
        onChanged: _setOnline,
      ),
    );
  }

  void _setOnline(bool isOnline) {
    setState(() => _isOnline = isOnline);
    if (!isOnline) {
      final snacky = Snacky(
        title: 'You are offline',
        subtitle: 'Changes are kept on this device until you are back.',
        type: SnackyType.error,
        openUntillClosed: true,
        canBeClosed: true,
      );
      _offlineSnacky = snacky;
      _snacky.showMessage((context) => snacky);
      return;
    }
    if (_snacky.activeSnacky.value?.snacky == _offlineSnacky) {
      _snacky.cancelActiveSnacky();
    }
    _offlineSnacky = null;
    _snacky.showMessage(
      (context) => const Snacky(
        title: 'Back online',
        subtitle: 'Your changes are synced.',
        type: SnackyType.success,
      ),
    );
  }
}

/// A snacky to tap to retry.
class _RetryDemo extends StatefulWidget {
  const _RetryDemo();

  @override
  State<_RetryDemo> createState() => _RetryDemoState();
}

class _RetryDemoState extends State<_RetryDemo> {
  var _isPaying = false;

  @override
  Widget build(BuildContext context) {
    return ShowcaseCard(
      title: 'Tap to retry',
      subtitle: 'The first payment fails: tap the snacky (onTap) to retry.',
      child: ImpaktfullUiButton(
        type: ImpaktfullUiButtonType.primary,
        title: 'Pay € 24.00',
        leadingAsset: const ImpaktfullUiAsset.icon(PhosphorIcons.creditCard),
        isLoading: _isPaying,
        onTap: () => _pay(attempt: 1),
      ),
    );
  }

  Future<void> _pay({required int attempt}) async {
    setState(() => _isPaying = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isPaying = false);
    if (attempt == 1) {
      _snacky.showMessage(
        (context) => Snacky(
          title: 'Payment failed',
          subtitle: 'Your bank did not answer. Tap to try again.',
          type: SnackyType.error,
          onTap: () {
            _snacky.cancelActiveSnacky();
            _pay(attempt: attempt + 1);
          },
        ),
      );
      return;
    }
    _snacky.showMessage(
      (context) => const Snacky(
        title: 'Payment received',
        subtitle: 'Thank you! Your order is on its way.',
        type: SnackyType.success,
      ),
    );
  }
}

/// A snacky that is a widget of its own.
class _MessageDemo extends StatelessWidget {
  const _MessageDemo();

  @override
  Widget build(BuildContext context) {
    return ShowcaseCard(
      title: 'Any widget',
      subtitle: 'Snacky.widget shows whatever you build, with the same queue.',
      child: ImpaktfullUiButton(
        type: ImpaktfullUiButtonType.primary,
        title: 'Receive a message',
        leadingAsset: const ImpaktfullUiAsset.icon(
          PhosphorIcons.chatCircleText,
        ),
        onTap: () => _snacky.showMessage(
          (context) => Snacky.widget(
            builder: (context, cancelableSnacky) =>
                MessageSnacky(onReply: cancelableSnacky.cancel),
          ),
        ),
      ),
    );
  }
}

/// A chat message as a snacky.
class MessageSnacky extends StatelessWidget {
  final VoidCallback onReply;

  const MessageSnacky({required this.onReply, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            offset: const Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      // Row and Column sized to their content: a snacky may take the whole
      // screen, an ImpaktfullUiAutoLayout fills its main axis.
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colors.accent,
              shape: BoxShape.circle,
            ),
            child: Text(
              'AL',
              style: theme.textStyles.onAccent.text.small.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ada Lovelace',
                  style: theme.textStyles.onCard.text.medium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Are we still on for lunch? 🥪',
                  style: theme.textStyles.onCard.text.small.copyWith(
                    color: theme.colors.tertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ImpaktfullUiButton(
            type: ImpaktfullUiButtonType.primary,
            size: ImpaktfullUiButtonSize.extraSmall,
            title: 'Reply',
            onTap: onReply,
          ),
        ],
      ),
    );
  }
}
