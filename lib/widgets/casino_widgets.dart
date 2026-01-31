import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class CasinoTheme {
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color lightBlue = Color(0xFFE3F2FD);
  static const Color darkBlue = Color(0xFF1976D2);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color errorRed = Color(0xFFF44336);
  static const Color textDark = Color(0xFF212121);
  static const Color textLight = Color(0xFF757575);
  static const Color accentOrange = Color(0xFFFF9800); // Keep for compatibility
  static const Color emeraldGreen = Color(0xFF4CAF50); // Keep for compatibility

  // Legacy color names mapped to new light colors
  static const Color primaryGold = Color(0xFF2196F3); // Now blue instead of gold
  static const Color deepPurple = Color(0xFFF5F5F5); // Light gray
  static const Color darkPurple = Color(0xFFFFFFFF); // White background
  static const Color neonGreen = Color(0xFF4CAF50); // Simple green
  static const Color neonPink = Color(0xFFE91E63); // Simple pink
  static const Color crimsonRed = Color(0xFFF44336); // Simple red
  static const Color royalBlue = Color(0xFF2196F3); // Simple blue

  static LinearGradient get primaryGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F5F5)], // Light white to gray gradient
  );

  static LinearGradient get goldGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, darkBlue], // Blue gradient instead of gold
  );

  static LinearGradient get winGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [successGreen, Color(0xFF66BB6A)], // Light green gradient
  );

  static ThemeData get theme => ThemeData(
    primarySwatch: Colors.blue,
    fontFamily: GoogleFonts.inter().fontFamily, // Changed to Inter for modern look
    scaffoldBackgroundColor: Color(0xFFFFFFFF), // White background
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: primaryBlue),
      titleTextStyle: TextStyle(
        color: textDark,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: primaryBlue,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: darkBlue,
      ),
    ),
    // Configure bottom navigation bar theme to match system navigation
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: primaryBlue,
      selectedItemColor: Colors.white,
      unselectedItemColor: lightBlue,
      elevation: 8,
    ),
    // Configure navigation bar theme
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: primaryBlue,
      indicatorColor: Colors.white.withValues(alpha: 0.2),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: Colors.white, fontSize: 12),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: Colors.white);
        }
        return const IconThemeData(color: lightBlue);
      }),
    ),
  );
}

class CasinoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final bool glowing;

  const CasinoCard({
    super.key,
    required this.child,
    this.padding,
    this.glowing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: CasinoTheme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CasinoTheme.primaryGold,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: glowing
                ? CasinoTheme.primaryGold.withValues(alpha: 0.6)
                : Colors.black.withValues(alpha: 0.3),
            blurRadius: glowing ? 20 : 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class NeonText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final FontWeight fontWeight;
  final bool glowing;

  const NeonText({
    super.key,
    required this.text,
    this.fontSize = 16,
    this.color = CasinoTheme.textDark, // Changed default to dark text
    this.fontWeight = FontWeight.normal,
    this.glowing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter( // Changed to Inter for cleaner look
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        shadows: glowing
            ? [
          Shadow(
            color: color.withValues(alpha: 0.3), // Reduced shadow opacity for light theme
            blurRadius: 5,
          ),
        ]
            : null,
      ),
    );
  }
}

class CasinoButton extends StatelessWidget {
  final String text;
  final Color textColor;
  final VoidCallback? onPressed;
  final Color? color;
  final LinearGradient? gradient;
  final double? width;
  final bool isLoading;
  final IconData? icon;

  const CasinoButton({
    super.key,
    required this.text,
    this.textColor = Colors.white,
    this.onPressed,
    this.color,
    this.gradient,
    this.width,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient ??
                (color != null
                    ? LinearGradient(
                        colors: [color!, color!.withValues(alpha: 0.7)],
                      )
                    : CasinoTheme.goldGradient),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: (color ?? CasinoTheme.primaryGold).withValues(alpha: 0.4),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: isLoading
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white),
                        const SizedBox(width: 8),
                      ],
                      NeonText(
                        text: text,
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class BalanceCard extends StatelessWidget {
  final double balance;
  final int spins;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.spins,
  });

  @override
  Widget build(BuildContext context) {
    return CasinoCard(
      glowing: true,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NeonText(
                  text: 'SPINS',
                  fontSize: 14,
                  color: CasinoTheme.textLight, // Changed to gray for light theme
                ),
                const SizedBox(height: 4),
                NeonText(
                  text: spins.toString(),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: CasinoTheme.neonGreen, // Keep green for spins
                  glowing: true,
                ),
              ],
            ),
          ),

          Container(
            width: 2,
            height: 40,
            color: CasinoTheme.primaryGold,
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NeonText(
                  text: 'WALLET',
                  fontSize: 14,
                  color: CasinoTheme.textLight, // Changed to gray for light theme
                ),
                const SizedBox(height: 4),
                NeonText(
                  text: '₹${balance.toStringAsFixed(2)}',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: CasinoTheme.textDark, // Changed to dark text
                  glowing: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CasinoBackground extends StatelessWidget {
  final Widget child;

  const CasinoBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: CasinoTheme.primaryGradient,
      ),
      child: Stack(
        children: [
          // Animated background patterns
          Positioned.fill(
            child: CustomPaint(
              painter: CasinoBackgroundPainter(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class CasinoBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CasinoTheme.primaryGold.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw diamond pattern
    for (double x = -50; x < size.width + 50; x += 100) {
      for (double y = -50; y < size.height + 50; y += 100) {
        final path = Path();
        path.moveTo(x, y - 25);
        path.lineTo(x + 25, y);
        path.lineTo(x, y + 25);
        path.lineTo(x - 25, y);
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CasinoTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData? prefixIcon;
  final Widget? suffixWidget;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final int? maxLines;

  const CasinoTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.prefixIcon,
    this.suffixWidget,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NeonText(
          text: label,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: CasinoTheme.primaryGold,
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white, // White background for text field
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: CasinoTheme.primaryGold.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            obscureText: obscureText,
            maxLines: maxLines,
            style: GoogleFonts.inter( // Changed to Inter for consistency
              color: CasinoTheme.textDark, // Dark text for visibility
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter( // Changed to Inter
                color: CasinoTheme.textLight, // Light gray hint text
                fontSize: 14,
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(
                prefixIcon,
                color: CasinoTheme.primaryGold,
                size: 20,
              )
                  : null,
              suffix: suffixWidget,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(
                  color: CasinoTheme.primaryGold,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(
                  color: CasinoTheme.crimsonRed,
                  width: 2,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(
                  color: CasinoTheme.crimsonRed,
                  width: 2,
                ),
              ),
              errorStyle: GoogleFonts.inter( // Changed to Inter
                color: CasinoTheme.crimsonRed,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PulsingWidget extends StatefulWidget {
  final Widget child;

  const PulsingWidget({
    super.key,
    required this.child,
  });

  @override
  State<PulsingWidget> createState() => _PulsingWidgetState();
}

class _PulsingWidgetState extends State<PulsingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: widget.child,
        );
      },
    );
  }
}
