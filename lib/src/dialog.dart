/// @docImport 'package:fluid_dialog_plus/src/show_fluid_dialog.dart';
library;

import 'package:fluid_dialog_plus/src/fluid_dialog_theme.dart';
import 'package:fluid_dialog_plus/src/navigator.dart';
import 'package:material_ui/material_ui.dart';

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
/// Animations are skipped when the platform requests reduced motion
/// (`MediaQueryData.disableAnimations`).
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
/// - [showFluidDialog] for a convenience function to show a dialog.
/// {@endtemplate}
class FluidDialog extends StatefulWidget {
  /// {@macro fluid_dialog_docs}
  const new({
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
    this.forceClipContent,
  });

  /// The initial page shown by the dialog.
  ///
  /// Only read when the dialog is first built. Use [DialogNavigator] to
  /// change pages afterwards.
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
  /// Defaults to false.
  final bool? forceClipContent;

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
  void didUpdateWidget(FluidDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    _navigator.onPageChanged = widget.onPageChanged;
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = FluidDialogTheme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Duration duration(Duration? own, Duration? themed, Duration fallback) =>
        reduceMotion ? Duration.zero : own ?? themed ?? fallback;

    final config = _DialogConfig(
      alignmentDuration: duration(
        widget.alignmentDuration,
        theme?.alignmentDuration,
        const Duration(milliseconds: 500),
      ),
      alignmentCurve:
          widget.alignmentCurve ??
          theme?.alignmentCurve ??
          const Cubic(0.2, 0, 0, 1),
      sizeDuration: duration(
        widget.sizeDuration,
        theme?.sizeDuration,
        const Duration(milliseconds: 300),
      ),
      sizeCurve:
          widget.sizeCurve ?? theme?.sizeCurve ?? const Cubic(0.2, 0, 0, 1),
      transitionDuration: duration(
        widget.transitionDuration,
        theme?.transitionDuration,
        const Duration(milliseconds: 600),
      ),
      reverseTransitionDuration: duration(
        widget.reverseTransitionDuration,
        theme?.reverseTransitionDuration,
        const Duration(milliseconds: 100),
      ),
      transitionCurve:
          widget.transitionCurve ??
          theme?.transitionCurve ??
          Curves.easeInOutCubicEmphasized,
      reverseTransitionCurve:
          widget.reverseTransitionCurve ??
          theme?.reverseTransitionCurve ??
          Curves.easeInOutCubicEmphasized,
      transitionBuilder: widget.transitionBuilder ?? theme?.transitionBuilder,
      decoration:
          widget.defaultDecoration ??
          theme?.defaultDecoration ??
          BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(28),
          ),
      maxWidth: widget.maxWidth ?? theme?.maxWidth,
      maxHeight: widget.maxHeight ?? theme?.maxHeight,
      clip: (widget.forceClipContent ?? theme?.forceClipContent ?? false)
          ? Clip.antiAlias
          : Clip.none,
    );

    final viewInsetsPadding =
        widget.viewInsetsPadding ?? theme?.viewInsetsPadding ?? false;

    Widget child = DialogNavigatorProvider(
      navigator: _navigator,
      child: ValueListenableBuilder<List<FluidDialogPage>>(
        valueListenable: _pages,
        builder: (context, pages, _) => _FluidDialogBody(
          pages: pages,
          navigator: _navigator,
          config: config,
        ),
      ),
    );

    // Kept outside the page subtree so keyboard animations only relayout
    // the padding instead of rebuilding the page content every frame.
    if (viewInsetsPadding) {
      child = _ViewInsetsPadding(child: child);
    }

    return Padding(
      padding:
          widget.edgePadding ?? theme?.edgePadding ?? const EdgeInsets.all(12),
      child: child,
    );
  }
}

