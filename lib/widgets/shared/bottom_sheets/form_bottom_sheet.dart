import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import 'base_bottom_sheet.dart';

/// Bottom Sheet for forms with title and action buttons
class FormBottomSheet extends StatelessWidget {
  final String title;
  final Widget form;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;
  final String? saveButtonText;
  final String? cancelButtonText;
  final bool isLoading;

  const FormBottomSheet({
    super.key,
    required this.title,
    required this.form,
    this.onSave,
    this.onCancel,
    this.saveButtonText,
    this.cancelButtonText,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return BaseBottomSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          // Form content
          Expanded(child: SingleChildScrollView(child: form)),

          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          if (onCancel != null) {
                            onCancel!();
                          } else {
                            Navigator.pop(context);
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
                  onPressed: isLoading ? null : onSave,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(saveButtonText ?? AppStrings.save),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Helper function to show a form bottom sheet
Future<T?> showFormBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget form,
  VoidCallback? onSave,
  VoidCallback? onCancel,
  String? saveButtonText,
  String? cancelButtonText,
  bool isLoading = false,
}) {
  return showAppBottomSheet<T>(
    context: context,
    initialChildSize: 0.7,
    maxChildSize: 0.95,
    child: FormBottomSheet(
      title: title,
      form: form,
      onSave: onSave,
      onCancel: onCancel,
      saveButtonText: saveButtonText,
      cancelButtonText: cancelButtonText,
      isLoading: isLoading,
    ),
  );
}
