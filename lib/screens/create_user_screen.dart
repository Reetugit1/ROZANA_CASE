import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:rozana_cash/providers/PostApis.dart';
import 'package:rozana_cash/providers/game_provider.dart';
import 'package:rozana_cash/screens/game_screen.dart';
import 'package:rozana_cash/screens/recharge_screen.dart';
import 'package:rozana_cash/screens/signup.dart';
import 'package:rozana_cash/screens/withdrawal_screen.dart';
import 'package:rozana_cash/widgets/custom_bottom_navigation.dart';
import '../widgets/casino_widgets.dart';
import 'SendOtpScreen.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  final passwordController = TextEditingController();
  final emailController = TextEditingController();

  File? profileImageFile;
  final ImagePicker _picker = ImagePicker();

  // 📸 pick image
  Future<void> _pickProfileImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        profileImageFile = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔵 Profile Avatar
            Stack(
              alignment: Alignment.bottomRight,
              children: [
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
                    radius: 60,
                    backgroundImage: profileImageFile != null
                        ? FileImage(profileImageFile!)
                        : const AssetImage('assets/sounds/logo_roj_kheloo.png')
                              as ImageProvider,
                  ),
                ),

                // ➕ Add Profile Icon
                GestureDetector(
                  onTap: _pickProfileImage,
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: CasinoTheme.primaryGold,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.add, size: 22, color: Colors.black),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 👤 Name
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
                } else if (value.length <= 6) {
                  return 'Password must be at l          east 8 characters';
                }
                return null;
              },
              hint: 'Enter Password',
            ),

            const SizedBox(height: 20),

            // ✅ Create User
            CasinoButton(
              text: "Sign In",
              onPressed: () async {
                if (emailController.text.isNotEmpty &&
                    passwordController.text.isNotEmpty) {
                  try {
                    final response = await signIn(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                    );
                    final token = response['access_token'];
                    // Provider.of<GameProvider>(
                    //   context,
                    //   listen: false,
                    // ).setToken(token);
                    // print("Token saved: $token");
                    final gameProvider = Provider.of<GameProvider>(context, listen: false); gameProvider.setToken(token); gameProvider.initializeUser(response['user']); 
                     print("Token saved: $token");

                    // ✅ Show success
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Login Successful')),
                    );

                    // 👉 Save token/user info here if needed (SharedPref / Firebase)
                    print("Token: ${response['access_token']}");

                    // ✅ Navigate to home screen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CustomBottomNavigation(
                          screens: [
                            const GameScreen(),
                            const RechargeScreen(),
                            const WithdrawalScreen(),
                          ],
                          initialIndex: 0,
                          onTabChanged: (index) => print('Tab: $index'),
                        ),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Login Failed: $e")));
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter email & password'),
                    ),
                  );
                }
              },
            ),

            const SizedBox(height: 20),

            // // 🔁 Already have account
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                children: [
                  const TextSpan(text: "Don't have a account? "),
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpscreen(),
                          ),
                          (route) => false, // 🔥 removes all previous routes
                        );
                      },
                      child: Text(
                        "SignUp",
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
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
