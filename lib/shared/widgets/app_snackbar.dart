
import 'package:material_ui/material_ui.dart';

import '../../../../core/constant/app_colors.dart'; // আপনার আসল path অনুযায়ী মিলিয়ে নিন

/// অ্যাপের সব snackbar এখান থেকে দেখাতে হবে।
/// রঙ বদলাতে চাইলে শুধু [AppColors]-এ বদলান।
class AppSnackbar {
  AppSnackbar._();

  static void success(BuildContext context, String message) =>
      _show(context, message, AppColors.success, Icons.check_circle_outline);

  static void error(BuildContext context, String message) =>
      _show(context, message, AppColors.error, Icons.error_outline);

  static void info(BuildContext context, String message) =>
      _show(context, message, AppColors.primary, Icons.info_outline);

  /// আগের কোডের সাথে মেলানোর জন্য (isError দিয়ে success/error বাছে)।
  static void show(BuildContext context, String message,
      {bool isError = false}) {
    isError ? error(context, message) : success(context, message);
  }

  static void _show(
      BuildContext context,
      String message,
      Color color,
      IconData icon,
      ) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
