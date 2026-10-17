import 'package:animations/animations.dart';
import 'package:fluid_dialog_plus/fluid_dialog_plus.dart';
import 'package:material_ui/material_ui.dart';

const String placeholder = '''
Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum. Scripta periculis ei eam, te pro movet reformidans. Eos verear percipit ex, eos ne eligendi inimicus. Pri posse graeco definitiones cu, id eam populo quaestio adipiscing, usu quod malorum te. Offendit eleifend moderatius ex vix, quem odio mazim et qui, purto expetendis cotidieque quo cu, veri persius vituperata ei nec. Pri viderer tamquam ei. Partiendo adversarium no mea.
''';

class DemoPage extends StatelessWidget {
  const DemoPage({super.key});

  /// Shows the menu dialog with `showModal` from the animations package,
  /// which provides a fade-scale entrance animation.
  void _showMenuDialog(BuildContext context) {
    showModal<void>(
      context: context,
      builder: (context) => FluidDialog(
        // Custom durations for all animations.
        sizeDuration: const Duration(milliseconds: 300),
        alignmentDuration: const Duration(milliseconds: 600),
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 50),
        // Another transition from the animations package instead of the
        // default one.
        transitionBuilder: (child, animation) =>
            FadeScaleTransition(animation: animation, child: child),
        // The first dialog page. The decoration comes from the
        // FluidDialogTheme registered in main.dart.
        rootPage: FluidDialogPage(
          alignment: Alignment.topRight,
          semanticLabel: 'Menu',
          builder: (context) => const InfoDialog(),
        ),
      ),
    );
  }

  /// Shows a multi-step dialog with `showFluidDialog` and awaits its result.
  Future<void> _showWizard(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showFluidDialog<String>(
      context: context,
      rootPage: FluidDialogPage(
        alignment: Alignment.bottomCenter,
        semanticLabel: 'Choose a color',
        builder: (context) => const ColorStepPage(),
      ),
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result == null ? 'Dialog dismissed' : 'You picked: $result',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo'),
        actions: [
          IconButton(
            tooltip: 'Open menu',
            onPressed: () => _showMenuDialog(context),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: () => _showWizard(context),
            icon: const Icon(Icons.palette_outlined),
            label: const Text('Open wizard (showFluidDialog)'),
          ),
          const SizedBox(height: 16),
          const Text(placeholder),
        ],
      ),
    );
  }
}

/// The root page of the menu dialog.
class InfoDialog extends StatelessWidget {
  const InfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 220,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(
              title: Text('Style'),
              leading: Icon(Icons.color_lens_outlined),
            ),
            ListTile(
              title: const Text('Format'),
              leading: const Icon(Icons.text_format_rounded),
              // Navigate to the next page of the dialog.
              onTap: () => DialogNavigator.of(context).push(
                FluidDialogPage(
                  alignment: Alignment.topRight,
                  semanticLabel: 'Format',
                  builder: (context) => const FormatPage(),
                ),
              ),
            ),
            const ListTile(
              title: Text('Settings'),
              leading: Icon(Icons.settings_outlined),
            ),
            ListTile(
              title: const Text('About'),
              leading: const Icon(Icons.info_outline),
              onTap: () => DialogNavigator.of(context).push(
                FluidDialogPage(
                  // This page moves the dialog to the center of the screen.
                  alignment: Alignment.center,
                  semanticLabel: 'About',
                  // A per-page decoration overrides the default one.
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    color: colorScheme.surfaceContainerLowest,
                  ),
                  builder: (context) => const AboutPage(),
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Words: 420\nReading time: 6 min 9 s',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FormatPage extends StatefulWidget {
  const FormatPage({super.key});

  @override
  State<FormatPage> createState() => _FormatPageState();
}

class _FormatPageState extends State<FormatPage> {
  bool _justify = true;
  bool _hyphenate = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              tooltip: 'Back',
              // Go back to the previous page.
              onPressed: () => DialogNavigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
            ),
            ListTile(
              title: Text(
                'Format',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              subtitle: const Text('Change the format of the page.'),
            ),
            SwitchListTile(
              value: _justify,
              title: const Text('Justify text'),
              onChanged: (value) => setState(() => _justify = value),
            ),
            SwitchListTile(
              value: _hyphenate,
              title: const Text('Hyphenate'),
              onChanged: (value) => setState(() => _hyphenate = value),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => DialogNavigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
                IconButton(
                  tooltip: 'Close',
                  // Close the whole dialog.
                  onPressed: () => DialogNavigator.of(context).close(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text('Fluid Dialog Demo', style: textTheme.titleLarge),
            Text('Version 2.0.0', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            const Text(placeholder),
          ],
        ),
      ),
    );
  }
}

/// Step 1 of the wizard: pick a color.
class ColorStepPage extends StatelessWidget {
  const ColorStepPage({super.key});

  static const _colors = {
    'Red': Colors.red,
    'Green': Colors.green,
    'Blue': Colors.blue,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step 1: Pick a color',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final entry in _colors.entries)
              ListTile(
                leading: CircleAvatar(backgroundColor: entry.value),
                title: Text(entry.key),
                // Push the next step and move the dialog to the center.
                onTap: () => DialogNavigator.of(context).push(
                  FluidDialogPage(
                    alignment: Alignment.center,
                    semanticLabel: 'Confirm ${entry.key}',
                    builder: (context) => ConfirmStepPage(color: entry.key),
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                // Closes the dialog without a result.
                onPressed: () => DialogNavigator.of(context).close(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 2 of the wizard: confirm, edit or finish.
class ConfirmStepPage extends StatelessWidget {
  const ConfirmStepPage({required this.color, super.key});

  final String color;

  @override
  Widget build(BuildContext context) {
    final navigator = DialogNavigator.of(context);
    return SizedBox(
      width: 360,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step 2: Confirm',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('You selected $color.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  // Back to the first page, regardless of stack depth.
                  onPressed: navigator.popUntilRoot,
                  child: const Text('Start over'),
                ),
                OutlinedButton(
                  // Replace this page instead of stacking a new one.
                  onPressed: () => navigator.pushReplacement(
                    FluidDialogPage(
                      alignment: Alignment.topCenter,
                      semanticLabel: 'Details',
                      builder: (context) => DetailsStepPage(color: color),
                    ),
                  ),
                  child: const Text('Details'),
                ),
                FilledButton(
                  // Close the dialog and return a result to the caller.
                  onPressed: () => navigator.close<String>(color),
                  child: const Text('Done'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown via `pushReplacement`; popping returns to step 1.
class DetailsStepPage extends StatelessWidget {
  const DetailsStepPage({required this.color, super.key});

  final String color;

  @override
  Widget build(BuildContext context) {
    final navigator = DialogNavigator.of(context);
    return SizedBox(
      width: 300,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Details', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'This page replaced the confirm step, so going back returns '
              'to the color picker.',
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => navigator.pop(),
                  child: const Text('Back'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => navigator.close<String>(color),
                  child: Text('Use $color'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
