import 'package:campus_pulse/configuration/component/main_layout.dart';
import 'package:campus_pulse/views/notifications/notifications_screen.dart';
import 'package:campus_pulse/views/resume/post_generator_screen.dart';
import 'package:campus_pulse/views/certificates/certificates_screen.dart';
import 'package:campus_pulse/views/checkin/scan_screen.dart';
import 'package:campus_pulse/views/skillgap/skill_gap_screen.dart';
import 'package:campus_pulse/views/assistant/assistant_screen.dart';
import 'package:campus_pulse/views/roadmap/roadmap_screen.dart';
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
      case RoutesName.scanScreen:
        return MaterialPageRoute(builder: (context) => ScanScreen(eventId: settings.arguments as int?));

      case RoutesName.certificatesScreen:
        return MaterialPageRoute(builder: (context) => const CertificatesScreen());

      case RoutesName.skillGapScreen:
        return MaterialPageRoute(builder: (context) => const SkillGapScreen());
      case RoutesName.roadmapScreen:
        return MaterialPageRoute(builder: (context) => const RoadmapScreen());
      case RoutesName.assistantScreen:
        return MaterialPageRoute(builder: (context) => const AssistantScreen());
      default:
        return MaterialPageRoute(
          builder: (context) =>
              const Scaffold(body: Center(child: Text('No route generated'))),
        );
    }
  }
}
