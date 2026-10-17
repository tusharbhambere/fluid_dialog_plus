import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Signature for callbacks when the dialog page changes.
typedef FluidDialogPageChangedCallback = void Function(
  FluidDialogPage page,
  int index,
);

/// {@template dialog_navigator_provider_docs}
/// Provides a [DialogNavigator] to its descendants.
///
/// Access via `DialogNavigator.of(context)`. Widgets that do so rebuild
/// whenever the page stack changes, so getters such as
/// [DialogNavigator.canPop] stay current.
///
/// See also:
/// - [DialogNavigator] for navigating a dialog.
/// - [FluidDialogPage] for creating pages.
/// {@endtemplate}
class DialogNavigatorProvider
    extends InheritedNotifier<ValueNotifier<List<FluidDialogPage>>> {
  /// {@macro dialog_navigator_provider_docs}
  new({required this.navigator, required super.child, super.key})
    : super(notifier: navigator.pages);

  /// The [DialogNavigator] provided by this widget.
  final DialogNavigator navigator;

  /// The closest instance of this class that encloses the given context.
  ///
  /// Throws a [FlutterError] if there is none.
  static DialogNavigatorProvider of(BuildContext context) {
    final result = maybeOf(context);
    if (result == null) {
      throw FlutterError.fromParts([
        ErrorSummary('No DialogNavigatorProvider found in context.'),
        ErrorDescription(
          'DialogNavigator.of() was called with a context that is not a '
          'descendant of a FluidDialog.',
        ),
        ErrorHint(
          'Call DialogNavigator.of() from within a FluidDialogPage.builder, '
          'or use DialogNavigator.maybeOf() if the dialog is optional.',
        ),
      ]);
    }
    return result;
  }

  /// The closest instance of this class that encloses the given context,
  /// or null if there is none.
  static DialogNavigatorProvider? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<DialogNavigatorProvider>();
  }

  @override
  bool updateShouldNotify(DialogNavigatorProvider oldWidget) =>
      super.updateShouldNotify(oldWidget) || navigator != oldWidget.navigator;
}

/// {@template dialog_navigator_docs}
/// Controls navigation within a `FluidDialog`.
///
/// Use [push], [pop], [pushReplacement], [pushAndRemoveUntil] and
/// [popUntilRoot] to navigate between pages, and [close] to dismiss the
/// whole dialog.
///
/// {@macro dialog_navigator_example}
/// {@endtemplate}
class DialogNavigator {
  /// {@macro dialog_navigator_docs}
  new({required this.pages, required this.context, this.onPageChanged});

  /// The pages stored in the navigation stack.
  ///
  /// Do not modify directly. Use [push] and [pop] instead.
  final ValueNotifier<List<FluidDialogPage>> pages;

  /// `BuildContext` used for navigation.
  final BuildContext context;

  /// Called whenever the current page changes.
  ///
  /// `FluidDialog` keeps this in sync with its own `onPageChanged`.
  FluidDialogPageChangedCallback? onPageChanged;

  bool _closed = false;

  /// Gets the [DialogNavigator] from the closest [DialogNavigatorProvider].
  ///
  /// Must be called within a [FluidDialogPage] or where a
  /// [DialogNavigatorProvider] exists in the widget tree.
  static DialogNavigator of(BuildContext context) {
    return DialogNavigatorProvider.of(context).navigator;
  }

  /// Like [of], but returns null when no dialog encloses [context].
  static DialogNavigator? maybeOf(BuildContext context) {
    return DialogNavigatorProvider.maybeOf(context)?.navigator;
  }

  /// The current page at the top of the navigation stack.
  FluidDialogPage get currentPage => pages.value.last;

  /// The number of pages in the navigation stack.
  int get pageCount => pages.value.length;

  /// Whether the navigator can pop (has more than one page).
  bool get canPop => pages.value.length > 1;

  /// Whether navigation calls still have an effect.
  ///
  /// False once the dialog has been closed or removed from the tree.
  bool get isActive => !_closed && context.mounted;

  void _setPages(List<FluidDialogPage> next) {
    if (!isActive) return;
    pages.value = List.unmodifiable(next);
    _notifyPageChanged();
  }

