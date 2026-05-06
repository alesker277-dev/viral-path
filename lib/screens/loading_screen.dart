import 'package:flutter/material.dart';
import 'dart:async';
import 'package:permission_handler/permission_handler.dart';

import '../services/activity_tracker.dart'; 
import 'main_navigation.dart';
import 'auth_screen.dart'; 

class LoadingScreen extends StatefulWidget {
  final bool isLoggedIn;
  const LoadingScreen({super.key, required this.isLoggedIn});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    
    // Animasiya idarəçisi
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();
    _prepareApp();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _prepareApp() async {
    try {
      // 1. ActivityTracker-i arxa fonda başlat
      ActivityTracker.init(); 
      
      // 2. Fiziki fəaliyyət icazəsini yoxla
      await Permission.activityRecognition.request();

      // 3. Vizual animasiyanın tamamlanması üçün gözləmə (3 saniyə)
      await Future.delayed(const Duration(seconds: 3));

      if (!mounted) return;
      _navigateUser();
    } catch (e) {
      // Hər hansı xəta olsa belə tətbiqi dondurma, keçid et
      if (!mounted) return;
      _navigateUser();
    }
  }

  void _navigateUser() {
    // Səhifələr arası ən sürətli və axıcı keçid (FadeTransition)
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => 
            widget.isLoggedIn ? const MainNavigation() : const AuthScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _opacityAnimation,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // VitalPath Loqosu
                const Icon(
                  Icons.shield_rounded, 
                  size: 90, 
                  color: Color(0xFF0065FF),
                ),
                const SizedBox(height: 40),
                
                // İncə və Modern Yüklənmə Çubuğu
                SizedBox(
                  width: 160,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: const LinearProgressIndicator(
                      backgroundColor: Color(0xFFF0F5FF),
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0065FF)),
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                
                // Marka Adı
                Text(
                  "VITAL PATH",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                    color: Colors.blueAccent.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}