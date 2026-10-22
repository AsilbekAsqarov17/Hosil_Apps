import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'core/app_config.dart';
import 'data/repositories/logistics_repository.dart';
import 'screens/logistika_home_screen.dart';
import 'screens/logistika_shipments_screen.dart';
import 'screens/logistika_tracker_screen.dart';
import 'screens/logistika_leasing_screen.dart';
import 'screens/logistika_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sessionManager = SecureSessionManager();
  final apiClient = HosilApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    timeout: AppConfig.requestTimeout,
    sessionManager: sessionManager,
  );
  await apiClient.restoreSession();

  final repository = HttpLogisticsRepository(apiClient: apiClient);
  runApp(HosilLogistikaApp(
    repository: repository,
    apiClient: apiClient,
  ));
}

class HosilLogistikaApp extends StatelessWidget {
  final LogisticsRepository repository;
  final HosilApiClient? apiClient;

  const HosilLogistikaApp({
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
      home: LogistikaNavigationShell(
        repository: repository,
        apiClient: client,
      ),
    );
  }
}

class LogistikaNavigationShell extends StatefulWidget {
  final LogisticsRepository repository;
  final HosilApiClient apiClient;

  const LogistikaNavigationShell({
    super.key,
    required this.repository,
    required this.apiClient,
  });

  @override
  State<LogistikaNavigationShell> createState() => _LogistikaNavigationShellState();
}

class _LogistikaNavigationShellState extends State<LogistikaNavigationShell> {
  int _currentIndex = 0;

  void _switchToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      LogistikaHomeScreen(
        repository: widget.repository,
        onNavigateToShipments: () => _switchToTab(1),
        onNavigateToTracker: () => _switchToTab(2),
      ),
      LogistikaShipmentsScreen(repository: widget.repository),
      LogistikaTrackerScreen(repository: widget.repository),
      LogistikaLeasingScreen(
        repository: widget.repository,
        apiClient: widget.apiClient,
      ),
      LogistikaProfileScreen(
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
          selectedItemColor: HosilColors.bluePrimary,
          unselectedItemColor: HosilColors.slate500,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Asosiy',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping_outlined),
              activeIcon: Icon(Icons.local_shipping),
              label: 'Yuklar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.alt_route_outlined),
              activeIcon: Icon(Icons.alt_route),
              label: 'Marshrut',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.precision_manufacturing_outlined),
              activeIcon: Icon(Icons.precision_manufacturing),
              label: 'Lizing',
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
