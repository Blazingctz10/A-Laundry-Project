import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'welcome_screen.dart'; 
import 'package:intl/date_symbol_data_local.dart';
import 'splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('id_ID', null).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ayo Cuci',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins',
        primarySwatch: Colors.orange,
      ),
      // Mulai aplikasi dari Splash Screen
      home: const SplashScreen(),
    );
  }
}

  // Logika pengecekan 3 arah: Home, Welcome, atau Login
  Future<String> _determineInitialRoute() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Cek Token JWT (Sudah login?)
    final token = prefs.getString('jwt_token');
    if (token != null && token.isNotEmpty) {
      return 'home';
    }

    // 2. Cek apakah ini pertama kali buka aplikasi?
    // Jika 'is_first_time' null, berarti iya (default true)
    final bool isFirstTime = prefs.getBool('is_first_time') ?? true;
    if (isFirstTime) {
      return 'welcome';
    }

    // 3. Jika bukan pertama kali tapi tidak ada token -> Login
    return 'login';
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ayo Cuci',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Poppins', // Pastikan font terdaftar di pubspec.yaml
        primarySwatch: Colors.orange,
      ),
      home: FutureBuilder<String>(
        future: _determineInitialRoute(),
        builder: (context, snapshot) {
          // Loading screen saat mengecek memori
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFFF25C3B),
              body: Center(child: CircularProgressIndicator(color: Colors.white)),
            );
          }
          
          // Penentu arah berdasarkan hasil pengecekan
          switch (snapshot.data) {
            case 'home':
              return const HomeScreen();
            case 'welcome':
              return const WelcomeScreen();
            case 'login':
            default:
              return const LoginScreen();
          }
        },
      ),
    );
  }