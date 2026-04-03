import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/login_controller.dart';
import '../resources/widgets/colors.dart';
import '../resources/widgets/validators.dart';

class ScreenLogin extends StatelessWidget {
  ScreenLogin({super.key});
  final LoginController loginController = Get.put(LoginController());
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          double titleFontSize = constraints.maxWidth < 600 ? 28 : 40;
          double subtitleFontSize = constraints.maxWidth < 600 ? 16 : 22;
          double buttonHorizontalPadding =
          constraints.maxWidth < 600 ? media.width * 0.25 : media.width * 0.15;

          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/login_page.jpg',
                  fit: BoxFit.cover,
                ),
              ),
              Center(
                child: SingleChildScrollView( // ✅ fixes overflow
                  padding: EdgeInsets.symmetric(
                    horizontal: media.width * 0.05,
                    vertical: media.height * 0.02,
                  ),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: loginController.autoValidateMode.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/images/archaeology_logo.png",
                          height: media.height * 0.12,
                          width: media.height * 0.12,
                        ),
                        SizedBox(height: media.height * 0.02),
                        Text(
                          'Welcome Back!',
                          style: TextStyle(
                            fontSize: titleFontSize,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: media.height * 0.01),
                        Text(
                          'Login to your account',
                          style: TextStyle(
                            fontSize: subtitleFontSize,
                            color: Colors.black.withOpacity(0.8),
                          ),
                        ),
                        SizedBox(height: media.height * 0.05),
                        _buildTextField(
                          hintText: 'Email or Username',
                          icon: Icons.person,
                          obscureText: false,
                          controller: loginController.emailController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email or username';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: media.height * 0.02),
                        _buildPasswordTextField(),
                        SizedBox(height: media.height * 0.04),
                        _buildLoginButton(buttonHorizontalPadding),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: FormValidators.validateUsername,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.black),
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.black.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      style: const TextStyle(color: Colors.black),
    );
  }

  Widget _buildPasswordTextField() {
    return Obx(() {
      return TextFormField(
        controller: loginController.passwordController,
        obscureText: loginController.obscureText.value,
        validator: FormValidators.validatePassword,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.key, color: Colors.black),
          hintText: 'Password',
          hintStyle: TextStyle(color: Colors.black.withOpacity(0.7)),
          filled: true,
          fillColor: Colors.white.withOpacity(0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              loginController.obscureText.value
                  ? Icons.visibility_off
                  : Icons.visibility,
              color: Colors.black,
            ),
            onPressed: loginController.togglePasswordVisibility,
          ),
        ),
        style: const TextStyle(color: Colors.black),
      );
    });
  }

  Widget _buildLoginButton(double buttonHorizontalPadding) {
    return Obx(() {
      return loginController.isLoading.value
          ? const CircularProgressIndicator()
          : ElevatedButton(
        onPressed: () {
          if (_formKey.currentState?.validate() ?? false) {
            loginController.login();
          } else {
            loginController.autoValidateMode.value =
                AutovalidateMode.always;
          }
        },
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            vertical: 12,
            horizontal: buttonHorizontalPadding,
          ),
          backgroundColor: AppColour.archaeologyColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Text(
          'Login',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
        ),
      );
    });
  }
}
