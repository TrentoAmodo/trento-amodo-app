import 'package:material_ui/material_ui.dart';

import 'services/auth_session.dart';
import 'theme/colors.dart';
import 'theme/theme.dart';
import 'theme/theme_controller.dart';
import 'screens/onboarding/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthSession.restore();
  runApp(const TrentoAModo());
}

class TrentoAModo extends StatefulWidget {
  final bool showTiles;

  /// Optional, mainly for tests. By default the app owns its controller.
  final ThemeController? themeController;

  const TrentoAModo({super.key, this.showTiles = true, this.themeController});

  @override
  State<TrentoAModo> createState() => _TrentoAModoState();
}

class _TrentoAModoState extends State<TrentoAModo> with WidgetsBindingObserver {
  late final ThemeController _themeController =
      widget.themeController ?? ThemeController();

  AppPalette get _palette {
    switch (_themeController.mode) {
      case AppThemeMode.light:
        return AppPalette.light;
      case AppThemeMode.dark:
        return AppPalette.dark;
      case AppThemeMode.system:
        final brightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        return brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _themeController.addListener(_applyTheme);
  }

  @override
  void didChangePlatformBrightness() {
    if (_themeController.mode == AppThemeMode.system) _applyTheme();
  }

  /// Switches the active palette and rebuilds the whole app.
  ///
  /// Screens read [AppColors] directly, so they do not rebuild by themselves
  /// when the palette changes: every element is marked dirty (widget state,
  /// text fields and navigation stack are kept).
  void _applyTheme() {
    if (!mounted) return;
    AppColors.use(_palette);
    setState(() {});

    void markDirty(Element element) {
      element.markNeedsBuild();
      element.visitChildren(markDirty);
    }

    (context as Element).visitChildren(markDirty);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _themeController.removeListener(_applyTheme);
    if (widget.themeController == null) _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: MaterialApp(
        title: 'TrentoAModo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(_palette),
        home: WelcomeScreen(showTiles: widget.showTiles),
      ),
    );
  }
}
