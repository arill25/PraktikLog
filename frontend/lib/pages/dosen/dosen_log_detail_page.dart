import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../service/api_service.dart';

class DosenLogDetailPage extends StatefulWidget {
  final int logId;

  const DosenLogDetailPage({super.key, required this.logId});

  @override
  State<DosenLogDetailPage> createState() => _DosenLogDetailPageState();
}

class _DosenLogDetailPageState extends State<DosenLogDetailPage> {
  static const Color primaryColor = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF8FAFC);

  final TextEditingController commentController = TextEditingController();

  Map<String, dynamic>? logData;

  bool isLoading = true;
  bool isSendingComment = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadLogDetail();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  // Mengambil detail laporan dari API
  Future<void> loadLogDetail() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result = await ApiService.getDosenLogDetail(widget.logId);

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        logData = Map<String, dynamic>.from(result['data']);
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Gagal mengambil detail laporan.';
        isLoading = false;
      });
    }
  }

  // Mengirim komentar dosen
  Future<void> sendComment() async {
    final comment = commentController.text.trim();

    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Komentar tidak boleh kosong.')),
      );
      return;
    }

    setState(() {
      isSendingComment = true;
    });

    final result = await ApiService.sendDosenComment(
      logId: widget.logId,
      comment: comment,
    );

    if (!mounted) return;

    setState(() {
      isSendingComment = false;
    });

    if (result['success'] == true) {
      commentController.clear();

      await loadLogDetail();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Komentar berhasil dikirim.'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal mengirim komentar.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Text(
          'Detail Laporan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadLogDetail,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryColor))
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 50,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    Text(errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: loadLogDetail,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : buildDetailContent(),
    );
  }

  Widget buildDetailContent() {
    final log = logData ?? {};
    final assignment = log['assignment'] ?? {};
    final student = assignment['student'] ?? {};
    final profile = student['student_profile'] ?? {};
    final internship = assignment['internship'] ?? {};
    final company = internship['company'] ?? {};
    final comments = log['comments'] as List? ?? [];
    final attachments = log['attachments'] as List? ?? [];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Status laporan
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Color(0xFF15803D)),
              SizedBox(width: 10),
              Text(
                'Laporan telah dikirim mahasiswa',
                style: TextStyle(
                  color: Color(0xFF15803D),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Informasi mahasiswa
        buildSectionTitle('Informasi Mahasiswa'),
        buildInfoCard([
          buildInfoRow('Nama', student['name'] ?? '-'),
          buildInfoRow('NIM', profile['nim'] ?? '-'),
          buildInfoRow('Program Studi', profile['program_studi'] ?? '-'),
          buildInfoRow('Perusahaan', company['name'] ?? '-'),
        ]),

        const SizedBox(height: 22),

        // Detail aktivitas
        buildSectionTitle('Detail Aktivitas'),
        buildInfoCard([
          buildInfoRow(
            'Tanggal',
            log['activity_date']?.toString().substring(0, 10) ?? '-',
          ),
          buildInfoRow('Waktu Mulai', log['start_time']?.toString() ?? '-'),
          buildInfoRow('Waktu Selesai', log['end_time']?.toString() ?? '-'),
        ]),

        const SizedBox(height: 15),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Judul Aktivitas',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 7),
              Text(
                log['title'] ?? '-',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'Deskripsi Aktivitas',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 7),
              Text(
                log['description'] ?? '-',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Bukti aktivitas mahasiswa
        buildSectionTitle('Bukti Aktivitas (${attachments.length})'),
        buildAttachments(attachments),

        const SizedBox(height: 24),

        // Riwayat komentar
        buildSectionTitle('Komentar dan Catatan (${comments.length})'),

        if (comments.isEmpty)
          buildEmptyComments()
        else
          ...comments.map((item) {
            final comment = Map<String, dynamic>.from(item);
            return buildCommentCard(comment);
          }),

        const SizedBox(height: 24),

        // Form komentar
        buildSectionTitle('Berikan Komentar'),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: commentController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tuliskan komentar, masukan, atau saran untuk mahasiswa...',
                  hintStyle: const TextStyle(fontSize: 12),
                  filled: true,
                  fillColor: backgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isSendingComment ? null : sendComment,
                  icon: isSendingComment
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    isSendingComment ? 'Mengirim...' : 'Kirim Komentar',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),
      ],
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(children: children),
    );
  }

  Widget buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyComments() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 35,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 10),
          const Text(
            'Belum Ada Komentar',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          Text(
            'Berikan komentar atau saran untuk mahasiswa.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget buildCommentCard(Map<String, dynamic> comment) {
    final lecturer = comment['lecturer'] ?? {};

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFFEFF6FF),
                child: Icon(
                  Icons.person_outline,
                  color: primaryColor,
                  size: 19,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  lecturer['name'] ?? 'Dosen Pembimbing',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comment['comment'] ?? '-',
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  // Membuat URL publik untuk mengakses file lampiran.
  // file_path dari database sudah berbentuk: attachments/nama-file.jpg

  String attachmentUrl(String filePath) {
    final fileName = filePath.split('/').last;

    return 'http://127.0.0.1:8000/media/$fileName';
  }

  // Membuka gambar dalam tampilan besar dan mendukung zoom.
  void openImagePreview(String imageUrl, String fileName) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 5,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Gambar tidak dapat ditampilkan.',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: 'Tutup',
                ),
              ),
              Positioned(
                left: 12,
                right: 48,
                top: 14,
                child: Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Membuka PDF/file di tab browser baru.
  Future<void> openAttachmentFile(String fileUrl) async {
    final uri = Uri.tryParse(fileUrl);

    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat lampiran tidak valid.')),
      );
      return;
    }

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lampiran gagal dibuka.')));
    }
  }

  // Menampilkan lampiran aktivitas mahasiswa.
  Widget buildAttachments(List attachments) {
    if (attachments.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text(
          'Belum ada lampiran.',
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      );
    }

    return Column(
      children: attachments.map((item) {
        final attachment = Map<String, dynamic>.from(item);
        final fileName = (attachment['file_name'] ?? 'Lampiran').toString();
        final filePath = (attachment['file_path'] ?? '').toString();
        final fileType = (attachment['file_type'] ?? '').toString();
        final isImage = fileType.startsWith('image/');
        final fileUrl = attachmentUrl(filePath);

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isImage)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => openImagePreview(fileUrl, fileName),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.network(
                        fileUrl,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const SizedBox(
                            height: 200,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const SizedBox(
                            height: 120,
                            child: Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                )
              else
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => openAttachmentFile(fileUrl),
                    child: Container(
                      width: double.infinity,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            color: Colors.red,
                            size: 42,
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Ketuk untuk membuka PDF',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF991B1B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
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
                      fileName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => openAttachmentFile(fileUrl),
                    icon: const Icon(
                      Icons.open_in_new_rounded,
                      size: 19,
                      color: primaryColor,
                    ),
                    tooltip: 'Buka lampiran',
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
