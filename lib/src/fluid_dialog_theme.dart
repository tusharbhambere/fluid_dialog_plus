import 'package:fluid_dialog_plus/fluid_dialog_plus.dart' show FluidDialog;
import 'package:fluid_dialog_plus/src/dialog.dart' show FluidDialog;
import 'package:flutter/material.dart';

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
class FluidDialogTheme extends ThemeExtension<FluidDialogTheme> {
  /// {@macro fluid_dialog_theme}
  const FluidDialogTheme({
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
    );
  }

  @override
  FluidDialogTheme lerp(covariant FluidDialogTheme? other, double t) {
    if (other is! FluidDialogTheme) return this;
    return FluidDialogTheme(
      edgePadding: EdgeInsetsGeometry.lerp(edgePadding, other.edgePadding, t),
      alignmentDuration: t < 0.5 ? alignmentDuration : other.alignmentDuration,
      alignmentCurve: t < 0.5 ? alignmentCurve : other.alignmentCurve,
      sizeDuration: t < 0.5 ? sizeDuration : other.sizeDuration,
      sizeCurve: t < 0.5 ? sizeCurve : other.sizeCurve,
      transitionDuration:
          t < 0.5 ? transitionDuration : other.transitionDuration,
      reverseTransitionDuration:
          t < 0.5 ? reverseTransitionDuration : other.reverseTransitionDuration,
      transitionCurve: t < 0.5 ? transitionCurve : other.transitionCurve,
      reverseTransitionCurve:
          t < 0.5 ? reverseTransitionCurve : other.reverseTransitionCurve,
      defaultDecoration:
          Decoration.lerp(defaultDecoration, other.defaultDecoration, t),
      viewInsetsPadding: t < 0.5 ? viewInsetsPadding : other.viewInsetsPadding,
    );
  }
}
