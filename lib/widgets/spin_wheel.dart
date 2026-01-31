import 'dart:math';
import 'package:flutter/material.dart';
import '../models/spin_model.dart';
import '../services/sound_service.dart';


class SpinWheel extends StatefulWidget {
  final List<WheelPrize> prizes;
  final Function(WheelPrize) onSpinComplete;
  final bool isSpinning;
  final WheelPrize? targetPrize;

  const SpinWheel({
    super.key,
    required this.prizes,
    required this.onSpinComplete,
    this.isSpinning = false,
    this.targetPrize,
  });

  @override
  State<SpinWheel> createState() => SpinWheelState();
}

class SpinWheelState extends State<SpinWheel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _currentRotation = 0;
  double _baseRotation = 0; // Track base rotation separately
  WheelPrize? _selectedPrize;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    // Initialize with a dummy animation
    _animation = Tween<double>(begin: 0, end: 0).animate(_controller);

    // Set up listeners once only
    _setupAnimationListeners();
  }

  void _setupAnimationListeners() {
    _animation.addListener(() {
      setState(() {
        _currentRotation = _baseRotation + _animation.value;
      });
    });

    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Update base rotation to current position
        _baseRotation = _currentRotation;
        if (_selectedPrize != null) {
          widget.onSpinComplete(_selectedPrize!);
        }
      }
    });
  }

  @override
  void didUpdateWidget(SpinWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.targetPrize != null &&
        oldWidget.targetPrize != widget.targetPrize &&
        !_controller.isAnimating) {
      spin(widget.targetPrize!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void spin(WheelPrize targetPrize) {
    if (_controller.isAnimating || widget.prizes.isEmpty) return;

    _selectedPrize = targetPrize;

    // Find exact index by ID for perfect matching
    final prizeIndex = widget.prizes.indexWhere((p) => p.id == targetPrize.id);
    if (prizeIndex == -1) {
      debugPrint('⚠️ Prize not found: ${targetPrize.id}');
      return;
    }

    final segmentAngle = (2 * pi) / widget.prizes.length;

    // CRITICAL FIX: Calculate precise target position
    // We want the target prize to end up at the top (where the pointer is)
    final currentNormalizedRotation = _currentRotation % (2 * pi);
    final targetSegmentCenter = (prizeIndex * segmentAngle) + (segmentAngle / 2);

    // Calculate the shortest path to get target to the top
    double rotationToTarget = (2 * pi - targetSegmentCenter) - currentNormalizedRotation;

    // Normalize to ensure we always rotate forward
    while (rotationToTarget <= 0) {
      rotationToTarget += 2 * pi;
    }

    // Add extra full rotations for visual effect
    final extraSpins = 5 + Random().nextInt(3);
    final totalRotation = (extraSpins * 2 * pi) + rotationToTarget;

    debugPrint('🎯 SPIN DEBUG:');
    debugPrint('  - Target Prize: ${targetPrize.name} (Index: $prizeIndex)');
    debugPrint('  - Current Rotation: ${(currentNormalizedRotation * 180/pi).toStringAsFixed(1)}°');
    debugPrint('  - Target Center: ${(targetSegmentCenter * 180/pi).toStringAsFixed(1)}°');
    debugPrint('  - Rotation Needed: ${(rotationToTarget * 180/pi).toStringAsFixed(1)}°');
    debugPrint('  - Total Rotation: ${(totalRotation * 180/pi).toStringAsFixed(1)}°');

    // Create precise animation
    _animation = Tween<double>(
      begin: 0,
      end: totalRotation,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.decelerate,
    ));

    // Reconnect listeners for new animation
    _setupAnimationListeners();

    // Reset and start animation
    _controller.reset();
    _controller.forward();

    // Play spin sound effect
    SoundService.playSpinSound();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 320,
      child: Stack(
        alignment: Alignment.center,
        children: [



          // Enhanced outer glow with theme colors
          Container(
            width: 340,
            height: 340,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                // BoxShadow(
                //   color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                //   blurRadius: 20,
                //   spreadRadius: 5,
                //   offset: const Offset(0, 0),
                // ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
          ),

          // Stylish wheel base with gradient
          Container(
            width: 310,
            height: 310,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  // const Color(0xFF1A1A1A),
                  const Color(0xFF0A0A0A),
                  Colors.black,
                  Colors.black,
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),

          // Main rotating wheel with enhanced styling
          Transform.rotate(
            angle: _currentRotation,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.1),
                    blurRadius: 5,
                    offset: const Offset(-2, -2),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 8,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: CustomPaint(
                size: const Size(300, 300),
                painter: ThemedWheelPainter(widget.prizes, _controller.isAnimating),
              ),
            ),
          ),



          // Enhanced center button with theme styling
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _controller.isAnimating
                  ? RadialGradient(
                      colors: [
                        Colors.grey[400]!,
                        Colors.grey[600]!,
                        Colors.grey[800]!,
                      ],
                    )
                  : RadialGradient(
                      colors: [
                        const Color(0xFFFFD700),
                        const Color(0xFFFF8C00),
                        const Color(0xFFE67E22),
                      ],
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.2),
                  blurRadius: 5,
                  offset: const Offset(-2, -2),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 8,
                  offset: const Offset(3, 3),
                ),
                BoxShadow(
                  color: _controller.isAnimating
                      ? Colors.grey.withValues(alpha: 0.3)
                      : const Color(0xFFFFD700).withValues(alpha: 0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _controller.isAnimating
                      ? [
                          Colors.green[500]!,
                          Colors.green[700]!,
                        ]
                      : [
                          const Color(0xFFFFF700),
                          const Color(0xFFFFD700),
                        ],
                ),
              ),
              child: Icon(
                _controller.isAnimating ? Icons.monetization_on_outlined : Icons.play_arrow,
                size: 35,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 3,
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),



          // Pointer highlight for better visibility
          Positioned(
            top: 2,
            child: Container(
              width: 0,
              height: 0,
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(width: 8, color: Colors.transparent),
                  right: BorderSide(width: 8, color: Colors.transparent),
                  bottom: BorderSide(width: 15, color: Colors.white),
                ),
              ),
            ),
          ),

          // Outer decorative border with theme colors
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                  width: 3,
                ),
              ),
            ),
          ),


          // Clear, prominent pointer at the top
          Positioned(
            top: 20,
            child: Container(
              width: 0,
              height: 0,
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(width: 15, color: Colors.transparent),
                  right: BorderSide(width: 15, color: Colors.transparent),
                  bottom: BorderSide(width: 25, color: Colors.red),
                ),
              ),
            ),
          ),

          // Pointer highlight for better visibility
          Positioned(
            top: 12,
            child: Container(
              width: 0,
              height: 0,
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(width: 8, color: Colors.transparent),
                  right: BorderSide(width: 8, color: Colors.transparent),
                  bottom: BorderSide(width: 15, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ThemedWheelPainter extends CustomPainter {
  final List<WheelPrize> prizes;
  final bool isSpinning;

  ThemedWheelPainter(this.prizes, this.isSpinning);

  @override
  void paint(Canvas canvas, Size size) {
    if (prizes.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segmentAngle = (2 * pi) / prizes.length;

    for (int i = 0; i < prizes.length; i++) {
      final startAngle = (i * segmentAngle) - (pi / 2);

      // Create themed gradient for each segment
      final baseColor = _hexToColor(prizes[i].color);
      final lighterColor = _lightenColor(baseColor, 0.2);
      final darkerColor = _darkenColor(baseColor, 0.1);

      // Draw segment with gradient effect
      final segmentPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            lighterColor,
            baseColor,
            darkerColor,
          ],
          stops: const [0.3, 0.7, 1.0],
          center: Alignment.center,
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        segmentPaint,
      );

      // Add subtle inner shadow for depth
      final shadowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.black.withValues(alpha: 0.2),
            Colors.transparent,
          ],
          stops: const [0.0, 0.4],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.9))
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.9),
        startAngle,
        segmentAngle,
        true,
        shadowPaint,
      );

      // Enhanced borders with glow effect
      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 1);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        borderPaint,
      );

      // Inner border for premium look
      final innerBorderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.95),
        startAngle,
        segmentAngle,
        true,
        innerBorderPaint,
      );

      // Draw enhanced text
      _drawThemedText(canvas, center, radius, startAngle, segmentAngle, prizes[i]);
    }
  }

  void _drawThemedText(Canvas canvas, Offset center, double radius,
      double startAngle, double segmentAngle, WheelPrize prize) {
    final textAngle = startAngle + (segmentAngle / 2);
    final textRadius = radius * 0.68;
    final textX = center.dx + (textRadius * cos(textAngle));
    final textY = center.dy + (textRadius * sin(textAngle));

    final isNegative = prize.amount < 0;

    // Enhanced text with multiple shadows and styling
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${prize.icon}\n${prize.name}',
        style: TextStyle(
          color: Colors.white,
          fontSize: isNegative ? 15.0 : 17.0,
          fontWeight: FontWeight.w800,
          height: 1.1,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: 0.8),
              blurRadius: 3,
              offset: const Offset(1.5, 1.5),
            ),
            Shadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 6,
              offset: const Offset(0, 0),
            ),
            Shadow(
              color: isNegative
                  ? Colors.red.withValues(alpha: 0.5)
                  : const Color(0xFFFFD700).withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 0),
            ),
          ],
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    canvas.save();
    canvas.translate(textX, textY);
    canvas.rotate(textAngle + (pi / 2));

    // Text background glow for better visibility
    final textGlowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    // canvas.drawCircle(
    //   Offset(0, 0),
    //   textPainter.width * 0.8,
    //   textGlowPaint,
    // );

    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 1.2),
    );
    canvas.restore();
  }

  Color _hexToColor(String hex) {
    final hexCode = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexCode', radix: 16));
  }

  Color _lightenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  Color _darkenColor(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