  void _notifyPageChanged() {
    final current = pages.value;
    onPageChanged?.call(current.last, current.length - 1);
    final label = current.last.semanticLabel;
    if (label == null) return;
    final view = View.maybeOf(context);
    if (view == null) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        view,
        label,
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
    );
  }

  /// Pushes a new [FluidDialogPage] onto the navigation stack.
  ///
  /// Size and alignment will be changed automatically.
  ///
  /// {@template dialog_navigator_example}
  /// **Example:**
  /// ```dart
  /// DialogNavigator.of(context).push(
  ///   FluidDialogPage(
  ///     builder: (context) => Text('Gday'),
  ///  ),
  /// );
  /// ```
  /// {@endtemplate}
  void push(FluidDialogPage page) {
    _setPages([...pages.value, page]);
  }

  /// Goes back one page.
  ///
  /// If on the root page, closes the entire dialog instead and completes
  /// the dialog's future with [result].
  void pop<T>([T? result]) {
    if (!canPop) {
      close(result);
      return;
    }
    _setPages(pages.value.sublist(0, pages.value.length - 1));
  }

  /// Replaces the current page with [page].
  ///
  /// The root page can also be replaced.
  void pushReplacement(FluidDialogPage page) {
    _setPages([...pages.value.sublist(0, pages.value.length - 1), page]);
  }

  /// Pushes [page] and then removes pages below it until [predicate]
  /// returns true.
  ///
  /// Mirrors [NavigatorState.pushAndRemoveUntil]: pages are tested from the
  /// top of the stack downwards, and the first page for which [predicate]
  /// returns true (and every page below it) is kept. If [predicate] never
  /// returns true, every existing page is removed and [page] becomes the
  /// root page.
  void pushAndRemoveUntil(
    FluidDialogPage page,
    bool Function(FluidDialogPage page) predicate,
  ) {
    final current = pages.value;
    var keep = current.length;
    while (keep > 0 && !predicate(current[keep - 1])) {
      keep--;
    }
    _setPages([...current.sublist(0, keep), page]);
  }

  /// Pops all pages and returns to the root page.
  void popUntilRoot() {
    if (pages.value.length <= 1) return;
    _setPages([pages.value.first]);
  }

  /// Closes the entire dialog.
  ///
  /// Optionally returns [result] to the caller of `showDialog`.
  ///
  /// Calling this more than once, or after the dialog has been removed,
  /// has no effect. If another route has been pushed on top of the dialog,
  /// only the dialog's route is removed.
  void close<T>([T? result]) {
    if (!isActive) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isActive) return;
    _closed = true;
    if (route == null || route.isCurrent) {
      Navigator.of(context).pop(result);
    } else {
      route.navigator!.removeRoute<Object?>(route, result);
    }
  }

  /// Returns the widget of the current page wrapped in a [Builder].
  Widget getCurrentWidget() {
    if (pages.value.isEmpty) {
      throw StateError(
        'No pages in navigation stack. '
        'Ensure at least one FluidDialogPage exists.',
      );
    }
    final page = pages.value.last;
    return Builder(builder: page.builder);
  }
}

/// {@template fluid_dialog_page}
/// A page for the `FluidDialog`.
///
/// Contains the widget content, alignment, decoration, optional constraints,
/// per-page transition, and accessibility label.
/// {@endtemplate}
class FluidDialogPage {
  /// {@macro fluid_dialog_page}
  const new({
    required this.builder,
    this.decoration,
    this.alignment = Alignment.center,
    this.constraints,
    this.transitionBuilder,
    this.semanticLabel,
  });

  /// Builds the widget shown in the dialog.
  ///
  /// The `context` contains a [DialogNavigator] accessible
  /// via `DialogNavigator.of(context)`.
  final WidgetBuilder builder;

  /// The alignment of the dialog when this page is active.
  ///
  /// Defaults to `Alignment.center`.
  final AlignmentGeometry alignment;

  /// The [Decoration] used for this page.
  ///
  /// Typically a [BoxDecoration]. Overrides `FluidDialog.defaultDecoration`.
  final Decoration? decoration;

  /// Optional size constraints for this page.
  ///
  /// When non-null, wraps the page content in a [ConstrainedBox].
  final BoxConstraints? constraints;

  /// Optional per-page transition builder.
  ///
  /// Overrides `FluidDialog.transitionBuilder` for this page only.
  final AnimatedSwitcherTransitionBuilder? transitionBuilder;

  /// Semantic label announced when this page becomes active.
  ///
  /// Also used as the name of the dialog route for screen readers.
  /// When non-null, the label is announced via
  /// [SemanticsService.sendAnnouncement].
  final String? semanticLabel;
}
