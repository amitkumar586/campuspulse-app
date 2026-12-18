import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/configuration/component/bottom_navbar.dart';
import 'package:campus_pulse/views/event/event.dart';
import 'package:campus_pulse/views/home/home_screen.dart';
import 'package:campus_pulse/views/profile/profile_screen.dart';
import 'package:campus_pulse/views/resume/resume_screen.dart';
import 'package:campus_pulse/views/teams/teams_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


/// Shell screen: owns the NavController + CustomBottomNavBar and
/// swaps between tab screens with an IndexedStack (so scroll
/// position / state is preserved when switching tabs).
///
/// Point your post-splash / post-login route at MainLayout instead
/// of HomeScreen directly.
class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  static final List<Widget> _pages = [
    const HomeScreen(),
    const EventListScreen(),
    const TeamsScreen(),
    const ResumeScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<NavigationCubit, int>(
      listener: (context, index) {
        if (index == 2) context.read<TeamsCubit>().load(keepEvent: true);
        if (index == 3) context.read<ContentCubit>().load();
        if (index == 4) context.read<GrowthCubit>().load();
        context.read<NotificationsCubit>().refreshUnread();
      },
      child: Scaffold(
      body: BlocBuilder<NavigationCubit, int>(
        builder: (context, index) => IndexedStack(
          index: index,
          children: _pages,
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(),
    ));
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      body: Center(
        child: Text(
          '$title screen coming soon',
          style: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
