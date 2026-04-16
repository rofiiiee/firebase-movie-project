import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/theme_provider.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'uid': userCredential.user!.uid,
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'favorites': [],
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF800000),
            content: Text(e.message ?? 'Registration failed'),
          ),
        );
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    final success = await _authService.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF800000),
          content: Text('Failed'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    const Color primaryBurgundy = Color(0xFF800000);
    const Color accentGold = Color(0xFFC5A059);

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
            height: MediaQuery.of(context).size.height * 0.35,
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
                  decoration: const BoxDecoration(
                    color: Color(0xFF101010),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.movie_filter_outlined,
                      size: 60, color: accentGold),
                ),
                const SizedBox(height: 15),
                const Text("CINE EXPLORER",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4)),
              ],
            ),
          ),
          Container(
            constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * 0.65),
            decoration: BoxDecoration(
              color: formBackground,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40), topRight: Radius.circular(40)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text("Create Account",
                      style: TextStyle(
                          color: textColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 25),
                  _buildField(
                      _nameController,
                      'Full Name',
                      Icons.person_outline,
                      isDark,
                      fieldColor,
                      accentGold,
                      primaryBurgundy),
                  const SizedBox(height: 15),
                  _buildField(_emailController, 'Email', Icons.email_outlined,
                      isDark, fieldColor, accentGold, primaryBurgundy),
                  const SizedBox(height: 15),
                  _buildField(
                      _passwordController,
                      'Password',
                      Icons.lock_outline,
                      isDark,
                      fieldColor,
                      accentGold,
                      primaryBurgundy,
                      isPassword: true),
                  const SizedBox(height: 30),
                  _isLoading
                      ? const Center(
                          child: CupertinoActivityIndicator(
                              radius: 15, color: primaryBurgundy))
                      : Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark
                                      ? accentGold
                                      : const Color(0xFF101010),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15)),
                                ),
                                onPressed: _register,
                                child: Text("REGISTER",
                                    style: TextStyle(
                                        color: isDark
                                            ? Colors.black
                                            : Colors.white,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(children: [
                              Expanded(
                                  child: Divider(
                                      color: textColor.withOpacity(0.2))),
                              Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: Text("OR",
                                      style: TextStyle(
                                          color: textColor.withOpacity(0.5)))),
                              Expanded(
                                  child: Divider(
                                      color: textColor.withOpacity(0.2))),
                            ]),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                      color: isDark
                                          ? accentGold
                                          : primaryBurgundy),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15)),
                                ),
                                icon: const Icon(Icons.g_mobiledata, size: 30),
                                label: const Text("Continue with Google"),
                                onPressed: _handleGoogleSignIn,
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Already have an account?",
                          style: TextStyle(
                              color: isDark ? Colors.white54 : Colors.black54)),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Login",
                            style: TextStyle(
                                color: accentGold,
                                fontWeight: FontWeight.bold)),
                      ),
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

  Widget _buildField(TextEditingController controller, String hint,
      IconData icon, bool isDark, Color fill, Color gold, Color burgundy,
      {bool isPassword = false}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      style: TextStyle(color: isDark ? Colors.white : burgundy),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: isDark ? gold : burgundy),
        filled: true,
        fillColor: fill,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none),
      ),
      validator: (value) =>
          (value == null || value.isEmpty) ? 'Required' : null,
    );
  }
}