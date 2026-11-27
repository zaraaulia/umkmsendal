import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/auth_config.dart';
import '../../services/auth_service.dart';
import '../../utils/phone_formatter.dart';
import '../../main.dart';
import '../../screens.dart';

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  bool _isCodeSent = false;
  int _timerSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _timerSeconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _timerSeconds--);
      if (_timerSeconds <= 0) t.cancel();
    });
  }

  Future<bool> _sendOtpCode({bool isResend = false}) async {
    try {
      await AuthService.sendOtp(_phoneController.text, resend: isResend);
    } on AuthException catch (e) {
      if (mounted) toast(context, e.message, secs: 4);
      return false;
    } catch (e) {
      if (mounted) toast(context, 'Gagal mengirim OTP: $e', secs: 4);
      return false;
    }

    if (!mounted) return true;

    setState(() => _isCodeSent = true);
    _startCountdown();

    if (AuthService.autoVerified) {
      authRun(context, () => AuthService.verifyOtp(''));
    } else {
      final formattedPhone = PhoneFormatter.normalizePhone(_phoneController.text);
      toast(context, 'Kode OTP dikirim ke $formattedPhone', secs: 3);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: ink,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          authHeader(
            'Masuk dengan nomor HP',
            'Kami kirim kode OTP 6 digit lewat SMS. Tanpa sandi.',
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nomor HP',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                authField(
                  _phoneController,
                  '0812xxxxxxxx',
                  Icons.phone_android,
                  kb: TextInputType.phone,
                ),
                if (!_isCodeSent) ...[
                  const SizedBox(height: 16),
                  PButton(
                    'Kirim Kode OTP',
                    _sendOtpCode,
                    icon: Icons.sms_outlined,
                  ),
                ],
                if (_isCodeSent) _buildOtpSection(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        const Text(
          'Kode OTP',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
            fontSize: 26,
            letterSpacing: 10,
            fontWeight: FontWeight.w800,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '••••••',
            filled: true,
            fillColor: lav,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        PButton(
          'Verifikasi & Masuk',
              () => authRun(
            context,
                () => AuthService.verifyOtp(_codeController.text),
          ),
          icon: Icons.verified_user,
        ),
        const SizedBox(height: 8),
        Center(
          child: _timerSeconds > 0
              ? Text(
            'Kirim ulang kode dalam ${_timerSeconds}s',
            style: const TextStyle(color: Colors.black54),
          )
              : Bouncy(
            onTap: () => _sendOtpCode(isResend: true),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Kirim ulang kode',
                style: TextStyle(
                  color: pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}