/// Resolved animation and appearance values for a [FluidDialog].
class _DialogConfig {
  const new({
    required this.alignmentDuration,
    required this.alignmentCurve,
    required this.sizeDuration,
    required this.sizeCurve,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    required this.transitionCurve,
    required this.reverseTransitionCurve,
    required this.transitionBuilder,
    required this.decoration,
    required this.maxWidth,
    required this.maxHeight,
    required this.clip,
  });

  final Duration alignmentDuration;
  final Curve alignmentCurve;
  final Duration sizeDuration;
  final Curve sizeCurve;
  final Duration transitionDuration;
  final Duration reverseTransitionDuration;
  final Curve transitionCurve;
  final Curve reverseTransitionCurve;
  final AnimatedSwitcherTransitionBuilder? transitionBuilder;
  final Decoration decoration;
  final double? maxWidth;
  final double? maxHeight;
  final Clip clip;
}

class _FluidDialogBody extends StatelessWidget {
  const new({
    required this.pages,
    required this.navigator,
    required this.config,
  });

  final List<FluidDialogPage> pages;
  final DialogNavigator navigator;
  final _DialogConfig config;

  static Widget _fadeTransition(Widget child, Animation<double> animation) =>
      FadeTransition(opacity: animation, child: child);

  // Outgoing pages stay visible while they animate out, but must not
  // receive taps, keep focus, or be read by screen readers.
  static Widget _layoutBuilder(Widget? current, List<Widget> previous) {
    return Stack(
      alignment: Alignment.center,
      children: [
        for (final child in previous)
          IgnorePointer(
            child: ExcludeFocus(child: ExcludeSemantics(child: child)),
          ),
        ?current,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = pages.last;
    // Only the top page is mounted: going back rebuilds the previous page
    // from its builder, so keep state that must survive outside the page.
    final pageIndex = pages.length - 1;

    // Keyed by position and page identity so that replacing a page (same
    // index, different page) animates and resets state.
    Widget content = KeyedSubtree(
      key: ValueKey<(int, FluidDialogPage)>((pageIndex, page)),
      child: page.constraints == null
          ? Builder(builder: page.builder)
          : ConstrainedBox(
              constraints: page.constraints!,
              child: Builder(builder: page.builder),
            ),
    );

    content = AnimatedSwitcher(
      duration: config.transitionDuration,
      reverseDuration: config.reverseTransitionDuration,
      switchInCurve: config.transitionCurve,
      switchOutCurve: config.reverseTransitionCurve,
      transitionBuilder:
          page.transitionBuilder ?? config.transitionBuilder ?? _fadeTransition,
      layoutBuilder: _layoutBuilder,
      child: content,
    );

    content = AnimatedSize(
      duration: config.sizeDuration,
      curve: config.sizeCurve,
      child: content,
    );

    // The transparent Material sits inside the decoration so ink splashes
    // (InkWell, ListTile, buttons) paint above the dialog surface.
    content = AnimatedContainer(
      duration: config.sizeDuration,
      curve: config.sizeCurve,
      decoration: page.decoration ?? config.decoration,
      clipBehavior: config.clip,
      child: Material(type: MaterialType.transparency, child: content),
    );

    if (config.maxWidth != null || config.maxHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: config.maxWidth ?? double.infinity,
          maxHeight: config.maxHeight ?? double.infinity,
        ),
        child: content,
      );
    }

    content = Semantics(
      scopesRoute: true,
      namesRoute: page.semanticLabel != null,
      explicitChildNodes: true,
      label: page.semanticLabel,
      child: content,
    );

    return AnimatedAlign(
      duration: config.alignmentDuration,
      curve: config.alignmentCurve,
      alignment: page.alignment,
      child: PopScope<Object?>(
        canPop: !navigator.canPop,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && navigator.canPop) navigator.pop<void>();
        },
        child: content,
      ),
    );
  }
}

class _ViewInsetsPadding extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(padding: MediaQuery.viewInsetsOf(context), child: child);
  }
}
