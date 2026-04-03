import 'package:flutter/material.dart';
import '../controller/splash_service.dart';

class ScreenSplash extends StatefulWidget {
  const ScreenSplash({super.key});

  @override
  State<ScreenSplash> createState() => _ScreenSplashState();
}

class _ScreenSplashState extends State<ScreenSplash> {
  final SplashServices _services = SplashServices();
  @override
  void initState() {
    super.initState();
    _services.isLogin();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash_screen.jpg', // Add your splash image in assets folder
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
