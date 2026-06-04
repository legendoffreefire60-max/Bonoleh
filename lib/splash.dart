import 'package:flutter/material.dart';
import 'dart:async';
import 'main.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  bool _isVisible = false;
  
  late AnimationController _entranceController;
  late Animation<double> _popUpAnimation;

  late AnimationController _idleController;
  late Animation<double> _floatAnimation;
  
  Timer? _timer;

  final Color primaryGradientStart = const Color(0xFFFF8F00); 

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    _popUpAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.elasticOut,
    );

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true); 

    _floatAnimation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOutSine),
    );

    _entranceController.forward();

    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _isVisible = true);
    });

    _timer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 800),
            pageBuilder: (_, __, ___) => const LoginPage(),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _idleController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          // --- GRADASI DIBALIK: COKLAT GELAP DI ATAS, PUTIH DI BAWAH ---
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4E342E),   // Atas Coklat gelap (biar logo putih stand out)
              Color(0xFF8D6E63),   // Coklat terang
              Color(0xFFD7CCC8),   // Coklat muda (Kopi Susu)
              Colors.white,        // Bawah Putih
            ],
            stops: [0.0, 0.4, 0.7, 1.0], 
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),
            
            // --- FULL LOGO GAMBAR ---
            ScaleTransition(
              scale: _popUpAnimation, 
              child: AnimatedBuilder(
                animation: _idleController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _floatAnimation.value), 
                    child: Image.asset(
                      'assets/images/Bonoleh_new.png', 
                      width: 300, 
                      fit: BoxFit.contain, 
                      errorBuilder: (context, error, stackTrace) {
                        return Column(
                          children: [
                            const Icon(Icons.broken_image_rounded, color: Colors.white54, size: 80),
                            const SizedBox(height: 10),
                            Text("Gambar tidak ditemukan", style: TextStyle(color: Colors.white.withOpacity(0.5))),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            
            const Spacer(flex: 2),
            
            // --- LOADING INDICATOR ---
            AnimatedOpacity(
              opacity: _isVisible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 2000),
              child: Column(
                children: [
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(primaryGradientStart), 
                      backgroundColor: Colors.black12, // Background loading dibikin sedikit gelap biar pas di atas warna putih
                      strokeWidth: 4.0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Memuat aplikasi...',
                    style: TextStyle(
                      // --- WARNA TEKS DIUBAH KE COKLAT GELAP ---
                      color: const Color(0xFF4E342E), 
                      fontSize: 14,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}