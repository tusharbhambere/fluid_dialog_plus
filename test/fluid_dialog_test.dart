import 'dart:async';

import 'package:fluid_dialog_plus/fluid_dialog_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget buildTestApp({
  required FluidDialogPage rootPage,
  Duration? alignmentDuration,
  Duration? sizeDuration,
  Duration? transitionDuration,
  Decoration? defaultDecoration,
  bool viewInsetsPadding = false,
  double? maxWidth,
  double? maxHeight,
  FluidDialogPageChangedCallback? onPageChanged,
  bool? forceClipContent,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: ElevatedButton(
            onPressed: () async {
              await showDialog<void>(
                context: context,
                builder: (context) => FluidDialog(
                  rootPage: rootPage,
                  alignmentDuration: alignmentDuration,
                  sizeDuration: sizeDuration,
                  transitionDuration: transitionDuration,
                  defaultDecoration: defaultDecoration,
                  viewInsetsPadding: viewInsetsPadding,
                  maxWidth: maxWidth,
                  maxHeight: maxHeight,
                  onPageChanged: onPageChanged,
                  forceClipContent: forceClipContent,
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
}

Future<void> openDialog(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  group('FluidDialogPage', () {
    test('default alignment is center', () {
      final page = FluidDialogPage(builder: (_) => const SizedBox());
      expect(page.alignment, Alignment.center);
    });

    test('accepts custom alignment', () {
      final page = FluidDialogPage(
        builder: (_) => const SizedBox(),
        alignment: Alignment.topRight,
      );
      expect(page.alignment, Alignment.topRight);
    });

    test('accepts decoration', () {
      const decoration = BoxDecoration(color: Colors.red);
      final page = FluidDialogPage(
        builder: (_) => const SizedBox(),
        decoration: decoration,
      );
      expect(page.decoration, decoration);
    });

    test('accepts constraints', () {
      const constraints = BoxConstraints(maxWidth: 300);
      final page = FluidDialogPage(
        builder: (_) => const SizedBox(),
        constraints: constraints,
      );
      expect(page.constraints, constraints);
    });

    test('accepts semanticLabel', () {
      final page = FluidDialogPage(
        builder: (_) => const SizedBox(),
        semanticLabel: 'Test dialog',
      );
      expect(page.semanticLabel, 'Test dialog');
    });
  });

  group('DialogNavigator', () {
    late ValueNotifier<List<FluidDialogPage>> pages;
    late DialogNavigator navigator;

    setUp(() {
      final rootPage = FluidDialogPage(builder: (_) => const Text('Root'));
      pages = ValueNotifier(List.unmodifiable([rootPage]));
    });

    tearDown(() {
      pages.dispose();
    });

    testWidgets('push adds page to stack', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      navigator.push(FluidDialogPage(builder: (_) => const Text('Page 2')));
      expect(navigator.pageCount, 2);
    });

    testWidgets('canPop is false with one page', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(navigator.canPop, isFalse);
    });

    testWidgets('canPop is true with two pages', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      navigator.push(FluidDialogPage(builder: (_) => const Text('Page 2')));
      expect(navigator.canPop, isTrue);
    });

    testWidgets('pop removes last page when canPop', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      navigator.push(FluidDialogPage(builder: (_) => const Text('Page 2')));
      expect(navigator.pageCount, 2);

      navigator.pop<void>();
      expect(navigator.pageCount, 1);
    });

    testWidgets('currentPage returns last page', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      final page2 = FluidDialogPage(builder: (_) => const Text('Page 2'));
      navigator.push(page2);
      expect(navigator.currentPage, page2);
    });

    testWidgets('pushReplacement replaces current page', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      navigator.push(FluidDialogPage(builder: (_) => const Text('Page 2')));
      final replacement = FluidDialogPage(
        builder: (_) => const Text('Replaced'),
      );
      navigator.pushReplacement(replacement);

      expect(navigator.pageCount, 2);
      expect(navigator.currentPage, replacement);
    });

    testWidgets('popUntilRoot returns to first page', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      navigator
        ..push(FluidDialogPage(builder: (_) => const Text('Page 2')))
        ..push(FluidDialogPage(builder: (_) => const Text('Page 3')));
      expect(navigator.pageCount, 3);

      navigator.popUntilRoot();
      expect(navigator.pageCount, 1);
    });

    testWidgets('pushAndRemoveUntil works correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(pages: pages, context: context);
              return const SizedBox();
            },
          ),
        ),
      );

      navigator
        ..push(FluidDialogPage(builder: (_) => const Text('Page 2')))
        ..push(FluidDialogPage(builder: (_) => const Text('Page 3')));

      final root = pages.value.first;
      final newPage = FluidDialogPage(builder: (_) => const Text('New'));

      // Predicate matching the top page keeps the whole stack.
      navigator.pushAndRemoveUntil(newPage, (page) => true);
      expect(navigator.pageCount, 4);
      expect(navigator.currentPage, newPage);

      // Predicate matching only the root removes everything above it.
      navigator.pushAndRemoveUntil(newPage, (page) => page == root);
      expect(navigator.pageCount, 2);
      expect(pages.value.first, root);

      // Predicate never matching replaces the whole stack.
      navigator.pushAndRemoveUntil(newPage, (page) => false);
      expect(navigator.pageCount, 1);
      expect(navigator.currentPage, newPage);
    });

    testWidgets('onPageChanged callback fires on push', (tester) async {
      FluidDialogPage? changedPage;
      int? changedIndex;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              navigator = DialogNavigator(
                pages: pages,
                context: context,
                onPageChanged: (page, index) {
                  changedPage = page;
                  changedIndex = index;
                },
              );
              return const SizedBox();
            },
          ),
        ),
      );

      final page2 = FluidDialogPage(builder: (_) => const Text('Page 2'));
      navigator.push(page2);

      expect(changedPage, page2);
      expect(changedIndex, 1);
    });

    test('getCurrentWidget throws on empty pages', () {
      final emptyPages = ValueNotifier<List<FluidDialogPage>>(
        List.unmodifiable([]),
      );
      // We need a context, so use a dummy one
      expect(() {
        // This will fail because pages is empty
        DialogNavigator(
          pages: emptyPages,
          context: _DummyBuildContext(),
        ).getCurrentWidget();
      }, throwsA(isA<StateError>()));
      emptyPages.dispose();
    });
  });

  group('FluidDialog widget', () {
    testWidgets('renders root page content', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(builder: (context) => const Text('Hello')),
        ),
      );

      await openDialog(tester);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('push shows new content', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (context) => TextButton(
              onPressed: () => DialogNavigator.of(context)
                  .push(FluidDialogPage(builder: (_) => const Text('Page 2'))),
              child: const Text('Next'),
            ),
          ),
        ),
      );

      await openDialog(tester);
      expect(find.text('Next'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);
    });

    testWidgets('pop returns to previous page', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (context) => TextButton(
              onPressed: () => DialogNavigator.of(context).push(
                FluidDialogPage(
                  builder: (ctx) => TextButton(
                    onPressed: () => DialogNavigator.of(ctx).pop<void>(),
                    child: const Text('Back'),
                  ),
                ),
              ),
              child: const Text('Next'),
            ),
          ),
        ),
      );

      await openDialog(tester);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('pop on root page closes dialog', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (context) => TextButton(
              onPressed: () => DialogNavigator.of(context).pop<void>(),
              child: const Text('Pop Root'),
            ),
          ),
        ),
      );

      await openDialog(tester);
      expect(find.text('Pop Root'), findsOneWidget);

      await tester.tap(find.text('Pop Root'));
      await tester.pumpAndSettle();

      // Dialog should be closed
      expect(find.text('Pop Root'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('close dismisses dialog', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (context) => TextButton(
              onPressed: () => DialogNavigator.of(context).close<void>(),
              child: const Text('Close'),
            ),
          ),
        ),
      );

      await openDialog(tester);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.text('Close'), findsNothing);
    });

    testWidgets('applies custom decoration', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (_) => const SizedBox(width: 100, height: 100),
          ),
          defaultDecoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );

      await openDialog(tester);

      final animatedContainer = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = animatedContainer.decoration! as BoxDecoration;
      expect(decoration.color, Colors.red);
    });

    testWidgets('page decoration overrides default', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (_) => const SizedBox(width: 100, height: 100),
            decoration: const BoxDecoration(color: Colors.blue),
          ),
          defaultDecoration: const BoxDecoration(color: Colors.red),
        ),
      );

      await openDialog(tester);

      final animatedContainer = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = animatedContainer.decoration! as BoxDecoration;
      expect(decoration.color, Colors.blue);
    });

    testWidgets('maxWidth constraint applied', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (_) => const SizedBox(width: 1000, height: 100),
          ),
          maxWidth: 400,
        ),
      );

      await openDialog(tester);

      final constrainedBoxes = tester.widgetList<ConstrainedBox>(
        find.byType(ConstrainedBox),
      );
      final hasMaxWidth = constrainedBoxes.any(
        (box) => box.constraints.maxWidth == 400,
      );
      expect(hasMaxWidth, isTrue);
    });

    testWidgets('page constraints applied', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (_) => const SizedBox(width: 1000, height: 1000),
            constraints: const BoxConstraints(maxWidth: 200, maxHeight: 200),
          ),
        ),
      );

      await openDialog(tester);

      final constrainedBoxes = tester.widgetList<ConstrainedBox>(
        find.byType(ConstrainedBox),
      );
      final hasPageConstraints = constrainedBoxes.any(
        (box) =>
            box.constraints.maxWidth == 200 && box.constraints.maxHeight == 200,
      );
      expect(hasPageConstraints, isTrue);
    });

    testWidgets('onPageChanged callback fires', (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (context) => TextButton(
              onPressed: () => DialogNavigator.of(context)
                  .push(FluidDialogPage(builder: (_) => const Text('Page 2'))),
              child: const Text('Next'),
            ),
          ),
          onPageChanged: (_, _) => callCount++,
        ),
      );

      await openDialog(tester);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(callCount, 1);
    });

    testWidgets('semantics scope is present', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (_) => const Text('With Semantics'),
            semanticLabel: 'Test dialog page',
          ),
        ),
      );

      await openDialog(tester);

      expect(find.bySemanticsLabel('Test dialog page'), findsOneWidget);
    });

    testWidgets('pushReplacement works in widget', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          rootPage: FluidDialogPage(
            builder: (context) => TextButton(
              onPressed: () => DialogNavigator.of(context).pushReplacement(
                FluidDialogPage(
                  builder: (ctx) => TextButton(
                    onPressed: () => DialogNavigator.of(ctx).pop<void>(),
                    child: const Text('Pop Replaced'),
                  ),
                ),
              ),
              child: const Text('Replace'),
            ),
          ),
        ),
      );

      await openDialog(tester);
      await tester.tap(find.text('Replace'));
      await tester.pumpAndSettle();
      expect(find.text('Pop Replaced'), findsOneWidget);

      // Pop should close dialog because pushReplacement kept same stack depth
      await tester.tap(find.text('Pop Replaced'));
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
    });
  });

  group('FluidDialogTheme', () {
    test('copyWith preserves unset values', () {
      const theme = FluidDialogTheme(sizeDuration: Duration(milliseconds: 500));
      final copied = theme.copyWith(
        alignmentDuration: const Duration(milliseconds: 300),
      );

      expect(copied.sizeDuration, const Duration(milliseconds: 500));
      expect(copied.alignmentDuration, const Duration(milliseconds: 300));
    });

    test('lerp returns this when other is null', () {
      const theme = FluidDialogTheme(sizeDuration: Duration(milliseconds: 500));
      final result = theme.lerp(null, 0.5);
      expect(result.sizeDuration, const Duration(milliseconds: 500));
    });

    testWidgets('theme values applied to dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              FluidDialogTheme(
                defaultDecoration: BoxDecoration(color: Colors.green),
              ),
            ],
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (context) => FluidDialog(
                      rootPage: FluidDialogPage(
                        builder: (_) => const SizedBox(width: 100, height: 100),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final animatedContainer = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = animatedContainer.decoration! as BoxDecoration;
      expect(decoration.color, Colors.green);
    });
  });

  group('showFluidDialog', () {
    testWidgets('shows dialog and returns result', (tester) async {
      String? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showFluidDialog<String>(
                    context: context,
                    rootPage: FluidDialogPage(
                      builder: (ctx) => TextButton(
                        onPressed: () =>
                            DialogNavigator.of(ctx).close<String>('done'),
                        child: const Text('Finish'),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();

      expect(result, 'done');
    });

    testWidgets('barrier is dismissible by default', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  unawaited(
                    showFluidDialog<void>(
                      context: context,
                      rootPage: FluidDialogPage(
                        builder: (_) => const Text('Dialog Content'),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Dialog Content'), findsOneWidget);

      // Tap barrier to dismiss
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      expect(find.text('Dialog Content'), findsNothing);
    });
  });

  group('regressions', () {
    Widget host(Widget Function(BuildContext) dialog, {bool reduce = false}) {
      return MaterialApp(
        // Above the navigator, so the dialog route sees it as well.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () =>
                    showDialog<Object?>(context: context, builder: dialog),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('pushReplacement resets page state', (tester) async {
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            rootPage: FluidDialogPage(
              builder: (context) => _Counter(
                onNext: () => DialogNavigator.of(context).pushReplacement(
                  FluidDialogPage(builder: (_) => const _Counter()),
                ),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      await tester.tap(find.text('count 0'));
      await tester.pump();
      expect(find.text('count 1'), findsOneWidget);

      await tester.tap(find.text('next'));
      await tester.pumpAndSettle();
      expect(find.text('count 0'), findsOneWidget);
      expect(find.text('count 1'), findsNothing);
    });

    testWidgets('double close only pops the dialog', (tester) async {
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            rootPage: FluidDialogPage(
              builder: (context) => TextButton(
                onPressed: () {
                  DialogNavigator.of(context)
                    ..close<void>()
                    ..close<void>();
                },
                child: const Text('Close twice'),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      await tester.tap(find.text('Close twice'));
      await tester.pumpAndSettle();
      expect(find.text('Close twice'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('navigation after dialog is gone is a no-op', (tester) async {
      late DialogNavigator nav;
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            rootPage: FluidDialogPage(
              builder: (context) {
                nav = DialogNavigator.of(context);
                return const Text('Root');
              },
            ),
          ),
        ),
      );
      await openDialog(tester);
      nav.close<void>();
      await tester.pumpAndSettle();
      expect(find.text('Root'), findsNothing);

      nav
        ..push(FluidDialogPage(builder: (_) => const Text('Late')))
        ..pop<void>()
        ..close<void>();
      await tester.pumpAndSettle();
      expect(nav.isActive, isFalse);
      expect(find.text('Open'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('system back pops a page before closing', (tester) async {
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            rootPage: FluidDialogPage(
              builder: (context) => TextButton(
                onPressed: () => DialogNavigator.of(
                  context,
                ).push(FluidDialogPage(builder: (_) => const Text('Second'))),
                child: const Text('First'),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      await tester.tap(find.text('First'));
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('First'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('First'), findsNothing);
    });

    testWidgets('pages rebuild with current canPop', (tester) async {
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            rootPage: FluidDialogPage(builder: (_) => const _CanPopLabel()),
          ),
        ),
      );
      await openDialog(tester);
      expect(find.text('canPop false'), findsOneWidget);

      DialogNavigator.of(tester.element(find.byType(_CanPopLabel)))
        ..pushReplacement(FluidDialogPage(builder: (_) => const _CanPopLabel()))
        ..push(FluidDialogPage(builder: (_) => const _CanPopLabel()));
      await tester.pumpAndSettle();
      expect(find.text('canPop true'), findsOneWidget);
    });

    testWidgets('outgoing page ignores taps during transition', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            transitionDuration: const Duration(seconds: 1),
            reverseTransitionDuration: const Duration(seconds: 1),
            rootPage: FluidDialogPage(
              builder: (context) => TextButton(
                onPressed: () {
                  taps++;
                  DialogNavigator.of(context).push(
                    FluidDialogPage(builder: (_) => const SizedBox.shrink()),
                  );
                },
                child: const Text('Next'),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Next'), findsOneWidget);
      await tester.tap(find.text('Next'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('onPageChanged follows widget updates', (tester) async {
      final calls = <String>[];
      final which = ValueNotifier<String>('a');
      addTearDown(which.dispose);
      await tester.pumpWidget(
        host(
          (_) => ValueListenableBuilder<String>(
            valueListenable: which,
            builder: (_, value, _) => FluidDialog(
              onPageChanged: (_, _) => calls.add(value),
              rootPage: FluidDialogPage(
                builder: (context) => TextButton(
                  onPressed: () => DialogNavigator.of(
                    context,
                  ).push(FluidDialogPage(builder: (_) => const Text('Next'))),
                  child: const Text('Push'),
                ),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      which.value = 'b';
      await tester.pump();
      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();
      expect(calls, ['b']);
    });

    testWidgets('ink widgets render inside a decorated page', (tester) async {
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            defaultDecoration: const BoxDecoration(color: Colors.white),
            rootPage: FluidDialogPage(
              builder: (_) => SizedBox(
                width: 200,
                child: ListTile(title: const Text('Tile'), onTap: () {}),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      await tester.tap(find.text('Tile'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion disables dialog animations', (tester) async {
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            rootPage: FluidDialogPage(builder: (_) => const Text('Root')),
          ),
          reduce: true,
        ),
      );
      await openDialog(tester);
      final size = tester.widget<AnimatedSize>(find.byType(AnimatedSize));
      final align = tester.widget<AnimatedAlign>(find.byType(AnimatedAlign));
      final switcher = tester.widget<AnimatedSwitcher>(
        find.byType(AnimatedSwitcher),
      );
      expect(size.duration, Duration.zero);
      expect(align.duration, Duration.zero);
      expect(switcher.duration, Duration.zero);
    });

    testWidgets('semantic label names the route and is announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          (_) => FluidDialog(
            rootPage: FluidDialogPage(
              semanticLabel: 'Root page',
              builder: (context) => TextButton(
                onPressed: () => DialogNavigator.of(context).push(
                  FluidDialogPage(
                    semanticLabel: 'Second page',
                    builder: (_) => const Text('Second'),
                  ),
                ),
                child: const Text('Go'),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      expect(tester.getSemantics(find.text('Go')), isNotNull);
      expect(find.bySemanticsLabel('Root page'), findsOneWidget);
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      final announcements = tester.takeAnnouncements();
      expect(announcements.map((a) => a.message), contains('Second page'));
      handle.dispose();
    });

    testWidgets('theme supplies maxWidth and forceClipContent', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [
              FluidDialogTheme(maxWidth: 150, forceClipContent: true),
            ],
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => unawaited(
                  showFluidDialog<void>(
                    context: context,
                    rootPage: FluidDialogPage(
                      builder: (_) => const SizedBox(width: 400, height: 50),
                    ),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await openDialog(tester);
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 150);
      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(container.clipBehavior, Clip.antiAlias);
    });

    test('FluidDialogTheme equality and lerp', () {
      const a = FluidDialogTheme(maxWidth: 100, sizeDuration: Duration.zero);
      const b = FluidDialogTheme(maxWidth: 100, sizeDuration: Duration.zero);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.copyWith(maxWidth: 200), isNot(a));

      const c = FluidDialogTheme(maxWidth: 300);
      expect(a.lerp(c, 0.5).maxWidth, 200);
      expect(const FluidDialogTheme().lerp(c, 0.25).maxWidth, isNull);
      expect(const FluidDialogTheme().lerp(c, 0.75).maxWidth, 300);
    });
  });
}

class _Counter extends StatefulWidget {
  const new({this.onNext});

  final VoidCallback? onNext;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () => setState(() => _count++),
          child: Text('count $_count'),
        ),
        if (widget.onNext != null)
          TextButton(onPressed: widget.onNext, child: const Text('next')),
      ],
    );
  }
}

class _CanPopLabel extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Text('canPop ${DialogNavigator.of(context).canPop}');
  }
}

/// Minimal BuildContext for unit tests that don't need real widget tree.
class _DummyBuildContext extends Fake implements BuildContext;
