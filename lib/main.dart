import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kurukuru Magic',
      theme: ThemeData(primarySwatch: Colors.purple, fontFamily: 'Roboto'),
      home: const KurukuruHome(),
    );
  }
}

class KurukuruHome extends StatefulWidget {
  const KurukuruHome({super.key});
  @override
  State<KurukuruHome> createState() => _KurukuruHomeState();
}

class _KurukuruHomeState extends State<KurukuruHome>
    with TickerProviderStateMixin {
  final AudioPlayer _audio = AudioPlayer();
  int _clickCount = 0;

  // Daftar overlay GIF yang sedang tampil
  final List<_GifOverlay> _gifs = [];

  // Animation controller untuk button bounce
  late AnimationController _buttonController;
  late Animation<double> _buttonScale;

  // Animation controller untuk background gradient
  late AnimationController _backgroundController;
  late Animation<Color?> _backgroundColor;

  @override
  void initState() {
    super.initState();

    // Setup button animation
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _buttonScale = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut),
    );

    // Setup background animation
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _backgroundColor = ColorTween(
      begin: const Color(0xFF6A5ACD),
      end: const Color(0xFF9370DB),
    ).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );
  }

  void _handleClick() {
    // Button bounce animation
    _buttonController.forward().then((_) => _buttonController.reverse());

    setState(() => _clickCount++);

    final isOdd = _clickCount.isOdd;
    final file = isOdd ? 'audio/kuru_kuru.mp3' : 'audio/kururing.mp3';
    _audio.play(AssetSource(file));

    // Spawn GIF setiap kali diklik
    final rand = Random();
    final size = MediaQuery.of(context).size;

    // Posisi vertikal di area tengah-atas layar (lebih tinggi)
    final double top =
        size.height * 0.15 + rand.nextDouble() * size.height * 0.4;

    final overlayKey = UniqueKey();
    final overlay = _GifOverlay(
      key: overlayKey,
      top: top,
      vsync: this,
      onFinish:
          () => setState(() => _gifs.removeWhere((v) => v.key == overlayKey)),
    );

    setState(() => _gifs.add(overlay));
  }

  @override
  void dispose() {
    _audio.dispose();
    _buttonController.dispose();
    _backgroundController.dispose();
    for (var v in _gifs) {
      v.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundColor,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _backgroundColor.value ?? const Color(0xFF6A5ACD),
                  const Color(0xFF4B0082),
                  const Color(0xFF8B008B),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Animated particles background
                ...List.generate(
                  20,
                  (index) => _AnimatedParticle(key: ValueKey(index)),
                ),

                // Content area
                SafeArea(
                  child: Column(
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              'KURU KURU MAGIC',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(2, 2),
                                    blurRadius: 4,
                                    color: Colors.black.withOpacity(0.5),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Click Count: $_clickCount',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main content area
                      Expanded(child: Stack(children: _gifs)),

                      // Watermark - lebih jauh dari tombol
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: 100,
                          left: 16,
                          right: 16,
                        ),
                        child: Text(
                          '✨ Made By Kanek ✨',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: ScaleTransition(
        scale: _buttonScale,
        child: Container(
          margin: const EdgeInsets.only(
            bottom: 20,
          ), // Margin untuk menjauhkan dari bottom
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: _handleClick,
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

/// Widget untuk partikel animasi di background
class _AnimatedParticle extends StatefulWidget {
  const _AnimatedParticle({super.key});

  @override
  State<_AnimatedParticle> createState() => _AnimatedParticleState();
}

class _AnimatedParticleState extends State<_AnimatedParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late double _startX, _startY, _endX, _endY;

  @override
  void initState() {
    super.initState();
    _setupAnimation();
  }

  void _setupAnimation() {
    _controller = AnimationController(
      duration: Duration(seconds: 3 + Random().nextInt(4)),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    final rand = Random();
    _startX = rand.nextDouble();
    _startY = rand.nextDouble();
    _endX = rand.nextDouble();
    _endY = rand.nextDouble();

    _controller.forward().then((_) {
      if (mounted) {
        _setupAnimation();
        _controller.forward();
      }
    });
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
        final size = MediaQuery.of(context).size;
        final x = _startX + (_endX - _startX) * _animation.value;
        final y = _startY + (_endY - _startY) * _animation.value;

        return Positioned(
          left: x * size.width,
          top: y * size.height,
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}

/// Widget untuk menampilkan GIF dengan animasi slide dari kanan ke kiri
class _GifOverlay extends StatefulWidget {
  final double top;
  final TickerProvider vsync;
  final VoidCallback onFinish;

  const _GifOverlay({
    super.key,
    required this.top,
    required this.vsync,
    required this.onFinish,
  });

  @override
  State<_GifOverlay> createState() => _GifOverlayState();

  void dispose() {
    // dipanggil dari parent jika perlu
  }
}

class _GifOverlayState extends State<_GifOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _slideAnim;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _rotationAnim;

  @override
  void initState() {
    super.initState();

    _animCtrl = AnimationController(
      duration: const Duration(milliseconds: 3500),
      vsync: widget.vsync,
    );

    // Slide animation dari kanan ke kiri
    _slideAnim = Tween<double>(
      begin: 1.2, // mulai dari luar layar kanan
      end: -0.5, // berakhir di luar layar kiri
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut));

    // Scale animation untuk efek bounce
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.0, 0.3, curve: Curves.elasticOut),
      ),
    );

    // Rotation animation
    _rotationAnim = Tween<double>(
      begin: 0.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.linear));

    _animCtrl.forward();

    // Auto-remove setelah animasi selesai
    Future.delayed(const Duration(milliseconds: 4000), widget.onFinish);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (context, child) {
        return Positioned(
          top: widget.top,
          left: _slideAnim.value * screenWidth,
          child: Transform.scale(
            scale: _scaleAnim.value,
            child: Transform.rotate(
              angle: _rotationAnim.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset('assets/gif/herta.gif', fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
