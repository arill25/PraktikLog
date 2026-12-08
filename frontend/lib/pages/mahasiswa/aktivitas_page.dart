import 'package:flutter/material.dart';

import '../../service/api_service.dart';

import 'package:file_picker/file_picker.dart';

class AktivitasPage extends StatefulWidget {
  final Future<void> Function()? onLogSaved;

  const AktivitasPage({super.key, this.onLogSaved});

  @override
  State<AktivitasPage> createState() => _AktivitasPageState();
}

class _AktivitasPageState extends State<AktivitasPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay endTime = const TimeOfDay(hour: 12, minute: 0);

  bool isSaving = false;
  List<PlatformFile> selectedAttachments = [];

  String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> pickStartTime() async {
    final time = await showTimePicker(context: context, initialTime: startTime);

    if (time != null) {
      setState(() => startTime = time);
    }
  }

  Future<void> pickEndTime() async {
    final time = await showTimePicker(context: context, initialTime: endTime);

    if (time != null) {
      setState(() => endTime = time);
    }
  }

  Future<void> submitLog(String status) async {
    if (!_formKey.currentState!.validate()) return;

    if (formatTime(endTime).compareTo(formatTime(startTime)) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Waktu selesai harus setelah waktu mulai.'),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    final result = await ApiService.createDailyLog(
      activityDate: formatDate(selectedDate),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      startTime: formatTime(startTime),
      endTime: formatTime(endTime),
      status: status,
      attachments: selectedAttachments,
    );

    if (!mounted) return;

    setState(() => isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Proses selesai.'),
        backgroundColor: result['success'] == true ? Colors.green : Colors.red,
      ),
    );

    if (result['success'] == true) selectedAttachments.clear();
    {
      _titleController.clear();
      _descriptionController.clear();

      setState(() {
        selectedDate = DateTime.now();
        startTime = const TimeOfDay(hour: 8, minute: 0);
        endTime = const TimeOfDay(hour: 12, minute: 0);
      });

      // Memperbarui data dashboard secara otomatis
      await widget.onLogSaved?.call();
    }
  }

  Future<void> pickAttachments() async {
    final remainingSlots = 5 - selectedAttachments.length;

    if (remainingSlots <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimal hanya 5 file lampiran.')),
      );
      return;
    }

    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (!mounted || files.isEmpty) return;

    if (selectedAttachments.length + files.length > 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimal hanya 5 file lampiran.')),
      );
      return;
    }

    for (final file in files) {
      final fileSize = file.lengthSync();

      if (fileSize == null || fileSize > 5 * 1024 * 1024) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${file.name} melebihi batas 5 MB atau tidak dapat dibaca.',
            ),
          ),
        );
        return;
      }
    }

    if (!mounted) return;

    setState(() {
      selectedAttachments.addAll(files);
    });
  }

  void removeAttachment(int index) {
    setState(() {
      selectedAttachments.removeAt(index);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Buat Laporan Aktivitas',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Catat kegiatan magang harianmu di sini.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        const SizedBox(height: 22),

        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tanggal Aktivitas',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              buildPicker(
                Icons.calendar_month,
                formatDate(selectedDate),
                pickDate,
              ),

              const SizedBox(height: 18),

              const Text(
                'Judul Kegiatan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                maxLength: 255,
                decoration: inputDecoration(
                  'Contoh: Membuat desain antarmuka',
                  Icons.edit_note,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul kegiatan wajib diisi.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 12),

              const Text(
                'Deskripsi Kegiatan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: inputDecoration(
                  'Jelaskan kegiatan yang kamu lakukan...',
                  Icons.description_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi kegiatan wajib diisi.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              const Text(
                'Waktu Kegiatan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: buildPicker(
                      Icons.access_time,
                      formatTime(startTime),
                      pickStartTime,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: buildPicker(
                      Icons.access_time_filled,
                      formatTime(endTime),
                      pickEndTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              buildAttachmentSection(),

              const SizedBox(height: 5),
              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: isSaving ? null : () => submitLog('draft'),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan sebagai Draft'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    side: const BorderSide(color: Color(0xFF2563EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : () => submitLog('submitted'),
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: const Text('Kirim Laporan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildAttachmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bukti Aktivitas',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          'Unggah foto atau dokumen sebagai bukti kegiatan.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 10),

        OutlinedButton.icon(
          onPressed: isSaving ? null : pickAttachments,
          icon: const Icon(Icons.attach_file),
          label: const Text('Pilih File Lampiran'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF2563EB),
            side: const BorderSide(color: Color(0xFF2563EB)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Format: JPG, JPEG, PNG, PDF • Maks. 5 file • 5 MB/file',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),

        if (selectedAttachments.isNotEmpty) ...[
          const SizedBox(height: 12),

          ...selectedAttachments.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;
            final isPdf = file.extension?.toLowerCase() == 'pdf';

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    isPdf
                        ? Icons.picture_as_pdf_outlined
                        : Icons.image_outlined,
                    color: const Color(0xFF2563EB),
                    size: 25,
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${((file.lengthSync() ?? 0) / (1024 * 1024)).toStringAsFixed(2)} MB',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: isSaving ? null : () => removeAttachment(index),
                    icon: const Icon(Icons.close, color: Colors.red, size: 20),
                    tooltip: 'Hapus lampiran',
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
    );
  }

  Widget buildPicker(IconData icon, String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF2563EB), size: 19),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
