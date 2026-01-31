import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rozana_cash/screens/SendOtpScreen.dart';
import 'package:rozana_cash/screens/create_user_screen.dart';
import '../providers/game_provider.dart';
import '../services/SharedPref.dart';
import '../widgets/custom_bottom_navigation.dart';
import '../widgets/spin_wheel.dart';
import '../widgets/casino_widgets.dart';
import '../models/spin_model.dart';
import '../services/sound_service.dart';
import 'recharge_screen.dart';
import 'withdrawal_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _isSpinning = false;
  final GlobalKey<SpinWheelState> _spinWheelKey = GlobalKey<SpinWheelState>();
  WheelPrize? _targetPrize;

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive design
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    final isVerySmallScreen = screenHeight < 600;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Consumer<GameProvider>(
      builder: (context, gameProvider, child) {
        return Scaffold(
          body: SafeArea(
            child: CasinoBackground(
              child: Column(
                children: [
                  // Header with responsive padding
                  _buildHeader(context, gameProvider, isSmallScreen),

                  // Main content without scroll - use Expanded to fill available space
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: screenWidth * 0.05, // 5% of screen width
                        right: screenWidth * 0.05,
                        bottom: bottomPadding + 10, // Minimal bottom padding
                      ),
                      child: Column(
                        children: [
                          // Balance and spins card with responsive sizing
                          _buildResponsiveBalanceCard(
                            gameProvider,
                            screenWidth,
                            isSmallScreen,
                          ),

                          // Flexible spacing that adjusts based on available space
                          Flexible(
                            flex: 1,
                            child: SizedBox(
                              height: isVerySmallScreen
                                  ? 4
                                  : (isSmallScreen ? 6 : 8),
                            ),
                          ),

                          // Action buttons with responsive sizing
                          _buildResponsiveActionButtons(
                            context,
                            gameProvider,
                            screenWidth,
                            isSmallScreen,
                          ),

                          // Flexible spacing that adjusts based on available space
                          Flexible(
                            flex: 2,
                            child: SizedBox(
                              height: isVerySmallScreen
                                  ? 8
                                  : (isSmallScreen ? 12 : 30),
                            ),
                          ),

                          // Spin wheel section - this takes most of the remaining space
                          Expanded(
                            flex: 6,
                            child: _buildResponsiveSpinSection(
                              gameProvider,
                              screenWidth,
                              screenHeight,
                              isSmallScreen,
                            ),
                          ),

                          // Small bottom spacing
                          SizedBox(height: isSmallScreen ? 6 : 1),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    GameProvider gameProvider,
    bool isSmallScreen,
  ) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
      child: Row(
        children: [
          // App logo/title with responsive text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: CasinoTheme.goldGradient,
                        boxShadow: [
                          BoxShadow(
                            color: CasinoTheme.primaryGold.withValues(
                              alpha: 0.6,
                            ),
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
                    SizedBox(width: isSmallScreen ? 6 : 8),
                    NeonText(
                      text: 'ROZANA DHANI',
                      fontSize: isSmallScreen ? 16 : 18,
                      fontWeight: FontWeight.bold,
                      color: CasinoTheme.textDark,
                      glowing: true,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Menu button with responsive size
          IconButton(
            onPressed: () => _showMenuBottomSheet(context),
            icon: Icon(
              Icons.menu,
              color: CasinoTheme.primaryGold,
              size: isSmallScreen ? 24 : 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveBalanceCard(
    GameProvider gameProvider,
    double screenWidth,
    bool isSmallScreen,
  ) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: screenWidth > 600 ? 400 : screenWidth * 0.9,
      ),
      child: BalanceCard(
        balance: gameProvider.userBalance,
        spins: gameProvider.availableSpins,
      ),
    );
  }

  Widget _buildResponsiveActionButtons(
    BuildContext context,
    GameProvider gameProvider,
    double screenWidth,
    bool isSmallScreen,
  ) {
    final buttonWidth = screenWidth > 400 ? 140.0 : (screenWidth * 0.35);
    final buttonHeight = isSmallScreen ? 40.0 : 45.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Recharge button with responsive sizing
          Flexible(
            child: Container(
              width: buttonWidth,
              height: buttonHeight,
              margin: const EdgeInsets.only(right: 8),
              child: CasinoButton(
                text: 'RECHARGE',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RechargeScreen(),
                  ),
                ),
                icon: Icons.account_balance_wallet,
                gradient: const LinearGradient(
                  colors: [CasinoTheme.neonGreen, CasinoTheme.emeraldGreen],
                ),
              ),
            ),
          ),

          // Withdraw button with responsive sizing
          Flexible(
            child: Container(
              width: buttonWidth,
              height: buttonHeight,
              margin: const EdgeInsets.only(left: 8),
              child: CasinoButton(
                text: 'WITHDRAW',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WithdrawalScreen(),
                  ),
                ),
                icon: Icons.money,
                color: CasinoTheme.crimsonRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveSpinSection(
    GameProvider gameProvider,
    double screenWidth,
    double screenHeight,
    bool isSmallScreen,
  ) {
    // Calculate wheel size based on available space more dynamically
    final availableHeight =
        screenHeight * 0.6; // Use 50% of screen height for wheel area
    final wheelSize = (screenWidth * 0.80).clamp(185.0, availableHeight * 0.7);
    final spinButtonWidth = (screenWidth * 0.5).clamp(160.0, 220.0);

    return Column(
      children: [
        SizedBox(height: 10),
        // Spin wheel with responsive sizing - this takes most space
        Flexible(
          flex: 12,
          child: Center(
            child: SizedBox(
              width: wheelSize,
              height: wheelSize,
              child: gameProvider.wheelPrizes.isNotEmpty
                  ? SpinWheel(
                      key: _spinWheelKey,
                      prizes: gameProvider.wheelPrizes,
                      isSpinning: _isSpinning,
                      targetPrize: _targetPrize,
                      onSpinComplete: (prize) =>
                          _onSpinComplete(gameProvider, prize),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          CasinoTheme.primaryGold,
                        ),
                      ),
                    ),
            ),
          ),
        ),

        SizedBox(height: 20),
        // Flexible spacing
        Flexible(flex: 1, child: SizedBox(height: isSmallScreen ? 20 : 30)),

        // Spin button - fixed size at bottom
        SizedBox(
          width: _isSpinning ? spinButtonWidth - 20 : spinButtonWidth,
          height: _isSpinning ? 40 : 45,
          child: CasinoButton(
            text: _isSpinning ? 'SPINNING...' : 'SPIN NOW!',
            onPressed: !_isSpinning ? () => _spinWheel(gameProvider) : null,
            color: _isSpinning
                ? CasinoTheme.royalBlue
                : CasinoTheme.primaryBlue,
            textColor: _isSpinning ? Colors.white54 : Colors.white,
          ),
        ),

        // Small spacing
        // SizedBox(height: isSmallScreen ? 4 : 6),

        // Spins remaining text - compact layout
        NeonText(
          text: gameProvider.availableSpins > 0
              ? ''
              : 'No spins available - Recharge now!',
          fontSize: isSmallScreen ? 11 : 12,
          color: gameProvider.availableSpins > 0
              ? CasinoTheme.neonGreen
              : CasinoTheme.crimsonRed,
        ),
      ],
    );
  }

  void _spinWheel(GameProvider gameProvider) async {
    if (gameProvider.availableSpins <= 0) {
      _showNoSpinsDialog();
      return;
    }

    // Hide bottom navigation for focused spin experience
    _hideBottomNavigation();

    // Play spin sound IMMEDIATELY when button is pressed
    SoundService.playSpinSound();

    setState(() {
      _isSpinning = true;
      _targetPrize = null; // RESET target prize before new spin
    });

    try {
      // Get the spin result first (this determines the prize but doesn't update balance)
      final result = await gameProvider.spinWheel();

      if (result != null) {
        // Use the EXACT selected prize from provider - not search by name
        final selectedPrize = gameProvider.getCurrentSelectedPrize();

        if (selectedPrize == null) {
          throw Exception('No selected prize found in provider');
          await gameProvider.applySpinResult(result);
        }

        debugPrint(
          '🎯 Using selected prize: ${selectedPrize.name} (ID: ${selectedPrize.id})',
        );

        // Set target prize and trigger animation
        setState(() {
          _targetPrize = selectedPrize;
        });

        // Wait for animation to complete
        await Future.delayed(const Duration(seconds: 4));

        // NOW apply the spin result to update balance after animation
        await gameProvider.applySpinResult(result);

        setState(() {
          _isSpinning = false;
          _targetPrize = null; // Reset target after completion
        });

        // Show result dialog based on positive/negative amount
        if (result.winningAmount >= 0) {
          _showWinDialog(result);
        } else {
          _showLossDialog(result);
        }

        // Show bottom navigation after spin completes
        _showBottomNavigation();
      } else {
        setState(() {
          _isSpinning = false;
          _targetPrize = null;
        });
        // Show navigation if spin fails
        _showBottomNavigation();
      }
    } catch (e) {
      setState(() {
        _isSpinning = false;
        _targetPrize = null;
      });
      // Show navigation if error occurs
      _showBottomNavigation();
      debugPrint('Spin error: $e');
    }
  }

  // Helper method to hide bottom navigation
  void _hideBottomNavigation() {
    final navState = CustomBottomNavigationExtension.of(context);
    navState?.hideNavigation();
  }

  // Helper method to show bottom navigation
  void _showBottomNavigation() {
    final navState = CustomBottomNavigationExtension.of(context);
    navState?.showNavigation();
  }

  void _onSpinComplete(GameProvider gameProvider, WheelPrize prize) {
    // Animation completed - result already processed in _spinWheel
    print('Wheel animation completed for ${prize.name}');
  }

  void _showWinDialog(SpinResult result) {
    // Play win sound effect based on amount
    SoundService.playWinSound(result.winningAmount);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1A237E), // Deep blue
                Color(0xFF3949AB), // Medium blue
                Color(0xFF5C6BC0), // Light blue
              ],
            ),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: const Color(0xFFFFD700), // Gold border
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 1,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Trophy icon with glow effect
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.emoji_events,
                  size: 50,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              // Congratulations text with better styling
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.1),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: const NeonText(
                  text: '🎉 CONGRATULATIONS! 🎉',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  glowing: true,
                ),
              ),

              const SizedBox(height: 20),

              // "You Won" text
              const NeonText(
                text: 'You Won',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFFE8EAF6), // Light blue-grey
              ),

              const SizedBox(height: 12),

              // Winning amount with enhanced styling
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.5),
                      blurRadius: 15,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: NeonText(
                  text: '₹${result.winningAmount.toStringAsFixed(2)}',
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  glowing: true,
                ),
              ),

              const SizedBox(height: 24),

              // Enhanced button with gradient and glow
              SizedBox(
                width: double.infinity,
                height: 50,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                        blurRadius: 15,
                        spreadRadius: 1,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.celebration, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        NeonText(
                          text: 'AWESOME!',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Success message
              NeonText(
                text: 'Balance Updated Successfully! 🎊',
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLossDialog(SpinResult result) {
    // Play lose sound effect
    SoundService.playWinSound(0); // This will play the lose sound

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF8E24AA), // Deep purple
                Color(0xFFE91E63), // Pink
                Color(0xFFFF5722), // Deep orange
              ],
            ),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: const Color(0xFFFF6B6B), // Coral red border
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF6B6B).withValues(alpha: 0.4),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 1,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Loss icon with glow effect
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF5252)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B6B).withValues(alpha: 0.6),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.sentiment_dissatisfied,
                  size: 50,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 24),

              // Better luck text with styling
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.1),
                      Colors.white.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: const NeonText(
                  text: '💸 BETTER LUCK NEXT TIME! 💸',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  glowing: true,
                ),
              ),

              const SizedBox(height: 20),

              // "You Lost" text
              const NeonText(
                text: 'You Lost',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFFCDD2), // Light pink
              ),

              const SizedBox(height: 12),

              // Lost amount with enhanced styling
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF5252)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B6B).withValues(alpha: 0.5),
                      blurRadius: 15,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: NeonText(
                  text: '₹${result.winningAmount.abs().toStringAsFixed(2)}',
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  glowing: true,
                ),
              ),

              const SizedBox(height: 24),

              // Enhanced button with gradient and glow
              SizedBox(
                width: double.infinity,
                height: 50,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF9800).withValues(alpha: 0.4),
                        blurRadius: 15,
                        spreadRadius: 1,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.refresh, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        NeonText(
                          text: 'TRY AGAIN!',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Motivational message
              NeonText(
                text: 'Don\'t give up! Fortune favors the brave! 💪',
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNoSpinsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple, // White background
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: 'No Spins Available!',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.crimsonRed,
        ),
        content: const NeonText(
          text: 'Please recharge your account to get more spins.',
          color: CasinoTheme.textDark, // Changed from white70 to dark text
        ),
        actions: [
          CasinoButton(
            text: 'RECHARGE NOW',
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RechargeScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showMenuBottomSheet(BuildContext context) {
    String? name = SharedPrefHelper.getString('userName');
    String? number = SharedPrefHelper.getString('userMobile');
    String? profileImage = SharedPrefHelper.getString('userProfile');

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: CasinoTheme.primaryGradient,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: const Border(
            top: BorderSide(color: CasinoTheme.primaryGold, width: 2),
            left: BorderSide(color: CasinoTheme.primaryGold, width: 2),
            right: BorderSide(color: CasinoTheme.primaryGold, width: 2),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const NeonText(
              text: 'MENU',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              glowing: true,
            ),

            //const SizedBox(height: 20),
            const SizedBox(height: 20),

            // ✅ Circle Avatar at BOTTOM with profile image
            // ✅ Profile Avatar with Edit Button
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: CasinoTheme.primaryGold,
                  backgroundImage:
                      profileImage != null && profileImage.isNotEmpty
                      ? NetworkImage(profileImage)
                      : null,
                  child: (profileImage == null || profileImage.isEmpty)
                      ? const Icon(Icons.person, size: 40, color: Colors.black)
                      : null,
                ),

                // ✏️ Edit Icon
                GestureDetector(
                  onTap: () {
                    // Navigator.pop(context); // close bottom sheet
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) => const EditProfileScreen(),
                    //   ),
                    // );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: CasinoTheme.primaryGold,
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Text(
              "Name:   ${name ?? 'Guest'}",
              style: const TextStyle(
                color: CasinoTheme.textLight,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Mobile: ${number ?? 'Not Set'}",
              style: const TextStyle(
                color: CasinoTheme.textLight,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 20),

            _buildMenuButton(
              'Recharge Account',
              Icons.account_balance_wallet,
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RechargeScreen(),
                  ),
                );
              },
            ),

            _buildMenuButton('Game Rules', Icons.info, () {
              Navigator.pop(context);
              _showGameRules();
            }),

            _buildMenuButton('Logout', Icons.exit_to_app_sharp, () {
              SharedPrefHelper.clear();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateUserScreen(),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(String title, IconData icon, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: CasinoButton(text: title, icon: icon, onPressed: onTap),
    );
  }

  void _showGameRules() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple, // White background
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: 'Game Rules',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.textDark, // Changed to dark text
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              NeonText(
                text: '1. Recharge your account using UPI apps',
                color:
                    CasinoTheme.textDark, // Changed from white70 to dark text
              ),
              SizedBox(height: 8),
              NeonText(
                text: '2. Get spins based on recharge amount',
                color:
                    CasinoTheme.textDark, // Changed from white70 to dark text
              ),
              SizedBox(height: 8),
              NeonText(
                text: '3. Spin the wheel to win prizes',
                color:
                    CasinoTheme.textDark, // Changed from white70 to dark text
              ),
              SizedBox(height: 8),
              NeonText(
                text: '4. Winnings are added to your balance',
                color:
                    CasinoTheme.textDark, // Changed from white70 to dark text
              ),
              SizedBox(height: 8),
              NeonText(
                text: '5. Use balance to buy more spins',
                color:
                    CasinoTheme.textDark, // Changed from white70 to dark text
              ),
            ],
          ),
        ),
        actions: [
          CasinoButton(
            text: 'GOT IT!',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showWithdrawNotAvailableDialog(GameProvider gameProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CasinoTheme.darkPurple, // White background
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: CasinoTheme.primaryGold, width: 2),
        ),
        title: const NeonText(
          text: 'Withdrawal Not Available',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.crimsonRed,
        ),
        content: const NeonText(
          text: 'Your account balance is not eligible for withdrawal yet.',
          color: CasinoTheme.textDark, // Changed from white70 to dark text
        ),
        actions: [
          CasinoButton(
            text: 'OK',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
