import 'package:flutter/material.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import 'package:hosil_design_system/hosil_design_system.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';

/// Modal bottom sheet for submitting transaction-verified reviews.
/// Implements double-blind review principles per docs/12_reputation_and_reviews.md.
class OrderReviewSheet extends StatefulWidget {
  final HosilApiClient apiClient;
  final String orderId;
  final String reviewType; // 'BUYER_TO_SELLER', 'SELLER_TO_BUYER', 'LISTING_PRODUCT'
  final String? orderItemId;
  final VoidCallback? onSubmitted;

  const OrderReviewSheet({
    super.key,
    required this.apiClient,
    required this.orderId,
    required this.reviewType,
    this.orderItemId,
    this.onSubmitted,
  });

  static Future<void> show(
    BuildContext context, {
    required HosilApiClient apiClient,
    required String orderId,
    required String reviewType,
    String? orderItemId,
    VoidCallback? onSubmitted,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(HosilSpacing.s16)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: OrderReviewSheet(
          apiClient: apiClient,
          orderId: orderId,
          reviewType: reviewType,
          orderItemId: orderItemId,
          onSubmitted: onSubmitted,
        ),
      ),
    );
  }

  @override
  State<OrderReviewSheet> createState() => _OrderReviewSheetState();
}

class _OrderReviewSheetState extends State<OrderReviewSheet> {
  int _overallRating = 5;
  int _dimScore1 = 5;
  int _dimScore2 = 5;
  int _dimScore3 = 5;
  final TextEditingController _commentaryController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _commentaryController.dispose();
    super.dispose();
  }

  String get _title {
    switch (widget.reviewType) {
      case 'BUYER_TO_SELLER':
        return 'Sotuvchini baholash';
      case 'SELLER_TO_BUYER':
        return 'Xaridorni baholash';
      case 'LISTING_PRODUCT':
        return 'Mahsulot sifatini baholash';
      default:
        return 'Baholash';
    }
  }

  Map<String, int> _buildDimensionScores() {
    if (widget.reviewType == 'BUYER_TO_SELLER') {
      return {
        'accuracy': _dimScore1,
        'communication': _dimScore2,
        'fulfillment': _dimScore3,
      };
    } else if (widget.reviewType == 'SELLER_TO_BUYER') {
      return {
        'communication': _dimScore1,
        'commitment': _dimScore2,
        'timeliness': _dimScore3,
      };
    } else {
      return {
        'quality': _dimScore1,
        'packaging': _dimScore2,
      };
    }
  }

  Future<void> _submitReview() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await widget.apiClient.submitOrderReview(
        widget.orderId,
        reviewType: widget.reviewType,
        orderItemId: widget.orderItemId,
        overallRating: _overallRating,
        dimensionScores: _buildDimensionScores(),
        commentary: _commentaryController.text.trim().isNotEmpty
            ? _commentaryController.text.trim()
            : null,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bahongiz muvaffaqiyatli qabul qilindi!'),
            backgroundColor: HosilColors.greenPrimary,
          ),
        );
        widget.onSubmitted?.call();
      }
    } on HosilApiException catch (e) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.error.message;
      });
    } catch (e) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Kutilmagan xatolik yuz berdi: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(HosilSpacing.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_title, style: HosilTypography.titleLarge),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: HosilSpacing.s8),

          // Double-blind privacy notification banner (§3.2)
          Container(
            padding: const EdgeInsets.all(HosilSpacing.s12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(HosilSpacing.s8),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              children: [
                const Icon(Icons.visibility_off_outlined, color: HosilColors.bluePrimary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Xolislik kafolati: Bahongiz ikkala tomon baho qoldirguncha yoki 14 kun oʻtguncha ikkinchi tomondan berkitiladi.',
                    style: HosilTypography.labelMedium.copyWith(color: const Color(0xFF1E3A8A)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: HosilSpacing.s16),

          // Primary star rating (1 to 5)
          const Text('Umumiy baho', style: HosilTypography.titleMedium),
          const SizedBox(height: HosilSpacing.s8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starIndex = index + 1;
              return IconButton(
                iconSize: 36,
                icon: Icon(
                  starIndex <= _overallRating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
                onPressed: () => setState(() => _overallRating = starIndex),
              );
            }),
          ),
          const SizedBox(height: HosilSpacing.s16),

          // Dimension criteria
          if (widget.reviewType == 'BUYER_TO_SELLER') ...[
            _buildDimensionRow('Tavsifga muvofiqlik', _dimScore1, (v) => setState(() => _dimScore1 = v)),
            _buildDimensionRow('Muloqot va tezkorlik', _dimScore2, (v) => setState(() => _dimScore2 = v)),
            _buildDimensionRow('Yuklash va joʻnatish', _dimScore3, (v) => setState(() => _dimScore3 = v)),
          ] else if (widget.reviewType == 'SELLER_TO_BUYER') ...[
            _buildDimensionRow('Muloqot va hamkorlik', _dimScore1, (v) => setState(() => _dimScore1 = v)),
            _buildDimensionRow('Kafolatlarni bajarish', _dimScore2, (v) => setState(() => _dimScore2 = v)),
            _buildDimensionRow('Toʻlov va qabul qilish', _dimScore3, (v) => setState(() => _dimScore3 = v)),
          ] else ...[
            _buildDimensionRow('Mahsulot sifati', _dimScore1, (v) => setState(() => _dimScore1 = v)),
            _buildDimensionRow('Qadoqlash holati', _dimScore2, (v) => setState(() => _dimScore2 = v)),
          ],

          const SizedBox(height: HosilSpacing.s16),

          // Written commentary (max 1000 chars)
          const Text('Fikr va izoh (ixtiyoriy)', style: HosilTypography.titleMedium),
          const SizedBox(height: HosilSpacing.s8),
          TextField(
            controller: _commentaryController,
            maxLines: 3,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'Bitim haqida xolis fikringizni yozing (telefon raqam va haqoratomuz soʻzlar taqiqlanadi)...',
              border: OutlineInputBorder(),
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: HosilSpacing.s8),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ],

          const SizedBox(height: HosilSpacing.s16),

          // Submit action button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: HosilButton(
              onPressed: _isSubmitting ? null : _submitReview,
              label: _isSubmitting ? 'Yuborilmoqda...' : 'Bahoni topshirish',
              isLoading: _isSubmitting,
            ),
          ),
          const SizedBox(height: HosilSpacing.s12),
        ],
      ),
    );
  }

  Widget _buildDimensionRow(String label, int score, ValueChanged<int> onSelect) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: HosilTypography.bodyMedium),
          Row(
            children: List.generate(5, (i) {
              final star = i + 1;
              return InkWell(
                onTap: () => onSelect(star),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(
                    star <= score ? Icons.star : Icons.star_border,
                    size: 20,
                    color: Colors.amber,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
