import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hosil_shared_models/hosil_shared_models.dart';
import 'package:hosil_api_client/hosil_api_client.dart';
import '../tokens/hosil_colors.dart';
import '../tokens/hosil_spacing.dart';
import '../tokens/hosil_typography.dart';
import 'hosil_button.dart';
import 'hosil_card.dart';
import 'hosil_status_pill.dart';

enum _AuthStep {
  phoneInput,
  telegramLinkRequired,
  otpInput,
  authenticated,
}

/// Unified authentication widget supporting Telegram Bot OTP delivery per Milestone 6C.5 and DEC-003.
class HosilAuthSection extends StatefulWidget {
  final HosilApiClient apiClient;
  final VoidCallback? onAuthenticated;
  final VoidCallback? onLoggedOut;
  final String appTitle;

  const HosilAuthSection({
    super.key,
    required this.apiClient,
    this.onAuthenticated,
    this.onLoggedOut,
    this.appTitle = 'Hosil Platformasi',
  });

  @override
  State<HosilAuthSection> createState() => _HosilAuthSectionState();
}

class _HosilAuthSectionState extends State<HosilAuthSection> {
  _AuthStep _step = _AuthStep.phoneInput;
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  TelegramLinkSession? _linkSession;
  OtpChallenge? _challenge;
  UserSession? _session;

  bool _isLoading = false;
  String? _errorMessage;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _checkInitialSession();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _checkInitialSession() async {
    final existingSession = await widget.apiClient.sessionManager?.getSession();
    if (existingSession != null && !existingSession.isExpired) {
      if (mounted) {
        setState(() {
          _session = existingSession;
          _step = _AuthStep.authenticated;
        });
      }
    }
  }

  String _getCanonicalPhone() {
    final digits = _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('998') && digits.length == 12) {
      return '+$digits';
    }
    if (digits.length == 9) {
      return '+998$digits';
    }
    return '+998$digits';
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  Future<void> _handleRequestOtp() async {
    final phone = _getCanonicalPhone();
    if (phone.length != 13) {
      setState(() => _errorMessage = 'Iltimos, toʻliq 9 xonali telefon raqamingizni kiriting');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final challenge = await widget.apiClient.requestOtp(phone);
      if (!mounted) return;
      setState(() {
        _challenge = challenge;
        _step = _AuthStep.otpInput;
        _isLoading = false;
        _errorMessage = null;
      });
      _startCooldown(challenge.resendAfterSeconds);
    } on HosilApiException catch (e) {
      if (!mounted) return;
      if (e.error.code == 'TELEGRAM_LINK_REQUIRED' || e.statusCode == 428) {
        // Phone is not linked -> initiate Telegram linking session
        try {
          final linkSession = await widget.apiClient.createTelegramLinkSession(phone);
          if (!mounted) return;
          setState(() {
            _linkSession = linkSession;
            _step = _AuthStep.telegramLinkRequired;
            _isLoading = false;
            _errorMessage = null;
          });
        } catch (linkError) {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
            _errorMessage = 'Telegram havolasini olishda xatolik yuz berdi: $linkError';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = e.error.message;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Tarmoq xatosi: $e';
      });
    }
  }

