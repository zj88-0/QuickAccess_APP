import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'services/data_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final user = await DataService().getLoggedInUser();
  runApp(ElderlyHelperApp(isLoggedIn: user != null));
}

class ElderlyHelperApp extends StatelessWidget {
  final bool isLoggedIn;
  const ElderlyHelperApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Easy Helper',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
