import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'providers/movie_provider.dart';
import 'providers/theme_provider.dart';
import 'views/splash_screen.dart';
import 'views/login_screen.dart';
import 'views/main_screen.dart';
import 'views/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();

  bool isFirstTime = prefs.getBool('is_first_time') ?? true;
  String? token = prefs.getString('user_token');

  String initialRoute = '/';

  if (!isFirstTime) {
    initialRoute = (token != null) ? '/home' : '/login';
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: MovieApp(initialRoute: initialRoute),
    ),
  );
}

class MovieApp extends StatelessWidget {
  final String initialRoute;

  const MovieApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cine Explorer',
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF101010),
      ),
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: Colors.white,
      ),
      home: _getHome(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => const RegisterScreen(), 
        '/home': (context) => const MainScreen(),
      },
    );
  }

  Widget _getHome() {
    switch (initialRoute) {
      case '/home':
        return const MainScreen();
      case '/login':
        return LoginScreen();
      default:
        return const SplashScreen();
    }
  }
}
