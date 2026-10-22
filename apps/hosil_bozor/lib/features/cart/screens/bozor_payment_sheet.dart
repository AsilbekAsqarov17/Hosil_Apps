import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Modal bottom sheet for marketplace order payment lifecycle (PAY-001, PAY-002, PAY-004).
class BozorPaymentSheet extends StatefulWidget {
  final HosilApiClient apiClient;
  final String orderId;
  final String orderNumber;
  final double totalAmount;
  final String currency;
  final VoidCallback? onPaymentSuccess;

  const BozorPaymentSheet({
    super.key,
    required this.apiClient,
    required this.orderId,
    required this.orderNumber,
    required this.totalAmount,
    this.currency = 'UZS',
    this.onPaymentSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required HosilApiClient apiClient,
    required String orderId,
    required String orderNumber,
    required double totalAmount,
    String currency = 'UZS',
    VoidCallback? onPaymentSuccess,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BozorPaymentSheet(
        apiClient: apiClient,
        orderId: orderId,
        orderNumber: orderNumber,
        totalAmount: totalAmount,
        currency: currency,
        onPaymentSuccess: onPaymentSuccess,
      ),
    );
  }

  @override
  State<BozorPaymentSheet> createState() => _BozorPaymentSheetState();
}

class _BozorPaymentSheetState extends State<BozorPaymentSheet> {
  String _selectedProvider = 'MOCK_SANDBOX';
  bool _isLoading = false;
  PaymentModel? _currentPayment;
  String? _errorMessage;

  String _formatAmount(double amount) {
    final parts = amount.toStringAsFixed(0).split('');
    final buffer = StringBuffer();
    for (int i = 0; i < parts.length; i++) {
      if (i > 0 && (parts.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(parts[i]);
    }
    return '${buffer.toString()} ${widget.currency}';
  }

  Future<void> _handleInitiatePayment() async {
    if (_isLoading) return; // Prevent duplicate taps

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final payment = await widget.apiClient.initiatePayment(
        orderId: widget.orderId,
        providerName: _selectedProvider,
        idempotencyKey: 'pay-${widget.orderId}-${DateTime.now().millisecondsSinceEpoch}',
      );

      setState(() {
        _currentPayment = payment;
        _isLoading = false;
      });
    } on HosilApiException catch (e) {
      setState(() {
        _errorMessage = e.error.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Toʻlovni boshlashda kutilmagan xatolik: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSimulateCapture({bool success = true}) async {
    if (_isLoading || _currentPayment == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.apiClient.simulateSandboxCapture(
        paymentId: _currentPayment!.id,
        success: success,
        failureReason: success ? null : 'Mablagʻ yetarli emas yoki karta muddati tugagan',
      );

      if (result.success) {
        final updatedPayment = await widget.apiClient.getPayment(_currentPayment!.id);
        setState(() {
          _currentPayment = updatedPayment;
          _isLoading = false;
        });
        widget.onPaymentSuccess?.call();
      } else {
        final updatedPayment = await widget.apiClient.getPayment(_currentPayment!.id);
        setState(() {
          _currentPayment = updatedPayment;
          _errorMessage = result.message;
          _isLoading = false;
        });
      }
    } on HosilApiException catch (e) {
      setState(() {
        _errorMessage = e.error.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Toʻlovni yakunlashda xatolik yuz berdi: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: HosilSpacing.s16,
        right: HosilSpacing.s16,
        top: HosilSpacing.s24,
        bottom: MediaQuery.of(context).viewInsets.bottom + HosilSpacing.s24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Buyurtma toʻlovi',
                style: HosilTypography.titleLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: HosilSpacing.s8),

          // Order Reference & Amount Card
          Container(
            padding: const EdgeInsets.all(HosilSpacing.s16),
            decoration: BoxDecoration(
              color: HosilColors.slate50,
              borderRadius: BorderRadius.circular(HosilSpacing.s12),
              border: Border.all(color: HosilColors.slate200),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Buyurtma raqami:', style: HosilTypography.bodyMedium),
                    Text(widget.orderNumber, style: HosilTypography.titleMedium),
                  ],
                ),
                const SizedBox(height: HosilSpacing.s8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Toʻlov miqdori:', style: HosilTypography.bodyMedium),
                    Text(
                      _formatAmount(widget.totalAmount),
                      style: HosilTypography.titleLarge.copyWith(
                        color: HosilColors.greenPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: HosilSpacing.s16),

          // Error Message Display
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(HosilSpacing.s12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(HosilSpacing.s8),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 20),
                  const SizedBox(width: HosilSpacing.s8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: HosilTypography.labelMedium.copyWith(color: const Color(0xFFB91C1C)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HosilSpacing.s16),
          ],

          // Active Payment Lifecycle State
          if (_currentPayment != null) ...[
            _buildPaymentStateView(),
          ] else ...[
            _buildProviderSelectionView(),
          ],
        ],
      ),
    );
  }

  Widget _buildProviderSelectionView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Toʻlov usulini tanlang',
          style: HosilTypography.titleMedium,
        ),
        const SizedBox(height: HosilSpacing.s12),

        _buildProviderRadio(
          title: 'Hosil Sinov Toʻlovi (Mock Sandbox)',
          subtitle: 'Xavfsiz sinov rejimi — test uchun bir zumda toʻlov',
          value: 'MOCK_SANDBOX',
          icon: Icons.science_outlined,
        ),
        const SizedBox(height: HosilSpacing.s8),

        _buildProviderRadio(
          title: 'Payme',
          subtitle: 'Payme Business orqali xavfsiz toʻlov',
          value: 'PAYME',
          icon: Icons.payment,
        ),
        const SizedBox(height: HosilSpacing.s8),

        _buildProviderRadio(
          title: 'Click',
          subtitle: 'Click Merchant orqali toʻlov',
          value: 'CLICK',
          icon: Icons.credit_card,
        ),
        const SizedBox(height: HosilSpacing.s24),

        ElevatedButton(
          onPressed: _isLoading ? null : _handleInitiatePayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: HosilColors.greenPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HosilSpacing.s12)),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text(
                  'Toʻlovni boshlash',
                  style: HosilTypography.titleMedium,
                ),
        ),
      ],
    );
  }

