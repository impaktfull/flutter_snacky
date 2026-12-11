import 'dart:math';

import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A scrollable page of the showcase with a title and an introduction.
class ShowcasePage extends StatelessWidget {
  static const maxWidth = 1120.0;

  final String title;
  final String subtitle;
  final List<Widget> children;

  const ShowcasePage({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 600;
        final gutter = isNarrow ? 16.0 : 40.0;
        final horizontal = max(gutter, (constraints.maxWidth - maxWidth) / 2);
        return ImpaktfullUiListView(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            isNarrow ? 16 : 48,
            horizontal,
            48,
          ),
          spacing: 24,
          children: [
            ImpaktfullUiAutoLayout.vertical(
              spacing: 8,
              children: [
                Text(
                  title,
                  style: theme.textStyles.onCanvas.display.large.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Text(
                    subtitle,
                    style: theme.textStyles.onCanvas.text.large.copyWith(
                      color: theme.colors.tertiary,
                    ),
                  ),
                ),
              ],
            ),
            ...children,
          ],
        );
      },
    );
  }
}

/// A card with a title and a short explanation above its content.
class ShowcaseCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  const ShowcaseCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return ImpaktfullUiCard(
      padding: const EdgeInsets.all(20),
      child: ImpaktfullUiAutoLayout.vertical(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImpaktfullUiAutoLayout.horizontal(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: ImpaktfullUiAutoLayout.vertical(
                  spacing: 4,
                  children: [
                    Text(
                      title,
                      style: theme.textStyles.onCard.text.large.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      Text(
                        subtitle!,
                        style: theme.textStyles.onCard.text.small.copyWith(
                          color: theme.colors.tertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          child,
        ],
      ),
    );
  }
}

/// Lays out [children] in columns of at least [minChildWidth] wide.
class ShowcaseGrid extends StatelessWidget {
  final double minChildWidth;
  final double spacing;
  final List<Widget> children;

  const ShowcaseGrid({
    required this.children,
    this.minChildWidth = 360,
    this.spacing = 24,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = max(
          1,
          ((constraints.maxWidth + spacing) / (minChildWidth + spacing))
              .floor(),
        );
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < columns; j++) ...[
                    if (j > 0) SizedBox(width: spacing),
                    Expanded(
                      child: i + j < children.length
                          ? children[i + j]
                          : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return ImpaktfullUiAutoLayout.vertical(
          spacing: spacing,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
