import 'package:flutter/material.dart';
import 'package:rozana_cash/screens/create_user_screen.dart';
import 'package:rozana_cash/screens/signup.dart';
import '../providers/PostApis.dart';
import '../widgets/casino_widgets.dart';
import 'VerifyOtpScreen.dart';

class Sendotpscreen extends StatefulWidget {
  const Sendotpscreen({super.key});

  @override
  State<Sendotpscreen> createState() => _SendotpscreenState();
}

class _SendotpscreenState extends State<Sendotpscreen> {
  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
                radius: 50,
                backgroundImage: Image.asset(
                  'assets/sounds/logo_roj_kheloo.png',
                  fit: BoxFit.none,
                ).image,
              ),
            ),
            SizedBox(height: 10),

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
            SizedBox(height: 20),

            CasinoButton(
              text: "Send Otp",
              onPressed: () async {
                final input = emailController.text.trim();
                if (input.contains("@")) {
                  final String otp = await sendOtp(input);
                  ;

                  if (otp != 'error') {
                    print("Received OTP: $otp");
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('OTP sent successfully: $otp')),
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VerifyOtpScreen(otp: otp),
                      ),
                    );
                    // Navigate to OTP verification screen with the received OTP
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error sending OTP. Please try again.'),
                      ),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Please enter a vailid email')),
                  );
                }
              },
            ),

            // add this section in this page
            const SizedBox(height: 20),

            // here
          ],
        ),
      ),
    );
  }
}
