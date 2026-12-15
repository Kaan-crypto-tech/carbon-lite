import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CarbonLiteApp());
}

/// Placeholder shell. Theme, localization and navigation arrive in P0-06.
class CarbonLiteApp extends StatelessWidget {
  const CarbonLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'CarbonLite',
      home: Scaffold(body: Center(child: Text('CarbonLite'))),
    );
  }
}
