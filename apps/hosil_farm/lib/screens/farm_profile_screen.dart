import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import '../core/app_config.dart';
import '../data/repositories/farm_repository.dart';

/// Screen 17 / Screen 2: Farm Profile, Boundary & Team Management (FARM-SCR-02 & FARM-SCR-17).
/// Supports unified Telegram OTP authentication per Milestone 6C.5 and DEC-003.
class FarmProfileScreen extends StatefulWidget {
  final FarmRepository repository;
  final HosilApiClient? apiClient;

  const FarmProfileScreen({
    super.key,
    required this.repository,
    this.apiClient,
  });

  @override
  State<FarmProfileScreen> createState() => _FarmProfileScreenState();
}

class _FarmProfileScreenState extends State<FarmProfileScreen> {
  late final HosilApiClient _apiClient;
  String _selectedLanguage = 'uz';

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ??
        HosilApiClient(
          baseUrl: AppConfig.apiBaseUrl,
          timeout: AppConfig.requestTimeout,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Farm • FARM-SCR-02',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Fermer Xoʻjaligi Profili',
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
              appTitle: 'Hosil Farm',
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Farm Holding Card
            HosilCard(
              backgroundColor: HosilColors.slate50,
              border: Border.all(color: HosilColors.slate200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: HosilColors.greenPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.agriculture, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: HosilSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Baraka Fermer Xoʻjaligi',
                              style: HosilTypography.titleMedium,
                            ),
                            const SizedBox(height: HosilSpacing.s4),
                            Text(
                              'STIR / INN: 301 458 920 • Faol',
                              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: HosilSpacing.s24),
                  _buildProfileRow('Hudud', 'Toshkent viloyati, Yangiyoʻl tumani'),
                  const SizedBox(height: HosilSpacing.s8),
                  _buildProfileRow('Jami ekin maydoni', '25.5 Gektar'),
                  const SizedBox(height: HosilSpacing.s8),
                  _buildProfileRow('Yuridik maqomi', 'Fermer xoʻjaligi (Yuridik shaxs)'),
                  const SizedBox(height: HosilSpacing.s8),
                  _buildProfileRow('Asosiy yoʻnalish', 'Sabzavotchilik va polizchilik'),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Offline Sync & Local Drift Engine Banner
            Container(
              padding: const EdgeInsets.all(HosilSpacing.s12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(HosilSpacing.s8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.sync_outlined, color: Color(0xFF2563EB), size: 22),
                  const SizedBox(width: HosilSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Oflayn-birinchi arxitektura (docs/07_offline_strategy.md)',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A8A),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: HosilSpacing.s4),
                        Text(
                          'Hosil Farm dalada internet boʻlmagan taqdirda ham toʻliq ishlaydi. Maʼlumotlar lokal xotirada saqlanadi va aloqa paydo boʻlganda server bilan mutaxassis darajasida sinxronlanadi.',
                          style: HosilTypography.bodyMedium.copyWith(
                            color: const Color(0xFF1E40AF),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Farm Brigade & Members Card
            const HosilCard(
              border: Border.fromBorderSide(BorderSide(color: HosilColors.slate200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Fermer Xoʻjaligi Aʼzolari', style: HosilTypography.titleMedium),
                  SizedBox(height: HosilSpacing.s12),
                  _MemberTile(name: 'Alisher Usmonov', role: 'Xoʻjalik rahbari / Ega', badgeColor: HosilColors.greenPrimary),
                  Divider(height: HosilSpacing.s16),
                  _MemberTile(name: 'Bobur Rahimov', role: 'Bosh agronom', badgeColor: HosilColors.bluePrimary),
                  Divider(height: HosilSpacing.s16),
                  _MemberTile(name: 'Jasur Norboyev', role: 'Brigada boshligʻi', badgeColor: HosilColors.slate700),
                ],
              ),
            ),

            const SizedBox(height: HosilSpacing.s24),

            // Settings Card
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
                        'Hosil Farm v0.1.0-SNAPSHOT (Milestone 6C.4)',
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

  Widget _buildProfileRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600)),
        Text(value, style: HosilTypography.titleMedium.copyWith(fontSize: 13)),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  final String name;
  final String role;
  final Color badgeColor;

  const _MemberTile({
    required this.name,
    required this.role,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 16,
              backgroundColor: HosilColors.slate100,
              child: Icon(Icons.person, size: 18, color: HosilColors.slate600),
            ),
            const SizedBox(width: HosilSpacing.s12),
            Text(name, style: HosilTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor.withAlpha(25),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            role,
            style: TextStyle(color: badgeColor, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
