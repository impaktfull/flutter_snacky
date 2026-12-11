import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:snacky_example/src/showcase_settings.dart';
import 'package:snacky_example/src/style/snacky_style.dart';
import 'package:snacky_example/src/widget/choice_wrap.dart';
import 'package:snacky_example/src/widget/code_block.dart';
import 'package:snacky_example/src/widget/showcase_page.dart';
import 'package:snacky_example/src/widget/snacky_parts.dart';
import 'package:snacky_example/src/widget/snacky_preview.dart';

enum _Position { auto, top, bottom }

enum _Alignment { start, center, end }

/// Every option of a snacky, with a live preview and its code.
class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  var _type = SnackyType.success;
  var _title = 'Changes saved';
  var _subtitle = 'Your profile is up to date.';
  var _position = _Position.auto;
  var _alignment = _Alignment.end;
  var _canBeClosed = false;
  var _openUntilClosed = false;
  var _onTap = false;
  var _trailingAction = false;
  var _countdown = true;

  SnackyLocation? get _location => switch ((_position, _alignment)) {
    (_Position.auto, _) => null,
    (_Position.top, _Alignment.start) => SnackyLocation.topStart,
    (_Position.top, _Alignment.center) => SnackyLocation.top,
    (_Position.top, _Alignment.end) => SnackyLocation.topEnd,
    (_Position.bottom, _Alignment.start) => SnackyLocation.bottomStart,
    (_Position.bottom, _Alignment.center) => SnackyLocation.bottom,
    (_Position.bottom, _Alignment.end) => SnackyLocation.bottomEnd,
  };

  String? get _subtitleOrNull => _subtitle.trim().isEmpty ? null : _subtitle;

  Duration get _duration =>
      SnackyDurationUtil.calculateDuration(_title, _subtitleOrNull);

  bool get _hasCountdown => _countdown && !_openUntilClosed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShowcaseSettings.instance,
      builder: (context, _) => ShowcasePage(
        title: 'You deserve a simple snack',
        subtitle: 'Snackbars and toasts for Flutter with one line of code. Change any option below, see it live, and show it for real.',
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final controls = _buildControls(context);
              final preview = _buildPreview(context);
              if (constraints.maxWidth < 880) {
                return ImpaktfullUiAutoLayout.vertical(
                  spacing: 24,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [preview, controls],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 400, child: controls),
                  const SizedBox(width: 24),
                  Expanded(child: preview),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    final settings = ShowcaseSettings.instance;
    return ShowcaseCard(
      title: 'Options',
      subtitle: 'Every one of them is a parameter of Snacky.',
      child: ImpaktfullUiAutoLayout.vertical(
        spacing: 20,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceWrap<SnackyStyle>(
            label: 'Style (the builder of the configurator)',
            items: SnackyStyle.values,
            value: settings.style,
            titleBuilder: (item) => item.title,
            onChanged: (value) => settings.style = value,
          ),
          ChoiceWrap<SnackyType>(
            label: 'Type',
            items: SnackyType.values,
            value: _type,
            titleBuilder: (item) => _capitalize(item.name),
            onChanged: (value) => setState(() => _type = value),
          ),
          ImpaktfullUiInputField(
            label: 'Title',
            value: _title,
            onChanged: (value) => setState(() => _title = value),
          ),
          ImpaktfullUiInputField(
            label: 'Subtitle',
            placeholder: 'Optional',
            value: _subtitle,
            onChanged: (value) => setState(() => _subtitle = value),
          ),
          ChoiceWrap<_Position>(
            label: 'Location',
            items: _Position.values,
            value: _position,
            titleBuilder: (item) => switch (item) {
              _Position.auto => 'Responsive',
              _Position.top => 'Top',
              _Position.bottom => 'Bottom',
            },
            onChanged: (value) => setState(() => _position = value),
          ),
          ChoiceWrap<_Alignment>(
            label: 'Alignment',
            items: _Alignment.values,
            value: _alignment,
            titleBuilder: (item) => _capitalize(item.name),
            onChanged: _position == _Position.auto
                ? null
                : (value) => setState(() => _alignment = value),
          ),
          const ImpaktfullUiDivider(),
          _Toggle(
            title: 'Close button',
            subtitle: 'canBeClosed',
            value: _canBeClosed,
            onChanged: (value) => setState(() => _canBeClosed = value),
          ),
          _Toggle(
            title: 'Stay open until closed',
            subtitle: 'openUntillClosed',
            value: _openUntilClosed,
            onChanged: (value) => setState(() {
              _openUntilClosed = value;
              if (value) _canBeClosed = true;
            }),
          ),
          _Toggle(
            title: 'Tap action',
            subtitle: 'onTap',
            value: _onTap,
            onChanged: (value) => setState(() => _onTap = value),
          ),
          _Toggle(
            title: 'Undo button',
            subtitle: 'trailingWidgetBuilder',
            value: _trailingAction,
            onChanged: (value) => setState(() => _trailingAction = value),
          ),
          _Toggle(
            title: 'Countdown bar',
            subtitle: 'bottomWidgetBuilder',
            value: _hasCountdown,
            onChanged: _openUntilClosed
                ? null
                : (value) => setState(() => _countdown = value),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return ImpaktfullUiAutoLayout.vertical(
      spacing: 24,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShowcaseCard(
          title: 'Preview',
          subtitle: _openUntilClosed
              ? 'Stays on the screen until it is closed.'
              : 'Closes after ${_duration.inSeconds} seconds, based on the length of its text.',
          trailing: ImpaktfullUiButton(
            type: ImpaktfullUiButtonType.primary,
            title: 'Show snacky',
            leadingAsset: const ImpaktfullUiAsset.icon(PhosphorIcons.play),
            onTap: _show,
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 160),
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colors.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colors.border),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SnackyPreview(snacky: _buildSnacky(preview: true)),
            ),
          ),
        ),
        ShowcaseCard(
          title: 'Show it from anywhere',
          subtitle: 'No BuildContext needed: call the controller from a button, a view model or a repository.',
          child: CodeBlock(code: _code),
        ),
        ShowcaseCard(
          title: 'Set up once',
          subtitle:
              'Wrap your app in a configurator with the builder you like.',
          child: CodeBlock(code: ShowcaseSettings.instance.style.code),
        ),
      ],
    );
  }

  void _show() => SnackyController.instance.showMessage(
    (context) => _buildSnacky(preview: false),
  );

  Snacky _buildSnacky({required bool preview}) {
    Widget Function(BuildContext, CancelableSnacky)? trailing;
    if (_trailingAction) {
      trailing = (context, cancelableSnacky) => SnackyActionButton(
        title: 'Undo',
        onTap: () {
          cancelableSnacky.cancel();
          SnackyController.instance.showMessage(
            (context) => const Snacky(
              title: 'Undone',
              type: SnackyType.info,
              showDuration: Duration(seconds: 2),
            ),
          );
        },
      );
    }
    Widget Function(BuildContext, CancelableSnacky)? bottom;
    if (_hasCountdown) {
      final duration = _duration;
      bottom = (context, cancelableSnacky) =>
          SnackyCountdownBar(duration: duration, animate: !preview);
    }
    VoidCallback? onTap;
    if (_onTap) {
      onTap = () {
        SnackyController.instance.cancelActiveSnacky();
        SnackyController.instance.showMessage(
          (context) => const Snacky(
            title: 'You tapped the snacky',
            subtitle: 'Open a screen, retry a request: onTap is yours.',
            type: SnackyType.branded,
          ),
        );
      };
    }
    final title = _title.trim().isEmpty ? 'Snacky' : _title;
    if (preview) {
      return SnackyPreview.prepare(
        title: title,
        subtitle: _subtitleOrNull,
        type: _type,
        canBeClosed: _canBeClosed,
        onTap: onTap,
        trailingWidgetBuilder: trailing,
        bottomWidgetBuilder: bottom,
      );
    }
    return Snacky(
      title: title,
      subtitle: _subtitleOrNull,
      type: _type,
      location: _location,
      canBeClosed: _canBeClosed,
      openUntillClosed: _openUntilClosed,
      onTap: onTap,
      trailingWidgetBuilder: trailing,
      bottomWidgetBuilder: bottom,
    );
  }

  String get _code {
    final lines = [
      "title: '${_escape(_title)}',",
      if (_subtitleOrNull != null) "subtitle: '${_escape(_subtitle)}',",
      'type: SnackyType.${_type.name},',
      if (_location != null) 'location: SnackyLocation.${_location!.name},',
      if (_canBeClosed) 'canBeClosed: true,',
      if (_openUntilClosed) 'openUntillClosed: true,',
      if (_onTap) 'onTap: () => openDetails(),',
      if (_trailingAction) 'trailingWidgetBuilder: (context, snacky) => UndoButton(\n  onTap: snacky.cancel,\n),',
      if (_hasCountdown)
        'bottomWidgetBuilder: (context, snacky) => const CountdownBar(),',
    ];
    final body = lines
        .map((line) => line.replaceAll('\n', '\n      '))
        .join('\n    ');
    final isConst = !_onTap && !_trailingAction && !_hasCountdown;
    return '''SnackyController.instance.showMessage(
  (context) => ${isConst ? 'const ' : ''}Snacky(
    $body
  ),
);''';
  }
}

class _Toggle extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _Toggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return Opacity(
      opacity: onChanged == null ? 0.4 : 1,
      child: ImpaktfullUiAutoLayout.horizontal(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: ImpaktfullUiAutoLayout.vertical(
              spacing: 2,
              children: [
                Text(title, style: theme.textStyles.onCard.text.medium),
                Text(
                  subtitle,
                  style: theme.textStyles.onCardTertiary.text.extraSmall
                      .copyWith(fontFamily: 'GeistMono'),
                ),
              ],
            ),
          ),
          IgnorePointer(
            ignoring: onChanged == null,
            child: ImpaktfullUiSwitch(
              value: value,
              onChanged: (value) => onChanged?.call(value),
              semanticLabel: title,
            ),
          ),
        ],
      ),
    );
  }
}

String _capitalize(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

String _escape(String value) => value.replaceAll("'", r"\'");