  Widget _buildProviderRadio({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
  }) {
    final isSelected = _selectedProvider == value;
    return InkWell(
      onTap: _isLoading ? null : () => setState(() => _selectedProvider = value),
      borderRadius: BorderRadius.circular(HosilSpacing.s12),
      child: Container(
        padding: const EdgeInsets.all(HosilSpacing.s12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(HosilSpacing.s12),
          border: Border.all(
            color: isSelected ? HosilColors.greenPrimary : HosilColors.slate200,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? const Color(0xFFF0FDF4) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? HosilColors.greenPrimary : HosilColors.slate500),
            const SizedBox(width: HosilSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: HosilTypography.titleMedium),
                  Text(subtitle, style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500)),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: _selectedProvider,
              activeColor: HosilColors.greenPrimary,
              onChanged: _isLoading ? null : (v) => setState(() => _selectedProvider = v!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStateView() {
    final payment = _currentPayment!;

    Color badgeBg;
    Color badgeText;
    IconData statusIcon;

    if (payment.isSuccessful) {
      badgeBg = const Color(0xFFDCFCE7);
      badgeText = const Color(0xFF15803D);
      statusIcon = Icons.check_circle;
    } else if (payment.isFailed) {
      badgeBg = const Color(0xFFFEE2E2);
      badgeText = const Color(0xFFB91C1C);
      statusIcon = Icons.cancel;
    } else {
      badgeBg = const Color(0xFFFEF3C7);
      badgeText = const Color(0xFFB45309);
      statusIcon = Icons.hourglass_top;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(HosilSpacing.s16),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(HosilSpacing.s12),
          ),
          child: Row(
            children: [
              Icon(statusIcon, color: badgeText, size: 28),
              const SizedBox(width: HosilSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.status.localizedUz,
                      style: HosilTypography.titleMedium.copyWith(color: badgeText, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Ref: ${payment.paymentIntentReference}',
                      style: HosilTypography.labelMedium.copyWith(color: badgeText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HosilSpacing.s16),

        if (payment.isSuccessful) ...[
          const Text(
            'Toʻlov server tomonidan tasdiqlandi. Buyurtmangiz qayta ishlashga qabul qilindi.',
            style: HosilTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: HosilSpacing.s24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: HosilColors.greenPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s16),
            ),
            child: const Text('Tushunarli, yopish'),
          ),
        ] else if (payment.isPending && payment.providerName == 'MOCK_SANDBOX') ...[
          const Text(
            'Sandbox sinov toʻlovi faol. Sinovni yakunlash uchun quyidagi tugmalardan birini tanlang:',
            style: HosilTypography.labelMedium,
          ),
          const SizedBox(height: HosilSpacing.s16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () => _handleSimulateCapture(success: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HosilColors.greenPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s12),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Toʻlovni tasdiqlash'),
                ),
              ),
              const SizedBox(width: HosilSpacing.s12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () => _handleSimulateCapture(success: false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFDC2626)),
                    padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s12),
                  ),
                  child: const Text('Rad etishni sinash'),
                ),
              ),
            ],
          ),
        ] else if (payment.isFailed) ...[
          ElevatedButton(
            onPressed: _isLoading ? null : _handleInitiatePayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: HosilColors.greenPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: HosilSpacing.s16),
            ),
            child: const Text('Qaytadan toʻlash'),
          ),
        ],
      ],
    );
  }
}
