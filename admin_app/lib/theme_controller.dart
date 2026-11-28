import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Light or dark mode. Starts by following the phone's setting; the toggle
/// button switches it for the rest of the session. Keep identical in both apps.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  /// Switches to the opposite of what is showing now.
  void toggle(Brightness showing) {
    _mode = showing == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}

/// Sun or moon button that switches between light and dark mode.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? 'Light mode' : 'Dark mode',
      icon: Icon(dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
      onPressed: () => context.read<ThemeController>().toggle(brightness),
    );
  }
}
