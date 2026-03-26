import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class BusinessAvatar extends StatelessWidget {
  final Uint8List? photoBytes;
  final String fallbackText;
  final VoidCallback? onTap;
  final double size;
  final double fontSize;

  const BusinessAvatar({
    super.key,
    required this.photoBytes,
    required this.fallbackText,
    this.onTap,
    this.size = 36,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final radius = size / 2;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primaryPurple,
          borderRadius: BorderRadius.circular(radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: photoBytes != null
            ? Image.memory(
                photoBytes!,
                fit: BoxFit.cover,
              )
            : Center(
                child: Text(
                  fallbackText,
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: fontSize,
                  ),
                ),
              ),
      ),
    );
  }
}
