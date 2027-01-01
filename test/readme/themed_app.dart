import 'package:material_ui/material_ui.dart' hide ThemeData;
import 'package:seed_ui/seed_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      token: const SeedToken(colorPrimary: Color(0xFF722ED1)),
      dark: MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    );

    return ConfigProvider(
      theme: theme,
      child: MaterialApp(
        theme: theme.materialTheme,
        navigatorKey: UiKit.navigatorKey,
        home: Scaffold(
          body: Center(
            child: Button(
              variant: ButtonVariant.solid,
              color: ButtonColor.primary,
              onPressed: () => message.success('Saved'),
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );
  }
}
