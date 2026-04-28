import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/app_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildLogo(),
              const SizedBox(height: 40),
              _buildTitle(),
              const SizedBox(height: 32),
              _buildGoogleButton(),
              const SizedBox(height: 16),
              _buildDivider(),
              const SizedBox(height: 16),
              _buildPhoneSection(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)),
              ],
              const Spacer(),
              _buildGuestButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: AppColors.orangeGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text('دـ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: 'Cairo')),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('دليل شبرا', style: AppTextStyles.titleLarge.copyWith(color: AppColors.orange)),
            Text('Shobra Guide', style: AppTextStyles.labelSmall),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.2, end: 0);
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('أهلاً بك!', style: AppTextStyles.displayLarge),
        const SizedBox(height: 8),
        Text(
          'سجل الدخول لاكتشاف أفضل\nالأماكن في شبرا الخيمة',
          style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms, delay: 200.ms);
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _loading ? null : _signInWithGoogle,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: AppColors.card,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.orange)),
            const SizedBox(width: 12),
            Text('الدخول بحساب Google', style: AppTextStyles.buttonText.copyWith(color: AppColors.textPrimary)),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 300.ms);
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('أو', style: AppTextStyles.labelMedium),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }

  Widget _buildPhoneSection() {
    return Column(
      children: [
        if (!_otpSent) ...[
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: AppTextStyles.bodyMedium,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              hintText: '+20 1XX XXX XXXX',
              prefixIcon: Icon(Icons.phone, color: AppColors.orange, size: 20),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _sendOtp,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('إرسال رمز التحقق'),
            ),
          ),
        ] else ...[
          Text('أدخل رمز التحقق المرسل لـ ${_phoneController.text}', style: AppTextStyles.bodySmall),
          const SizedBox(height: 12),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            style: AppTextStyles.titleLarge.copyWith(letterSpacing: 8),
            textAlign: TextAlign.center,
            maxLength: 6,
            decoration: const InputDecoration(counterText: '', hintText: '------'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _verifyOtp,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('تأكيد'),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _otpSent = false),
            child: Text('تغيير رقم الهاتف', style: AppTextStyles.labelMedium.copyWith(color: AppColors.orange)),
          ),
        ],
      ],
    ).animate().fadeIn(duration: 600.ms, delay: 400.ms);
  }

  Widget _buildGuestButton() {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: () => context.go(AppRoutes.home),
        child: Text(
          'تصفح كزائر بدون تسجيل',
          style: AppTextStyles.labelLarge.copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      await ref.read(supabaseDataSourceProvider).signInWithGoogle();
    } catch (e) {
      setState(() => _error = 'فشل الدخول بـ Google: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(supabaseDataSourceProvider).signInWithPhone(phone);
      setState(() => _otpSent = true);
    } catch (e) {
      setState(() => _error = 'فشل إرسال الرمز: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    final token = _otpController.text.trim();
    if (token.length < 6) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(supabaseDataSourceProvider).verifyOtp(_phoneController.text.trim(), token);
      if (mounted) context.go(AppRoutes.home);
    } catch (e) {
      setState(() => _error = 'رمز التحقق غير صحيح');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
