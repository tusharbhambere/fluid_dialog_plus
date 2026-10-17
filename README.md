![cover](https://github.com/tusharbhambere/fluid_dialog_plus/blob/main/images/cover.png?raw=true)

# Fluid Dialog Plus

[![pub package](https://img.shields.io/pub/v/fluid_dialog_plus.svg)](https://pub.dev/packages/fluid_dialog_plus)
[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![License: MIT][license_badge]][license_link]

A dialog that can switch between multiple contents and animates size and alignment dynamically. Supports multi-page navigation, per-page transitions, theming, accessibility, and back button handling.

## Video Demo

![video demo](https://github.com/tusharbhambere/fluid_dialog_plus/blob/main/images/video.gif?raw=true)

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

## Requirements

- Flutter **>=3.47.0**
- Dart **>=3.13.0**
- Built on the standalone [`material_ui`](https://pub.dev/packages/material_ui) package (`import 'package:material_ui/material_ui.dart';`) instead of `package:flutter/material.dart`.

`FluidDialog` reads `FluidDialogTheme` from `material_ui`'s `Theme`, and `showFluidDialog` uses `material_ui`'s `showDialog`. Your app therefore needs to provide its theme through `material_ui` (for example `MaterialApp` from `package:material_ui`).

If your app still uses `package:flutter/material.dart`:

- Stay on **`fluid_dialog_plus: ^1.0.0`** until you migrate, or
- Migrate your app to `material_ui` (`dart fix --apply --code=migrate_design_widgets`). Any remaining legacy-material packages in your tree can be wrapped with `material_ui`'s `MaterialUiCompatibilityBridge`, which exposes the `material_ui` theme to them. The bridge only works in that direction: it cannot pass a legacy `ThemeData` to this package.

## Getting Started

Add to your `pubspec.yaml`:

```yaml
dependencies:
  fluid_dialog_plus: ^2.0.0
  material_ui: ^1.7.0
```

Then run:

```sh
flutter pub get
```

## Usage

All examples assume these imports:

```dart
import 'package:fluid_dialog_plus/fluid_dialog_plus.dart';
import 'package:material_ui/material_ui.dart';
```

To show a `FluidDialog` you typically use `showDialog`:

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

To **navigate** in the dialog, use the `DialogNavigator`. It works similarly to Flutter's navigator and is only available to widgets inside a `FluidDialog`:

```dart
TextButton(
  onPressed: () => DialogNavigator.of(context).push(
    FluidDialogPage(
      alignment: Alignment.center, // The dialog animates to its new alignment.
      builder: (context) => const SecondDialogPage(),
    ),
  ),
  child: const Text('Go to next page'),
),
```

Other navigation methods:

```dart
final navigator = DialogNavigator.of(context);

// Go back one page (closes the dialog when on the root page).
navigator.pop();

// Replace the current page.
navigator.pushReplacement(
  FluidDialogPage(builder: (context) => const OtherPage()),
);

// Return to the root page.
navigator.popUntilRoot();

// Close the dialog and return a result to showFluidDialog / showDialog.
navigator.close<String>('ok');
```

### Theming

Apply global defaults via `FluidDialogTheme` in `ThemeData.extensions`. Values passed directly to `FluidDialog` take precedence.

```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent),
    extensions: [
      FluidDialogTheme(
        defaultDecoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        sizeDuration: const Duration(milliseconds: 400),
      ),
    ],
  ),
  home: const HomePage(),
);
```

### Behavior notes

- Only the top page is mounted. Going back rebuilds the previous page from its `builder`, so keep state that must survive (form input, scroll position) outside the page.
- The system back button, `Esc`, and tapping the barrier go back one page while `canPop` is true, and close the dialog on the root page. Call `DialogNavigator.of(context).close()` to close from any page.
- Animations are skipped when the platform requests reduced motion.

## Migrating from 1.x

2.0.0 moves from `package:flutter/material.dart` to the standalone `material_ui` package. The widget and navigator APIs keep their names, but some behavior changed (Material 3 default surface, `pushAndRemoveUntil` semantics, nullable `forceClipContent`/`barrierColor`, `AlignmentGeometry` alignment). See the [CHANGELOG](https://github.com/tusharbhambere/fluid_dialog_plus/blob/main/CHANGELOG.md) for the full list.

1. Upgrade to Flutter >=3.47 and Dart >=3.13, and set `sdk: ^3.13.0` in your `pubspec.yaml`.
2. Bump the dependency to `fluid_dialog_plus: ^2.0.0` and add `material_ui: ^1.7.0`.
3. Migrate your imports from `package:flutter/material.dart` to `package:material_ui/material_ui.dart`:

   ```sh
   dart fix --apply --code=migrate_design_widgets
   ```

4. Make sure your `MaterialApp`/`ThemeData` (and so your `FluidDialogTheme` extension) come from `material_ui`. A `FluidDialogTheme` registered on a legacy `package:flutter/material.dart` `ThemeData` will not be found.
5. If you still depend on packages that use `package:flutter/material.dart`, wrap them (or your whole app via `MaterialApp.builder`) in `MaterialUiCompatibilityBridge`.

Take a look at the [example](https://github.com/tusharbhambere/fluid_dialog_plus/blob/main/example/lib/main.dart) or [demo](https://github.com/tusharbhambere/fluid_dialog_plus/blob/main/example/lib/demo.dart) for more code.

## Additional Information

- [API Documentation](https://pub.dev/documentation/fluid_dialog_plus/latest/)
- [GitHub Repository](https://github.com/tusharbhambere/fluid_dialog_plus)
- [Issue Tracker](https://github.com/tusharbhambere/fluid_dialog_plus/issues)

Based on [fluid_dialog](https://github.com/RoundedInfinity/fluid_dialog) by RoundedInfinity.

Contributions are welcome! Please file issues and pull requests on GitHub.

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
