import 'dart:async';

import 'package:flutter/material.dart';

import '../widgets/auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _controller.forward();

    _timer = Timer(const Duration(seconds: 3), ouvrirApplication);
  }

  void ouvrirApplication() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),

        pageBuilder: (context, animation, secondaryAnimation) {
          return const AuthGate();
        },

        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

            colors: [
              Color(0xFF4338CA),
              Color(0xFF6D5CE8),
              Color(0xFF8B5CF6),
              Color(0xFFA78BFA),
            ],
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),

              ScaleTransition(
                scale: _animation,

                child: Container(
                  width: 115,
                  height: 115,

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(32),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),

                  child: const Icon(
                    Icons.edit_note_rounded,
                    color: Color(0xFF6D5CE8),
                    size: 75,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'NotesApp',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Ton espace productivité',

                style: TextStyle(color: Color(0xFFEDE9FE), fontSize: 16),
              ),

              const SizedBox(height: 40),

              const SizedBox(
                width: 30,
                height: 30,

                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),

              const Spacer(),

              const Text(
                'Développé par Amine Belhenniche',

                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),

              const SizedBox(height: 8),

              const Text(
                'Version 2.0',

                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
