import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

import '../controller/login_controller.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import 'signup_page.dart';
import 'main_screen.dart';


class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final LoginController controller = Get.put(LoginController());

  Future<void> _handleLogin() async {
    if (!controller.formKey.currentState!.validate()) return;

    controller.isLoading.value = true;

    try {
      final result = await DatabaseHelper().loginUser(
        usernameOrEmail: controller.usernameController.text.trim(),
        password: controller.passwordController.text,
        email: '',
      );

      if (result['success']) {
        UserModel user = UserModel.fromMap(result['user']);
        Get.offAll(() => MainScreen(user: user));
      } else {
        Get.snackbar("Error", result['message'],
            backgroundColor: Colors.red[600], colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Login failed. Please try again.",
          backgroundColor: Colors.red[600], colorText: Colors.white);
    }

    controller.isLoading.value = false;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final screenHeight = media.size.height;
    final isTablet = screenWidth >= 600;
    final isSmall = screenWidth < 360;

    return Scaffold(
      body: Container(
        width: screenWidth,
        height: screenHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4A90E2), Color(0xFF6BCB77)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: OrientationBuilder(
            builder: (context, orientation) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final horizontalPadding = constraints.maxWidth * 0.08;
                  final verticalSpacing = constraints.maxHeight * 0.025;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: verticalSpacing,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight -
                            media.padding.top -
                            verticalSpacing,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            SizedBox(height: verticalSpacing * 2),

                            /// 🔹 Logo & Title
                            FadeInDown(
                              child: Column(
                                children: [
                                  Container(
                                    height: orientation == Orientation.portrait
                                        ? screenHeight * 0.10
                                        : screenHeight * 0.25,
                                    width: orientation == Orientation.portrait
                                        ? screenHeight * 0.15
                                        : screenHeight * 0.25,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(100),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.medical_services_outlined,
                                      size: isTablet ? 80 : 60,
                                      color: Colors.blue[600],
                                    ),
                                  ),
                                  SizedBox(height: verticalSpacing),
                                  Text(
                                    'MediCare',
                                    style: GoogleFonts.poppins(
                                      fontSize:
                                      isTablet ? 40 : isSmall ? 24 : 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Your Medicine Reminder',
                                    style: GoogleFonts.poppins(
                                      fontSize:
                                      isTablet ? 20 : isSmall ? 12 : 16,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: verticalSpacing * 2),

                            /// 🔹 Login Form
                            FadeInUp(
                              child: Container(
                                padding: EdgeInsets.all(isTablet ? 32 : 15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Form(
                                  key: controller.formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        'Welcome Back!',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: isTablet ? 28 : 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      SizedBox(height: verticalSpacing * 1.5),

                                      /// Username / Email
                                      TextFormField(
                                        controller:
                                        controller.usernameController,
                                        decoration: InputDecoration(
                                          labelText: 'Username or Email',
                                          prefixIcon: Icon(
                                            Icons.person_outline,
                                            color: Colors.blue[600],
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                          filled: true,
                                          fillColor: Colors.grey[50],
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Please enter username or email';
                                          }
                                          return null;
                                        },
                                      ),
                                      SizedBox(height: verticalSpacing),

                                      /// Password
                                      Obx(
                                            () => TextFormField(
                                          controller:
                                          controller.passwordController,
                                          obscureText:
                                          controller.obscurePassword.value,
                                          decoration: InputDecoration(
                                            labelText: 'Password',
                                            prefixIcon: Icon(
                                              Icons.lock_outline,
                                              color: Colors.blue[600],
                                            ),
                                            suffixIcon: IconButton(
                                              icon: Icon(
                                                controller.obscurePassword.value
                                                    ? Icons.visibility_off
                                                    : Icons.visibility,
                                                color: Colors.grey[600],
                                              ),
                                              onPressed: () {
                                                controller.obscurePassword
                                                    .toggle();
                                              },
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                              BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: Colors.grey[50],
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return 'Please enter password';
                                            }
                                            if (value.length < 6) {
                                              return 'Password must be at least 6 characters';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      SizedBox(height: verticalSpacing * 0.5),

                                      /// Remember Me & Forgot Password
                                      Obx(
                                            () => Row(
                                          children: [
                                            Checkbox(
                                              value:
                                              controller.rememberMe.value,
                                              onChanged: (value) {
                                                controller.rememberMe.value =
                                                    value ?? false;
                                              },
                                              activeColor: Colors.blue[600],
                                            ),
                                            Text(
                                              'Remember me',
                                              style: GoogleFonts.poppins(
                                                fontSize: isSmall ? 10 : 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            const Spacer(),
                                            TextButton(
                                              onPressed: () {},
                                              child: Text(
                                                'Forgot Password?',
                                                style: GoogleFonts.poppins(
                                                  fontSize: isSmall ? 10 : 12,
                                                  color: Colors.blue[600],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: verticalSpacing),

                                      /// Login Button
                                      Obx(
                                            () => ElevatedButton(
                                          onPressed: controller.isLoading.value
                                              ? null
                                              : _handleLogin,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue[600],
                                            padding: EdgeInsets.symmetric(
                                              vertical: orientation ==
                                                  Orientation.portrait
                                                  ? 16
                                                  : 12,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                              BorderRadius.circular(12),
                                            ),
                                            elevation: 3,
                                          ),
                                          child: controller.isLoading.value
                                              ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child:
                                            CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                              AlwaysStoppedAnimation<
                                                  Color>(
                                                  Colors.white),
                                            ),
                                          )
                                              : Text(
                                            'Login',
                                            style: GoogleFonts.poppins(
                                              fontSize:
                                              isTablet ? 18 : 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const Spacer(),

                            /// 🔹 Sign Up Link
                            FadeInUp(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Don't have an account? ",
                                    style: GoogleFonts.poppins(
                                      fontSize: isSmall ? 12 : 14,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Get.to(() => const SignupPage());
                                    },
                                    child: Text(
                                      'Sign Up',
                                      style: GoogleFonts.poppins(
                                        fontSize: isSmall ? 12 : 14,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
