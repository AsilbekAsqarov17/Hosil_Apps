import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'core/app_config.dart';
import 'data/repositories/catalog_repository.dart';
import 'features/catalog/screens/bozor_catalog_screen.dart';
import 'features/catalog/state/catalog_notifier.dart';
import 'features/search/screens/bozor_search_filter_screen.dart';
import 'features/cart/screens/bozor_cart_screen.dart';
import 'features/profile/screens/bozor_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sessionManager = SecureSessionManager();
  final apiClient = HosilApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    timeout: AppConfig.requestTimeout,
    sessionManager: sessionManager,
  );
  await apiClient.restoreSession();

  final catalogRepository = HttpCatalogRepository(apiClient: apiClient);
  final catalogNotifier = CatalogNotifier(repository: catalogRepository);

  runApp(HosilBozorApp(
    apiClient: apiClient,
    catalogRepository: catalogRepository,
    catalogNotifier: catalogNotifier,
  ));
}

class HosilBozorApp extends StatelessWidget {
  final HosilApiClient? apiClient;
  final CatalogRepository catalogRepository;
  final CatalogNotifier catalogNotifier;

  const HosilBozorApp({
    super.key,
    this.apiClient,
    required this.catalogRepository,
    required this.catalogNotifier,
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
      home: BozorNavigationShell(
        apiClient: client,
        catalogRepository: catalogRepository,
        catalogNotifier: catalogNotifier,
      ),
    );
  }
}

class BozorNavigationShell extends StatefulWidget {
  final HosilApiClient apiClient;
  final CatalogRepository catalogRepository;
  final CatalogNotifier catalogNotifier;

  const BozorNavigationShell({
    super.key,
    required this.apiClient,
    required this.catalogRepository,
    required this.catalogNotifier,
  });

  @override
  State<BozorNavigationShell> createState() => _BozorNavigationShellState();
}

class _BozorNavigationShellState extends State<BozorNavigationShell> {
  int _currentIndex = 0;

  void _switchToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      BozorCatalogScreen(
        notifier: widget.catalogNotifier,
        repository: widget.catalogRepository,
      ),
      BozorSearchFilterScreen(
        notifier: widget.catalogNotifier,
        repository: widget.catalogRepository,
        onApply: () => _switchToTab(0),
      ),
      BozorCartScreen(
        apiClient: widget.apiClient,
        onBrowseCatalog: () => _switchToTab(0),
      ),
      BozorProfileScreen(apiClient: widget.apiClient),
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
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Bozor',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined),
              activeIcon: Icon(Icons.search),
              label: 'Qidiruv',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_outlined),
              activeIcon: Icon(Icons.shopping_cart),
              label: 'Savat',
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
