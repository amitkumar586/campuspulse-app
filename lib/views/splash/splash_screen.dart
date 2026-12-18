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
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    final auth = context.read<AuthCubit>();
    if (_offline) setState(() => _offline = false);
    // Check the stored session with the server while the splash is showing.
    await Future.wait([
      auth.restoreSession(),
      Future.delayed(const Duration(seconds: 2)),
    ]);
    if (!mounted) return;

    final isLoggedIn = auth.state.isAuthenticated;
    if (!isLoggedIn && auth.hasStoredSession) {
      // Signed in earlier but the server did not answer: stay here and offer a retry instead of showing login.
      setState(() => _offline = true);
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      isLoggedIn ? RoutesName.homeScreen : RoutesName.loginScreen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDE3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.podcasts, // swap for your app logo/asset
                size: 44,
                color: Color(0xFFFF6B4A),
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
            if (_offline) ...[
              const Icon(Icons.cloud_off_outlined, color: Color(0xFFFF6B4A)),
              const SizedBox(height: 8),
              const Text("Can't reach CampusPulse right now.", style: TextStyle(fontSize: 14)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _navigateNext,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ] else
              SizedBox(
                width: 32,
                height: 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: const LinearProgressIndicator(
                    backgroundColor: Color(0xFFDDDDDD),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFFFF6B4A)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
