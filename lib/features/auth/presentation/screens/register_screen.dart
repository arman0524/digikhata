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
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _phoneOtpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _isSendingPhoneOtp = false;
  bool _isVerifyingPhoneOtp = false;
  bool _phoneOtpSent = false;
  bool _phoneVerified = false;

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
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _phoneOtpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _obscureConfirmPassword = !_obscureConfirmPassword;
    });
  }

  void _onCreateAccount() async {
    if (_formKey.currentState!.validate()) {
      if (!_phoneVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please verify your phone number with OTP first.'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        await AuthService.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          businessName: _businessNameController.text.trim(),
          ownerName: _ownerNameController.text.trim(),
          phone: _normalizePhone(_phoneController.text.trim()),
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _sendPhoneOtpForRegistration() async {
    final phone = _phoneController.text.trim();
    final digitsCount = phone.replaceAll(RegExp(r'[^0-9]'), '').length;
    if (digitsCount < 6 || digitsCount > 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid phone number to send OTP.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSendingPhoneOtp = true;
    });

    try {
      await AuthService.sendPhoneOtp(_normalizePhone(phone));
      if (!mounted) {
        return;
      }

      setState(() {
        _phoneOtpSent = true;
        _phoneVerified = false;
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingPhoneOtp = false;
        });
      }
    }
  }

  Future<void> _verifyPhoneOtpForRegistration() async {
    final otp = _phoneOtpController.text.trim();
    if (otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid OTP.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isVerifyingPhoneOtp = true;
    });

    try {
      await AuthService.verifyPhoneOtp(
        phone: _normalizePhone(_phoneController.text.trim()),
        otp: otp,
      );
      await AuthService.signOut();

      if (!mounted) {
        return;
      }

      setState(() {
        _phoneVerified = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phone number verified successfully.'),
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
          _isVerifyingPhoneOtp = false;
        });
      }
    }
  }

  void _onLoginTap() {
    Navigator.pushReplacement(
      context,
      PageTransitions.slideFromRight(const LoginScreen()),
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
                child: _buildRegistrationCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegistrationCard() {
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
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLogo(),
            const SizedBox(height: AppDimensions.paddingL),
            _buildHeader(),
            const SizedBox(height: AppDimensions.paddingXL),
            _buildFormFields(),
            const SizedBox(height: AppDimensions.paddingXL),
            GradientButton(
              text: AppStrings.createAccountButton,
              onPressed: _onCreateAccount,
              isLoading: _isLoading,
            ),
            const SizedBox(height: AppDimensions.paddingL),
            _buildLoginLink(),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: ThemeHelper.getCardBackgroundColor(context),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: ThemeHelper.getBorderColor(context)),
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
          AppStrings.createAccount,
          style: TextStyle(
            fontSize: AppDimensions.fontXXL,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        const Text(
          AppStrings.registerSubtitle,
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        CustomTextField(
          label: AppStrings.businessName,
          hintText: AppStrings.enterBusinessName,
          controller: _businessNameController,
          keyboardType: TextInputType.text,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.fieldRequired;
            }
            return null;
          },
        ),
        const SizedBox(height: AppDimensions.paddingM),
        CustomTextField(
          label: AppStrings.ownerName,
          hintText: AppStrings.enterYourName,
          controller: _ownerNameController,
          keyboardType: TextInputType.name,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.fieldRequired;
            }
            return null;
          },
        ),
        const SizedBox(height: AppDimensions.paddingM),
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
              _phoneVerified = false;
            });
          },
        ),
        const SizedBox(height: AppDimensions.paddingM),
        CustomTextField(
          label: AppStrings.phoneNumber,
          hintText: AppStrings.enterPhoneNumber,
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          onChanged: (_) {
            if (_phoneVerified) {
              setState(() {
                _phoneVerified = false;
              });
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.fieldRequired;
            }
            final digitsCount = value.replaceAll(RegExp(r'[^0-9]'), '').length;
            if (digitsCount < 6 || digitsCount > 15) {
              return AppStrings.invalidPhone;
            }
            return null;
          },
        ),
        const SizedBox(height: AppDimensions.paddingS),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isSendingPhoneOtp
                    ? null
                    : _sendPhoneOtpForRegistration,
                child: Text(_phoneOtpSent ? 'Resend OTP' : 'Send OTP'),
              ),
            ),
            if (_phoneVerified) ...[
              const SizedBox(width: AppDimensions.paddingM),
              const Icon(Icons.verified, color: AppColors.success, size: 20),
              const SizedBox(width: AppDimensions.paddingS),
              const Text(
                'Verified',
                style: TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        if (_phoneOtpSent && !_phoneVerified) ...[
          const SizedBox(height: AppDimensions.paddingM),
          CustomTextField(
            label: 'Phone OTP',
            hintText: 'Enter OTP',
            controller: _phoneOtpController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppDimensions.paddingS),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _isVerifyingPhoneOtp
                  ? null
                  : _verifyPhoneOtpForRegistration,
              child: Text(
                _isVerifyingPhoneOtp ? 'Verifying...' : 'Verify OTP',
              ),
            ),
          ),
        ],
        const SizedBox(height: AppDimensions.paddingM),
        CustomTextField(
          label: 'Email',
          hintText: 'Enter your email',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.fieldRequired;
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return AppStrings.invalidEmail;
            }
            return null;
          },
        ),
        const SizedBox(height: AppDimensions.paddingM),
        CustomTextField(
          label: AppStrings.password,
          hintText: AppStrings.createPassword,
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
            if (value.length < 6) {
              return AppStrings.passwordTooShort;
            }
            return null;
          },
        ),
        const SizedBox(height: AppDimensions.paddingM),
        CustomTextField(
          label: AppStrings.confirmPassword,
          hintText: AppStrings.confirmYourPassword,
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
              color: AppColors.textHint,
              size: 20,
            ),
            onPressed: _toggleConfirmPasswordVisibility,
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppStrings.fieldRequired;
            }
            if (value != _passwordController.text) {
              return AppStrings.passwordsDoNotMatch;
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          AppStrings.alreadyHaveAccount,
          style: TextStyle(
            fontSize: AppDimensions.fontS,
            color: AppColors.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: _onLoginTap,
          child: const Text(
            AppStrings.loginHere,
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
