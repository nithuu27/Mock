import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key, this.authService});

  final AuthService? authService;

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  late final AuthService _authService;
  int _selectedIndex = 0;
  bool _splashComplete = false;
  bool _showOnboarding = true;
  AuthSession? _session;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _restoreState();
  }

  Future<void> _restoreState() async {
    final onboardingComplete =
        await _authService.isOnboardingComplete();
    final session = await _authService.restoreSession();
    if (!mounted) return;
    setState(() {
      _showOnboarding = !onboardingComplete;
      _session = session;
    });
  }

  Future<void> _completeOnboarding() async {
    await _authService.completeOnboarding();
    if (!mounted) return;
    setState(() => _showOnboarding = false);
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() {
      _session = null;
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashComplete) {
      return MaterialApp(
        title: 'MealMatrix',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        home: SplashScreen(onComplete: () {
          setState(() => _splashComplete = true);
        }),
      );
    }

    if (_showOnboarding) {
      return MaterialApp(
        title: 'MealMatrix',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        home: OnboardingScreen(
          onComplete: _completeOnboarding,
        ),
      );
    }

    if (_session == null) {
      return MaterialApp(
        title: 'MealMatrix',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _themeMode,
        home: AuthScreen(
          authService: _authService,
          onAuthenticated: (session) {
            setState(() => _session = session);
          },
        ),
      );
    }

    final destinations = <Widget>[
      DashboardScreen(onCalculate: () => setState(() => _selectedIndex = 1)),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    return MaterialApp(
      title: 'MealMatrix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('MealMatrix'),
          actions: [
            Tooltip(
              message: 'Sign out',
              child: IconButton(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
              ),
            ),
          ],
        ),
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
            NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
          ],
        ),
      ),
    );
  }
}
