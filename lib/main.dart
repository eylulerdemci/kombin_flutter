import 'package:flutter/material.dart';
import 'screens/main_wrapper.dart';
import 'services/image_storage.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ImageStorage.init();
  runApp(const KombinApp());
}

class KombinApp extends StatelessWidget {
  const KombinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kombin Planlayıcı',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainWrapper(),
    );
  }
}
