import 'package:flutter/material.dart';

import '../../service/api_service.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<dynamic> logs = [];
  bool isLoading = true;
  String? errorMessage;
  String selectedFilter = 'Semua';

  String attachmentUrl(dynamic path) {
    final baseUrl = ApiService.baseUrl.replaceFirst('/api', '');
    final fileName = path.toString().split('/').last;

    return '$baseUrl/media/$fileName';
  }

  static const primaryColor = Color(0xFF2563EB);

  @override
  void initState() {
    super.initState();
    loadLogs();
  }

  Future<void> loadLogs() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result = await ApiService.getMahasiswaLogs();

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        logs = result['data'] ?? [];
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Gagal memuat riwayat.';
        isLoading = false;
      });
    }
  }

  List<dynamic> get filteredLogs {
    if (selectedFilter == 'Semua') return logs;

    final status = selectedFilter == 'Draft' ? 'draft' : 'submitted';

    return logs.where((log) => log['status'] == status).toList();
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString());
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return '-';
    }
  }

  String formatTime(dynamic value) {
    if (value == null) return '-';
    return value.toString().substring(0, 5);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Riwayat Aktivitas',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Lihat dan kelola laporan aktivitas magangmu.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  filterButton('Semua'),
                  const SizedBox(width: 8),
                  filterButton('Draft'),
                  const SizedBox(width: 8),
                  filterButton('Terkirim'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: primaryColor),
                )
              : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, size: 45),
                        const SizedBox(height: 12),
                        Text(errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: loadLogs,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : filteredLogs.isEmpty
              ? emptyState()
              : RefreshIndicator(
                  onRefresh: loadLogs,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),
                    itemCount: filteredLogs.length,
                    itemBuilder: (context, index) {
                      final log = filteredLogs[index];
                      return buildLogCard(log);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget filterButton(String label) {
    final selected = selectedFilter == label;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => selectedFilter = label);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? primaryColor : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLogCard(Map<String, dynamic> log) {
    final isDraft = log['status'] == 'draft';

    return InkWell(
      onTap: () => showLogDetail(log),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatDate(log['activity_date']),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ),
                statusBadge(isDraft),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              log['title'] ?? '-',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              log['description'] ?? '-',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Icon(Icons.access_time, size: 15, color: Colors.grey.shade600),
                const SizedBox(width: 5),
                Text(
                  '${formatTime(log['start_time'])} - ${formatTime(log['end_time'])}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const Spacer(),
                const Text(
                  'Lihat detail',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(Icons.chevron_right, color: primaryColor, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget statusBadge(bool isDraft) {
    final color = isDraft ? const Color(0xFFF59E0B) : const Color(0xFF10B981);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isDraft ? 'Draft' : 'Terkirim',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_rounded, size: 55, color: Colors.grey.shade400),
            const SizedBox(height: 14),
            const Text(
              'Belum Ada Aktivitas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 7),
            Text(
              selectedFilter == 'Semua'
                  ? 'Laporan aktivitas yang kamu buat akan muncul di sini.'
                  : 'Belum ada laporan dengan status $selectedFilter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showLogDetail(Map<String, dynamic> log) async {
    final result = await ApiService.getDailyLog(log['id']);

    if (!mounted) return;

    if (result['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Gagal memuat detail.')),
      );
      return;
    }

    final detail = Map<String, dynamic>.from(result['data']);
    final comments = detail['comments'] as List? ?? [];
    final isDraft = detail['status'] == 'draft';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Detail Laporan',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),
                  statusBadge(isDraft),
                  const SizedBox(height: 15),
                  Text(
                    detail['title'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 12),
                  detailRow('Tanggal', formatDate(detail['activity_date'])),
                  detailRow(
                    'Waktu',
                    '${formatTime(detail['start_time'])} - ${formatTime(detail['end_time'])}',
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Deskripsi Kegiatan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 7),
                  Text(detail['description'] ?? '-'),
                  const SizedBox(height: 20),

                  buildAttachments(detail['attachments'] as List? ?? []),

                  const SizedBox(height: 20),

                  if (!isDraft) ...[
                    const Text(
                      'Komentar Dosen',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    if (comments.isEmpty)
                      Text(
                        'Belum ada komentar dari dosen.',
                        style: TextStyle(color: Colors.grey.shade600),
                      )
                    else
                      ...comments.map((comment) {
                        final lecturer = comment['lecturer'] ?? {};

                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lecturer['name'] ?? 'Dosen',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(comment['comment'] ?? '-'),
                            ],
                          ),
                        );
                      }),
                  ],
                  if (isDraft) ...[
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          editLog(detail);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit Draft'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildAttachments(List attachments) {
    if (attachments.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bukti Aktivitas',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada lampiran.',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bukti Aktivitas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        ...attachments.map((attachment) {
          final fileName = attachment['file_name'] ?? 'Lampiran';
          final fileType = (attachment['file_type'] ?? '').toString();
          final filePath = attachment['file_path'] ?? '';
          final isImage = fileType.startsWith('image/');

          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isImage)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      attachmentUrl(filePath),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;

                        return const SizedBox(
                          height: 180,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          height: 100,
                          child: Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 35,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 40,
                      color: Colors.red,
                    ),
                  ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(
                      isImage
                          ? Icons.image_outlined
                          : Icons.picture_as_pdf_outlined,
                      color: primaryColor,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fileName.toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 75,
            child: Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> editLog(Map<String, dynamic> log) async {
    final titleController = TextEditingController(text: log['title'] ?? '');

    final descriptionController = TextEditingController(
      text: log['description'] ?? '',
    );

    DateTime date = DateTime.parse(log['activity_date'].toString());
    TimeOfDay start = parseTime(log['start_time']);
    TimeOfDay end = parseTime(log['end_time']);

    String dateText() =>
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    String timeText(TimeOfDay time) =>
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    final messenger = ScaffoldMessenger.of(context);

    Future<void> submitEdit(String status, BuildContext dialogContext) async {
      if (titleController.text.trim().isEmpty ||
          descriptionController.text.trim().isEmpty) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Judul dan deskripsi wajib diisi.')),
        );
        return;
      }

      if (timeText(end).compareTo(timeText(start)) <= 0) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Waktu selesai harus setelah waktu mulai.'),
          ),
        );
        return;
      }

      final result = await ApiService.updateDailyLog(
        id: log['id'],
        activityDate: dateText(),
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        startTime: timeText(start),
        endTime: timeText(end),
        status: status,
      );

      if (!mounted || !dialogContext.mounted) return;

      Navigator.pop(dialogContext);

      messenger.showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Proses selesai.')),
      );

      if (result['success'] == true) {
        await loadLogs();
      }
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (formContext, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Draft'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tanggal Aktivitas'),
                      subtitle: Text(dateText()),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: formContext,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );

                        if (picked != null) {
                          setDialogState(() => date = picked);
                        }
                      },
                    ),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Judul kegiatan',
                      ),
                    ),
                    TextField(
                      controller: descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi kegiatan',
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Waktu Mulai'),
                      subtitle: Text(timeText(start)),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: formContext,
                          initialTime: start,
                        );

                        if (picked != null) {
                          setDialogState(() => start = picked);
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Waktu Selesai'),
                      subtitle: Text(timeText(end)),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: formContext,
                          initialTime: end,
                        );

                        if (picked != null) {
                          setDialogState(() => end = picked);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),

                // Simpan perubahan sebagai draft
                TextButton(
                  onPressed: () {
                    submitEdit('draft', dialogContext);
                  },
                  child: const Text('Simpan Draft'),
                ),

                // Kirim laporan ke dosen
                ElevatedButton(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: dialogContext,
                      builder: (confirmContext) {
                        return AlertDialog(
                          title: const Text('Kirim Laporan?'),
                          content: const Text(
                            'Setelah dikirim, laporan tidak dapat diedit lagi. '
                            'Pastikan semua informasi sudah benar.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(confirmContext, false);
                              },
                              child: const Text('Periksa Lagi'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(confirmContext, true);
                              },
                              child: const Text('Ya, Kirim'),
                            ),
                          ],
                        );
                      },
                    );

                    if (!mounted || !dialogContext.mounted) return;

                    if (confirmed == true) {
                      await submitEdit('submitted', dialogContext);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Kirim ke Dosen'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
  }

  TimeOfDay parseTime(dynamic value) {
    if (value == null) return const TimeOfDay(hour: 8, minute: 0);

    final parts = value.toString().split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }
}
