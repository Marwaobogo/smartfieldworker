import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';
import 'package:sfw_app/register.dart'; 
import 'package:sfw_app/services/session.dart'; // Import session timeout wrapper
import 'package:sfw_app/dashboard.dart';
import 'package:sfw_app/services/database.dart'; // Import SQLite helper layer
import 'package:sfw_app/supervisor.dart'; // Ensure this path matches your supervisor page file
import 'package:sfw_app/admin/admin_dashboard.dart'; // Ensure this path matches your admin page file
import 'package:sfw_app/security/finger.dart';

// // Matches password hashing configuration used during registration
// String hashPassword(String password) {
//   var bytes = utf8.encode(password);
//   var digest = sha256.convert(bytes);
//   return digest.toString();
// }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void loginUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    try {
      // 1. Hash entry password to compare with saved DB record value
    //  String hashedPassword = hashPassword(password);

      // 2. Query internal storage database
      final userData = await DatabaseHelper.instance.loginUser(email, password);
      
      if (userData != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome Back, ${userData['username']}!'),
            backgroundColor: const Color(0xFF10B981),
          ),
        );

        // --- ROLE-BASED ROUTING LOGIC ---
        // Checks the 'role' column from your SQLite userData map. Defaults to 'fieldworker' if null.
        String userRole = userData['role']?.toString().toLowerCase() ?? 'fieldworker';
        Widget destinationScreen;

        if (userRole == 'supervisor') {
          destinationScreen = const SupervisorDashboard();
        } else if (userRole == 'admin') {
          destinationScreen = const AdminDashboard();
        }
        else {
          destinationScreen = HomeScreen(userData: userData);
        }

        // ROUTE AND INITIALIZE THE TARGET ROOT SESSION INSTANCE HERE
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AuthGate(
              child: SessionTimeoutWrapper(
                child: destinationScreen,
              ),
            ),
          ),
        );
      }
      else {
        // Fallthrough security fallback for both bad email or bad password parameters
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid email or password.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Database Access Error: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: 100, left: -30,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Colors.blueAccent.withOpacity(0.25), Colors.transparent]),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 25, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "SFW APP",
                              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Sign in to access your offline internal workspace",
                              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 28),

                            _buildGlassTextField(
                              controller: emailController,
                              hintText: "Email",
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) => (value == null || value.trim().isEmpty) ? "Email required" : null,
                            ),
                            const SizedBox(height: 16),

                            _buildGlassTextField(
                              controller: passwordController,
                              hintText: "Password",
                              icon: Icons.lock_outline_rounded,
                              obscureText: obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white60),
                                onPressed: () => setState(() => obscurePassword = !obscurePassword),
                              ),
                              validator: (value) => (value == null || value.isEmpty) ? "Password required" : null,
                            ),
                            const SizedBox(height: 28),

                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : loginUser,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFEF4444), 
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: const Color(0xFFEF4444).withOpacity(0.5),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 24, width: 24,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                      )
                                    : const Text("SIGN IN", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(height: 20),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                  Text("New here? ", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const RegisterPage()));
                                    },
                                    child: const Text("Create Account", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                                  ),
                              
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.white70, size: 22),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        errorStyle: const TextStyle(color: Color(0xFFFCA5A5)),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.redAccent.withOpacity(0.5))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFFCA5A5), width: 1.5)),
      ),
    );
  }
}