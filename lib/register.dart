import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart'; 
import 'package:sfw_app/login.dart'; // Ensure this matches your project layout
import 'package:sfw_app/services/database.dart'; // Import your new SQLite helper

// // Secure client-side password hashing helper (SHA-256)
// String hashPassword(String password) {
//   var bytes = utf8.encode(password); 
//   var digest = sha256.convert(bytes); 
//   return digest.toString();
// }

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool obscure1 = true;
  bool obscure2 = true;
  bool isLoading = false;

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // SQLite Offline Integration
  void registerClient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    String username = usernameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    try {
      // 1. Check if the email is already registered in the local SQLite file
      bool emailExists = await DatabaseHelper.instance.checkEmailExists(email);

      if (emailExists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('An account already exists for that email.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        setState(() {
          isLoading = false;
        });
        return;
      }

      // 2. Securely hash plaintext string password
      //String hashedPassword = hashPassword(password);

      // 3. Write profile mapping directly to internal SQLite row
      await DatabaseHelper.instance.registerUser({
        'username': username,
        'email': email,
        'password': password,
        'role': 'fieldworker',
        'createdAt': DateTime.now().toIso8601String(),
      });

      // Clear layout entry controllers
      usernameController.clear();
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful!'),
          ),
        );
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Local Storage Error: ${e.toString()}'),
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
            top: 50, right: -50,
            child: Container(
              width: 250, height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Colors.blueAccent.withOpacity(0.25), Colors.transparent]),
              ),
            ),
          ),
          Positioned(
            bottom: 50, left: -50,
            child: Container(
              width: 250, height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [const Color(0xFFEF4444).withOpacity(0.15), Colors.transparent]),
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
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.5),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 30, offset: const Offset(0, 10)),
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
                              "Create your offline internal database account",
                              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 28),

                            _buildGlassTextField(
                              controller: usernameController,
                              hintText: "Username",
                              icon: Icons.person_outline_rounded,
                              validator: (value) => (value == null || value.trim().isEmpty) ? "Username required" : null,
                            ),
                            const SizedBox(height: 16),

                            _buildGlassTextField(
                              controller: emailController,
                              hintText: "Email",
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) return "Email required";
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                                  return "Enter a valid email";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildGlassTextField(
                              controller: passwordController,
                              hintText: "Password",
                              icon: Icons.lock_outline_rounded,
                              obscureText: obscure1,
                              suffixIcon: IconButton(
                                icon: Icon(obscure1 ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white60),
                                onPressed: () => setState(() => obscure1 = !obscure1),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) return "Password required";
                                if (value.length < 6) return "At least 6 characters";
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            _buildGlassTextField(
                              controller: confirmPasswordController,
                              hintText: "Confirm Password",
                              icon: Icons.lock_clock_outlined,
                              obscureText: obscure2,
                              suffixIcon: IconButton(
                                icon: Icon(obscure2 ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white60),
                                onPressed: () => setState(() => obscure2 = !obscure2),
                              ),
                              validator: (value) => value != passwordController.text ? "Passwords do not match" : null,
                            ),
                            const SizedBox(height: 28),

                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : registerClient,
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
                                    : const Text("REGISTER", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(height: 20),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Already registered? ", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginPage()));
                                  },
                                  child: const Text("Sign In", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 13)),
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