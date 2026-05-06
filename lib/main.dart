import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/loading_screen.dart';

// Qlobal Notifier-lər
ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('az'));

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  
  // 1. Giriş statusunu yoxla
  bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;

  // 2. Qaranlıq rejim ayarını bərpa et
  bool isDark = prefs.getBool('isDarkMode') ?? false;
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;

  // 3. Dil ayarını bərpa et
  String langCode = prefs.getString('lang') ?? 'az';
  localeNotifier.value = Locale(langCode);

  runApp(VitalPathApp(isLoggedIn: isLoggedIn));
}

class VitalPathApp extends StatelessWidget {
  final bool isLoggedIn; 
  
  const VitalPathApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, currentThemeMode, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: localeNotifier,
          builder: (_, currentLocale, _) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'VitalPath',
              
              themeMode: currentThemeMode,
              theme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.light,
                primaryColor: const Color(0xFF0065FF),
                scaffoldBackgroundColor: const Color(0xFFF8F9FB),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.dark,
                primaryColor: const Color(0xFF0065FF),
              ),

              locale: currentLocale,
              home: LoadingScreen(isLoggedIn: isLoggedIn),
            );
          },
        );
      },
    );
  }
}