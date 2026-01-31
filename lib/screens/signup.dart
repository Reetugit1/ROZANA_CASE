import 'package:flutter/material.dart';
import 'package:rozana_cash/providers/PostApis.dart';
import 'package:rozana_cash/screens/SendOtpScreen.dart';
import 'package:rozana_cash/screens/create_user_screen.dart';
import '../widgets/casino_widgets.dart';
import 'VerifyOtpScreen.dart';

class SignUpscreen extends StatefulWidget {
  const SignUpscreen({super.key});

  @override
  State<SignUpscreen> createState() => _SignUpscreenState();
}

class _SignUpscreenState extends State<SignUpscreen> {
  final _formKey = GlobalKey<FormState>();
  final mobileController = TextEditingController();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();
  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                // Logo
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: CasinoTheme.goldGradient,
                    boxShadow: [
                      BoxShadow(
                        color: CasinoTheme.primaryGold.withValues(alpha: 0.6),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: Image.asset(
                      'assets/sounds/logo_roj_kheloo.png',
                      fit: BoxFit.none,
                    ).image,
                  ),
                ),

                const SizedBox(height: 20),

                // Name
                CasinoTextField(
                  controller: emailController,
                  label: "Email",
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value == null || !value.contains("@")
                      ? 'Enter valid email'
                      : null,
                  hint: 'Enter Your Email',
                ),

                const SizedBox(height: 8),

                // Mobile
                CasinoTextField(
                  controller: mobileController,
                  label: "Mobile Number",
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your mobile number';
                    } else if (!RegExp(r"^[0-9]{10}$").hasMatch(value)) {
                      return 'Mobile number must be exactly 10 digits';
                    }
                    return null;
                  },
                  hint: 'Enter Mobile Number',
                ),
                const SizedBox(height: 8),

                // name
                CasinoTextField(
                  controller: nameController,
                  label: "Name",
                  prefixIcon: Icons.person,
                  keyboardType: TextInputType.text,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter name';
                    } else if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(value)) {
                      return 'Name must contain only letters';
                    }
                    return null;
                  },
                  hint: 'Enter Your Name',
                ),

                const SizedBox(height: 8),

                // Password
                CasinoTextField(
                  controller: passwordController,
                  label: "Password",
                  prefixIcon: Icons.lock,
                  keyboardType: TextInputType.text,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter password';
                    } else if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                  hint: 'Enter Password',
                ),
                const SizedBox(height: 20),

                // Signup Button (no API call)
                CasinoButton(
                  text: "Signup",
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      try {
                        final response = await signUp(
                          email: emailController.text,
                          mobile: mobileController.text,
                          name: nameController.text,
                          password: passwordController.text,
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "✅ Signup successful: ${response['message'] ?? ''}",
                            ),
                          ),
                        );

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Sendotpscreen(),

                            // if backend returns OTP
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("❌ Signup failed: $e")),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: 20),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                    children: [
                      const TextSpan(text: "already have account? "),
                      WidgetSpan(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CreateUserScreen(),
                              ),
                            );
                          },
                          child: Text(
                            "login",
                            style: TextStyle(
                              color: CasinoTheme.primaryGold,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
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
      ),
    );
  }
}
