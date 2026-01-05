import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../controllers/task_controller.dart';
import '../../design_system/app_colors.dart';
import '../../design_system/app_typography.dart';
import '../../design_system/app_spacing.dart';

class TaskDetailPage extends StatefulWidget {
  final Task task;
  const TaskDetailPage({super.key, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  final TaskController _controller = TaskController();
  late TextEditingController _noteController;
  late bool _isDone;
  late String _status;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.task.note);
    _isDone = widget.task.isDone;
    _status = widget.task.status;
  }

  Future<void> _save() async {
    await _controller.updateTask(widget.task.id, {
      'note': _noteController.text,
      'is_done': _isDone,
      'status': _isDone ? 'SELESAI' : _status,
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            /// ================= CARD DETAIL (BESAR) =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg), // 🔥 LEBIH BESAR
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Judul Tugas'),
                  Text(
                    widget.task.title,
                    style: AppTextStyle.subtitle.copyWith(
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  _label('Mata Kuliah'),
                  Text(
                    widget.task.course,
                    style: AppTextStyle.body,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  _label('Deadline'),
                  Text(
                    widget.task.deadline,
                    style: AppTextStyle.body,
                  ),

                  const SizedBox(height: AppSpacing.md),

                  _label('Status'),
                  _statusBadge(_status),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            /// ================= PENYELESAIAN =================
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: _cardDecoration(),
              child: CheckboxListTile(
                value: _isDone,
                onChanged: (value) {
                  setState(() {
                    _isDone = value ?? false;
                    _status = _isDone ? 'SELESAI' : 'BERJALAN';
                  });
                },
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Tugas sudah selesai',
                  style: AppTextStyle.subtitle,
                ),
                subtitle: Text(
                  'Centang jika tugas sudah final.',
                  style: AppTextStyle.caption,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            /// ================= CATATAN =================
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Catatan',
                    style: AppTextStyle.subtitle,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _noteController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Catatan tambahan',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            /// ================= BUTTON =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Simpan Perubahan',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= LABEL BOLD =================
  Widget _label(String text) {
    return Text(
      text,
      style: AppTextStyle.caption.copyWith(
        fontWeight: FontWeight.w700, // 🔥 BOLD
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
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 6,
      ),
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
      borderRadius: BorderRadius.circular(20), // 🔥 lebih bulat
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}
