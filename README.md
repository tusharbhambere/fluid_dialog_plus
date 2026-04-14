![cover](https://github.com/RoundedInfinity/fluid_dialog/blob/main/images/cover.png?raw=true)

# Fluid Dialog Plus

[![pub package](https://img.shields.io/pub/v/fluid_dialog_plus.svg)](https://pub.dev/packages/fluid_dialog_plus)
[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

A dialog that can switch between multiple contents and animates size and alignment dynamically. Supports multi-page navigation, per-page transitions, theming, accessibility, and back button handling.

## Video Demo

![video demo](https://github.com/RoundedInfinity/fluid_dialog/blob/main/images/video.gif?raw=true)

## Features

- **Multi-page navigation** — push, pop, replace, and reset pages within a single dialog
- **Animated size and alignment** — smooth transitions when switching between pages
- **Per-page transitions** — customize the transition animation for each page
- **Theming** — use `FluidDialogTheme` to set global defaults via `ThemeExtension`
- **Accessibility** — `Semantics` scope, per-page `semanticLabel` announcements
- **Back button handling** — `PopScope` integration pops pages before closing
- **Convenience API** — `showFluidDialog()` wraps `showDialog` with all options
- **Result passing** — `close<T>()` and `pop<T>()` return results to the caller
- **Fully customizable** — decoration, constraints, curves, durations per page

## Getting Started

Add to your `pubspec.yaml`:

```yaml
dependencies:
  fluid_dialog_plus: ^1.0.0
```

Then run:

```sh
flutter pub get
```

## Usage

To show a `FluidDialog` you typically use Flutter's `showDialog` function:

```dart
showDialog(
 context: context,
 builder: (context) => FluidDialog(
  // Set the first page of the dialog.
  rootPage: FluidDialogPage(
    alignment: Alignment.bottomLeft, //Aligns the dialog to the bottom left.
    builder: (context) => const TestDialog(), // This can be any widget.
  ),
 ),
);
```

Or use the convenience function:

```dart
final result = await showFluidDialog<String>(
  context: context,
  rootPage: FluidDialogPage(
    alignment: Alignment.bottomLeft,
    builder: (context) => const MyDialog(),
  ),
  barrierDismissible: true,
);
```

To **navigate** in the dialog, use the `DialogNavigator`. It works similarly to Flutter's navigator:

```dart
TextButton(
  onPressed: () => DialogNavigator.of(context).push(
    FluidDialogPage(
      builder: (context) => const SecondDialogPage(),
    ),
  ),
  child: const Text('Go to next page'),
),
```

### Theming

Apply global defaults via `FluidDialogTheme`:

```dart
MaterialApp(
  theme: ThemeData(
    extensions: [
      FluidDialogTheme(
        defaultDecoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        sizeDuration: Duration(milliseconds: 400),
      ),
    ],
  ),
);
```

Take a look at the [example](https://github.com/RoundedInfinity/fluid_dialog/blob/main/example/lib/main.dart) or [demo](https://github.com/RoundedInfinity/fluid_dialog/blob/main/example/lib/demo.dart) for more code.

## Additional Information

- [API Documentation](https://pub.dev/documentation/fluid_dialog_plus/latest/)
- [GitHub Repository](https://github.com/RoundedInfinity/fluid_dialog)
- [Issue Tracker](https://github.com/RoundedInfinity/fluid_dialog/issues)

Contributions are welcome! Please file issues and pull requests on GitHub.

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
![cover](https://github.com/RoundedInfinity/fluid_dialog/blob/main/images/cover.png?raw=true)

# Fluid Dialog

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

A dialog that can switch between multiple contents and animates size and alignment dynamically.

### Video Demo

![video demo](https://github.com/RoundedInfinity/fluid_dialog/blob/main/images/video.gif?raw=true)

### Features 🎉

- Navigate between different pages
- Animated size and alignment
- Fully customizable

### Usage 🧪

To show a FluidDialog you typically use Flutter's `showDialog` function. You can also use your implementation to show the dialog.

Here's an example:

```dart
showDialog(
 context: context,
 builder: (context) => FluidDialog(
  // Set the first page of the dialog.
  rootPage: FluidDialogPage(
    alignment: Alignment.bottomLeft, //Aligns the dialog to the bottom left.
    builder: (context) => const TestDialog(), // This can be any widget.
  ),
 ),
);
```

To **navigate** in the dialog, use the `DialogNavigator`. It works similarly to the flutter navigator.

This only works for widgets in the FluidDialog

```dart
TextButton(
  onPressed: () => DialogNavigator.of(context).push(
    FluidDialogPage(
      builder: (context) => const SecondDialogPage(),
    ),
  ),
  child: const Text('Go to next page'),
),
```

Take a look at the [example](https://github.com/RoundedInfinity/fluid_dialog/blob/main/example/lib/main.dart) or [demo](https://github.com/RoundedInfinity/fluid_dialog/blob/main/example/lib/demo.dart) for more code.

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
