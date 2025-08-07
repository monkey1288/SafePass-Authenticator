import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemeProvider with ChangeNotifier {
  static const String _themeKey = 'app_theme';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  bool _isDarkMode = true;

  ThemeProvider() {
    _loadThemeFromStorage();
  }

  bool get isDarkMode => _isDarkMode;

  ThemeData get currentTheme => _isDarkMode ? _darkTheme : _lightTheme;

  // Dark theme settings
  ThemeData get _darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: Colors.blue,
    colorScheme: const ColorScheme.dark(
      primary: Colors.blue,
      secondary: Colors.blueAccent,
      background: Color.fromARGB(255, 15, 15, 15),
      surface: Color.fromARGB(255, 30, 30, 30),
    ),
    scaffoldBackgroundColor: const Color.fromARGB(255, 15, 15, 15),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color.fromARGB(255, 15, 15, 15),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color.fromARGB(255, 15, 15, 15),
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
    ),
    cardColor: const Color.fromARGB(255, 30, 30, 30),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.white;
        }
        return Colors.grey;
      }),
      trackColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.selected)) {
          return const Color.fromARGB(255, 52, 120, 246); // 自定义蓝色，稍微暗一些
        }
        return Colors.grey.withOpacity(0.5);
      }),
      trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
    ),
  );

  // Light theme settings
  ThemeData get _lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: Colors.blue,
    colorScheme: const ColorScheme.light(
      primary: Colors.blue,
      secondary: Colors.blueAccent,
      background: Colors.white,
      surface: Color(0xFFF5F5F5),
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      elevation: 8.0,
    ),
    cardColor: const Color(0xFFF0F0F0),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.white;
        }
        return Colors.grey.shade400;
      }),
      trackColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.blue;
        }
        return Colors.grey.withOpacity(0.3);
      }),
    ),
    // 确保弹出对话框和底部表单在明亮模式下有合适的颜色
    dialogBackgroundColor: Colors.white,
    // dialogTheme: const DialogTheme(
    //   backgroundColor: Colors.white,
    //   surfaceTintColor: Colors.white,
    // ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      modalBackgroundColor: Colors.white,
    ),
  );

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveThemeToStorage();
    notifyListeners();
  }

  Future<void> _loadThemeFromStorage() async {
    try {
      final themeValue = await _storage.read(key: _themeKey);
      _isDarkMode = themeValue == null || themeValue == 'dark';
    } catch (e) {
      _isDarkMode = true; // Default to dark mode if there's an error
    }
    // 延迟通知以避免初始化时的问题
    Future.microtask(() => notifyListeners());
  }

  Future<void> _saveThemeToStorage() async {
    try {
      await _storage.write(
        key: _themeKey,
        value: _isDarkMode ? 'dark' : 'light',
      );
    } catch (e) {
      // Handle error if needed
    }
  }
}
