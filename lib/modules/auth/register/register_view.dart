import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'register_controller.dart';

/// Matches registartio.png exactly:
/// • Fork+knife icon + "Cafe Bridge" title + subtitle at top (no AppBar)
/// • Single scrolling white card: "Create Account" header + all fields
/// • Logo upload area: dashed border, camera icon, label, format hint
/// • Fields in order: Restaurant Name, Owner Name, Phone, Email,
///   Password, Confirm Password, GST (optional), Address
/// • Full-width rounded "Register →" button
/// • "Already have an account? Login" footer link
class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 28),

                // ── Page header (matches mockup top) ──────────────────
                _PageHeader(),
                const SizedBox(height: 20),

                // ── Main form card ─────────────────────────────────────
                _FormCard(),
                const SizedBox(height: 20),

                // ── Register button ────────────────────────────────────
                Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : controller.register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB94A1A),
                        disabledBackgroundColor:
                            const Color(0xFFB94A1A).withOpacity(0.55),
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28)),
                      ),
                      child: controller.isLoading.value
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5),
                                ),
                                const SizedBox(width: 12),
                                Obx(() => Text(
                                      controller.logoUploadStatus.value ==
                                              'uploading'
                                          ? 'Uploading logo…'
                                          : 'Creating account…',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    )),
                              ],
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Register',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Icon(Icons.arrow_forward_rounded,
                                    color: Colors.white, size: 20),
                              ],
                            ),
                    )),

                const SizedBox(height: 16),

                // ── Already have account ───────────────────────────────
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: Color(0xFF5A5A5A),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB94A1A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Page Header ───────────────────────────────────────────────────────────────
class _PageHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Fork & knife icon + "Cafe Bridge" (matches mockup heading row)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.restaurant_menu_rounded,
                color: Color(0xFFB94A1A), size: 28),
            const SizedBox(width: 8),
            const Text(
              'Cafe Bridge',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Color(0xFFB94A1A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Empowering hospitality with seamless\noperational intelligence.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: Color(0xFF7A7A7A),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

// ── Form Card ─────────────────────────────────────────────────────────────────
class _FormCard extends GetView<RegisterController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card title
          const Text(
            'Create Account',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Join our network of premium cafes and restaurants.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: Color(0xFF8A8A8A),
              height: 1.4,
            ),
          ),

          const SizedBox(height: 20),

          // ── Logo Upload ─────────────────────────────────────────────
          _FieldLabel('Restaurant Logo'),
          const SizedBox(height: 8),
          _LogoUploader(),

          const SizedBox(height: 16),

          // ── Restaurant Name ─────────────────────────────────────────
          _FieldLabel('Restaurant Name'),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.restaurantNameController,
            textInputAction: TextInputAction.next,
            validator: (v) =>
                controller.validateRequired(v, 'Restaurant name'),
            decoration: const InputDecoration(
              hintText: 'Le Petit Café',
              prefixIcon: Icon(Icons.storefront_outlined, size: 20),
            ),
          ),

          const SizedBox(height: 14),

          // ── Owner Name ──────────────────────────────────────────────
          _FieldLabel('Owner Name'),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.ownerNameController,
            textInputAction: TextInputAction.next,
            validator: (v) =>
                controller.validateRequired(v, 'Owner name'),
            decoration: const InputDecoration(
              hintText: 'Julian Vane',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
            ),
          ),

          const SizedBox(height: 14),

          // ── Phone ───────────────────────────────────────────────────
          _FieldLabel('Phone Number'),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: controller.validatePhone,
            decoration: const InputDecoration(
              hintText: '+1 (555) 000-0000',
              prefixIcon: Icon(Icons.phone_outlined, size: 20),
            ),
          ),

          const SizedBox(height: 14),

          // ── Email ───────────────────────────────────────────────────
          _FieldLabel('Email'),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: controller.validateEmail,
            decoration: const InputDecoration(
              hintText: 'admin@cafe.com',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
            ),
          ),

          const SizedBox(height: 14),

          // ── Password ────────────────────────────────────────────────
          _FieldLabel('Password'),
          const SizedBox(height: 8),
          Obx(() => TextFormField(
                controller: controller.passwordController,
                obscureText: controller.obscurePassword.value,
                textInputAction: TextInputAction.next,
                validator: controller.validatePassword,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.obscurePassword.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                    onPressed: controller.togglePassword,
                  ),
                ),
              )),

          const SizedBox(height: 14),

          // ── Confirm Password ────────────────────────────────────────
          _FieldLabel('Confirm Password'),
          const SizedBox(height: 8),
          Obx(() => TextFormField(
                controller: controller.confirmPasswordController,
                obscureText: controller.obscureConfirmPassword.value,
                textInputAction: TextInputAction.next,
                validator: controller.validateConfirmPassword,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  prefixIcon:
                      const Icon(Icons.lock_reset_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.obscureConfirmPassword.value
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                    onPressed: controller.toggleConfirmPassword,
                  ),
                ),
              )),

          const SizedBox(height: 14),

          // ── GST (Optional) ──────────────────────────────────────────
          Row(
            children: const [
              Text(
                'GST Number',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF3D3D3D),
                ),
              ),
              SizedBox(width: 6),
              Text(
                '(Optional)',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: Color(0xFF9E9E9E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.gstController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            validator: controller.validateGST,
            decoration: const InputDecoration(
              hintText: '22AAAAA0000A1Z5',
              prefixIcon:
                  Icon(Icons.receipt_long_outlined, size: 20),
            ),
          ),

          const SizedBox(height: 14),

          // ── Address ─────────────────────────────────────────────────
          _FieldLabel('Address'),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller.addressController,
            textInputAction: TextInputAction.done,
            maxLines: 2,
            validator: (v) =>
                controller.validateRequired(v, 'Address'),
            decoration: const InputDecoration(
              hintText: '123 Culinary Ave, Gastronomy District...',
              prefixIcon: Padding(
                padding: EdgeInsets.only(bottom: 22),
                child: Icon(Icons.location_on_outlined, size: 20),
              ),
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Logo Uploader ─────────────────────────────────────────────────────────────
class _LogoUploader extends GetView<RegisterController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() => GestureDetector(
          onTap: controller.pickLogo,
          child: controller.logoFile.value != null
              // ── File chosen: show preview ────────────────────────────
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        controller.logoFile.value!,
                        height: 100,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: controller.removeLogo,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                )
              // ── No file: dashed upload area ──────────────────────────
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5EE),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFE8A87C),
                      width: 1.5,
                      // Dashed approximation via strokeAlign isn't native;
                      // we use a solid thin orange border as in the mockup.
                    ),
                  ),
                  child: Column(
                    children: const [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 34,
                        color: Color(0xFFB94A1A),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Upload Restaurant Logo',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB94A1A),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'SVG, PNG, JPG (max. 2MB)',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                ),
        ));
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