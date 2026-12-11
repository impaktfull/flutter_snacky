<p align="center">
  <a href="https://example.snacky.opensource.impaktfull.com"><img src="https://raw.githubusercontent.com/impaktfull/flutter_snacky/main/assets/logo.svg" alt="Snacky" height="96"></a>
</p>

<p align="center"><b>You deserve a simple snack.</b><br>Snackbars and toasts for Flutter with one line of code, from anywhere in your app.</p>

<p align="center">
  <a href="https://pub.dev/packages/snacky"><img src="https://img.shields.io/pub/v/snacky.svg" alt="pub package"></a>
  <a href="https://pub.dev/packages/snacky/score"><img src="https://img.shields.io/pub/points/snacky" alt="pub points"></a>
  <a href="https://pub.dev/packages/snacky/score"><img src="https://img.shields.io/pub/likes/snacky" alt="pub likes"></a>
  <a href="https://github.com/impaktfull/flutter_snacky/actions/workflows/publish_to_githubpages.yaml"><img src="https://github.com/impaktfull/flutter_snacky/actions/workflows/publish_to_githubpages.yaml/badge.svg" alt="publish to github pages"></a>
  <a href="https://docs.page/impaktfull/flutter_snacky"><img src="https://img.shields.io/badge/docs-docs.page-7D64F2" alt="docs"></a>
  <a href="https://example.snacky.opensource.impaktfull.com"><img src="https://img.shields.io/badge/Live%20Demo-Available-7D64F2" alt="live demo"></a>
</p>

<p align="center">
  <b><a href="https://docs.page/impaktfull/flutter_snacky">Documentation</a></b> ·
  <b><a href="https://example.snacky.opensource.impaktfull.com">Live demo</a></b> ·
  <b><a href="https://pub.dev/packages/snacky">pub.dev</a></b> ·
  <b><a href="https://github.com/impaktfull/flutter_snacky/blob/main/CHANGELOG.md">Changelog</a></b>
</p>

