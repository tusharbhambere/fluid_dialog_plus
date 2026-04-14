import 'package:fluid_dialog_plus/src/fluid_dialog_theme.dart';
import 'package:fluid_dialog_plus/src/navigator.dart';
import 'package:flutter/material.dart';

/// {@template fluid_dialog_docs}
/// A dialog that can switch between multiple contents
/// and animates size and alignment dynamically.
///
/// Control navigation with [DialogNavigator.of(context)].
///
/// Content is stored in [FluidDialogPage]s. The [rootPage] is the first page
/// in the navigation stack. Use [DialogNavigator] to push/pop pages.
///
/// The dialog size is determined by its child elements.
///
/// **Example:**
/// ```dart
/// showDialog(
///  context: context,
///  builder: (context) => FluidDialog(
///   rootPage: FluidDialogPage(
///     alignment: Alignment.bottomLeft,
///     builder: (context) => const TestDialog(),
///   ),
///  ),
/// );
/// ```
///
/// See also:
/// - [DialogNavigator] for navigating within a dialog.
/// - [FluidDialogPage] for creating pages.
/// - [FluidDialogTheme] for global theming.
/// {@endtemplate}
class FluidDialog extends StatefulWidget {
  /// {@macro fluid_dialog_docs}
  const FluidDialog({
    required this.rootPage,
    super.key,
    this.edgePadding,
    this.alignmentDuration,
    this.alignmentCurve,
    this.sizeDuration,
    this.sizeCurve,
    this.transitionBuilder,
    this.transitionDuration,
    this.reverseTransitionDuration,
    this.transitionCurve,
    this.reverseTransitionCurve,
    this.defaultDecoration,
    this.viewInsetsPadding,
    this.maxWidth,
    this.maxHeight,
    this.onPageChanged,
    this.forceClipContent = false,
  });

  /// The initial page shown by the dialog.
  final FluidDialogPage rootPage;

  /// Minimum padding on screen edges. Limits dialog size.
  ///
  /// When zero, the dialog can take up the entire screen.
  final EdgeInsetsGeometry? edgePadding;

  /// Duration for the dialog alignment animation.
  final Duration? alignmentDuration;

  /// Curve for the alignment animation.
  final Curve? alignmentCurve;

  /// Duration for the dialog size change animation.
  final Duration? sizeDuration;

  /// Curve for the size change animation.
  final Curve? sizeCurve;

  /// Duration for the new page appearing.
  final Duration? transitionDuration;

  /// Duration for the old page disappearing.
  final Duration? reverseTransitionDuration;

  /// Curve for the appearing page animation.
  final Curve? transitionCurve;

  /// Curve for the disappearing page animation.
  final Curve? reverseTransitionCurve;

  /// Transition builder for switching between pages.
  ///
  /// Defaults to a [FadeTransition]. Can be overridden per-page
  /// via [FluidDialogPage.transitionBuilder].
  final AnimatedSwitcherTransitionBuilder? transitionBuilder;

  /// Default decoration for the dialog surface.
  ///
  /// Typically a [BoxDecoration]. Can be overridden per-page
  /// via [FluidDialogPage.decoration].
  final Decoration? defaultDecoration;

  /// Whether to add padding for keyboard view insets.
  final bool? viewInsetsPadding;

  /// Maximum width of the dialog.
  final double? maxWidth;

  /// Maximum height of the dialog.
  final double? maxHeight;

  /// Called whenever the current page changes.
  final FluidDialogPageChangedCallback? onPageChanged;

  /// Whether to clip content that overflows the decorated container.
  ///
  /// Useful when using rounded corners with content that may overflow.
  final bool forceClipContent;

  @override
  State<FluidDialog> createState() => _FluidDialogState();
}

class _FluidDialogState extends State<FluidDialog> {
  late final ValueNotifier<List<FluidDialogPage>> _pages;
  late final DialogNavigator _navigator;

