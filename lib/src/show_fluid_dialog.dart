import 'package:fluid_dialog_plus/src/dialog.dart';
import 'package:fluid_dialog_plus/src/navigator.dart';
import 'package:material_ui/material_ui.dart';

/// {@template show_fluid_dialog}
/// Shows a [FluidDialog] using Flutter's [showDialog].
///
/// This is a convenience function that wraps [showDialog] with
/// all common configuration options.
///
/// [barrierColor] defaults to the ambient `DialogThemeData.barrierColor`,
/// falling back to `Colors.black54`.
///
/// Returns a `Future<T?>` that resolves when the dialog is closed,
/// with the optional result passed to [DialogNavigator.close].
///
/// **Example:**
/// ```dart
/// final result = await showFluidDialog<String>(
///   context: context,
///   rootPage: FluidDialogPage(
///     alignment: Alignment.bottomLeft,
///     builder: (context) => const MyDialog(),
///   ),
///   barrierDismissible: true,
/// );
/// ```
/// {@endtemplate}
Future<T?> showFluidDialog<T>({
  required BuildContext context,
  required FluidDialogPage rootPage,
  EdgeInsetsGeometry? edgePadding,
  Duration? alignmentDuration,
  Curve? alignmentCurve,
  Duration? sizeDuration,
  Curve? sizeCurve,
  AnimatedSwitcherTransitionBuilder? transitionBuilder,
  Duration? transitionDuration,
  Duration? reverseTransitionDuration,
  Curve? transitionCurve,
  Curve? reverseTransitionCurve,
  Decoration? defaultDecoration,
  bool? viewInsetsPadding,
  double? maxWidth,
  double? maxHeight,
  FluidDialogPageChangedCallback? onPageChanged,
  bool? forceClipContent,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useSafeArea = true,
  bool fullscreenDialog = false,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  TraversalEdgeBehavior? traversalEdgeBehavior,
  bool? requestFocus,
  AnimationStyle? animationStyle,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useSafeArea: useSafeArea,
    fullscreenDialog: fullscreenDialog,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    traversalEdgeBehavior: traversalEdgeBehavior,
    requestFocus: requestFocus,
    animationStyle: animationStyle,
    builder: (context) => FluidDialog(
      rootPage: rootPage,
      edgePadding: edgePadding,
      alignmentDuration: alignmentDuration,
      alignmentCurve: alignmentCurve,
      sizeDuration: sizeDuration,
      sizeCurve: sizeCurve,
      transitionBuilder: transitionBuilder,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      transitionCurve: transitionCurve,
      reverseTransitionCurve: reverseTransitionCurve,
      defaultDecoration: defaultDecoration,
      viewInsetsPadding: viewInsetsPadding,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      onPageChanged: onPageChanged,
      forceClipContent: forceClipContent,
    ),
  );
}
