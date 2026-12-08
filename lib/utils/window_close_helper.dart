import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
import '../controllers/time_tracking_controller.dart';
import '../database/database_helper.dart';
import '../theme/app_colors.dart';

class WindowCloseHelper {
  static bool _isPromptOpen = false;
  static bool _isClosing = false;

  /// Prompts the user to confirm closing the application, then closes
  /// immediately on confirmation.
  static Future<void> requestClose([BuildContext? context]) async {
    if (_isClosing || _isPromptOpen) return;

    final dialogContext = _resolveContext(context);
    if (dialogContext == null) {
      await _performClose();
      return;
    }

    _isPromptOpen = true;
    bool? shouldClose;
    try {
      final hasActiveTimer = Get.isRegistered<TimeTrackingController>() &&
          Get.find<TimeTrackingController>().hasActiveTimer;

      shouldClose = await showDialog<bool>(
        context: dialogContext,
        barrierDismissible: true,
        builder: (ctx) => CloseConfirmationDialog(hasActiveTimer: hasActiveTimer),
      );
    } finally {
      _isPromptOpen = false;
    }

    if (shouldClose == true) {
      await _performClose();
    }
  }

  static BuildContext? _resolveContext(BuildContext? context) {
    if (context != null && context.mounted) {
      return context;
    }
    if (Get.overlayContext != null && Get.overlayContext!.mounted) {
      return Get.overlayContext;
    }
    if (Get.context != null && Get.context!.mounted) {
      return Get.context;
    }
    return null;
  }

  static Future<void> _performClose() async {
    if (_isClosing) return;
    _isClosing = true;

    // Hide the window immediately so the app disappears without any UI hang.
    try {
      await windowManager.hide().timeout(const Duration(milliseconds: 150));
    } catch (_) {}

    // Persist any running timer entry and stop timers quickly (never block exit).
    if (Get.isRegistered<TimeTrackingController>()) {
      try {
        await Get.find<TimeTrackingController>()
            .handleAppClosing()
            .timeout(const Duration(milliseconds: 500), onTimeout: () {});
      } catch (_) {}
    }

    // Close SQLite cleanly so journal files are flushed.
    try {
      await DatabaseHelper.instance
          .closeDatabase()
          .timeout(const Duration(milliseconds: 300), onTimeout: () {});
    } catch (_) {}

    try {
      await windowManager
          .setPreventClose(false)
          .timeout(const Duration(milliseconds: 100), onTimeout: () {});
    } catch (_) {}

    exit(0);
  }
}

class CloseConfirmationDialog extends StatelessWidget {
  final bool hasActiveTimer;

  const CloseConfirmationDialog({
    super.key,
    this.hasActiveTimer = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isMini = screenHeight < 260;

    if (isMini) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  Icon(Icons.power_settings_new_rounded, size: 16, color: AppColors.primaryGreen),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Are you sure you want to close?',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: const Text('No', style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deleteRed,
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    ),
                    child: const Text('Yes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.deleteBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.power_settings_new_rounded, color: AppColors.deleteRed, size: 18),
          ),
          const SizedBox(width: 10),
          const Text(
            'Close TickMark',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Are you sure you want to close the application?',
            style: TextStyle(fontSize: 13.5, color: AppColors.textDark),
          ),
          if (hasActiveTimer) ...[
            const SizedBox(height: 8),
            const Text(
              'Your active timer will be paused and saved automatically.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textDark,
            side: const BorderSide(color: AppColors.cardBorder),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('No', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.deleteRed,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('Yes', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