  Future<void> _openTelegramDeepLink() async {
    if (_linkSession == null) return;
    final uri = Uri.parse(_linkSession!.deepLink);
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        // Fallback to browser
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Havolani ochib boʻlmadi: ${_linkSession!.deepLink}')),
        );
      }
    }
  }

  Future<void> _handleVerifyOtp() async {
    final code = _otpController.text.trim();
    if (code.length != 6) {
      setState(() => _errorMessage = '6 xonali tasdiqlash kodini toʻliq kiriting');
      return;
    }

    if (_challenge == null) {
      setState(() => _errorMessage = 'OTP soʻrovi topilmadi. Qaytadan kod soʻrang.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final session = await widget.apiClient.verifyOtp(
        challengeId: _challenge!.challengeId,
        otpCode: code,
      );

      if (!mounted) return;
      setState(() {
        _session = session;
        _step = _AuthStep.authenticated;
        _isLoading = false;
        _errorMessage = null;
      });
      _cooldownTimer?.cancel();
      widget.onAuthenticated?.call();
    } on HosilApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.error.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Tasdiqlashda xatolik: $e';
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hisobdan chiqish'),
        content: const Text('Rostdan ham hisobingizdan chiqmoqchimisiz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: HosilColors.redAlert),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Chiqish', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.apiClient.logout();
      if (!mounted) return;
      setState(() {
        _session = null;
        _step = _AuthStep.phoneInput;
        _otpController.clear();
        _errorMessage = null;
      });
      widget.onLoggedOut?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_step) {
      case _AuthStep.authenticated:
        return _buildAuthenticatedCard();
      case _AuthStep.telegramLinkRequired:
        return _buildTelegramLinkRequiredCard();
      case _AuthStep.otpInput:
        return _buildOtpInputCard();
      case _AuthStep.phoneInput:
        return _buildPhoneInputCard();
    }
  }

  Widget _buildPhoneInputCard() {
    return HosilCard(
      border: Border.all(color: HosilColors.slate200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: HosilColors.greenPrimary.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.login, color: HosilColors.greenPrimary, size: 24),
              ),
              const SizedBox(width: HosilSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Kirish yoki Roʻyxatdan oʻtish', style: HosilTypography.titleMedium),
                    Text(
                      '${widget.appTitle} xizmatlaridan foydalanish',
                      style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: HosilSpacing.s16),
          Text(
            'Telefon raqamingiz:',
            style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate700),
          ),
          const SizedBox(height: HosilSpacing.s8),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              prefixText: '+998 ',
              prefixStyle: HosilTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold),
              hintText: '90 123 45 67',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: HosilSpacing.s8),
            Text(
              _errorMessage!,
              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.redAlert),
            ),
          ],
          const SizedBox(height: HosilSpacing.s16),
          SizedBox(
            width: double.infinity,
            child: HosilButton(
              label: 'Tasdiqlash kodini olish',
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _handleRequestOtp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelegramLinkRequiredCard() {
    return HosilCard(
      backgroundColor: const Color(0xFFF0F7FF),
      border: Border.all(color: const Color(0xFFB8D8FA)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFF229ED9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: Colors.white, size: 22),
              ),
              const SizedBox(width: HosilSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Telegram orqali tasdiqlash',
                      style: HosilTypography.titleMedium,
                    ),
                    Text(
                      'Bir martalik bogʻlanish talab etiladi',
                      style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: HosilSpacing.s16),
          Container(
            padding: const EdgeInsets.all(HosilSpacing.s12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD0E4FA)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ushbu raqamga birinchi marta kirilmoqda. Xavfsizlik maqsadida OTP kodi Telegram botimiz orqali yetkaziladi:',
                  style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate700),
                ),
                const SizedBox(height: HosilSpacing.s8),
                Text(
                  '1. Pastdagi tugma orqali Telegram botni oching\n'
                  '2. Botda «📱 Telefon raqamimni yuborish» tugmasini bosing\n'
                  '3. Tasdiqlangach, bu yerga qaytib «Kodni soʻrash»ni bosing',
                  style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
                ),
              ],
            ),
          ),
          const SizedBox(height: HosilSpacing.s16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF229ED9),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.open_in_new, color: Colors.white, size: 20),
            label: const Text(
              '1. Telegram botni ochish',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            onPressed: _openTelegramDeepLink,
          ),
          const SizedBox(height: HosilSpacing.s8),
          SizedBox(
            width: double.infinity,
            child: HosilButton(
              label: '2. Ulandim, tasdiqlash kodini yuboring',
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _handleRequestOtp,
            ),
          ),
          const SizedBox(height: HosilSpacing.s8),
          Center(
            child: TextButton(
              onPressed: () {
                setState(() {
                  _step = _AuthStep.phoneInput;
                  _errorMessage = null;
                });
              },
              child: const Text('Boshqa raqam kiritish'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpInputCard() {
    return HosilCard(
      border: Border.all(color: HosilColors.slate200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Kodni kiritish', style: HosilTypography.titleMedium),
              HosilStatusPill(label: 'OTP Joʻnatildi', syncStatus: SyncStatus.syncing),
            ],
          ),
          const SizedBox(height: HosilSpacing.s8),
          Text(
            '${_getCanonicalPhone()} raqamiga Telegram bot orqali 6 xonali tasdiqlash kodi yuborildi:',
            style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600),
          ),
          const SizedBox(height: HosilSpacing.s16),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            autofocus: true,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: HosilTypography.headlineMedium.copyWith(letterSpacing: 8),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••••',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: HosilSpacing.s8),
            Text(
              _errorMessage!,
              style: HosilTypography.bodyMedium.copyWith(color: HosilColors.redAlert),
            ),
          ],
          const SizedBox(height: HosilSpacing.s16),
          SizedBox(
            width: double.infinity,
            child: HosilButton(
              label: 'Tasdiqlash va Kirish',
              isLoading: _isLoading,
              onPressed: _isLoading ? null : _handleVerifyOtp,
            ),
          ),
          const SizedBox(height: HosilSpacing.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (_cooldownSeconds > 0)
                Text(
                  'Qayta yuborish: ${_cooldownSeconds}s',
                  style: HosilTypography.labelMedium.copyWith(color: HosilColors.slate500),
                )
              else
                TextButton(
                  onPressed: _isLoading ? null : _handleRequestOtp,
                  child: const Text('Kodni qayta soʻrash'),
                ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _step = _AuthStep.phoneInput;
                    _otpController.clear();
                    _errorMessage = null;
                  });
                },
                child: const Text('Raqamni oʻzgartirish'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuthenticatedCard() {
    final session = _session;
    if (session == null) return const SizedBox.shrink();

    return HosilCard(
      backgroundColor: HosilColors.greenPrimary.withAlpha(12),
      border: Border.all(color: HosilColors.greenPrimary.withAlpha(60)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: HosilColors.greenPrimary,
                child: Icon(Icons.check, color: Colors.white, size: 28),
              ),
              const SizedBox(width: HosilSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.phoneNumber,
                      style: HosilTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    const HosilStatusPill(label: 'Faol Hisob (Tizimga kirilgan)', syncStatus: SyncStatus.synced),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: HosilSpacing.s24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Foydalanuvchi ID:', style: HosilTypography.bodyMedium.copyWith(color: HosilColors.slate600)),
              Text(
                session.userId.length > 12 ? '${session.userId.substring(0, 8)}...' : session.userId,
                style: HosilTypography.labelMedium.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
          if (session.roles.isNotEmpty) ...[
            const SizedBox(height: HosilSpacing.s8),
            Wrap(
              spacing: 6,
              children: session.roles.map((r) => Chip(
                label: Text(r, style: const TextStyle(fontSize: 11)),
                padding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              )).toList(),
            ),
          ],
          const SizedBox(height: HosilSpacing.s16),
          SizedBox(
            width: double.infinity,
            child: HosilButton(
              label: 'Hisobdan chiqish (Logout)',
              variant: HosilButtonVariant.outlined,
              onPressed: _handleLogout,
            ),
          ),
        ],
      ),
    );
  }
}
