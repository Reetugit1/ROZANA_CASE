import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rozana_cash/providers/game_provider.dart';

void main() {
  group('First-Time User Spin Control Tests', () {
    late GameProvider gameProvider;

    setUp(() async {
      // Clear SharedPreferences for each test
      SharedPreferences.setMockInitialValues({});
      gameProvider = GameProvider();

      // Wait for initialization
      await Future.delayed(Duration(milliseconds: 100));
    });

    test('New user should get 6 free spins and be marked as first-time user', () async {
      expect(gameProvider.availableSpins, equals(6));
      expect(gameProvider.isFirstTimeUser, isTrue);
      expect(gameProvider.firstTimeSpinsUsed, equals(0));
      expect(gameProvider.firstTimeAccumulatedWinnings, equals(0.0));
    });

    test('First-time user spins should accumulate winnings within target range', () async {
      List<double> spinResults = [];

      // Simulate all 6 first-time spins
      for (int i = 0; i < 6; i++) {
        final spinResult = await gameProvider.spinWheel();
        expect(spinResult, isNotNull);

        await gameProvider.applySpinResult(spinResult!);
        spinResults.add(spinResult.winningAmount);

        print('Spin ${i + 1}: ₹${spinResult.winningAmount} (Total: ₹${gameProvider.firstTimeAccumulatedWinnings})');
      }

      // After 6 spins, user should no longer be first-time user
      expect(gameProvider.isFirstTimeUser, isFalse);
      expect(gameProvider.firstTimeSpinsUsed, equals(6));

      // Total winnings should be within target range
      final totalWinnings = gameProvider.firstTimeAccumulatedWinnings;
      expect(totalWinnings, greaterThanOrEqualTo(450.0));
      expect(totalWinnings, lessThanOrEqualTo(550.0));

      print('✅ First-time user target achieved: ₹$totalWinnings (₹450 - ₹550)');
    });

    test('User balance should never exceed ₹800 limit', () async {
      // First complete the first-time spins
      for (int i = 0; i < 6; i++) {
        final spinResult = await gameProvider.spinWheel();
        await gameProvider.applySpinResult(spinResult!);
      }

      // Add more spins to test balance limit
      await gameProvider.rechargeAccount(gameProvider.rechargePackages.first);

      double maxBalance = 0.0;

      // Spin until we run out or hit limits
      while (gameProvider.availableSpins > 0) {
        final spinResult = await gameProvider.spinWheel();
        if (spinResult == null) break;

        await gameProvider.applySpinResult(spinResult);
        maxBalance = gameProvider.userBalance;

        // Balance should never reach ₹800
        expect(maxBalance, lessThan(800.0));

        // Stop if we're getting close to limit to avoid infinite loop
        if (maxBalance > 750) break;
      }

      print('✅ Maximum balance reached: ₹$maxBalance (under ₹800 limit)');
    });

    test('Recharged spins should follow normal rules after first-time period', () async {
      // Complete first-time spins
      for (int i = 0; i < 6; i++) {
        final spinResult = await gameProvider.spinWheel();
        await gameProvider.applySpinResult(spinResult!);
      }

      expect(gameProvider.isFirstTimeUser, isFalse);

      // Add more spins
      await gameProvider.rechargeAccount(gameProvider.rechargePackages.first);
      expect(gameProvider.availableSpins, greaterThan(0));

      // These spins should follow normal logic, not first-time constraints
      final spinResult = await gameProvider.spinWheel();
      expect(spinResult, isNotNull);

      // The winning amount can be any valid prize amount
      final validAmounts = [250.0, 100.0, 50.0, 25.0, 80.0, 60.0, 75.0, -10.0, -50.0, -80.0];
      expect(validAmounts.contains(spinResult!.winningAmount), isTrue);

      print('✅ Post-first-time spin: ₹${spinResult.winningAmount}');
    });
  });
}