  @override
  void initState() {
    super.initState();
    _pages = ValueNotifier(List.unmodifiable([widget.rootPage]));
    _navigator = DialogNavigator(
      context: context,
      pages: _pages,
      onPageChanged: widget.onPageChanged,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = FluidDialogTheme.of(context);
    final effectiveEdgePadding =
        widget.edgePadding ?? theme?.edgePadding ?? const EdgeInsets.all(12);
    final effectiveAlignmentDuration = widget.alignmentDuration ??
        theme?.alignmentDuration ??
        const Duration(milliseconds: 500);
    final effectiveAlignmentCurve = widget.alignmentCurve ??
        theme?.alignmentCurve ??
        const Cubic(0.2, 0, 0, 1);
    final effectiveSizeDuration = widget.sizeDuration ??
        theme?.sizeDuration ??
        const Duration(milliseconds: 300);
    final effectiveSizeCurve =
        widget.sizeCurve ?? theme?.sizeCurve ?? const Cubic(0.2, 0, 0, 1);
    final effectiveTransitionDuration = widget.transitionDuration ??
        theme?.transitionDuration ??
        const Duration(milliseconds: 600);
    final effectiveReverseTransitionDuration =
        widget.reverseTransitionDuration ??
            theme?.reverseTransitionDuration ??
            const Duration(milliseconds: 100);
    final effectiveTransitionCurve = widget.transitionCurve ??
        theme?.transitionCurve ??
        Curves.easeInOutCubicEmphasized;
    final effectiveReverseTransitionCurve = widget.reverseTransitionCurve ??
        theme?.reverseTransitionCurve ??
        Curves.easeInOutCubicEmphasized;
    final effectiveViewInsetsPadding =
        widget.viewInsetsPadding ?? theme?.viewInsetsPadding ?? false;
    final effectiveDefaultDecoration =
        widget.defaultDecoration ?? theme?.defaultDecoration;

    return Padding(
      padding: effectiveEdgePadding,
      child: DialogNavigatorProvider(
        navigator: _navigator,
        child: Builder(
          builder: (context) {
            return ValueListenableBuilder<List<FluidDialogPage>>(
              valueListenable: _pages,
              builder: (context, value, _) {
                final page = value.last;
                final pageIndex = value.length - 1;

                final effectiveTransition =
                    page.transitionBuilder ?? widget.transitionBuilder;

                final decoration = page.decoration ??
                    effectiveDefaultDecoration ??
                    BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    );

                Widget content = KeyedSubtree(
                  key: ValueKey<int>(pageIndex),
                  child: page.builder(context),
                );

                if (page.constraints != null) {
                  content = ConstrainedBox(
                    constraints: page.constraints!,
                    child: content,
                  );
                }

                Widget dialog = AnimatedSwitcher(
                  duration: effectiveTransitionDuration,
                  reverseDuration: effectiveReverseTransitionDuration,
                  switchInCurve: effectiveTransitionCurve,
                  switchOutCurve: effectiveReverseTransitionCurve,
                  transitionBuilder: effectiveTransition ??
                      (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: child,
                        );
                      },
                  child: content,
                );

                dialog = AnimatedSize(
                  duration: effectiveSizeDuration,
                  curve: effectiveSizeCurve,
                  reverseDuration: effectiveSizeDuration,
                  child: dialog,
                );

                dialog = AnimatedContainer(
                  duration: effectiveSizeDuration,
                  curve: effectiveSizeCurve,
                  decoration: decoration,
                  clipBehavior:
                      widget.forceClipContent ? Clip.antiAlias : Clip.none,
                  child: dialog,
                );

                if (widget.maxWidth != null || widget.maxHeight != null) {
                  dialog = ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: widget.maxWidth ?? double.infinity,
                      maxHeight: widget.maxHeight ?? double.infinity,
                    ),
                    child: dialog,
                  );
                }

                dialog = Material(
                  borderOnForeground: false,
                  color: Colors.transparent,
                  child: dialog,
                );

                dialog = Semantics(
                  scopesRoute: true,
                  explicitChildNodes: true,
                  label: page.semanticLabel,
                  child: dialog,
                );

                return Padding(
                  padding: effectiveViewInsetsPadding
                      ? MediaQuery.viewInsetsOf(context)
                      : EdgeInsets.zero,
                  child: AnimatedAlign(
                    duration: effectiveAlignmentDuration,
                    curve: effectiveAlignmentCurve,
                    alignment: page.alignment,
                    child: PopScope(
                      canPop: !_navigator.canPop,
                      onPopInvokedWithResult: (didPop, _) {
                        if (!didPop && _navigator.canPop) {
                          _navigator.pop<void>();
                        }
                      },
                      child: dialog,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
