import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/theme_helper.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/utils/page_transitions.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';

class AccountRecoveryScreen extends StatefulWidget {
  const AccountRecoveryScreen({super.key});

  @override
  State<AccountRecoveryScreen> createState() => _AccountRecoveryScreenState();
}

class _AccountRecoveryScreenState extends State<AccountRecoveryScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _phoneFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isEmailLoading = false;
  bool _isPhoneLoading = false;
  bool _otpSent = false;
  int _resendSecondsRemaining = 0;
  bool _hasResentBefore = false;

  Timer? _resendTimer;

  static const List<Map<String, String>> _countryCodes = [
    {'label': 'India (+91)', 'code': '+91'},
    {'label': 'UAE (+971)', 'code': '+971'},
    {'label': 'USA (+1)', 'code': '+1'},
    {'label': 'UK (+44)', 'code': '+44'},
    {'label': 'Nepal (+977)', 'code': '+977'},
    {'label': 'Bangladesh (+880)', 'code': '+880'},
  ];

  String _selectedDialCode = '+91';

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  String _normalizePhone(String rawPhone) {
    final compact = rawPhone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final digitsOnly = compact.replaceAll(RegExp(r'[^0-9+]'), '');

    if (digitsOnly.startsWith('+')) {
      return digitsOnly;
    }

    final localDigits = digitsOnly.replaceAll(RegExp(r'[^0-9]'), '');
    return '$_selectedDialCode$localDigits';
  }

  void _startResendTimer(int seconds) {
    _resendTimer?.cancel();
    setState(() {
      _resendSecondsRemaining = seconds;
    });

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_resendSecondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _resendSecondsRemaining = 0;
        });
        return;
      }

      setState(() {
        _resendSecondsRemaining -= 1;
      });
    });
  }

  Future<void> _sendEmailReset() async {
    if (!_emailFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isEmailLoading = true;
    });

    try {
      await AuthService.resetPassword(_emailController.text.trim());

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset link sent to your Gmail.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isEmailLoading = false;
        });
      }
    }
  }

  Future<void> _sendPhoneOtp({bool isResend = false}) async {
    if (!_phoneFormKey.currentState!.validate()) {
      return;
    }

    if (isResend && _resendSecondsRemaining > 0) {
      return;
    }

    setState(() {
      _isPhoneLoading = true;
    });

    try {
      final phone = _normalizePhone(_phoneController.text.trim());
      await AuthService.sendPhoneOtp(phone);

      if (!mounted) {
        return;
      }

      setState(() {
        _otpSent = true;
        if (isResend) {
          _hasResentBefore = true;
        }
      });

      final resendDuration = _hasResentBefore ? 30 : 60;
      _startResendTimer(resendDuration);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isResend
                ? 'OTP resent successfully.'
                : 'OTP sent to your phone number.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPhoneLoading = false;
        });
      }
    }
  }

  Future<void> _verifyPhoneOtp() async {
    if (!_phoneFormKey.currentState!.validate()) {
      return;
    }

    if (_otpController.text.trim().length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid OTP.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isPhoneLoading = true;
    });

    try {
      final phone = _normalizePhone(_phoneController.text.trim());
      await AuthService.verifyPhoneOtp(phone: phone, otp: _otpController.text.trim());

      if (!mounted) {
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        PageTransitions.scaleUp(const DashboardScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPhoneLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppDimensions.cardMaxWidth),
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingXL),
                  decoration: BoxDecoration(
                    color: ThemeHelper.getCardBackgroundColor(context),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: DefaultTabController(
                    length: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(height: AppDimensions.paddingM),
                        const Text(
                          'Account Recovery',
                          style: TextStyle(
                            fontSize: AppDimensions.fontXL,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.paddingS),
                        const Text(
                          'Choose a recovery method below.',
                          style: TextStyle(
                            fontSize: AppDimensions.fontS,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.paddingL),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                          ),
                          child: const TabBar(
                            dividerColor: Colors.transparent,
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelColor: AppColors.white,
                            unselectedLabelColor: AppColors.textSecondary,
                            indicator: BoxDecoration(
                              color: AppColors.primaryPurple,
                              borderRadius: BorderRadius.all(
                                Radius.circular(AppDimensions.radiusM),
                              ),
                            ),
                            tabs: [
                              Tab(text: 'Gmail Reset'),
                              Tab(text: 'Phone OTP Login'),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppDimensions.paddingL),
                        SizedBox(
                          height: _otpSent ? 400 : 350,
                          child: TabBarView(
                            children: [
                              _buildEmailResetSection(),
                              _buildPhoneOtpSection(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailResetSection() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Forgot Password via Gmail',
            style: TextStyle(
              fontSize: AppDimensions.fontM,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          CustomTextField(
            label: 'Gmail ID',
            hintText: 'Enter your Gmail address',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Gmail is required';
              }

              final email = value.trim();
              if (!email.contains('@') || !email.contains('.')) {
                return 'Enter a valid email address';
              }

              if (!email.toLowerCase().endsWith('@gmail.com')) {
                return 'Please enter a valid Gmail ID';
              }

              return null;
            },
          ),
          const SizedBox(height: AppDimensions.paddingL),
          GradientButton(
            text: 'Send Gmail Reset Link',
            onPressed: _sendEmailReset,
            isLoading: _isEmailLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneOtpSection() {
    return Form(
      key: _phoneFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Use your phone number to receive OTP and login.',
            style: TextStyle(
              fontSize: AppDimensions.fontS,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          DropdownButtonFormField<String>(
            initialValue: _selectedDialCode,
            decoration: const InputDecoration(
              labelText: 'Country Code',
            ),
            items: _countryCodes
                .map(
                  (country) => DropdownMenuItem<String>(
                    value: country['code'],
                    child: Text(country['label']!),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) {
                return;
              }
              setState(() {
                _selectedDialCode = value;
              });
            },
          ),
          const SizedBox(height: AppDimensions.paddingM),
          CustomTextField(
            label: 'Phone Number',
            hintText: 'Enter phone number',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Phone number is required';
              }

              final digitsCount = value.replaceAll(RegExp(r'[^0-9]'), '').length;
              if (digitsCount < 6 || digitsCount > 15) {
                return 'Enter a valid phone number';
              }

              return null;
            },
          ),
          if (_otpSent) ...[
            const SizedBox(height: AppDimensions.paddingM),
            CustomTextField(
              label: 'OTP',
              hintText: 'Enter OTP from SMS',
              controller: _otpController,
              keyboardType: TextInputType.number,
            ),
          ],
          const SizedBox(height: AppDimensions.paddingL),
          if (!_otpSent)
            GradientButton(
              text: 'Send OTP',
              onPressed: _sendPhoneOtp,
              isLoading: _isPhoneLoading,
            )
          else ...[
            GradientButton(
              text: 'Verify OTP & Login',
              onPressed: _verifyPhoneOtp,
              isLoading: _isPhoneLoading,
            ),
            const SizedBox(height: AppDimensions.paddingM),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _resendSecondsRemaining == 0 && !_isPhoneLoading
                    ? () => _sendPhoneOtp(isResend: true)
                    : null,
                child: Text(
                  _resendSecondsRemaining == 0
                      ? 'Resend OTP'
                      : 'Resend OTP in ${_resendSecondsRemaining}s',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
