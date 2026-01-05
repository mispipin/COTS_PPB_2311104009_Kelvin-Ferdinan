import 'package:flutter/material.dart';
import '../../controllers/task_controller.dart';
import '../../design_system/app_colors.dart';
import '../../design_system/app_typography.dart';
import '../../design_system/app_spacing.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final TaskController controller = TaskController();

  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController noteCtrl = TextEditingController();

  String? selectedCourse;
  DateTime? selectedDate;
  bool isDone = false;

  bool titleError = false;

  final List<String> courses = [
    'PPB',
    'PPW',
    'Manpro',
    'UX',
    'SQA',
    'DesThink',
    'KWU',
    'WGTIK',
  ];

  /// ================= LOGIC STATUS =================
  String _getStatusByDeadline(DateTime deadline) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(deadline.year, deadline.month, deadline.day);

    if (d.isBefore(today)) return 'TERLAMBAT';
    return 'BERJALAN';
  }

  /// ================= SUBMIT =================
  Future<void> _submit() async {
    setState(() {
      titleError = titleCtrl.text.isEmpty;
    });

    if (titleError || selectedCourse == null || selectedDate == null) {
      return;
    }

    final status =
        isDone ? 'SELESAI' : _getStatusByDeadline(selectedDate!);

    await controller.add({
      'title': titleCtrl.text,
      'course': selectedCourse!,
      'deadline':
          selectedDate!.toIso8601String().substring(0, 10),
      'status': status,
      'note': noteCtrl.text,
      'is_done': isDone,
    });

    Navigator.pop(context);
  }

  /// ================= DATE PICKER =================
  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tambah Tugas'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            /// ================= FORM CARD =================
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// JUDUL TUGAS
                  _label('Judul Tugas'),
                  TextField(
                    controller: titleCtrl,
                    decoration: _inputDecoration(
                      hint: 'Masukkan judul tugas',
                      errorText:
                          titleError ? 'Judul tugas wajib diisi' : null,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// MATA KULIAH
                  _label('Mata Kuliah'),
                  DropdownButtonFormField<String>(
                    value: selectedCourse,
                    hint: const Text('Pilih mata kuliah'),
                    items: courses
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCourse = value;
                      });
                    },
                    decoration: _inputDecoration(),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// DEADLINE
                  _label('Deadline'),
                  TextField(
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: _inputDecoration(
                      hint: selectedDate == null
                          ? 'Pilih tanggal'
                          : selectedDate!
                              .toIso8601String()
                              .substring(0, 10),
                      suffixIcon:
                          const Icon(Icons.calendar_today),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// SELESAI
                  CheckboxListTile(
                    value: isDone,
                    onChanged: (v) {
                      setState(() {
                        isDone = v ?? false;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Tugas sudah selesai',
                      style: AppTextStyle.subtitle,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  /// CATATAN
                  _label('Catatan'),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 3,
                    decoration: _inputDecoration(
                      hint: 'Catatan tambahan (opsional)',
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            /// ================= BUTTON =================
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Simpan',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// ================= LABEL =================
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AppTextStyle.caption.copyWith(
          fontWeight: FontWeight.w700, // 🔥 BOLD
        ),
      ),
    );
  }

  /// ================= INPUT DECORATION =================
  InputDecoration _inputDecoration({
    String? hint,
    String? errorText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      errorText: errorText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surface,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  /// ================= CARD DECORATION =================
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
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
