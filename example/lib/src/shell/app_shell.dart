import 'package:impaktfull_ui/impaktfull_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:snacky_example/src/shell/app_section.dart';
import 'package:snacky_example/src/shell/showcase_navigator.dart';
import 'package:snacky_example/src/showcase_settings.dart';
import 'package:snacky_example/src/util/links.dart';

/// The frame of every screen: a sidebar on a wide screen, a bottom navigation
/// on a phone.
class AppShell extends StatelessWidget {
  /// The width from which the sidebar is shown instead of the bottom
  /// navigation.
  static const wideBreakpoint = 840.0;

  final AppSection section;
  final Widget child;

  const AppShell({required this.section, required this.child, super.key});

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;

  @override
  Widget build(BuildContext context) {
    if (isWide(context)) {
      return ImpaktfullUiScreen(
        child: ImpaktfullUiAutoLayout.horizontal(
          children: [
            _AppSidebar(section: section),
            const ImpaktfullUiDivider(vertical: true),
            Expanded(child: child),
          ],
        ),
      );
    }
    return ImpaktfullUiScreen(
      title: section.title,
      actions: const [_ThemeModeButton()],
      child: ImpaktfullUiAutoLayout.vertical(
        children: [
          Expanded(child: child),
          ImpaktfullUiBottomNavigation(
            items: [
              for (final item in AppSection.values) ...[
                ImpaktfullUiBottomNavigationItem(
                  asset: ImpaktfullUiAsset.icon(item.icon),
                  selectedAsset: ImpaktfullUiAsset.icon(item.selectedIcon),
                  title: item.shortTitle,
                  isSelected: item == section,
                  onTap: () => ShowcaseNavigator.instance.goTo(item),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AppSidebar extends StatelessWidget {
  final AppSection section;

  const _AppSidebar({required this.section});

  @override
  Widget build(BuildContext context) {
    return ImpaktfullUiSidebarNavigation(
      width: 256,
      header: const AppLogo(),
      items: [
        for (final item in AppSection.values) ...[
          ImpaktfullUiSidebarNavigationItem(
            leading: ImpaktfullUiAsset.icon(
              item == section ? item.selectedIcon : item.icon,
            ),
            title: item.title,
            isSelected: item == section,
            onTap: () => ShowcaseNavigator.instance.goTo(item),
          ),
        ],
      ],
      footerItems: [
        ImpaktfullUiSidebarNavigationItem(
          leading: const ImpaktfullUiAsset.icon(PhosphorIcons.bookOpen),
          title: 'Documentation',
          onTap: () => Links.open(Links.docs),
        ),
        ImpaktfullUiSidebarNavigationItem(
          leading: const ImpaktfullUiAsset.icon(PhosphorIcons.package),
          title: 'pub.dev',
          onTap: () => Links.open(Links.pub),
        ),
        ImpaktfullUiSidebarNavigationItem(
          leading: const ImpaktfullUiAsset.icon(PhosphorIcons.githubLogo),
          title: 'GitHub',
          onTap: () => Links.open(Links.github),
        ),
      ],
      footer: const _ThemeModeControl(),
    );
  }
}

/// The logo and name of snacky.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ImpaktfullUiTheme.of(context);
    return ImpaktfullUiAutoLayout.horizontal(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset('assets/images/logo_mark.png', width: 32, height: 32),
        Text(
          'Snacky',
          style: theme.textStyles.onCanvas.display.small.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ThemeModeControl extends StatelessWidget {
  const _ThemeModeControl();

  @override
  Widget build(BuildContext context) {
    final settings = ShowcaseSettings.instance;
    // The screen is not rebuilt when only the selected mode changes (Dark on
    // a dark platform), so the control listens to the settings itself.
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) =>
          ImpaktfullUiSegmentedControl<ImpaktfullUiThemeMode>(
            value: settings.themeMode,
            items: ImpaktfullUiThemeMode.values,
            onChanged: (value) => settings.themeMode = value,
            leadingBuilder: (context, item) => ImpaktfullUiAssetWidget(
              asset: ImpaktfullUiAsset.icon(_themeModeIcon(item)),
              size: 16,
            ),
            titleBuilder: (context, item) => switch (item) {
              ImpaktfullUiThemeMode.system => 'Auto',
              ImpaktfullUiThemeMode.light => 'Light',
              ImpaktfullUiThemeMode.dark => 'Dark',
            },
          ),
    );
  }
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton();

  @override
  Widget build(BuildContext context) {
    final settings = ShowcaseSettings.instance;
    final isDark = ImpaktfullUiTheme.of(context).brightness == Brightness.dark;
    return ImpaktfullUiIconButton(
      onTap: () => settings.themeMode = isDark
          ? ImpaktfullUiThemeMode.light
          : ImpaktfullUiThemeMode.dark,
      asset: ImpaktfullUiAsset.icon(
        isDark ? PhosphorIcons.sun : PhosphorIcons.moon,
      ),
      tooltip: isDark ? 'Light' : 'Dark',
    );
  }
}

IconData _themeModeIcon(ImpaktfullUiThemeMode mode) => switch (mode) {
  ImpaktfullUiThemeMode.system => PhosphorIcons.monitor,
  ImpaktfullUiThemeMode.light => PhosphorIcons.sun,
  ImpaktfullUiThemeMode.dark => PhosphorIcons.moon,
};
