import 'package:fluid_dialog_plus/fluid_dialog_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'demo.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.redAccent,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      extensions: [
        // Global defaults for every FluidDialog in the app.
        // Values passed directly to a FluidDialog take precedence.
        FluidDialogTheme(
          defaultDecoration: BoxDecoration(
            color: colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.2),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          sizeDuration: const Duration(milliseconds: 400),
          alignmentCurve: Curves.easeInOutCubicEmphasized,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fluid Dialog Demo',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: const DemoPage(),
    );
  }
}
