import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
import '../controllers/time_tracking_controller.dart';
import '../models/task_model.dart';
import '../theme/app_colors.dart';
import '../utils/window_close_helper.dart';

class MiniTrackerWidget extends StatelessWidget {
  final VoidCallback onExpandToFull;

  const MiniTrackerWidget({
    super.key,
    required this.onExpandToFull,
  });

  TaskModel? _getOngoingOrLastTask(TimeTrackingController controller) {
    if (controller.tasks.isEmpty) return null;

    // 1. If there's an active running task, return it
    if (controller.activeTaskId.value != null) {
      final running = controller.tasks.where((t) => t.id == controller.activeTaskId.value);
      if (running.isNotEmpty) return running.first;
    }

    // 2. Otherwise return the task with the most recent tracked time
    final tracked = controller.tasks.where((t) => t.totalDurationSeconds > 0).toList();
    if (tracked.isNotEmpty) {
      tracked.sort((a, b) => b.totalDurationSeconds.compareTo(a.totalDurationSeconds));
      return tracked.first;
    }

    // 3. Fallback to first task
    return controller.tasks.first;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TimeTrackingController>()
        ? Get.find<TimeTrackingController>()
        : Get.put<TimeTrackingController>(TimeTrackingController());

    return Obx(() {
      final ongoingTask = _getOngoingOrLastTask(controller);
      final isRunning = ongoingTask != null && ongoingTask.isRunning;

      return Scaffold(
        backgroundColor: Colors.white,
        body: DragToResizeArea(
          resizeEdgeSize: 6,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: isRunning ? AppColors.primaryGreen : AppColors.cardBorder,
                width: isRunning ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                // 1. Draggable Mini Header
                DragToMoveArea(
                  child: Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: const BoxDecoration(
                      color: AppColors.backgroundLightGreen,
                      border: Border(
                        bottom: BorderSide(color: AppColors.headerBorder, width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Small App Icon
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Center(
                            child: Icon(Icons.check_rounded, color: Colors.white, size: 12),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'TickMark',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Live Status Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isRunning ? AppColors.billableBg : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isRunning ? AppColors.primaryGreen : AppColors.textMuted,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isRunning
                                    ? 'TRACKING'
                                    : (ongoingTask != null && ongoingTask.totalDurationSeconds > 0
                                        ? 'PAUSED'
                                        : 'IDLE'),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: isRunning ? AppColors.primaryGreen : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Expand to Full App Button
                        IconButton(
                          tooltip: 'Expand to Full Application',
                          icon: const Icon(Icons.open_in_full_rounded, size: 14, color: AppColors.primaryGreen),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                          onPressed: onExpandToFull,
                        ),

                        // Minimize to Taskbar
                        IconButton(
                          tooltip: 'Minimize to Taskbar',
                          icon: const Icon(Icons.remove, size: 14, color: AppColors.textSecondary),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                          onPressed: () => windowManager.minimize(),
                        ),

                        // Close Window
                        IconButton(
                          tooltip: 'Close',
                          icon: const Icon(Icons.close, size: 14, color: AppColors.textSecondary),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                          onPressed: () => windowManager.close(),
                          onPressed: () => WindowCloseHelper.requestClose(context),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Ongoing Task Body
                Expanded(
                  child: DragToMoveArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      child: ongoingTask != null
                          ? Row(
                              children: [
                                // Task details
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Task title
                                        Text(
                                          ongoingTask.taskDescription,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: isRunning ? AppColors.primaryGreen : AppColors.textDark,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 3),
                                        // Project chip & Billable tag
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryGreenLight,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                ongoingTask.projectName.isNotEmpty
                                                    ? ongoingTask.projectName
                                                    : 'General',
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.primaryGreen,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            if (ongoingTask.billable)
                                              const Text(
                                                '• Billable',
                                                style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                // Timer display & controls
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Large Monospace Timer
                                      Text(
                                        ongoingTask.formattedDuration,
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'monospace',
                                          color: isRunning ? AppColors.primaryGreen : AppColors.textPrimary,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),

                                      // Controls: Play/Pause and Stop
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (!isRunning)
                                            InkWell(
                                              onTap: () => controller.startOrResumeTimer(ongoingTask),
                                              borderRadius: BorderRadius.circular(4),
                                              child: Container(
                                                padding: const EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.playBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: const Icon(
                                                  Icons.play_arrow_rounded,
                                                  color: AppColors.playGreen,
                                                  size: 16,
                                                ),
                                              ),
                                            )
                                          else
                                            InkWell(
                                              onTap: () => controller.pauseActiveTimer(),
                                              borderRadius: BorderRadius.circular(4),
                                              child: Container(
                                                padding: const EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.pauseBg,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: const Icon(
                                                  Icons.pause_rounded,
                                                  color: AppColors.pauseAmber,
                                                  size: 16,
                                                ),
                                              ),
                                            ),

                                          const SizedBox(width: 4),

                                          InkWell(
                                            onTap: isRunning ? () => controller.stopTimer(ongoingTask.id!) : null,
                                            borderRadius: BorderRadius.circular(4),
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: isRunning ? AppColors.stopBg : const Color(0xFFF3F4F6),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Icon(
                                                Icons.stop_rounded,
                                                color: isRunning ? AppColors.stopGray : AppColors.textMuted,
                                                size: 16,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.textSecondary),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'No task currently tracked.',
                                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: onExpandToFull,
                                  icon: const Icon(Icons.open_in_full_rounded, size: 13),
                                  label: const Text('Open App', style: TextStyle(fontSize: 12)),
                                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
