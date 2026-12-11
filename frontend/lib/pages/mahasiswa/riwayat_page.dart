import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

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

  void showImagePreview(String imageUrl, String fileName) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            children: [
              InteractiveViewer(
                minScale: 0.5,
                maxScale: 4,
                child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.broken_image,
                        color: Colors.white,
                        size: 50,
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 12,
                right: 12,
                child: Text(
                  fileName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> openPdf(String filePath) async {
    final uri = Uri.parse(attachmentUrl(filePath));

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
        webOnlyWindowName: '_blank',
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF tidak dapat dibuka.')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal membuka PDF: $e')));
    }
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
          final url = attachmentUrl(filePath);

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
                  InkWell(
                    onTap: () => showImagePreview(url, fileName.toString()),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.network(
                            url,
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;

                              return const SizedBox(
                                height: 180,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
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
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.zoom_in,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  InkWell(
                    onTap: () => openPdf(filePath.toString()),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf,
                            color: Colors.red,
                            size: 42,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Ketuk untuk membuka PDF',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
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
                    if (isImage)
                      const Icon(
                        Icons.open_in_full,
                        color: Colors.grey,
                        size: 17,
                      )
                    else
                      const Icon(
                        Icons.open_in_new,
                        color: Colors.grey,
                        size: 17,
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

    // Lampiran yang sudah tersimpan di server.
    List<Map<String, dynamic>> existingAttachments =
        (log['attachments'] as List? ?? [])
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

    // Lampiran baru yang dipilih mahasiswa.
    List<PlatformFile> selectedAttachments = [];

    // ID lampiran lama yang akan dihapus.
    List<int> removedAttachmentIds = [];

    bool isSaving = false;

    String dateText() =>
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    String timeText(TimeOfDay time) =>
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    final messenger = ScaffoldMessenger.of(context);

    Future<void> pickEditAttachments(
      StateSetter setDialogState,
      BuildContext formContext,
    ) async {
      final remainingSlots =
          5 - existingAttachments.length - selectedAttachments.length;

      if (remainingSlots <= 0) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Maksimal hanya 5 file lampiran.')),
        );
        return;
      }

      final pickedFiles = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (!mounted || !formContext.mounted || pickedFiles.isEmpty) {
        return;
      }

      if (pickedFiles.length > remainingSlots) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Kamu hanya bisa menambahkan $remainingSlots file lagi.',
            ),
          ),
        );
        return;
      }

      final validFiles = <PlatformFile>[];

      for (final file in pickedFiles) {
        final extension = (file.extension ?? '').toLowerCase();

        if (!['jpg', 'jpeg', 'png', 'pdf'].contains(extension)) {
          messenger.showSnackBar(
            SnackBar(content: Text('Format ${file.name} tidak didukung.')),
          );
          continue;
        }

        final fileSize = file.lengthSync() ?? await file.length();

        if (fileSize == null || fileSize > 5 * 1024 * 1024) {
          messenger.showSnackBar(
            SnackBar(content: Text('${file.name} melebihi batas 5 MB.')),
          );
          continue;
        }

        try {
          await file.readAsBytes();
        } catch (e) {
          messenger.showSnackBar(
            SnackBar(content: Text('File ${file.name} tidak dapat dibaca.')),
          );
          continue;
        }

        validFiles.add(file);
      }

      setDialogState(() {
        selectedAttachments.addAll(validFiles);
      });
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (formContext, setDialogState) {
            Future<void> submitEdit(String status) async {
              if (isSaving) return;

              if (titleController.text.trim().isEmpty ||
                  descriptionController.text.trim().isEmpty) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Judul dan deskripsi wajib diisi.'),
                  ),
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

              if (existingAttachments.length + selectedAttachments.length > 5) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Maksimal hanya 5 file lampiran.'),
                  ),
                );
                return;
              }

              setDialogState(() => isSaving = true);

              final result = await ApiService.updateDailyLog(
                id: log['id'],
                activityDate: dateText(),
                title: titleController.text.trim(),
                description: descriptionController.text.trim(),
                startTime: timeText(start),
                endTime: timeText(end),
                status: status,
                attachments: selectedAttachments,
                removeAttachmentIds: removedAttachmentIds,
              );

              if (!mounted || !formContext.mounted) return;

              if (result['success'] == true) {
                Navigator.pop(dialogContext);

                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      result['message'] ?? 'Laporan berhasil diperbarui.',
                    ),
                  ),
                );

                await loadLogs();
              } else {
                setDialogState(() => isSaving = false);

                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      result['message'] ?? 'Gagal memperbarui laporan.',
                    ),
                  ),
                );
              }
            }

            Widget attachmentPreview({
              required String fileName,
              required bool isImage,
              required Widget preview,
              required VoidCallback onRemove,
            }) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(9),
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
                        child: preview,
                      )
                    else
                      SizedBox(height: 65, child: Center(child: preview)),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          isImage
                              ? Icons.image_outlined
                              : Icons.picture_as_pdf_outlined,
                          color: primaryColor,
                          size: 19,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            fileName,
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus lampiran',
                          onPressed: isSaving ? null : onRemove,
                          icon: const Icon(
                            Icons.close,
                            color: Colors.red,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }

            return AlertDialog(
              title: const Text('Edit Draft'),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Tanggal Aktivitas'),
                        subtitle: Text(dateText()),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: isSaving
                            ? null
                            : () async {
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
                        enabled: !isSaving,
                        decoration: const InputDecoration(
                          labelText: 'Judul kegiatan',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: descriptionController,
                        enabled: !isSaving,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi kegiatan',
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Waktu Mulai'),
                        subtitle: Text(timeText(start)),
                        trailing: const Icon(Icons.access_time),
                        onTap: isSaving
                            ? null
                            : () async {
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
                        onTap: isSaving
                            ? null
                            : () async {
                                final picked = await showTimePicker(
                                  context: formContext,
                                  initialTime: end,
                                );

                                if (picked != null) {
                                  setDialogState(() => end = picked);
                                }
                              },
                      ),
                      const SizedBox(height: 12),

                      // Bagian lampiran.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Bukti Aktivitas',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${existingAttachments.length + selectedAttachments.length}/5 file',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (existingAttachments.isEmpty &&
                          selectedAttachments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Belum ada lampiran.',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),

                      // Lampiran lama.
                      ...existingAttachments.map((attachment) {
                        final fileName = attachment['file_name'] ?? 'Lampiran';
                        final fileType = (attachment['file_type'] ?? '')
                            .toString();
                        final filePath = attachment['file_path'] ?? '';
                        final isImage = fileType.startsWith('image/');

                        return attachmentPreview(
                          fileName: fileName.toString(),
                          isImage: isImage,
                          preview: isImage
                              ? Image.network(
                                  attachmentUrl(filePath),
                                  width: double.infinity,
                                  height: 130,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const SizedBox(
                                      height: 80,
                                      child: Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          size: 30,
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : const Icon(
                                  Icons.picture_as_pdf,
                                  color: Colors.red,
                                  size: 38,
                                ),
                          onRemove: () {
                            final id = int.tryParse(
                              attachment['id'].toString(),
                            );

                            if (id != null) {
                              setDialogState(() {
                                removedAttachmentIds.add(id);
                                existingAttachments.remove(attachment);
                              });
                            }
                          },
                        );
                      }),

                      // Lampiran baru.
                      ...selectedAttachments.map((file) {
                        final extension = (file.extension ?? '').toLowerCase();
                        final isImage = [
                          'jpg',
                          'jpeg',
                          'png',
                        ].contains(extension);

                        return attachmentPreview(
                          fileName: file.name,
                          isImage: isImage,
                          preview: isImage
                              ? FutureBuilder(
                                  future: file.readAsBytes(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      return Image.memory(
                                        snapshot.data!,
                                        width: double.infinity,
                                        height: 130,
                                        fit: BoxFit.cover,
                                      );
                                    }

                                    return const SizedBox(
                                      height: 80,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  },
                                )
                              : const Icon(
                                  Icons.picture_as_pdf,
                                  color: Colors.red,
                                  size: 38,
                                ),
                          onRemove: () {
                            setDialogState(() {
                              selectedAttachments.remove(file);
                            });
                          },
                        );
                      }),

                      const SizedBox(height: 5),
                      OutlinedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () => pickEditAttachments(
                                setDialogState,
                                formContext,
                              ),
                        icon: const Icon(Icons.attach_file),
                        label: const Text('Tambah Lampiran'),
                      ),
                      Text(
                        'Format: JPG, JPEG, PNG, PDF. Maks. 5 MB/file.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: isSaving ? null : () => submitEdit('draft'),
                  child: const Text('Simpan Draft'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: dialogContext,
                            builder: (confirmContext) {
                              return AlertDialog(
                                title: const Text('Kirim Laporan?'),
                                content: const Text(
                                  'Setelah dikirim, laporan tidak dapat '
                                  'diedit lagi. Pastikan semua informasi '
                                  'dan lampiran sudah benar.',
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

                          if (!mounted || !formContext.mounted) return;

                          if (confirmed == true) {
                            await submitEdit('submitted');
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Kirim ke Dosen'),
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
