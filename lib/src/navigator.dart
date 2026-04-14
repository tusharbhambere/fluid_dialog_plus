import 'package:fluid_dialog_plus/fluid_dialog_plus.dart' show FluidDialog;
import 'package:fluid_dialog_plus/src/dialog.dart' show FluidDialog;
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
/// Access via `DialogNavigator.of(context)`.
///
/// See also:
/// - [DialogNavigator] for navigating a dialog.
/// - [FluidDialogPage] for creating pages.
/// {@endtemplate}
class DialogNavigatorProvider extends InheritedWidget {
  /// {@macro dialog_navigator_provider_docs}
  const DialogNavigatorProvider({
    required this.navigator,
    required super.child,
    super.key,
  });

  /// The [DialogNavigator] provided by this widget.
  final DialogNavigator navigator;

  /// The state from the closest instance of this class
  /// that encloses the given context.
  static DialogNavigatorProvider of(BuildContext context) {
    final result =
        context.dependOnInheritedWidgetOfExactType<DialogNavigatorProvider>();
    assert(result != null, 'No DialogNavigatorProvider found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(DialogNavigatorProvider oldWidget) =>
      navigator != oldWidget.navigator;
}

/// {@template dialog_navigator_docs}
/// Controls navigation within a `FluidDialog`.
///
/// Use [push], [pop], [pushReplacement], and [popUntilRoot] to navigate.
///
/// {@macro dialog_navigator_example}
/// {@endtemplate}
class DialogNavigator {
  /// {@macro dialog_navigator_docs}
  DialogNavigator({
    required this.pages,
    required this.context,
    this.onPageChanged,
  });

  /// The pages stored in the navigation stack.
  ///
  /// Do not modify directly. Use [push] and [pop] instead.
  final ValueNotifier<List<FluidDialogPage>> pages;

  /// `BuildContext` used for navigation.
  final BuildContext context;

  /// Called whenever the current page changes.
  final FluidDialogPageChangedCallback? onPageChanged;

  /// Gets the [DialogNavigator] from the closest [DialogNavigatorProvider].
  ///
  /// Must be called within a [FluidDialogPage] or where a
  /// [DialogNavigatorProvider] exists in the widget tree.
  static DialogNavigator of(BuildContext context) {
    return DialogNavigatorProvider.of(context).navigator;
  }

  /// The current page at the top of the navigation stack.
  FluidDialogPage get currentPage => pages.value.last;

  /// The number of pages in the navigation stack.
  int get pageCount => pages.value.length;

  /// Whether the navigator can pop (has more than one page).
  bool get canPop => pages.value.length > 1;

  void _notifyPageChanged() {
    final current = pages.value;
    onPageChanged?.call(current.last, current.length - 1);
    final label = current.last.semanticLabel;
    if (label != null) {
      final view = View.maybeOf(context);
      if (view != null) {
        SemanticsService.sendAnnouncement(view, label, TextDirection.ltr);
      }
    }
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
    pages.value = List.unmodifiable([...pages.value, page]);
    _notifyPageChanged();
  }

  /// Goes back one page.
  ///
  /// If on the root page, closes the entire dialog instead.
  void pop<T>([T? result]) {
    if (!canPop) {
      close(result);
      return;
    }
    pages.value = List.unmodifiable(
      pages.value.sublist(0, pages.value.length - 1),
    );
    _notifyPageChanged();
  }

  /// Replaces the current page with [page].
  ///
  /// The root page can also be replaced.
  void pushReplacement(FluidDialogPage page) {
    final current = pages.value.toList()
      ..removeLast()
      ..add(page);
    pages.value = List.unmodifiable(current);
    _notifyPageChanged();
  }

  /// Pushes [page] and removes all pages until [predicate] returns true.
  void pushAndRemoveUntil(
    FluidDialogPage page,
    bool Function(FluidDialogPage) predicate,
  ) {
    final kept = <FluidDialogPage>[];
    for (final p in pages.value) {
      kept.add(p);
      if (predicate(p)) break;
    }
    kept.add(page);
    pages.value = List.unmodifiable(kept);
    _notifyPageChanged();
  }

  /// Pops all pages and returns to the root page.
  void popUntilRoot() {
    if (pages.value.length <= 1) return;
    pages.value = List.unmodifiable([pages.value.first]);
    _notifyPageChanged();
  }

  /// Closes the entire dialog.
  ///
  /// Optionally returns [result] to the caller of `showDialog`.
  void close<T>([T? result]) {
    Navigator.of(context).pop(result);
  }

  /// Returns the widget of the current page wrapped in a [Builder].
  Widget getCurrentWidget() {
    if (pages.value.isEmpty) {
      throw StateError(
        'No pages in navigation stack. '
        'Ensure at least one FluidDialogPage exists.',
      );
    }
    return Builder(
      builder: (context) => pages.value.last.builder(context),
    );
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
  const FluidDialogPage({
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
  final Widget Function(BuildContext context) builder;

  /// The alignment of the dialog when this page is active.
  ///
  /// Defaults to `Alignment.center`.
  final Alignment alignment;

  /// The [Decoration] used for this page.
  ///
  /// Typically a [BoxDecoration]. Overrides [FluidDialog.defaultDecoration].
  final Decoration? decoration;

  /// Optional size constraints for this page.
  ///
  /// When non-null, wraps the page content in a [ConstrainedBox].
  final BoxConstraints? constraints;

  /// Optional per-page transition builder.
  ///
  /// Overrides [FluidDialog.transitionBuilder] for this page only.
  final AnimatedSwitcherTransitionBuilder? transitionBuilder;

  /// Semantic label announced when this page becomes active.
  ///
  /// Used for accessibility. When non-null, the label is announced
  /// via [SemanticsService.sendAnnouncement].
  final String? semanticLabel;
}
