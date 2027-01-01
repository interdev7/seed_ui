import 'package:material_ui/material_ui.dart';
import 'package:seed_ui/seed_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Button(
            variant: ButtonVariant.solid,
            color: ButtonColor.primary,
            onPressed: () {},
            child: const Text('Hello'),
          ),
        ),
      ),
    );
  }
}
