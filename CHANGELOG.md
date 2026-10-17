# Changelog

## 2.0.0

Migrates to the standalone [`material_ui`](https://pub.dev/packages/material_ui)
package and fixes a set of navigation, performance and accessibility bugs.

### Breaking changes

* **Breaking**: Requires Flutter `>=3.47.0` and Dart `^3.13.0`.
* **Breaking**: Depends on `package:material_ui` instead of
  `package:flutter/material.dart`. The dialog now reads `Theme`,
  `ThemeExtension` and `MaterialLocalizations` from `material_ui`, so the app
  must use `material_ui`'s `MaterialApp`/`ThemeData`. Run
  `dart fix --apply --code=migrate_design_widgets` to migrate. Apps still on
  `package:flutter/material.dart` should stay on `fluid_dialog_plus` 1.x.
* **Breaking**: The default surface now follows the Material 3 dialog spec:
  `ColorScheme.surfaceContainerHigh` with a 28 px corner radius (was
  `surface` with 16 px). Pass `defaultDecoration` or set
  `FluidDialogTheme.defaultDecoration` to keep the old look.
* **Breaking**: `DialogNavigator.pushAndRemoveUntil` now matches
  `Navigator.pushAndRemoveUntil`: pages are tested from the top of the stack
  down, and if the predicate never matches, every page is removed. It used to
  test from the root up and kept every page when nothing matched.
* **Breaking**: `FluidDialogPage.alignment` is now `AlignmentGeometry`, so
  `AlignmentDirectional` works for right-to-left layouts.
* **Breaking**: `FluidDialog.forceClipContent` and
  `showFluidDialog(forceClipContent:)` are now `bool?`, so they can fall back to
  the theme. `showFluidDialog(barrierColor:)` is now `Color?` and defaults to
  `DialogThemeData.barrierColor`.
* **Breaking**: `DialogNavigatorProvider` is now an `InheritedNotifier` and its
  constructor is no longer `const`.

### Fixes

* **Fix**: `pushReplacement` now animates and gives the new page fresh state.
  Before, pages were keyed by stack index, so a replaced page kept the old
  page's `State` and skipped the transition.
* **Fix**: Calling `close()` twice, for example on a double tap, no longer pops
  the route underneath the dialog. If another route sits on top of the dialog,
  `close()` removes only the dialog's route.
* **Fix**: Calling `push`, `pop` or `close` after the dialog is gone, such as
  after an `await`, is now a no-op. It used to throw on a disposed notifier or
  a deactivated context. Check the new `DialogNavigator.isActive` to find out
  whether the dialog is still open.
* **Fix**: `onPageChanged` now picks up a new callback when the `FluidDialog`
  rebuilds. Before, the first callback was used forever.
* **Fix**: Widgets that call `DialogNavigator.of(context)` now rebuild when the
  page stack changes, so `canPop`, `pageCount` and `currentPage` stay current.
* **Fix**: A page that is animating out no longer takes taps, keeps focus, or
  gets read by screen readers. This stops a fast double tap from pushing twice.
* **Fix**: `InkWell`, `ListTile` and buttons inside a decorated page now show
  their ink splashes, and the "ink splashes may be invisible" assertion no
  longer fires.
* **Fix**: Page announcements use the ambient `Directionality` instead of a
  hard-coded `TextDirection.ltr`.

### Performance

* **Perf**: With `viewInsetsPadding: true`, a keyboard animation now only
  re-lays out the padding. It used to rebuild the whole page on every frame.
* **Perf**: The transparent `Material` uses `MaterialType.transparency`, which
  skips painting a surface.
* **Perf**: `FluidDialogTheme` implements `==` and `hashCode`, so an equal
  theme no longer counts as a theme change and starts a needless
  `AnimatedTheme` lerp.

### Features

* **Feat**: Dialog animations are skipped when the platform asks for reduced
  motion (`MediaQueryData.disableAnimations`).
* **Feat**: `FluidDialogPage.semanticLabel` now also names the dialog route
  for screen readers.
* **Feat**: `FluidDialogTheme` adds `transitionBuilder`, `maxWidth`,
  `maxHeight` and `forceClipContent`.
* **Feat**: Added `DialogNavigator.maybeOf` and `DialogNavigatorProvider.maybeOf`.
  `of` now throws a descriptive `FlutterError` when there is no dialog.
* **Feat**: `showFluidDialog` forwards `useSafeArea`, `fullscreenDialog`,
  `traversalEdgeBehavior`, `requestFocus` and `animationStyle` to `showDialog`.

### Chores

* **Chore**: Upgraded `very_good_analysis` to `^11.0.0`. The code uses Dart
  3.13 syntax (`new` constructor declarations, null-aware elements).
* **Chore**: The example app uses `material_ui`, `animations` 3 and
  `flutter_lints` 6, and shows `pushReplacement`, `popUntilRoot` and returning
  a result.
* **Chore**: Added regression tests for every fix above (44 tests).
* **Chore**: CI uses the Flutter package workflow, and its concurrency group is
  fixed.

## 1.0.0

First release as `fluid_dialog_plus`, forked from
[`fluid_dialog`](https://pub.dev/packages/fluid_dialog) 2.0.0.

* **Breaking**: Minimum SDK bumped to Dart 3.0 / Flutter 3.10.
* **Breaking**: `FluidDialog` is now a `StatefulWidget` (fixes ValueNotifier memory leak).
* **Breaking**: `FluidDialog` constructor params are now nullable (resolved from `FluidDialogTheme` or defaults).
* **Breaking**: `DialogNavigator.pop()` on root page now closes the dialog instead of crashing.
* **Fix**: Fixed `AnimatedSwitcher` not animating when pushing same widget type (added `KeyedSubtree` with page index).
* **Fix**: Fixed `AnimatedContainer` decoration using `transitionDuration` instead of `sizeDuration`.
* **Fix**: Fixed `getCurrentWidget()` catching `StateError` (now checks `isEmpty` explicitly).
* **Fix**: Added `PopScope` integration — back button pops dialog pages before closing.
* **Feat**: Added `DialogNavigator.canPop`, `currentPage`, `pageCount` getters.
* **Feat**: Added `DialogNavigator.pushReplacement()` to replace current page.
* **Feat**: Added `DialogNavigator.popUntilRoot()` to reset to root page.
* **Feat**: Added `DialogNavigator.pushAndRemoveUntil()` for conditional stack removal.
* **Feat**: Added `DialogNavigator.close<T>([T? result])` and `pop<T>([T? result])` for returning results.
* **Feat**: Added `FluidDialogPage.constraints` for per-page size constraints.
* **Feat**: Added `FluidDialogPage.transitionBuilder` for per-page transitions.
* **Feat**: Added `FluidDialogPage.semanticLabel` for accessibility announcements.
* **Feat**: Added `FluidDialog.maxWidth` and `maxHeight` for dialog size limits.
* **Feat**: Added `FluidDialog.onPageChanged` callback.
* **Feat**: Added `FluidDialog.forceClipContent` for clipping with rounded corners.
* **Feat**: Added `FluidDialogTheme` — `ThemeExtension` for global default configuration.
* **Feat**: Added `showFluidDialog()` convenience function with barrier, route, and anchor params.
* **Feat**: Added `Semantics(scopesRoute: true)` wrapper for accessibility.
* **Feat**: Pages list now uses `List.unmodifiable` to prevent accidental mutation.
* **Chore**: Updated SDK constraints to `>=3.0.0 <4.0.0`.
* **Chore**: Added comprehensive test suite (32 tests).
* **Chore**: Cleaned up example app dead code and fixed broken example test.

## 2.0.0 - 2023-06-29

* **Chore**: Updated flutter version and dependencies.

## 1.1.1

* **Docs**: Improved docs and readme.
* **Fix**: Updated dependencies

## 1.1.0

* **Breaking**: Renamed `dialogDecoration` to `defaultDecoration`.
* **Feat**: Added the ability to change the decoration of the dialog between routes.
* **Fix**: Fixed transition default animation not working properly.
* **Docs**: Improved docs and readme.
* **Refactor**: Now using [very_good_analysis](https://pub.dev/packages/very_good_analysis).

## 1.0.0

* initial release.
