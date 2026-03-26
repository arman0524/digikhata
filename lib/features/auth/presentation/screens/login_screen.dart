import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/theme_helper.dart';
import '../../../../core/utils/page_transitions.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import 'account_recovery_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _phoneFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _phoneOtpController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isEmailLoading = false;
  bool _isPhoneLoading = false;
  bool _phoneOtpSent = false;
  String? _errorMessage;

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
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _phoneOtpController.dispose();
    super.dispose();
  }

  String _normalizePhone(String rawPhone) {
    final compact = rawPhone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (compact.startsWith('+')) {
      return compact;
    }

    final digitsOnly = compact.replaceAll(RegExp(r'[^0-9]'), '');
    return '$_selectedDialCode$digitsOnly';
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleRememberMe(bool? value) {
    setState(() {
      _rememberMe = value ?? false;
    });
  }

  void _onLogin() async {
    if (_emailFormKey.currentState!.validate()) {
      setState(() {
        _isEmailLoading = true;
        _errorMessage = null;
      });

      try {
        await AuthService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        if (mounted) {
          // Navigate to dashboard with smooth transition
          Navigator.pushAndRemoveUntil(
            context,
            PageTransitions.scaleUp(const DashboardScreen()),
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _errorMessage = e.toString().replaceAll('Exception: ', '');
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_errorMessage ?? 'Login failed'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isEmailLoading = false;
          });
        }
      }
    }
  }

  Future<void> _onSendPhoneOtp() async {
    if (!_phoneFormKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isPhoneLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthService.sendPhoneOtp(_normalizePhone(_phoneController.text.trim()));

      if (!mounted) {
        return;
      }

      setState(() {
        _phoneOtpSent = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP sent to your phone number.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage ?? 'Failed to send OTP'),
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

  Future<void> _onLoginWithPhoneOtp() async {
    if (!_phoneFormKey.currentState!.validate()) {
      return;
    }

    final otp = _phoneOtpController.text.trim();
    if (otp.length < 4) {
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
      _errorMessage = null;
    });

    try {
      await AuthService.verifyPhoneOtp(
        phone: _normalizePhone(_phoneController.text.trim()),
        otp: otp,
      );

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          PageTransitions.scaleUp(const DashboardScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage ?? 'Phone login failed'),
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

  void _onForgotPassword() {
    Navigator.push(
      context,
      PageTransitions.slideFromRight(const AccountRecoveryScreen()),
    );
  }

  void _onRegisterTap() {
    Navigator.push(
      context,
      PageTransitions.slideFromRight(const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.cardMaxWidth,
                ),
                child: _buildLoginCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginCard() {
    return Container(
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
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLogo(),
            const SizedBox(height: AppDimensions.paddingL),
            _buildHeader(),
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
                  Tab(text: 'Gmail Login'),
                  Tab(text: 'Phone OTP'),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingL),
            SizedBox(
              height: 360,
              child: TabBarView(
                children: [
                  _buildEmailLoginTab(),
                  _buildPhoneLoginTab(),
                ],
              ),
            ),
            _buildRegisterLink(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailLoginTab() {
    return Form(
      key: _emailFormKey,
      child: Column(
        children: [
          _buildFormFields(),
          const SizedBox(height: AppDimensions.paddingM),
          _buildRememberForgotRow(),
          const SizedBox(height: AppDimensions.paddingL),
          GradientButton(
            text: AppStrings.login,
            onPressed: _onLogin,
            isLoading: _isEmailLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneLoginTab() {
    return Form(
      key: _phoneFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedDialCode,
            decoration: const InputDecoration(labelText: 'Country Code'),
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
            label: AppStrings.phoneNumber,
            hintText: AppStrings.enterPhoneNumber,
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppStrings.fieldRequired;
              }

              final digitsCount = value.replaceAll(RegExp(r'[^0-9]'), '').length;
              if (digitsCount < 6 || digitsCount > 15) {
                return AppStrings.invalidPhone;
              }
              return null;
            },
          ),
          if (_phoneOtpSent) ...[
            const SizedBox(height: AppDimensions.paddingM),
            CustomTextField(
              label: 'OTP',
              hintText: 'Enter OTP from SMS',
              controller: _phoneOtpController,
              keyboardType: TextInputType.number,
            ),
          ],
          const SizedBox(height: AppDimensions.paddingL),
          if (!_phoneOtpSent)
            GradientButton(
              text: 'Send OTP',
              onPressed: _onSendPhoneOtp,
              isLoading: _isPhoneLoading,
            )
          else ...[
            GradientButton(
              text: 'Login with OTP',
              onPressed: _onLoginWithPhoneOtp,
              isLoading: _isPhoneLoading,
            ),
            const SizedBox(height: AppDimensions.paddingS),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _isPhoneLoading ? null : _onSendPhoneOtp,
                child: const Text('Resend OTP'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.borderLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/logo.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.phone_android,
            color: AppColors.primaryPurple,
            size: 32,
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const Text(
          AppStrings.appName,
          style: TextStyle(
            fontSize: AppDimensions.fontXXL,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        const Text(
          AppStrings.appTagline,
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        CustomTextField(
          label: 'Email',
          hintText: 'Enter your email',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.fieldRequired;
            }
            if (!value.contains('@') || !value.contains('.')) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: AppDimensions.paddingM),
        CustomTextField(
          label: AppStrings.password,
          hintText: AppStrings.enterPassword,
          controller: _passwordController,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: AppColors.textHint,
              size: 20,
            ),
            onPressed: _togglePasswordVisibility,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.fieldRequired;
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildRememberForgotRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _rememberMe,
                onChanged: _toggleRememberMe,
                activeColor: AppColors.primaryPurple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                side: const BorderSide(
                  color: AppColors.borderLight,
                  width: 1.5,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.paddingS),
            const Text(
              AppStrings.rememberMe,
              style: TextStyle(
                fontSize: AppDimensions.fontS,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: _onForgotPassword,
          child: const Text(
            AppStrings.forgotPassword,
            style: TextStyle(
              fontSize: AppDimensions.fontS,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPurple,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          AppStrings.dontHaveAccount,
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            color: AppColors.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: _onRegisterTap,
          child: const Text(
            AppStrings.registerNow,
            style: TextStyle(
              fontSize: AppDimensions.fontS,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryPurple,
            ),
          ),
        ),
      ],
    );
  }
}
