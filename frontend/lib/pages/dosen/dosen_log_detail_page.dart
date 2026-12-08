import 'package:flutter/material.dart';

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
}
