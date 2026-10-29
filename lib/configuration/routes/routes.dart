import 'package:campus_pulse/configuration/component/main_layout.dart';
import 'package:campus_pulse/views/notifications/notifications_screen.dart';
import 'package:campus_pulse/views/resume/post_generator_screen.dart';
import 'package:flutter/material.dart';
import '../../views/view.dart';
import 'routes_name.dart';

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutesName.splashScreen:
        return MaterialPageRoute(builder: (context) => const SplashScreen());

      case RoutesName.loginScreen:
        return MaterialPageRoute(builder: (context) => const LoginScreen());

      case RoutesName.homeScreen:
        // MainLayout hosts the CustomBottomNavBar + tab screens
        // (HomeScreen is just the first tab now, not a standalone route).
        return MaterialPageRoute(builder: (context) => const MainLayout());

      case RoutesName.notificationsScreen:
        return MaterialPageRoute(builder: (context) => const NotificationsScreen());

      case RoutesName.postGeneratorScreen:
        return MaterialPageRoute(builder: (context) => const PostGeneratorScreen());
      default:
        return MaterialPageRoute(
          builder: (context) =>
              const Scaffold(body: Center(child: Text('No route generated'))),
        );
    }
  }
}
