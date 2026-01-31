import 'package:flutter/material.dart';
import '../widgets/custom_bottom_navigation.dart';
import 'game_screen.dart';
import 'recharge_screen.dart';
import 'withdrawal_screen.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomBottomNavigation(
      screens: [
        const GameScreen(),    // Index 0 - Game Screen
        const RechargeScreen(), // Index 1 - Recharge Screen
        const WithdrawalScreen(), // Index 2 - Withdraw Screen
      ],
      initialIndex: 0, // Start with Game screen
      onTabChanged: (index) {
        // Optional callback when tab changes
        print('Switched to tab: $index');
      },
    );
  }
}
