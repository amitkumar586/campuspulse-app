import 'package:campus_pulse/configuration/routes/routes.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/backend/cubit/event_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/backend/cubit/resume_filter_cubit.dart';
import 'package:campus_pulse/backend/cubit/student_profile_cubit.dart';
import 'package:campus_pulse/backend/cubit/team_filter_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(create: (_) => EventFilterCubit()),
        BlocProvider(create: (_) => TeamFilterCubit()),
        BlocProvider(create: (_) => ResumeFilterCubit()),
        BlocProvider(create: (_) => StudentProfileCubit()),
      ],
      child: MaterialApp(
        title: 'CampusPulse',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF185FA5),
            surface: const Color(0xFFF5F8FC),
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F8FC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF5F8FC),
            foregroundColor: Color(0xFF172B45),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF185FA5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          useMaterial3: true,
        ),
        initialRoute: RoutesName.splashScreen,
        onGenerateRoute: Routes.generateRoute,
      ),
    );
  }
}
