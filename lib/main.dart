import 'package:material_ui/material_ui.dart';

import 'screens/darlehensrechner_screen.dart';

void main() {
  runApp(const DarlehensrechnerApp());
}

class DarlehensrechnerApp extends StatelessWidget {
  const DarlehensrechnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
        primary: const Color(0xFF2563EB),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF1F5F9),
    );

    return MaterialApp(
      title: 'Darlehensrechner',
      debugShowCheckedModeBanner: false,
      theme: baseTheme,
      home: const DarlehensrechnerScreen(),
    );
  }
}
