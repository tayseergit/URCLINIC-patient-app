
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'core/router/app_router.dart';
import 'core/strings/app_strings.dart';
import 'core/theme/app_theme.dart';

import 'data/repositories/appointment_repository.dart';
import 'data/repositories/clinic_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/profile_repository.dart';

import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';

class UrclinicPatientApp extends StatelessWidget {
  const UrclinicPatientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // API authentication
        RepositoryProvider<TokenStorage>(
          create: (_) => TokenStorage(),
        ),
        RepositoryProvider<ApiClient>(
          create: (context) => ApiClient(
            context.read<TokenStorage>(),
          ),
        ),
        RepositoryProvider<AuthRemoteDataSource>(
          create: (context) => AuthRemoteDataSource(
            context.read<ApiClient>().dio,
          ),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            context.read<AuthRemoteDataSource>(),
            context.read<TokenStorage>(),
          ),
        ),

        // Other repositories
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

      // Arabic is the current default language.
      // English is also supported.
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
