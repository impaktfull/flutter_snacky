import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snacky_example/src/app.dart';
import 'package:snacky_example/src/widget/code_block.dart';
import 'package:snacky_example/src/widget/showcase_page.dart';

/// Where a snacky shows up, and how wide it is, per screen width.
class LayoutScreen extends StatelessWidget {
  const LayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return ShowcasePage(
      title: 'At home on every screen',
      subtitle: 'Full width at the top of a phone, a card in the corner of a desktop. Set it up once with breakpoints, or put a single snacky anywhere you like.',
      children: [
        ShowcaseGrid(
          minChildWidth: 400,
          children: [
            ShowcaseCard(
              title: 'Breakpoints',
              subtitle:
                  'This window is ${width.round()} px wide. Resize it and show a snacky.',
              child: ImpaktfullUiAutoLayout.vertical(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final breakpoint
                      in SnackyShowcaseApp.layoutConfig.breakpoints) ...[
                    _BreakpointRow(
                      breakpoint: breakpoint,
                      isActive:
                          width >= breakpoint.minWidth &&
                          width <= breakpoint.maxWidth,
                    ),
                  ],
                  const SizedBox(height: 8),
                  ImpaktfullUiButton(
                    type: ImpaktfullUiButtonType.primary,
                    title: 'Show a responsive snacky',
                    onTap: () => SnackyController.instance.showMessage(
                      (context) => const Snacky(
                        title: 'Right where it belongs',
                        subtitle: 'No location: the breakpoint of this width decides.',
                        type: SnackyType.branded,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ShowcaseCard(
              title: 'Any corner',
              subtitle: 'A location on the snacky wins over the breakpoint. Tap a spot.',
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colors.border),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: _LocationRow(
                          locations: const [
                            SnackyLocation.topStart,
                            SnackyLocation.top,
                            SnackyLocation.topEnd,
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: _LocationRow(
                          locations: const [
                            SnackyLocation.bottomStart,
                            SnackyLocation.bottom,
                            SnackyLocation.bottomEnd,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const ShowcaseCard(
          title: 'The layout of this showcase',
          subtitle: 'Pass it to the configurator of your app.',
          child: CodeBlock(
            code: '''SnackyConfiguratorWidget(
  layoutConfig: const SnackyLayoutConfig(
    breakpoints: [
      SnackyLayoutBreakpointConfig(
        minWidth: 0,
        maxWidth: 600,
        snackyMaxWidth: double.infinity,
        snackyLocation: SnackyLocation.top,
      ),
      SnackyLayoutBreakpointConfig(
        minWidth: 600,
        maxWidth: 900,
        snackyMaxWidth: 360,
        snackyLocation: SnackyLocation.topEnd,
      ),
      SnackyLayoutBreakpointConfig(
        minWidth: 900,
        maxWidth: double.infinity,
        snackyPercentage: 0.33,
        snackyMaxWidth: 480,
        snackyLocation: SnackyLocation.topEnd,
      ),
    ],
  ),
  app: MaterialApp(...),
)''',
          ),
        ),
      ],
    );
  }
}

class _BreakpointRow extends StatelessWidget {
  final SnackyLayoutBreakpointConfig breakpoint;
  final bool isActive;

  const _BreakpointRow({required this.breakpoint, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    final range = breakpoint.maxWidth == double.infinity
        ? '${breakpoint.minWidth.round()} px and wider'
        : '${breakpoint.minWidth.round()} – ${breakpoint.maxWidth.round()} px';
    final percentage = breakpoint.snackyPercentage;
    final size = breakpoint.snackyMaxWidth == double.infinity
        ? 'full width'
        : percentage != null
        ? '${(percentage * 100).round()}%, at most ${breakpoint.snackyMaxWidth.round()} px'
        : '${breakpoint.snackyMaxWidth.round()} px';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isActive
            ? theme.colors.accent.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? theme.colors.accent : theme.colors.border,
        ),
      ),
      child: ImpaktfullUiAutoLayout.vertical(
        spacing: 2,
        children: [
          Text(
            range,
            style: theme.textStyles.onCard.text.small.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${breakpoint.snackyLocation?.name}, $size',
            style: theme.textStyles.onCard.text.small.copyWith(
              color: theme.colors.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  final List<SnackyLocation> locations;

  const _LocationRow({required this.locations});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (index, location) in locations.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(child: _LocationButton(location: location)),
        ],
      ],
    );
  }
}

class _LocationButton extends StatelessWidget {
  final SnackyLocation location;

  const _LocationButton({required this.location});

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return ImpaktfullUiCard(
      padding: const EdgeInsets.all(8),
      onTap: () => SnackyController.instance.showMessage(
        (context) => Snacky(
          title: 'SnackyLocation.${location.name}',
          subtitle: 'Swipe it away or wait a few seconds.',
          type: SnackyType.info,
          location: location,
        ),
      ),
      child: Align(
        alignment: location.alignment,
        child: Text(
          location.name,
          style: theme.textStyles.onCard.text.extraSmall
              .copyWith(color: theme.colors.tertiary)
              .copyWith(fontFamily: 'GeistMono'),
        ),
      ),
    );
  }
}
