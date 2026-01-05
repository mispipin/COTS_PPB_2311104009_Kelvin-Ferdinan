import 'package:flutter/material.dart';
import '../../design_system/app_colors.dart';
import '../../design_system/app_typography.dart';
import '../../design_system/app_spacing.dart';
import '../../controllers/task_controller.dart';
import '../../models/task_model.dart';
import 'task_list_page.dart';
import 'add_task_page.dart';
import 'task_detail_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = TaskController();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tugas Besar'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TaskListPage(),
                ),
              );
            },
            child: Text(
              'Daftar Tugas',
              style: AppTextStyle.body.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Task>>(
        future: controller.fetchAll(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final tasks = snapshot.data!;
          final selesai =
              tasks.where((e) => e.status == 'SELESAI').length;

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// SUMMARY
                Row(
                  children: [
                    _summaryCard(
                      title: 'Total Tugas',
                      value: tasks.length.toString(),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _summaryCard(
                      title: 'Selesai',
                      value: selesai.toString(),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                Text('Tugas Terdekat', style: AppTextStyle.subtitle),
                const SizedBox(height: AppSpacing.md),

                /// LIST TUGAS TERDEKAT
                Expanded(
                  child: ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, i) {
                      final task = tasks[i];
                      return _taskCard(context, task);
                    },
                  ),
                ),

                /// BUTTON TAMBAH
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddTaskPage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Tambah Tugas',
                      style: AppTextStyle.body.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ================= SUMMARY CARD =================
  Widget _summaryCard({
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // 🔥 RATA KIRI
          children: [
            Text(title, style: AppTextStyle.caption),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyle.title.copyWith(fontSize: 28),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= TASK CARD =================
  Widget _taskCard(BuildContext context, Task task) {
    final bool isLate = task.status == 'TERLAMBAT';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TaskDetailPage(task: task),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            /// KIRI — INFO TUGAS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title, style: AppTextStyle.subtitle),
                  const SizedBox(height: 4),
                  Text(task.course, style: AppTextStyle.caption),
                  const SizedBox(height: 4),

                  /// DEADLINE
                  Text(
                    'Deadline: ${task.deadline}',
                    style: AppTextStyle.caption.copyWith(
                      color: isLate
                          ? AppColors.danger
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            /// KANAN — STATUS + ARROW
            Row(
              children: [
                _statusBadge(task.status),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  color: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ================= STATUS BADGE =================
  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'SELESAI':
        color = AppColors.success;
        break;
      case 'TERLAMBAT':
        color = AppColors.danger;
        break;
      default:
        color = AppColors.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: AppTextStyle.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// ================= CARD DECORATION =================
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
