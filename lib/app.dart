import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'features/alkhair/presentation/cubit/alkhair_cubit.dart';
import 'features/alkhair/presentation/screens/create_request_screen.dart';
import 'features/splash/presentation/splash_screen.dart';

class FeekAlkhairApp extends StatelessWidget {
  const FeekAlkhairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlkhairCubit, AlkhairState>(
      buildWhen: (previous, current) => previous.largeText != current.largeText,
      builder: (context, state) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'فيك الخير',
          theme: AppTheme.light,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(state.largeText ? 1.15 : 1.0),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          routes: {
            '/create-request': (_) => const CreateRequestScreen(),
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}
