# fluid_dialog_plus example

Demo app for [`fluid_dialog_plus`](https://pub.dev/packages/fluid_dialog_plus),
built with the standalone [`material_ui`](https://pub.dev/packages/material_ui)
package.

Requires Flutter >=3.47 and Dart >=3.13.

```sh
flutter pub get
flutter create . --platforms=web,macos   # generate platform folders once
flutter run
```

- `lib/main.dart` sets up the app theme and a global `FluidDialogTheme`.
- `lib/demo.dart` shows multi-page navigation, alignment changes,
  `pushReplacement`, `popUntilRoot`, closing with a result, and
  `showFluidDialog`.
