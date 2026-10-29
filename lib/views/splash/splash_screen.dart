import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Splash screen shown on app launch.
/// Displays the CampusPulse logo/tagline, then navigates to
/// MainLayout (or Login, if no session exists) after a short delay.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final isLoggedIn = context.read<AuthCubit>().state;
    Navigator.pushReplacementNamed(
      context,
      isLoggedIn ? RoutesName.homeScreen : RoutesName.loginScreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F1FB),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.podcasts, // swap for your app logo/asset
                size: 44,
                color: Color(0xFF185FA5),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'CampusPulse',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Discover events, teams and opportunities built for you',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 32,
              height: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: const LinearProgressIndicator(
                  backgroundColor: Color(0xFFDDDDDD),
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Color(0xFF185FA5)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
