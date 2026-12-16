import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Renamed replacement for the old `ToastMessage` helper
/// (`Authentication/toast_message.dart`, which used `fluttertoast`).
///
/// All messages now go through a themed [SnackBar] so no extra
/// toast package is needed.
abstract final class AppSnackbar {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
