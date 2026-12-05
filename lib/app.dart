import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/repositories/appointment_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/clinic_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/profile_repository.dart';

import 'core/router/app_router.dart';
import 'core/strings/app_strings.dart';
import 'core/theme/app_theme.dart';

class UrclinicPatientApp extends StatelessWidget {
  const UrclinicPatientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => MockAuthRepository()),
        RepositoryProvider<ClinicRepository>(
          create: (_) => MockClinicRepository(),
        ),
        RepositoryProvider<AppointmentRepository>(
          create: (_) => MockAppointmentRepository(),
        ),
        RepositoryProvider<NotificationRepository>(
          create: (_) => MockNotificationRepository(),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (_) => MockProfileRepository(),
        ),
      ],
      child: _app(),
    );
  }

  Widget _app() {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
      // Arabic only for now (RTL). English comes later.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
