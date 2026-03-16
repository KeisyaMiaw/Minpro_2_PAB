import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: dotenv.env['https://wljzniwtvosumxvjgygq.supabase.co']!,
    anonKey: dotenv.env['eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndsanpuaXd0dm9zdW14dmpneWdxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM0MDEzOTgsImV4cCI6MjA4ODk3NzM5OH0.zAo-8MJTVcUbZ_aLXKnaNLWLDf56ZEIMih3uF9vb6rY']!,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const FrozlyApp(),
    ),
  );
}

class FrozlyApp extends StatelessWidget {
  const FrozlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final user = Supabase.instance.client.auth.currentUser;

    return MaterialApp(
      title: 'Frozly App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: theme.mode,
      home: user != null ? const HomeScreen() : const LoginScreen(),
    );
  }
}