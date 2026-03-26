import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/state/app_state.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/gradient_background.dart';
import '../../../../shared/widgets/gradient_button.dart';
import '../../../../shared/widgets/business_avatar.dart';

class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  bool _isUpdating = false;
  bool _isPhotoLoading = false;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final business = appState.currentBusiness;
    if (business != null) {
      _businessNameController.text = business.name;
      _ownerNameController.text = business.ownerName;
      _phoneController.text = business.phone ?? '';
      _emailController.text = business.email ?? '';
      _addressController.text = business.address ?? '';
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _onUpdateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final business = appState.currentBusiness;
    if (business == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Business profile is not loaded. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    final updated = business.copyWith(
      name: _businessNameController.text.trim(),
      ownerName: _ownerNameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim().toLowerCase(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
    );

    final result = await appState.updateBusinessProfile(updated);

    if (!mounted) {
      return;
    }

    setState(() {
      _isUpdating = false;
    });

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            appState.error ?? 'Unable to update business profile right now.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Business profile updated successfully.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _showPhotoOptions() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusL),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take Photo'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _pickPhoto(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.upload_outlined),
                  title: const Text('Upload from Gallery'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _pickPhoto(ImageSource.gallery);
                  },
                ),
                if (appState.businessProfilePhotoBytes != null)
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: AppColors.error),
                    title: const Text('Remove Photo'),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await appState.removeBusinessProfilePhoto();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile photo removed.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      setState(() {
        _isPhotoLoading = true;
      });

      final file = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 78,
      );

      if (file == null) {
        return;
      }

      final bytes = await file.readAsBytes();
      await appState.saveBusinessProfilePhoto(bytes);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo updated.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to set photo: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPhotoLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final business = appState.currentBusiness;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final containerColor = isDark ? AppColors.darkCardBackground : AppColors.white;
    final titleColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondary;
    final iconColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;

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
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingXL),
                  decoration: BoxDecoration(
                    color: containerColor,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: business == null
                      ? _buildNotLoadedState(context)
                      : Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: Icon(
                                  Icons.arrow_back,
                                  color: iconColor,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const SizedBox(height: AppDimensions.paddingM),
                              Text(
                                'Business Profile',
                                style: TextStyle(
                                  fontSize: AppDimensions.fontXL,
                                  fontWeight: FontWeight.bold,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: AppDimensions.paddingS),
                              Text(
                                'View and update your business details.',
                                style: TextStyle(
                                  fontSize: AppDimensions.fontS,
                                  color: subtitleColor,
                                ),
                              ),
                              const SizedBox(height: AppDimensions.paddingL),
                              Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    BusinessAvatar(
                                      photoBytes: appState.businessProfilePhotoBytes,
                                      fallbackText: appState.ownerInitialsForDisplay,
                                      size: 84,
                                      fontSize: AppDimensions.fontM,
                                      onTap: _showPhotoOptions,
                                    ),
                                    if (_isPhotoLoading)
                                      Container(
                                        width: 84,
                                        height: 84,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.35),
                                          borderRadius: BorderRadius.circular(42),
                                        ),
                                        child: const Center(
                                          child: SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppDimensions.paddingS),
                              Center(
                                child: TextButton.icon(
                                  onPressed: _showPhotoOptions,
                                  icon: const Icon(Icons.camera_alt_outlined),
                                  label: const Text('Camera or Upload'),
                                ),
                              ),
                              const SizedBox(height: AppDimensions.paddingL),
                              CustomTextField(
                                label: 'Business Name',
                                hintText: 'Enter business name',
                                controller: _businessNameController,
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (text.isEmpty) {
                                    return 'Business name is required';
                                  }
                                  if (text.length < 3) {
                                    return 'Business name must be at least 3 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppDimensions.paddingM),
                              CustomTextField(
                                label: 'Owner Name',
                                hintText: 'Enter owner name',
                                controller: _ownerNameController,
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (text.isEmpty) {
                                    return 'Owner name is required';
                                  }
                                  if (text.length < 3) {
                                    return 'Owner name must be at least 3 characters';
                                  }
                                  if (!RegExp(r'^[A-Za-z ]+$').hasMatch(text)) {
                                    return 'Owner name can contain only letters and spaces';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppDimensions.paddingM),
                              CustomTextField(
                                label: 'Phone Number',
                                hintText: 'Enter phone number',
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (text.isEmpty) {
                                    return null;
                                  }
                                  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
                                  if (digits.length < 6 || digits.length > 15) {
                                    return 'Enter a valid phone number';
                                  }
                                  if (text.startsWith('+') && !RegExp(r'^\+[0-9]{6,15}$').hasMatch(text)) {
                                    return 'Use valid international format like +919876543210';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppDimensions.paddingM),
                              CustomTextField(
                                label: 'Email',
                                hintText: 'Enter email',
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (text.isEmpty) {
                                    return null;
                                  }
                                  if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(text)) {
                                    return 'Enter a valid email address';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppDimensions.paddingM),
                              CustomTextField(
                                label: 'Address',
                                hintText: 'Enter business address',
                                controller: _addressController,
                                maxLines: 3,
                                validator: (value) {
                                  final text = value?.trim() ?? '';
                                  if (text.isEmpty) {
                                    return null;
                                  }
                                  if (text.length < 5) {
                                    return 'Address should be at least 5 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppDimensions.paddingXL),
                              GradientButton(
                                text: 'Update Details',
                                onPressed: _onUpdateProfile,
                                isLoading: _isUpdating,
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

  Widget _buildNotLoadedState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: iconColor),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(height: AppDimensions.paddingM),
        Text(
          'Business profile is not available right now.',
          style: TextStyle(
            fontSize: AppDimensions.fontM,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
