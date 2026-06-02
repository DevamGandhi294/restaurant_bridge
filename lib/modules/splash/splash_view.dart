import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'splash_controller.dart';

/// Matches splashscreen.png exactly:
/// • Solid deep-orange (#E65100) full-screen background
/// • White rounded-rect logo card centred (logo.png asset)
/// • "Cafe Bridge" bold white title below logo
/// • "Smart Restaurant Management" subtitle
/// • Bottom: thin white progress bar + "INITIALIZING SYSTEM" uppercase label
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE65100),
      body: SafeArea(
        child: Column(
          children: [
            // ── Center section: logo + wordmark ──────────────────────────
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo card (white rounded container, matches mockup)
                  _LogoCard(),
                  const SizedBox(height: 32),

                  // App name
                  const Text(
                    'Cafe Bridge',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Tagline
                  const Text(
                    'Smart Restaurant Management',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),

            // ── Bottom: progress bar + label ──────────────────────────────
            Padding(
              padding: const EdgeInsets.only(bottom: 56),
              child: Column(
                children: [
                  SizedBox(
                    width: 200,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'INITIALIZING SYSTEM',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Logo Card ─────────────────────────────────────────────────────────────────
// White card showing the app logo asset. Falls back gracefully if asset
// is not yet added to pubspec.
class _LogoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 130,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.contain,
          // Fallback widget if asset not registered yet
          errorBuilder: (_, __, ___) => const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.coffee_rounded, size: 42, color: Color(0xFFB94A1A)),
                SizedBox(height: 6),
                Text(
                  'Cafe\nBridge',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3D3D3D),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}