import 'package:flutter/material.dart';
import 'package:flutter_authenticator/screens/splash_screen.dart';
import 'package:flutter_authenticator/utils/theme_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Authenticator',
      theme: themeProvider.currentTheme,
      home: const SplashScreen(),
    );
  }
}
