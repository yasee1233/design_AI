import 'dart:math' as math;
import 'dart:ui';
import 'package:demo_prj/next.dart';
import 'package:get/get_rx/src/rx_typedefs/rx_typedefs.dart';
import 'package:get/route_manager.dart';
import 'package:liquid_glass_effect/liquid_glass_buttons.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DemoOne(),
  ));
}

// ==========================================
// 1. THE LANDING PAGE (DemoOne)
// ==========================================
class DemoOne extends StatelessWidget {
  const DemoOne({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Shader Animation
          const Positioned.fill(child: DistortionBackground()),

          // Main Content
          Center(
            child: Container(
              // Simulating the border container from the React code
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 800),
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF27272a)),
                color: Colors.black.withOpacity(0.3), // Slight tint
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Headline
                  const Text(
                    "WELCOME TO THE SMART APP",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48, // Responsive sizing would go here
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.0,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Subtitle
                  Text(
                    "This is the  app of our INDIA...",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Status Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: const Duration(seconds: 1),
                            builder: (context, value, child) {
                              return Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.green.withOpacity(1.0 - value),
                                ),
                                transform: Matrix4.identity()..scale(1.0 + value),
                              );
                            },
                            onEnd: () {}, // Ideally loop this with a Controller
                          ),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "It is for indian parents and students",
                        style: TextStyle(color: Colors.green, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  // The Liquid Glass Button
                   SizedBox(
                    height: 50,
                    width: 200,
                    child: ElevatedButton(onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginScreen()));},style: ElevatedButton.styleFrom(
    backgroundColor: const Color.fromARGB(255, 10, 2, 2), // Button color
    foregroundColor: Colors.white, // Text color
    elevation: 6,
    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    
  ),
 child: Text("Let's Go"))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 2. THE WEBGL SHADER REPLACEMENT (CustomPainter)
// ==========================================
class DistortionBackground extends StatefulWidget {
  const DistortionBackground({super.key});

  @override
  State<DistortionBackground> createState() => _DistortionBackgroundState();
}

class _DistortionBackgroundState extends State<DistortionBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ShaderPainter(time: _controller.value * 2 * math.pi),
          size: Size.infinite,
        );
      },
    );
  }
}

class ShaderPainter extends CustomPainter {
  final double time;

  ShaderPainter({required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..strokeWidth = 2.0;

    // Settings to mimic the React shader uniforms
    const double xScale = 1.0;
    const double yScale = 0.5;
    const double distortion = 0.05;
    final double centerX = size.width / 2;
    final double centerY = size.height / 2;
    final double maxDim = math.min(size.width, size.height);

    // Draw a grid of points/lines to simulate the pixel shader
    // We reduce resolution for performance (step 4 instead of every pixel)
    for (double y = 0; y < size.height; y += 4) {
      for (double x = 0; x < size.width; x += 4) {
        // Normalize coordinates (-1 to 1)
        double nx = (x * 2.0 - size.width) / maxDim;
        double ny = (y * 2.0 - size.height) / maxDim;

        // Calculate distance from center
        double d = math.sqrt(nx * nx + ny * ny) * distortion;

        // RGB Offset Logic from the GLSL
        double rx = nx * (1.0 + d);
        double gx = nx;
        double bx = nx * (1.0 - d);

        // Calculate intensity based on Sine waves (Simulating the "wave" effect)
        double r = 0.05 / (calculateWave(ny, rx, time, xScale, yScale)).abs();
        double g = 0.05 / (calculateWave(ny, gx, time, xScale, yScale)).abs();
        double b = 0.05 / (calculateWave(ny, bx, time, xScale, yScale)).abs();

        // Optimization: Only draw if pixel is bright enough to see
        if (r > 0.1 || g > 0.1 || b > 0.1) {
          paint.color = Color.fromARGB(
            255,
            (r * 255).clamp(0, 255).toInt(),
            (g * 255).clamp(0, 255).toInt(),
            (b * 255).clamp(0, 255).toInt(),
          );
          canvas.drawPoints(PointMode.points, [Offset(x, y)], paint);
        }
      }
    }
  }

  double calculateWave(double pY, double pX, double t, double xS, double yS) {
    return pY + math.sin((pX + t) * xS) * yS;
  }

  @override
  bool shouldRepaint(covariant ShaderPainter oldDelegate) => true;
}

// ==========================================
// 3. THE LIQUID GLASS BUTTON
// ==========================================
class LiquidGlassButton extends StatefulWidget {
  final String text;
  const LiquidGlassButton({super.key, required this.text, required VoidCallback callback });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
  
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : (_isHovered ? 1.05 : 1.0),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              // The "Liquid" Shadow effect
              boxShadow: [
                // Outer Glow
                BoxShadow(
                  color: Colors.white.withOpacity(_isHovered ? 0.2 : 0.0),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(
                children: [
                  // Glass Background
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      color: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  
                  // Inner Gradient / Liquid Reflection simulation
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white.withAlpha(200)),
                      borderRadius: BorderRadius.circular(30),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withAlpha(4),
                          Colors.white.withAlpha(1),
                          Colors.white.withAlpha(5),
                        ],
                        stops: const [0.0, 0.4, 1.0],
                      ),
                    ),
                  ),

                  // Text Content
                  Center(
                    child: Text(
                      widget.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                         
                      ),
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}