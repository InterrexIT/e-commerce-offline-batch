import 'package:e_commerce/const/all_colors.dart';
import 'package:e_commerce/const/all_styles.dart';
import 'package:e_commerce/screens/signup_screen.dart';
import 'package:e_commerce/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AllColors.whiteColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80.0),
              
              // Header Section
              Text(
                "Welcome Back",
                style: AllStyles.headingTextStyle,
              ),
              const SizedBox(height: 8.0),
              Text(
                "Sign in to continue your shopping journey",
                style: AllStyles.subtitleTextStyle,
              ),
              const SizedBox(height: 50.0),

              // Input Fields
              _buildInputField(
                label: "Email",
                hint: "Enter your email",
                controller: emailController,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20.0),

              _buildInputField(
                label: "Password",
                hint: "Enter your password",
                controller: passwordController,
                icon: Icons.lock_outline,
                isPassword: true,
                obscureText: obscurePassword,
                onToggleVisibility: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
              ),
              
              const SizedBox(height: 12.0),

              // Forgot Password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // Handle forgot password
                  },
                  child: Text(
                    "Forgot Password?",
                    style: AllStyles.titleTextStyle.copyWith(
                      color: AllColors.themeColor,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30.0),

              // Sign In Button
              CustomButton(
                title: "Sign In",
                onPress: () {
                  // Handle sign in
                },
              ),

              const SizedBox(height: 30.0),

              // Social Login Divider
              Row(
                children: [
                  Expanded(child: Divider(color: AllColors.lightGreyColor, thickness: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text("Or continue with", style: AllStyles.subtitleTextStyle.copyWith(fontSize: 12)),
                  ),
                  Expanded(child: Divider(color: AllColors.lightGreyColor, thickness: 1)),
                ],
              ),

              const SizedBox(height: 30.0),

              // Social Buttons (Placeholders)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _socialButton(Icons.g_mobiledata, "Google"),
                  const SizedBox(width: 20),
                  _socialButton(Icons.facebook, "Facebook"),
                ],
              ),

              const SizedBox(height: 50.0),

              // Footer
              Center(
                child: GestureDetector(
                  onTap: () => Get.to(() => const SignupScreen()),
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account? ",
                      style: AllStyles.descriptionTextStyle.copyWith(color: AllColors.greyColor),
                      children: [
                        TextSpan(
                          text: "Sign Up",
                          style: AllStyles.titleTextStyle.copyWith(
                            color: AllColors.themeColor,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AllStyles.titleTextStyle.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 8.0),
        Container(
          decoration: BoxDecoration(
            color: AllColors.lightGreyColor,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: AllStyles.descriptionTextStyle,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AllColors.greyColor, size: 20),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AllColors.greyColor,
                        size: 20,
                      ),
                      onPressed: onToggleVisibility,
                    )
                  : null,
              hintText: hint,
              hintStyle: AllStyles.descriptionTextStyle.copyWith(color: AllColors.greyColor),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialButton(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AllColors.lightGreyColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AllColors.blackColor),
          const SizedBox(width: 8),
          Text(label, style: AllStyles.descriptionTextStyle.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}