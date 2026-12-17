import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/database_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const TaqaFitApp());
}

class TaqaFitApp extends StatefulWidget {
  final DatabaseService? databaseService;

  const TaqaFitApp({super.key, this.databaseService});

  @override
  State<TaqaFitApp> createState() => _TaqaFitAppState();
}

class _TaqaFitAppState extends State<TaqaFitApp> {
  late final AppState _appState;

  @override
  void initState() {
    super.initState();
    _appState = AppState(databaseService: widget.databaseService);
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'طاقة فت - TaqaFit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          if (!_appState.isLoaded) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }
          if (!_appState.onboardingCompleted) {
            return OnboardingScreen(appState: _appState);
          }
          return HomeShell(appState: _appState);
        },
      ),
    );
  }
}
