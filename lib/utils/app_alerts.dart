import 'package:flutter/material.dart';

/// Unified modern alert utilities with consistent design across all messages
class AppAlerts {
  /// Show a success message with dialog
  static void showSuccess(
    BuildContext context, {
    required String message,
    String title = 'Success',
    Duration duration = const Duration(milliseconds: 2500),
  }) {
    _showAlertDialog(
      context,
      title: title,
      message: message,
      icon: Icons.check_circle_rounded,
      iconColor: const Color(0xFF10B981),
      buttonText: 'OK',
      buttonColor: const Color(0xFF10B981),
      autoDismiss: true,
      duration: duration,
    );
  }

  /// Show an error message with dialog
  static void showError(
    BuildContext context, {
    required String message,
    String title = 'Error',
    Duration duration = const Duration(milliseconds: 3000),
  }) {
    _showAlertDialog(
      context,
      title: title,
      message: message,
      icon: Icons.error_rounded,
      iconColor: const Color(0xFF6366F1),
      buttonText: 'OK',
      buttonColor: const Color(0xFF6366F1),
      autoDismiss: true,
      duration: duration,
    );
  }

  /// Show a warning message with dialog
  static void showWarning(
    BuildContext context, {
    required String message,
    String title = 'Warning',
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    _showAlertDialog(
      context,
      title: title,
      message: message,
      icon: Icons.warning_rounded,
      iconColor: const Color(0xFF8B5CF6),
      buttonText: 'OK',
      buttonColor: const Color(0xFF8B5CF6),
      autoDismiss: true,
      duration: duration,
    );
  }

  /// Show an info message with dialog
  static void showInfo(
    BuildContext context, {
    required String message,
    String title = 'Info',
    Duration duration = const Duration(milliseconds: 3000),
  }) {
    _showAlertDialog(
      context,
      title: title,
      message: message,
      icon: Icons.info_rounded,
      iconColor: const Color(0xFF8B5CF6),
      buttonText: 'OK',
      buttonColor: const Color(0xFF8B5CF6),
      autoDismiss: true,
      duration: duration,
    );
  }

  /// Internal method to show consistent alert dialog
  static void _showAlertDialog(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    required Color iconColor,
    required String buttonText,
    required Color buttonColor,
    bool autoDismiss = true,
    Duration duration = const Duration(milliseconds: 2500),
  }) {
    showDialog(
      context: context,
      barrierDismissible: autoDismiss,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (DialogContext) {
        // Auto-dismiss after specified duration
        if (autoDismiss) {
          Future.delayed(duration, () {
            if (DialogContext.mounted) {
              Navigator.of(DialogContext).pop();
            }
          });
        }

        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.all(28),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon with color
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor.withOpacity(0.15),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Message
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                // OK Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(DialogContext).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show a custom styled alert dialog with two buttons
  static Future<dynamic> showCustomDialog(
    BuildContext context, {
    required String title,
    required String message,
    String? positiveBtnText,
    String? negativeBtnText,
    VoidCallback? onPositiveClick,
    VoidCallback? onNegativeClick,
    bool dismissible = true,
    Color positiveButtonColor = const Color(0xFF6366F1),
  }) {
    return showDialog(
      context: context,
      barrierDismissible: dismissible,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: const EdgeInsets.all(28),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Message
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                // Buttons Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cancel Button (if provided)
                    if (negativeBtnText != null)
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            onNegativeClick?.call();
                          },
                          child: Text(
                            negativeBtnText,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    // OK/Confirm Button (if provided)
                    if (positiveBtnText != null) ...[
                      if (negativeBtnText != null) const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            onPositiveClick?.call();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: positiveButtonColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            positiveBtnText,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Show a confirmation dialog with custom colors
  static Future<bool?> showConfirmation(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Delete',
    String cancelText = 'Cancel',
    bool isDangerous = false,
  }) {
    final buttonColor =
        isDangerous ? Colors.red.shade400 : const Color(0xFF6366F1);

    return showCustomDialog(
      context,
      title: title,
      message: message,
      positiveBtnText: confirmText,
      negativeBtnText: cancelText,
      positiveButtonColor: buttonColor,
      onPositiveClick: () {
        Navigator.pop(context, true);
      },
      onNegativeClick: () {
        Navigator.pop(context, false);
      },
    ).then((value) => value as bool?);
  }
}
