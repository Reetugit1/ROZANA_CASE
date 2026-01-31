import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rozana_cash/screens/SendOtpScreen.dart';
import 'package:rozana_cash/screens/create_user_screen.dart';
import 'package:rozana_cash/screens/recharge_screen.dart';
import 'package:rozana_cash/screens/signup.dart';
import 'package:rozana_cash/screens/withdrawal_screen.dart';
import 'package:rozana_cash/services/SharedPref.dart';
import 'package:rozana_cash/widgets/custom_bottom_navigation.dart';
import 'providers/game_provider.dart';
import 'services/sound_service.dart';
import 'screens/game_screen.dart';
import 'widgets/casino_widgets.dart';
import 'utils/system_ui_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize sound service
  await SoundService.initialize();
  await SharedPrefHelper.init();

  // Configure system navigation bar to match app theme
  SystemUIHelper.setLightSystemUI();

  runApp(const SpinWinApp());
}

class SpinWinApp extends StatelessWidget {
  const SpinWinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => GameProvider())],
      child: MaterialApp(
        title: 'Spin & Win - UPI Gaming',
        theme: CasinoTheme.theme,
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();

    CheckLoginStatus();
  }

  Future<void> CheckLoginStatus() async {
    String? token = SharedPrefHelper.getString('token');
    if (token != null && token.isNotEmpty) {
      // Navigate to game screen after splash
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => CustomBottomNavigation(
                screens: [
                  const GameScreen(), // Index 0
                  const RechargeScreen(), // Index 1
                  const WithdrawalScreen(),
                ],
                initialIndex: 0,
                onTabChanged: (index) => print('Tab: $index'),
              ),
            ),
          );
        }
      });
    } else {
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  
                  SignUpscreen(),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CasinoBackground(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App logo/icon
                      PulsingWidget(
                        child: Container(
                          width: 150,
                          height: 150,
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
                      ),

                      const SizedBox(height: 40),

                      // App name
                      NeonText(
                        text: 'ROZANA DHANI',
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        glowing: true,
                      ),

                      const SizedBox(height: 10),

                      const SizedBox(height: 40),

                      // Loading indicator
                      const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          CasinoTheme.primaryGold,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
