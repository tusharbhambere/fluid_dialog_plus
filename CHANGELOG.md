# Changelog

## 3.0.0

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
