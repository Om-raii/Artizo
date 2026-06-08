import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

import '../theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final AuthService api = AuthService();
  final _formKey = GlobalKey<FormState>();

  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final nicC = TextEditingController();
  final phoneC = TextEditingController();
  String _role = "user"; // Default role

  bool loading = false;
  bool showPass = false;

  Future<void> signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);

    final res = await api.signup(
      nameC.text.trim(),
      emailC.text.trim(),
      passC.text.trim(),
      _role,
      nicC.text.trim(),
      phoneC.text.trim(),
    );

    setState(() => loading = false);

    if (res.containsKey("email")) {
      if (mounted) {
        if (mounted) {
          // Navigate to OTP verification using GoRouter, passing email as extra
          context.go('/verify-otp', extra: emailC.text.trim());
        }
      }
    } else {
      _error(res["message"] ?? "Signup failed");
    }
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/auth_bg.png"),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              ),
            ),
          ),

          // Dark Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.9),
                  Colors.black.withOpacity(0.6),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),

          SafeArea(
            child: Row(
              children: [
                // Textual Content Area (Hidden on small screens)
                if (MediaQuery.of(context).size.width > 800)
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(64.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "CREATE.\nINSPIRE.\nTHRIVE.",
                            style: GoogleFonts.outfit(
                              fontSize: 64,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "Join a community of elite creative professionals and find your next masterpiece project.",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: Colors.white70,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Form Area
                Expanded(
                  flex: 1,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 40),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 450),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      const Hero(
                                        tag: "logo_icon",
                                        child: Icon(Icons.all_inclusive_rounded,
                                            color: AppTheme.primaryColor,
                                            size: 28),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "ARTIZO",
                                        style: GoogleFonts.outfit(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 32),
                                  Text(
                                    "Begin Your Journey",
                                    style: GoogleFonts.outfit(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Become part of the creative elite",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.white60,
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  Form(
                                    key: _formKey,
                                    child: Column(
                                      children: [
                                        _buildRoleSelector(),
                                        const SizedBox(height: 24),
                                        _buildGlassInput(
                                          controller: nameC,
                                          label: "Creative Name",
                                          icon: Icons.person_outline_rounded,
                                          validator: (v) =>
                                              v!.isEmpty ? "Required" : null,
                                        ),
                                        const SizedBox(height: 16),
                                        _buildGlassInput(
                                          controller: emailC,
                                          label: "Email Workspace",
                                          icon: Icons.alternate_email_rounded,
                                          validator: (v) =>
                                              v!.isEmpty ? "Required" : null,
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              flex: 3,
                                              child: _buildGlassInput(
                                                controller: nicC,
                                                label: "NIC",
                                                icon: Icons.badge_outlined,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              flex: 4,
                                              child: _buildGlassInput(
                                                controller: phoneC,
                                                label: "Contact",
                                                icon: Icons.phone_outlined,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        _buildGlassInput(
                                          controller: passC,
                                          label: "Studio Password",
                                          icon: Icons.lock_outline_rounded,
                                          isPassword: true,
                                          showPass: showPass,
                                          togglePass: () => setState(
                                              () => showPass = !showPass),
                                          validator: (v) =>
                                              v!.isEmpty ? "Required" : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 40),
                                  SizedBox(
                                    height: 60,
                                    child: ElevatedButton(
                                      onPressed: loading ? null : signup,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryColor,
                                        foregroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(20)),
                                      ),
                                      child: loading
                                          ? const SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                  color: Colors.black,
                                                  strokeWidth: 2),
                                            )
                                          : Text(
                                              "START CREATING",
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                letterSpacing: 1.5,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        "Already a member? ",
                                        style: TextStyle(color: Colors.white54),
                                      ),
                                      GestureDetector(
                                        onTap: () => context.go("/login"),
                                        child: Text(
                                          "Sign In",
                                          style: GoogleFonts.poppins(
                                            color: AppTheme.primaryColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(child: _roleButton("HIRE", "user")),
          Expanded(child: _roleButton("WORK", "provider")),
        ],
      ),
    );
  }

  Widget _roleButton(String text, String value) {
    final isSelected = _role == value;
    return GestureDetector(
      onTap: () => setState(() => _role = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.black : Colors.white60,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildGlassInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool showPass = false,
    VoidCallback? togglePass,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && !showPass,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.5), size: 18),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  showPass
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white.withOpacity(0.3),
                  size: 18,
                ),
                onPressed: togglePass,
              )
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:
              const BorderSide(color: AppTheme.primaryColor, width: 1.5),
        ),
      ),
    );
  }
}
