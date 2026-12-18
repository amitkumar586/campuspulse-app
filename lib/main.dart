import 'package:campus_pulse/configuration/routes/routes.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/backend/cubit/campus_cubits.dart';
import 'package:campus_pulse/backend/cubit/event_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/backend/cubit/resume_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/student_profile_cubit.dart';
import 'package:campus_pulse/backend/cubit/team_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/events_cubit.dart';
import 'package:campus_pulse/configuration/theme/app_theme.dart';
import 'package:campus_pulse/data/network/network_services_api.dart';
import 'package:campus_pulse/data/repository/auth_repository.dart';
import 'package:campus_pulse/data/repository/campus_repository.dart';
import 'package:campus_pulse/data/repository/event_repository.dart';
import 'package:campus_pulse/data/repository/user_repository.dart';
import 'package:campus_pulse/data/service/firebase_service.dart';
import 'package:campus_pulse/data/service/push_handler.dart';
import 'package:campus_pulse/data/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Lets the auth listener navigate (e.g. after a session expires) without a BuildContext.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();
final PushHandler pushHandler = PushHandler(navigatorKey, messengerKey);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.init();
  await setupServiceLocator();
  runApp(const MyApp());
  pushHandler.start();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) {
          final auth = AuthCubit(getIt<AuthRepository>(), getIt<FirebaseService>());
          // The network layer reports a dead session (refresh token rejected).
          getIt<NetworkServicesApi>().onSessionExpired = auth.sessionExpired;
          return auth;
        }),
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(create: (_) => EventFilterCubit()),
        BlocProvider(create: (_) => TeamFilterCubit()),
        BlocProvider(create: (_) => ResumeFilterCubit()),
        BlocProvider(create: (_) => StudentProfileCubit(getIt<UserRepository>())),
        BlocProvider(create: (_) => EventsCubit(getIt<EventRepository>())),
        BlocProvider(create: (_) => NotificationsCubit(getIt<CampusRepository>())),
        BlocProvider(create: (_) => TeamsCubit(getIt<CampusRepository>())),
        BlocProvider(create: (_) => ContentCubit(getIt<CampusRepository>())),
        BlocProvider(create: (_) => GrowthCubit(getIt<CampusRepository>())),
        BlocProvider(create: (_) => CertificatesCubit(getIt<CampusRepository>())),
        BlocProvider(create: (_) => SkillGapCubit(getIt<CampusRepository>())),
        BlocProvider(create: (_) => RoadmapCubit(getIt<CampusRepository>())),
        BlocProvider(create: (_) => ChatCubit(getIt<CampusRepository>())),
      ],
      child: MaterialApp(
        title: 'CampusPulse',
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: messengerKey,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MultiBlocListener(
          listeners: [
            // Signed in (or session restored): load this user's data.
            BlocListener<AuthCubit, AuthState>(
              listenWhen: (previous, current) =>
                  !previous.isAuthenticated && current.isAuthenticated,
              listener: (context, state) {
                context.read<StudentProfileCubit>().setUser(state.user!);
                context.read<EventsCubit>().refreshAll();
                context.read<NotificationsCubit>().load();
                context.read<GrowthCubit>().load();
                context.read<CertificatesCubit>().load();
                context.read<SkillGapCubit>().load();
                pushHandler.flushPending();
              },
            ),
            // Signed out or session expired: drop the data and go to login.
            BlocListener<AuthCubit, AuthState>(
              listenWhen: (previous, current) =>
                  previous.isAuthenticated && !current.isAuthenticated,
              listener: (context, state) {
                context.read<StudentProfileCubit>().clear();
                context.read<EventsCubit>().reset();
                context.read<NotificationsCubit>().clear();
                context.read<TeamsCubit>().clear();
                context.read<ContentCubit>().clear();
                context.read<GrowthCubit>().clear();
                context.read<CertificatesCubit>().clear();
                context.read<SkillGapCubit>().clear();
                context.read<RoadmapCubit>().clear();
                context.read<ChatCubit>().clear();
                context.read<NavigationCubit>().selectTab(0);
                context.read<EventFilterCubit>()
                  ..selectCategory('All')
                  ..search('');
                navigatorKey.currentState?.pushNamedAndRemoveUntil(
                  RoutesName.loginScreen,
                  (route) => false,
                );
              },
            ),
          ],
          child: child ?? const SizedBox.shrink(),
        ),
        theme: AppTheme.light(),
        initialRoute: RoutesName.splashScreen,
        onGenerateRoute: Routes.generateRoute,
      ),
    );
  }
}
