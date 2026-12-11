import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A label with a row of options of which one is selected. Wraps on a narrow
/// screen.
class ChoiceWrap<T> extends StatelessWidget {
  final String label;
  final List<T> items;
  final T value;
  final String Function(T item) titleBuilder;
  final ValueChanged<T>? onChanged;

  const ChoiceWrap({
    required this.label,
    required this.items,
    required this.value,
    required this.titleBuilder,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return ImpaktfullUiAutoLayout.vertical(
      spacing: 8,
      children: [
        Text(
          label,
          style: theme.textStyles.onCard.text.small
              .copyWith(color: theme.colors.tertiary)
              .copyWith(fontWeight: FontWeight.w500),
        ),
        Opacity(
          opacity: onChanged == null ? 0.4 : 1,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in items) ...[
                ImpaktfullUiButton(
                  type: item == value
                      ? ImpaktfullUiButtonType.primary
                      : ImpaktfullUiButtonType.secondaryGrey,
                  size: ImpaktfullUiButtonSize.extraSmall,
                  title: titleBuilder(item),
                  onTap: onChanged == null ? null : () => onChanged!(item),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
