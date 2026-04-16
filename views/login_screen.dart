import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/theme_provider.dart';
import '../providers/movie_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  void _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final success = await _authService.login(
          _emailController.text.trim(), _passwordController.text.trim());

      if (!mounted) return;

      if (success) {
        await Provider.of<MovieProvider>(context, listen: false).loadFavorites();
        
        if (!mounted) return;
        setState(() => _isLoading = false);
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF800000),
            content: Text('Invalid credentials!'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;

    const Color primaryBurgundy = Color(0xFF800000);
    const Color accentGold = Color(0xFFC5A059);

    final Color darkBgColor =
        isDark ? const Color(0xFF000000) : const Color(0xFF101010);
    final Color formBackground =
        isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF7F0E3);
    final Color textColor = isDark ? Colors.white : primaryBurgundy;
    final Color fieldColor = isDark ? Colors.white10 : Colors.white;

    return Scaffold(
      backgroundColor: primaryBurgundy,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [primaryBurgundy, Color(0xFF4D0000)],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101010),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: const Icon(Icons.movie_filter_outlined,
                      size: 60, color: accentGold),
                ),
                const SizedBox(height: 25),
                const Text("CINE EXPLORER",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4)),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * 0.6),
            decoration: BoxDecoration(
              color: formBackground,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(40),
                topRight: Radius.circular(40),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 45),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Sign In",
                      style: TextStyle(
                          color: textColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 35),
                  TextFormField(
                    controller: _emailController,
                    style: TextStyle(
                        color: isDark ? Colors.white : primaryBurgundy),
                    decoration: InputDecoration(
                      hintText: 'Username or Email',
                      prefixIcon: Icon(Icons.person_outline,
                          color: isDark ? accentGold : primaryBurgundy),
                      filled: true,
                      fillColor: fieldColor,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none),
                    ),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    style: TextStyle(
                        color: isDark ? Colors.white : primaryBurgundy),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline,
                          color: isDark ? accentGold : primaryBurgundy),
                      filled: true,
                      fillColor: fieldColor,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none),
                    ),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? 'Required' : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                        onPressed: () {},
                        child: Text('Forgot Password?',
                            style: TextStyle(
                                color: isDark ? accentGold : primaryBurgundy))),
                  ),
                  const SizedBox(height: 30),
                  _isLoading
                      ? const Center(
                          child: CupertinoActivityIndicator(
                              radius: 15, color: primaryBurgundy))
                      : SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? accentGold : darkBgColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                            ),
                            onPressed: _login,
                            child: Text("LOGIN",
                                style: TextStyle(
                                    color: isDark ? Colors.black : Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("New here?",
                          style: TextStyle(
                              color: isDark ? Colors.white54 : Colors.black54)),
                      TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/register');
                          },
                          child: Text('Create Account',
                              style: TextStyle(
                                  color: isDark ? accentGold : primaryBurgundy,
                                  fontWeight: FontWeight.bold))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}