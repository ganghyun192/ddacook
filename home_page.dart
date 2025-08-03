import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'thermometer_page.dart';
import 'timer_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Offset _swipeStart = Offset.zero;
  bool _isNavigating = false;

  void _navigateTo(Widget page, Offset beginOffset) {
    if (_isNavigating) return;
    _isNavigating = true;

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(begin: beginOffset, end: Offset.zero).animate(anim),
          child: child,
        ),
      ),
    ).then((_) => _isNavigating = false);
  }

  void _exitApp() {
    // Android: 완전 종료 시 exit(0), 아니면 최소화는 SystemNavigator.pop()
    Future.delayed(const Duration(milliseconds: 200), () {
      // exit(0); // 완전 종료
      SystemNavigator.pop(); // 최소화
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: GestureDetector(
        onPanStart: (details) => _swipeStart = details.localPosition,
        onPanEnd: (details) {
          final dx = details.velocity.pixelsPerSecond.dx;
          final dy = details.velocity.pixelsPerSecond.dy;

          if (dx > 500) {
            // 👉 오른쪽 → ThermometerPage
            _navigateTo(const ThermometerPage(), const Offset(-1, 0));
          } else if (dx < -500) {
            // 👈 왼쪽 → TimerPage
            _navigateTo(const TimerPage(), const Offset(1, 0));
          } else if (dy > 500) {
            // 👇 아래 → 앱 종료
            _exitApp();
          }
        },
        child: const Center(
          child: Text(
            '홈',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
