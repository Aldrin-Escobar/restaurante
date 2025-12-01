import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import 'base_bottom_sheet.dart';

/// Bottom Sheet for confirmation dialogs
class ConfirmationBottomSheet extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final String? confirmButtonText;
  final String? cancelButtonText;
  final Color? confirmButtonColor;
  final IconData? icon;

  const ConfirmationBottomSheet({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.onCancel,
    this.confirmButtonText,
    this.cancelButtonText,
    this.confirmButtonColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.35,
      maxChildSize: 0.5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon (optional)
          if (icon != null) ...[
            Icon(
              icon,
              size: 48,
              color: confirmButtonColor ?? AppColors.primary,
            ),
            const SizedBox(height: 16),
          ],

          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Message
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (onCancel != null) {
                      onCancel!();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.divider),
                  ),
                  child: Text(
                    cancelButtonText ?? AppStrings.cancel,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onConfirm();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: confirmButtonColor ?? AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(confirmButtonText ?? AppStrings.confirm),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Helper function to show a confirmation bottom sheet
Future<bool?> showConfirmationBottomSheet({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmButtonText,
  String? cancelButtonText,
  Color? confirmButtonColor,
  IconData? icon,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    initialChildSize: 0.35,
    maxChildSize: 0.5,
    child: ConfirmationBottomSheet(
      title: title,
      message: message,
      onConfirm: () {},
      confirmButtonText: confirmButtonText,
      cancelButtonText: cancelButtonText,
      confirmButtonColor: confirmButtonColor,
      icon: icon,
    ),
  );
}
