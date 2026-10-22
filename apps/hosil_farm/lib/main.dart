import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'core/app_config.dart';
import 'data/repositories/farm_repository.dart';
import 'screens/farm_dashboard_screen.dart';
import 'screens/farm_fields_screen.dart';
import 'screens/farm_crops_screen.dart';
import 'screens/farm_activities_screen.dart';
import 'screens/farm_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sessionManager = SecureSessionManager();
  final apiClient = HosilApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    timeout: AppConfig.requestTimeout,
    sessionManager: sessionManager,
  );
  await apiClient.restoreSession();

  final repository = InMemoryFarmRepository();
  runApp(HosilFarmApp(
    repository: repository,
    apiClient: apiClient,
  ));
}

class HosilFarmApp extends StatelessWidget {
  final FarmRepository repository;
  final HosilApiClient? apiClient;

  const HosilFarmApp({
    super.key,
    required this.repository,
    this.apiClient,
  });

  @override
  Widget build(BuildContext context) {
    final client = apiClient ??
        HosilApiClient(
          baseUrl: AppConfig.apiBaseUrl,
          timeout: AppConfig.requestTimeout,
        );

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: HosilTheme.lightTheme,
      home: FarmNavigationShell(
        repository: repository,
        apiClient: client,
      ),
    );
  }
}

class FarmNavigationShell extends StatefulWidget {
  final FarmRepository repository;
  final HosilApiClient apiClient;

  const FarmNavigationShell({
    super.key,
    required this.repository,
    required this.apiClient,
  });

  @override
  State<FarmNavigationShell> createState() => _FarmNavigationShellState();
}

class _FarmNavigationShellState extends State<FarmNavigationShell> {
  int _currentIndex = 0;

  void _switchToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      FarmDashboardScreen(
        repository: widget.repository,
        apiClient: widget.apiClient,
        onNavigateToFields: () => _switchToTab(1),
        onNavigateToCrops: () => _switchToTab(2),
        onNavigateToActivities: () => _switchToTab(3),
      ),
      FarmFieldsScreen(repository: widget.repository),
      FarmCropsScreen(repository: widget.repository),
      FarmActivitiesScreen(repository: widget.repository),
      FarmProfileScreen(
        repository: widget.repository,
        apiClient: widget.apiClient,
      ),
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _switchToTab,
          selectedItemColor: HosilColors.greenPrimary,
          unselectedItemColor: HosilColors.slate500,
          type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Boshqaruv',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Dalalar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.eco_outlined),
            activeIcon: Icon(Icons.eco),
            label: 'Ekinlar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note_outlined),
            activeIcon: Icon(Icons.event_note),
            label: 'Faoliyat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    ),
  );
}
}
