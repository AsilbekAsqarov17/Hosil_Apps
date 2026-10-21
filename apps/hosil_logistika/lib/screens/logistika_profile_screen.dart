import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import '../core/app_config.dart';
import '../data/repositories/logistics_repository.dart';

/// Screen 15: Carrier Profile & Fleet Management (LOG-SCR-15).
/// Supports unified Telegram OTP authentication per Milestone 6C.5 and DEC-003.
class LogistikaProfileScreen extends StatefulWidget {
  final LogisticsRepository repository;
  final HosilApiClient? apiClient;

  const LogistikaProfileScreen({
    super.key,
    required this.repository,
    this.apiClient,
  });

  @override
  State<LogistikaProfileScreen> createState() => _LogistikaProfileScreenState();
}

class _LogistikaProfileScreenState extends State<LogistikaProfileScreen> {
  late final HosilApiClient _apiClient;
  CarrierProfileModel? _profile;
  bool _isLoading = true;
  String _selectedLanguage = 'uz';

  @override
  void initState() {
    super.initState();
    _apiClient = widget.apiClient ??
        HosilApiClient(
          baseUrl: AppConfig.apiBaseUrl,
          timeout: AppConfig.requestTimeout,
        );
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final profile = await widget.repository.getCarrierProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hosil Logistika • LOG-SCR-15',
              style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
            ),
            const Text(
              'Tashuvchi Profili va Avtopark',
              style: HosilTypography.titleLarge,
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const HosilLoadingIndicator(
              message: 'Profil maʼlumotlari yuklanmoqda...',
              color: HosilColors.bluePrimary,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(HosilSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Unified Telegram OTP Authentication Section (Milestone 6C.5 / DEC-003)
                  HosilAuthSection(
                    apiClient: _apiClient,
                    appTitle: 'Hosil Logistika',
                  ),

                  const SizedBox(height: HosilSpacing.s24),

                  // Carrier Profile Card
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
                                color: HosilColors.bluePrimary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.local_shipping, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: HosilSpacing.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _profile?.companyName ?? 'Tashuvchi Kompaniya',
                                    style: HosilTypography.titleMedium,
                                  ),
                                  const SizedBox(height: HosilSpacing.s4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: HosilColors.greenSurface,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          '✓ Tasdiqlangan tashuvchi',
                                          style: TextStyle(
                                            color: HosilColors.greenDark,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: HosilSpacing.s24),
                        _buildInfoRow('Litsenziya raqami', _profile?.licenseNumber ?? 'Nomaʼlum'),
                        const SizedBox(height: HosilSpacing.s8),
                        _buildInfoRow('Tekshiruv holati', 'Rasmiy tekshirilgan va tasdiqlangan'),
                        const SizedBox(height: HosilSpacing.s8),
                        _buildInfoRow('Reputatsiya reytingi', '⭐ 4.9 (42 ta muvaffaqiyatli reys)'),
                      ],
                    ),
                  ),

                  const SizedBox(height: HosilSpacing.s24),

                  // Registered Fleet List
                  const Text('Roʻyxatdan Oʻtgan Avtopark', style: HosilTypography.titleLarge),
                  const SizedBox(height: HosilSpacing.s12),

                  _buildVehicleCard('01 A 777 BB', 'Isuzu NPR 75L', '5.0 tonna • Refrijerator', 'Mavjud'),
                  _buildVehicleCard('01 B 888 CC', 'KamAZ 5490 Neo', '20.0 tonna • Tentli yarimtirkama', 'Reysda'),

                  const SizedBox(height: HosilSpacing.s24),

                  // App Settings Card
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
                              'Hosil Logistika v0.1.0-SNAPSHOT (Milestone 6C.4)',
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600)),
        Text(value, style: HosilTypography.titleMedium.copyWith(fontSize: 12)),
      ],
    );
  }

  Widget _buildVehicleCard(String plate, String model, String specs, String status) {
    return Card(
      margin: const EdgeInsets.only(bottom: HosilSpacing.s12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: HosilColors.blueSurface,
          child: Icon(Icons.directions_bus, color: HosilColors.blueDark),
        ),
        title: Text('$model ($plate)', style: HosilTypography.titleMedium),
        subtitle: Text(specs, style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate600)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: status == 'Mavjud' ? HosilColors.greenSurface : HosilColors.amberSurface,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: status == 'Mavjud' ? HosilColors.greenDark : HosilColors.amberDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
