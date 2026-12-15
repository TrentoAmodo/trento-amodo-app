import 'package:flutter/widgets.dart';

/// How the app chooses between the light and the dark palette.
enum AppThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppThemeMode(this.label);
  final String label;
}

/// Holds the theme chosen by the user.
class ThemeController extends ChangeNotifier {
  ThemeController({AppThemeMode initialMode = AppThemeMode.dark})
    : _mode = initialMode;

  AppThemeMode _mode;

  AppThemeMode get mode => _mode;

  void setMode(AppThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }
}

/// Makes the [ThemeController] available to the whole widget tree.
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'No ThemeScope found above this context.');
    return scope!.notifier!;
  }
}
