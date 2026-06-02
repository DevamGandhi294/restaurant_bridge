import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'login_controller.dart';

/// Matches login.png exactly:
/// • Warm off-white (#FDF6F0) background
/// • Logo.png + "Cafe Bridge" title (deep burnt-orange) + tagline centered
/// • White card with shadow containing the form
/// • Email/Phone field, Password field with eye toggle
/// • Remember me checkbox (left) + Forgot Password link (right)
/// • Full-width rounded Login button with arrow icon
/// • "or continue with" divider + Google / Apple buttons
/// • "New restaurant? Register" footer link
/// • Help Center · Privacy Policy · Terms of Service footer row
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: controller.formKey,
            child: Column(
              children: [
                const SizedBox(height: 40),

                // ── Logo + Brand ────────────────────────────────────────
                _BrandHeader(),

                const SizedBox(height: 32),

                // ── Form Card ───────────────────────────────────────────
                _FormCard(),

                const SizedBox(height: 24),

                // ── Register footer ─────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'New restaurant? ',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: Color(0xFF5A5A5A),
                      ),
                    ),
                    GestureDetector(
                      onTap: controller.navigateToRegister,
                      child: const Text(
                        'Register',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB94A1A),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Footer links ────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _FooterLink('Help Center', onTap: () {}),
                    _footerDot(),
                    _FooterLink('Privacy Policy', onTap: () {}),
                    _footerDot(),
                    _FooterLink('Terms of Service', onTap: () {}),
                  ],
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _footerDot() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Text('·',
            style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 14)),
      );
}

// ── Brand Header ─────────────────────────────────────────────────────────────
class _BrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Logo thumbnail (white card, matches the small logo in mockup)
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: Image.asset(
            'assets/images/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.coffee_rounded,
              size: 40,
              color: Color(0xFFB94A1A),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // "Cafe Bridge"
        const Text(
          'Cafe Bridge',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFFB94A1A),
          ),
        ),
        const SizedBox(height: 6),

        // Tagline
        const Text(
          'Connecting hospitality with efficiency.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: Color(0xFF7A7A7A),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ── Form Card ─────────────────────────────────────────────────────────────────
class _FormCard extends GetView<LoginController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Email / Phone ─────────────────────────────────────────────
          _FieldLabel('Email or Phone Number'),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.emailOrPhoneController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: controller.validateEmailOrPhone,
            decoration: const InputDecoration(
              hintText: 'manager@cafebridge.com',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
            ),
          ),

          const SizedBox(height: 16),

          // ── Password ──────────────────────────────────────────────────
          _FieldLabel('Password'),
          const SizedBox(height: 8),
          Obx(() => TextFormField(
                controller: controller.passwordController,
                obscureText: controller.obscurePassword.value,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => controller.login(),
                validator: controller.validatePassword,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.obscurePassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: controller.togglePassword,
                  ),
                ),
              )),

          const SizedBox(height: 14),

          // ── Remember me + Forgot Password ─────────────────────────────
          Row(
            children: [
              // Remember me checkbox
              Obx(() => SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: controller.rememberMe.value,
                      onChanged: (_) => controller.toggleRememberMe(),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  )),
              const SizedBox(width: 8),
              const Text(
                'Remember me',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Color(0xFF5A5A5A),
                ),
              ),
              const Spacer(),
              // Forgot password
              GestureDetector(
                onTap: controller.forgotPassword,
                child: const Text(
                  'Forgot Password',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB94A1A),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ── Login Button ──────────────────────────────────────────────
          Obx(() => ElevatedButton(
                onPressed:
                    controller.isLoading.value ? null : controller.login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB94A1A),
                  disabledBackgroundColor:
                      const Color(0xFFB94A1A).withOpacity(0.55),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: controller.isLoading.value
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Login',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.login_rounded,
                              color: Colors.white, size: 20),
                        ],
                      ),
              )),

          const SizedBox(height: 22),

          // ── "or continue with" divider ────────────────────────────────
          Row(
            children: [
              const Expanded(child: Divider(thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'or continue with',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
              const Expanded(child: Divider(thickness: 1)),
            ],
          ),

          const SizedBox(height: 16),

          // ── Social buttons (Google + Apple placeholder) ───────────────
          Row(
            children: [
              // Google
              Expanded(
                child: OutlinedButton(
                  onPressed: () {}, // TODO: Google sign-in
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    side: const BorderSide(color: Color(0xFFE0D5CC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    backgroundColor: Colors.white,
                  ),
                  child: Image.network(
                    'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                    width: 24,
                    height: 24,
                    errorBuilder: (_, __, ___) => const Text(
                      'G',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4285F4)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Apple (placeholder)
              Expanded(
                child: OutlinedButton(
                  onPressed: () {}, // TODO: Apple sign-in
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    side: const BorderSide(color: Color(0xFFE0D5CC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    backgroundColor: Colors.white,
                  ),
                  child: const Icon(Icons.apple_rounded,
                      size: 26, color: Color(0xFF1A1A1A)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Field Label ───────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Color(0xFF3D3D3D),
      ),
    );
  }
}

// ── Footer Link ───────────────────────────────────────────────────────────────
class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FooterLink(this.label, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          color: Color(0xFF9E9E9E),
        ),
      ),
    );
  }
}