import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/login_page.dart';
import 'screens/user_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SharedPreferences prefs =
  await SharedPreferences.getInstance();

  bool isLoggedIn =
      prefs.getBool("isLoggedIn") ?? false;

  String username =
      prefs.getString("name") ?? "User";

  runApp(
    PriceGenieApp(
      isLoggedIn: isLoggedIn,
      username: username,
    ),
  );
}

class PriceGenieApp extends StatelessWidget {
  final bool isLoggedIn;
  final String username;

  const PriceGenieApp({
    super.key,
    required this.isLoggedIn,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isLoggedIn
          ? UserDashboard(
        username: username,
      )
          : const LoginPage(),
    );
  }
}