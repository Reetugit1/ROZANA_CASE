import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rozana_cash/providers/PostApis.dart';
import 'package:rozana_cash/providers/game_provider.dart';
import 'package:rozana_cash/screens/recharge_screen.dart';
import 'package:rozana_cash/screens/withdrawal_screen.dart';
import 'package:rozana_cash/widgets/casino_widgets.dart';

import '../widgets/custom_bottom_navigation.dart';
import 'game_screen.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String otp;

  const VerifyOtpScreen({super.key, required this.otp});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  TextEditingController otpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    otpController.text = "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Verify OTP",
              style: TextStyle(color: Colors.black, fontSize: 24),
            ),
            SizedBox(height: 20),
            // Text(
            //   "OTP sent to ${widget.mobile}",
            //   style: TextStyle(color: Colors.black, fontSize: 16),
            // ),
            SizedBox(height: 20),
            Text(
              "Your OTP is ${widget.otp}",
              style: TextStyle(color: Colors.black, fontSize: 16),
            ),
            SizedBox(height: 20),
            CasinoTextField(
              label: "Enter OTP",
              prefixIcon: Icons.lock,
              keyboardType: TextInputType.number,
              controller: otpController,
              hint: 'Enter Your OTP Here',
            ),
            SizedBox(height: 8),
            TextButton(
              onPressed: () {
                //sendOtp(widget.email);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("OTP Resent Successfully")),
                );
              },
              child: Text(
                "Resend OTP",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            SizedBox(height: 20),
            CasinoButton(
              text: "Verify OTP",
              onPressed: () async {
                // ✅ Always send user input to backend
                final result = await verifyOtp(otpController.text);

                if (result["error"] == true) {
                  // ❌ OTP invalid or expired
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(result["message"])));
                } else {
                  // ✅ OTP verified successfully
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        result["message"] ?? "OTP Verified Successfully",
                      ),
                    ),
                  );

                  final gameProvider = Provider.of<GameProvider>(
                    context,
                    listen: false,
                  );
                  gameProvider.setToken(result['access_token']);
                  gameProvider.initializeUser(result['user']);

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
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
