import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/bloc/auth_bloc.dart';
import '../features/splash/bloc/splash_bloc.dart';
import 'router.dart';

class AitmatovApp extends StatelessWidget {
  const AitmatovApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GetIt.I<SplashBloc>()),
        BlocProvider(create: (_) => GetIt.I<AuthBloc>()),
      ],
      child: MaterialApp.router(
        title: 'Aitmatov Digital',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: const [
          Locale('ru', 'RU'),
          Locale('ky', 'KG'),
        ],
      ),
    );
  }
}
