import 'dart:ui' show lerpDouble;

import 'package:fluid_dialog_plus/src/dialog.dart' show FluidDialog;
import 'package:material_ui/material_ui.dart';

/// {@template fluid_dialog_theme}
/// Theme extension for configuring default [FluidDialog] appearance.
///
/// Add to your [ThemeData] to set global defaults:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: [
///       FluidDialogTheme(
///         defaultDecoration: BoxDecoration(
///           color: Colors.white,
///           borderRadius: BorderRadius.circular(16),
///         ),
///         sizeDuration: Duration(milliseconds: 400),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// Values set directly on [FluidDialog] take precedence over theme values.
/// {@endtemplate}
@immutable
class FluidDialogTheme extends ThemeExtension<FluidDialogTheme> {
  /// {@macro fluid_dialog_theme}
  const new({
    this.edgePadding,
    this.alignmentDuration,
    this.alignmentCurve,
    this.sizeDuration,
    this.sizeCurve,
    this.transitionDuration,
    this.reverseTransitionDuration,
    this.transitionCurve,
    this.reverseTransitionCurve,
    this.defaultDecoration,
    this.viewInsetsPadding,
    this.transitionBuilder,
    this.maxWidth,
    this.maxHeight,
    this.forceClipContent,
  });

  /// Default edge padding for dialogs.
  final EdgeInsetsGeometry? edgePadding;

  /// Default alignment animation duration.
  final Duration? alignmentDuration;

  /// Default alignment animation curve.
  final Curve? alignmentCurve;

  /// Default size animation duration.
  final Duration? sizeDuration;

  /// Default size animation curve.
  final Curve? sizeCurve;

  /// Default page transition duration.
  final Duration? transitionDuration;

  /// Default reverse transition duration.
  final Duration? reverseTransitionDuration;

  /// Default page transition curve.
  final Curve? transitionCurve;

  /// Default reverse transition curve.
  final Curve? reverseTransitionCurve;

  /// Default decoration for dialog surface.
  final Decoration? defaultDecoration;

  /// Default value for keyboard view insets padding.
  final bool? viewInsetsPadding;

  /// Default transition builder for switching between pages.
  final AnimatedSwitcherTransitionBuilder? transitionBuilder;

  /// Default maximum width of dialogs.
  final double? maxWidth;

  /// Default maximum height of dialogs.
  final double? maxHeight;

  /// Default value for clipping dialog content to its decoration.
  final bool? forceClipContent;

  /// Retrieves the [FluidDialogTheme] from the nearest [Theme].
  ///
  /// Returns null if no [FluidDialogTheme] is found.
  static FluidDialogTheme? of(BuildContext context) {
    return Theme.of(context).extension<FluidDialogTheme>();
  }

  @override
  FluidDialogTheme copyWith({
    EdgeInsetsGeometry? edgePadding,
    Duration? alignmentDuration,
    Curve? alignmentCurve,
    Duration? sizeDuration,
    Curve? sizeCurve,
    Duration? transitionDuration,
    Duration? reverseTransitionDuration,
    Curve? transitionCurve,
    Curve? reverseTransitionCurve,
    Decoration? defaultDecoration,
    bool? viewInsetsPadding,
    AnimatedSwitcherTransitionBuilder? transitionBuilder,
    double? maxWidth,
    double? maxHeight,
    bool? forceClipContent,
  }) {
    return FluidDialogTheme(
      edgePadding: edgePadding ?? this.edgePadding,
      alignmentDuration: alignmentDuration ?? this.alignmentDuration,
      alignmentCurve: alignmentCurve ?? this.alignmentCurve,
      sizeDuration: sizeDuration ?? this.sizeDuration,
      sizeCurve: sizeCurve ?? this.sizeCurve,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      reverseTransitionDuration:
          reverseTransitionDuration ?? this.reverseTransitionDuration,
      transitionCurve: transitionCurve ?? this.transitionCurve,
      reverseTransitionCurve:
          reverseTransitionCurve ?? this.reverseTransitionCurve,
      defaultDecoration: defaultDecoration ?? this.defaultDecoration,
      viewInsetsPadding: viewInsetsPadding ?? this.viewInsetsPadding,
      transitionBuilder: transitionBuilder ?? this.transitionBuilder,
      maxWidth: maxWidth ?? this.maxWidth,
      maxHeight: maxHeight ?? this.maxHeight,
      forceClipContent: forceClipContent ?? this.forceClipContent,
    );
  }

  @override
  FluidDialogTheme lerp(covariant FluidDialogTheme? other, double t) {
    if (other == null) return this;
    return FluidDialogTheme(
      edgePadding: EdgeInsetsGeometry.lerp(edgePadding, other.edgePadding, t),
      alignmentDuration: t < 0.5 ? alignmentDuration : other.alignmentDuration,
      alignmentCurve: t < 0.5 ? alignmentCurve : other.alignmentCurve,
      sizeDuration: t < 0.5 ? sizeDuration : other.sizeDuration,
      sizeCurve: t < 0.5 ? sizeCurve : other.sizeCurve,
      transitionDuration: t < 0.5
          ? transitionDuration
          : other.transitionDuration,
      reverseTransitionDuration: t < 0.5
          ? reverseTransitionDuration
          : other.reverseTransitionDuration,
      transitionCurve: t < 0.5 ? transitionCurve : other.transitionCurve,
      reverseTransitionCurve: t < 0.5
          ? reverseTransitionCurve
          : other.reverseTransitionCurve,
      defaultDecoration: Decoration.lerp(
        defaultDecoration,
        other.defaultDecoration,
        t,
      ),
      viewInsetsPadding: t < 0.5 ? viewInsetsPadding : other.viewInsetsPadding,
      transitionBuilder: t < 0.5 ? transitionBuilder : other.transitionBuilder,
      maxWidth: _lerpNullableDouble(maxWidth, other.maxWidth, t),
      maxHeight: _lerpNullableDouble(maxHeight, other.maxHeight, t),
      forceClipContent: t < 0.5 ? forceClipContent : other.forceClipContent,
    );
  }

  // Lerps only when both sides are set; otherwise snaps at the midpoint so
  // an unset limit is not interpolated from zero.
  static double? _lerpNullableDouble(double? a, double? b, double t) {
    if (a == null || b == null) return t < 0.5 ? a : b;
    return lerpDouble(a, b, t);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FluidDialogTheme &&
        other.edgePadding == edgePadding &&
        other.alignmentDuration == alignmentDuration &&
        other.alignmentCurve == alignmentCurve &&
        other.sizeDuration == sizeDuration &&
        other.sizeCurve == sizeCurve &&
        other.transitionDuration == transitionDuration &&
        other.reverseTransitionDuration == reverseTransitionDuration &&
        other.transitionCurve == transitionCurve &&
        other.reverseTransitionCurve == reverseTransitionCurve &&
        other.defaultDecoration == defaultDecoration &&
        other.viewInsetsPadding == viewInsetsPadding &&
        other.transitionBuilder == transitionBuilder &&
        other.maxWidth == maxWidth &&
        other.maxHeight == maxHeight &&
        other.forceClipContent == forceClipContent;
  }

  @override
  int get hashCode => Object.hash(
    edgePadding,
    alignmentDuration,
    alignmentCurve,
    sizeDuration,
    sizeCurve,
    transitionDuration,
    reverseTransitionDuration,
    transitionCurve,
    reverseTransitionCurve,
    defaultDecoration,
    viewInsetsPadding,
    transitionBuilder,
    maxWidth,
    maxHeight,
    forceClipContent,
  );
}
