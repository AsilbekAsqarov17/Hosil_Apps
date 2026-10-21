import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import '../../../core/app_config.dart';

/// Screen 17 / Screen 1: User Profile, Authentication Gate & Orders History.
/// Follows docs/design/02_hosil_bozor_ui.md (BOZOR-SCR-01 & BOZOR-SCR-11/17)
/// and Milestone 6C.5 / DEC-003.
class BozorProfileScreen extends StatefulWidget {
  final HosilApiClient? apiClient;

  const BozorProfileScreen({super.key, this.apiClient});

  @override
  State<BozorProfileScreen> createState() => _BozorProfileScreenState();
}

class _BozorProfileScreenState extends State<BozorProfileScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final HosilApiClient _apiClient;
  String _selectedLanguage = 'uz';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _apiClient = widget.apiClient ??
        HosilApiClient(
          baseUrl: AppConfig.apiBaseUrl,
          timeout: AppConfig.requestTimeout,
        );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Bozor • BOZOR-SCR-17',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Profil va Buyurtmalar',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(HosilSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Unified Telegram OTP Authentication Section (Milestone 6C.5 / DEC-003)
            HosilAuthSection(
              apiClient: _apiClient,
              appTitle: 'Hosil Bozor',
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Order History Tabs
            const Text('Mening Buyurtmalarim', style: HosilTypography.titleLarge),
            const SizedBox(height: HosilSpacing.s12),
            Container(
              decoration: BoxDecoration(
                color: HosilColors.slate100,
                borderRadius: BorderRadius.circular(HosilSpacing.s8),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(HosilSpacing.s8),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
                  ],
                ),
                labelColor: HosilColors.greenPrimary,
                unselectedLabelColor: HosilColors.slate600,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: const [
                  Tab(text: 'Faol'),
                  Tab(text: 'Tugallangan'),
                  Tab(text: 'Bekor qilingan'),
                ],
              ),
            ),
            const SizedBox(height: HosilSpacing.s16),
            SizedBox(
              height: 260,
              child: TabBarView(
                controller: _tabController,
                children: const [
                  _OrdersPlaceholder(
                    icon: Icons.inventory_2_outlined,
                    title: 'Hozircha faol buyurtmalar yoʻq',
                    description: 'Katalogdan kerakli tovarlarni tanlab, birinchi buyurtmangizni bering.',
                  ),
                  _OrdersPlaceholder(
                    icon: Icons.task_alt,
                    title: 'Tugallangan buyurtmalar yoʻq',
                    description: 'Siz hali barcha bosqichlari yakunlangan buyurtmalarga ega emassiz.',
                  ),
                  _OrdersPlaceholder(
                    icon: Icons.cancel_outlined,
                    title: 'Bekor qilingan buyurtmalar yoʻq',
                    description: 'Bekor qilingan buyurtmalar tarixi bu yerda koʻrinadi.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Settings & Preferences Card
            HosilCard(
              border: Border.all(color: HosilColors.slate200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ilova Sozlamalari', style: HosilTypography.titleMedium),
                  const SizedBox(height: HosilSpacing.s12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ilova tili', style: HosilTypography.bodyMedium),
                      DropdownButton<String>(
                        value: _selectedLanguage,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: 'uz', child: Text('Oʻzbekcha (Lotin)')),
                          DropdownMenuItem(value: 'ru', child: Text('Русский')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedLanguage = val);
                        },
                      ),
                    ],
                  ),
                  const Divider(height: HosilSpacing.s16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Versiya', style: HosilTypography.bodyMedium),
                      Text(
                        'Hosil Bozor v0.1.0-SNAPSHOT (Milestone 6C.5)',
                        style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _OrdersPlaceholder({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: HosilColors.slate400),
          const SizedBox(height: HosilSpacing.s12),
          Text(title, style: HosilTypography.titleMedium),
          const SizedBox(height: HosilSpacing.s4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HosilSpacing.s24),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate500),
            ),
          ),
        ],
      ),
    );
  }
}