[![The Snacky playground on a desktop and a phone, each showing a snacky](https://raw.githubusercontent.com/impaktfull/flutter_snacky/main/docs/assets/readme/hero.png)](https://example.snacky.opensource.impaktfull.com)

## Why Snacky

Most snackbar and toast packages ask a lot for a simple message. Snacky asks for one line, and still gives you full control when you need it.

- ⚡ **One line, from anywhere.** `SnackyController.instance.showMessage(...)` works from a button, a view model or a repository. No `BuildContext`, no `ScaffoldMessenger`.
- 🧭 **No Scaffold needed.** Snackies live in the overlay of your navigator, on top of every screen, so any screen can show one.
- 🍿 **One at a time.** A built-in queue shows snackies one after the other instead of piling them up. Close the active one, or all of them, whenever you like.
- 🎨 **Seven styles built in, yours in one class.** Simple, Gradient, Toast, shadcn/ui, Material 3, Accent bar and Soft out of the box, light and dark, with every colour, icon and text style overridable. Extend `SnackyBuilder` for a look of your own, or show any widget with `Snacky.widget`.
- 📐 **At home on every screen.** Full width at the top of a phone, a card in the corner of a desktop: set the width and location per breakpoint once, or place a single snacky anywhere.
- 🧩 **Built for real apps.** Success, error, warning, info and branded types, a close button, tap actions, action buttons, live progress, snackies that stay until they are closed, swipe to dismiss and a duration that follows the length of the text.
- 🪶 **No dependencies.** Only the Flutter SDK. Works with `MaterialApp`, `CupertinoApp` and `WidgetsApp`.

## Quick start

```bash
flutter pub add snacky
```

Wrap your app once:

```dart
import 'package:flutter/material.dart';
import 'package:snacky/snacky.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SnackyConfiguratorWidget(
      app: MaterialApp(
        // Optional: closes the snackies when a screen is pushed.
        navigatorObservers: [SnackyNavigationObserver()],
        home: const HomeScreen(),
      ),
    );
  }
}
```

Then show a snacky from anywhere:

```dart
SnackyController.instance.showMessage(
  (context) => const Snacky(
    title: 'Changes saved',
    subtitle: 'Your profile is up to date.',
    type: SnackyType.success,
  ),
);
```

The [Quick Start](https://docs.page/impaktfull/flutter_snacky/quick-start) walks through the rest.

## Seven styles built in, yours in one class

A builder draws every snacky of your app. Pass one of the builders that ship with Snacky to the configurator, tune it, or [write your own](https://docs.page/impaktfull/flutter_snacky/guides/builders):

```dart
SnackyConfiguratorWidget(
  snackyBuilder: const ShadcnSnackyBuilder(),
  app: MaterialApp(...),
)
```

[![Every snacky type in each built-in builder and in a builder of your own](https://raw.githubusercontent.com/impaktfull/flutter_snacky/main/docs/assets/readme/styles.png)](https://example.snacky.opensource.impaktfull.com/#/styles)

## Made for real apps

The [live demo](https://example.snacky.opensource.impaktfull.com) is a playground for every option, with its code, and shows Snacky in the situations an app runs into every day. In light and dark:

| [![The playground: every option of a snacky with a live preview and its code](https://raw.githubusercontent.com/impaktfull/flutter_snacky/main/docs/assets/readme/tour/playground.png)](https://example.snacky.opensource.impaktfull.com/#/)<br>**[Playground](https://example.snacky.opensource.impaktfull.com/#/)**<br>Change any option, see it live and copy the code. | [![Snacky in an app: confirm a save, undo a delete, follow an upload](https://raw.githubusercontent.com/impaktfull/flutter_snacky/main/docs/assets/readme/tour/demos.png)](https://example.snacky.opensource.impaktfull.com/#/demos)<br>**[In an app](https://example.snacky.opensource.impaktfull.com/#/demos)**<br>Confirm a save, undo a delete, follow an upload, retry a payment. |
|:-:|:-:|
| [![The queue: snackies shown one after the other](https://raw.githubusercontent.com/impaktfull/flutter_snacky/main/docs/assets/readme/tour/queue.png)](https://example.snacky.opensource.impaktfull.com/#/queue)<br>**[Queue](https://example.snacky.opensource.impaktfull.com/#/queue)**<br>Queue as many as you like and watch the controller show them in order. | [![Responsive: breakpoints and every location](https://raw.githubusercontent.com/impaktfull/flutter_snacky/main/docs/assets/readme/tour/responsive.png)](https://example.snacky.opensource.impaktfull.com/#/responsive)<br>**[Responsive](https://example.snacky.opensource.impaktfull.com/#/responsive)**<br>Breakpoints for every screen width, and every corner of the screen. |

Its source is in [`example/`](https://github.com/impaktfull/flutter_snacky/tree/main/example).

## Everything you can do

| | |
|---|---|
| [Showing snackies](https://docs.page/impaktfull/flutter_snacky/guides/showing-snackies) | Types, subtitles, durations, close buttons, tap actions, leading, trailing and bottom widgets. |
| [Custom widgets](https://docs.page/impaktfull/flutter_snacky/guides/custom-widgets) | `Snacky.widget`: any widget, with the same queue, transitions and swipe to dismiss. |
| [Builders & theming](https://docs.page/impaktfull/flutter_snacky/guides/builders) | The seven built-in builders, their options, and a builder of your own. |
| [Layout & responsive](https://docs.page/impaktfull/flutter_snacky/guides/layout) | Width and location per breakpoint, and six locations for a single snacky. |
| [Queue & controller](https://docs.page/impaktfull/flutter_snacky/guides/controller) | The queue, the active snacky, closing one or all, and more than one controller. |
| [Navigation](https://docs.page/impaktfull/flutter_snacky/guides/navigation) | Close the snackies when the user navigates with `SnackyNavigationObserver`. |
| [Architecture](https://docs.page/impaktfull/flutter_snacky/concepts/architecture) | How Snacky works, and why it works that way. |
| [API reference](https://docs.page/impaktfull/flutter_snacky/reference/api) | Every class and parameter. |

**[Read the documentation](https://docs.page/impaktfull/flutter_snacky)** or try everything in the [live demo](https://example.snacky.opensource.impaktfull.com).

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/impaktfull/flutter_snacky). See [`AGENTS.md`](https://github.com/impaktfull/flutter_snacky/blob/main/AGENTS.md) for how the repository is validated and released.

## License

BSD 3-Clause, see [LICENSE](https://github.com/impaktfull/flutter_snacky/blob/main/LICENSE).
