import 'package:flutter/material.dart';

import '../../service/api_service.dart';
import 'dosen_log_detail_page.dart';

class DosenDashboardPage extends StatefulWidget {
  const DosenDashboardPage({super.key});

  @override
  State<DosenDashboardPage> createState() => _DosenDashboardPageState();
}

class _DosenDashboardPageState extends State<DosenDashboardPage> {
  Map<String, dynamic>? dashboardData;

  bool isLoading = true;
  String? errorMessage;

  // Data laporan aktivitas mahasiswa
  List<dynamic> dosenLogs = [];

  bool isLoadingLogs = true;
  String? logsErrorMessage;

  int selectedIndex = 0;

  static const Color primaryColor = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    loadDashboard();
    loadDosenLogs();
  }

  Future<void> loadDashboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result = await ApiService.getDosenDashboard();

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        dashboardData = result;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = result['message'] ?? 'Gagal mengambil data dashboard.';
        isLoading = false;
      });
    }
  }

  // Mengambil laporan aktivitas mahasiswa bimbingan
  Future<void> loadDosenLogs() async {
    setState(() {
      isLoadingLogs = true;
      logsErrorMessage = null;
    });

    final result = await ApiService.getDosenLogs();

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        dosenLogs = result['data'] ?? [];
        isLoadingLogs = false;
      });
    } else {
      setState(() {
        logsErrorMessage =
            result['message'] ?? 'Gagal mengambil laporan mahasiswa.';
        isLoadingLogs = false;
      });
    }
  }

  Future<void> handleLogout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHomePage(),
      buildStudentsPage(),
      buildReportsPage(),
      buildProfilePage(),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Text(
          'PraktikLog',
          style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor),
        ),
        actions: [
          IconButton(
            onPressed: loadDashboard,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
          ),
          IconButton(
            onPressed: handleLogout,
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: primaryColor),
              )
            : errorMessage != null
            ? buildErrorPage()
            : pages[selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_rounded),
            label: 'Mahasiswa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            label: 'Laporan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // =========================
  // HALAMAN BERANDA
  // =========================

  Widget buildHomePage() {
    final user = dashboardData?['user'] ?? {};
    final profile = user['profile'] ?? {};
    final statistics = dashboardData?['statistics'] ?? {};

    return RefreshIndicator(
      onRefresh: loadDashboard,
      color: primaryColor,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Selamat datang,',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 5),
          Text(
            user['name'] ?? 'Dosen',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Pantau perkembangan mahasiswa bimbinganmu.',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),

          const SizedBox(height: 24),

          // Kartu profil singkat dosen
          buildLecturerWelcomeCard(user, profile),

          const SizedBox(height: 25),

          const Text(
            'Ringkasan Monitoring',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),

          const SizedBox(height: 13),

          // Statistik mahasiswa
          buildStudentStatistic(statistics['total_students'] ?? 0),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: buildStatisticCard(
                  'Total Laporan',
                  statistics['total_logs'] ?? 0,
                  Icons.description_outlined,
                  primaryColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildStatisticCard(
                  'Terkirim',
                  statistics['submitted_logs'] ?? 0,
                  Icons.check_circle_outline,
                  const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildStatisticCard(
                  'Draft',
                  statistics['draft_logs'] ?? 0,
                  Icons.edit_note_rounded,
                  const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mahasiswa Bimbingan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedIndex = 1;
                  });
                },
                child: const Text('Lihat Semua'),
              ),
            ],
          ),

          const SizedBox(height: 5),

          buildStudentPreview(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildLecturerWelcomeCard(Map<String, dynamic> user, dynamic profile) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 53,
            height: 53,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['name'] ?? '-',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'NIDN: ${profile?['nidn'] ?? '-'}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  profile?['program_studi'] ?? '-',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStudentStatistic(dynamic value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.groups_rounded,
              color: primaryColor,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  'Total Mahasiswa Bimbingan',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatisticCard(
    String title,
    dynamic value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // =========================
  // HALAMAN MAHASISWA
  // =========================

  Widget buildStudentsPage() {
    final students = dashboardData?['students'] as List? ?? [];

    return RefreshIndicator(
      onRefresh: loadDashboard,
      color: primaryColor,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mahasiswa Bimbingan',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Daftar mahasiswa yang berada dalam bimbinganmu.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.groups_rounded, color: primaryColor, size: 26),
                const SizedBox(width: 12),
                Text(
                  '${students.length} Mahasiswa Terdaftar',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          if (students.isEmpty)
            buildEmptyState(
              Icons.people_outline,
              'Belum Ada Mahasiswa',
              'Mahasiswa bimbingan belum tersedia.',
            )
          else
            ...students.map((item) {
              return buildStudentCard(Map<String, dynamic>.from(item));
            }),
        ],
      ),
    );
  }

  Widget buildStudentCard(Map<String, dynamic> item) {
    final student = item['student'] ?? {};
    final profile = student['profile'] ?? {};
    final internship = item['internship'] ?? {};
    final statistics = item['statistics'] ?? {};

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: primaryColor,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student['name'] ?? '-',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIM: ${profile['nim'] ?? '-'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ],
          ),

          const SizedBox(height: 15),
          const Divider(height: 1),
          const SizedBox(height: 13),

          buildDetailRow(
            Icons.school_outlined,
            'Program Studi',
            profile['program_studi'] ?? '-',
          ),
          const SizedBox(height: 10),
          buildDetailRow(
            Icons.business_outlined,
            'Perusahaan',
            internship['company'] ?? '-',
          ),
          const SizedBox(height: 10),
          buildDetailRow(
            Icons.work_outline,
            'Program Magang',
            internship['name'] ?? '-',
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildMiniStatistic('Total', statistics['total_logs'] ?? 0),
                buildMiniStatistic('Draft', statistics['draft_logs'] ?? 0),
                buildMiniStatistic(
                  'Terkirim',
                  statistics['submitted_logs'] ?? 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDetailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 17),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget buildMiniStatistic(String title, dynamic value) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // =========================
  // HALAMAN LAPORAN
  // =========================

  Widget buildReportsPage() {
    return RefreshIndicator(
      onRefresh: loadDosenLogs,
      color: primaryColor,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Monitoring Laporan',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Daftar aktivitas mahasiswa yang telah dikirim.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 20),

          if (isLoadingLogs)
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(
                child: CircularProgressIndicator(color: primaryColor),
              ),
            )
          else if (logsErrorMessage != null)
            buildEmptyState(
              Icons.cloud_off_rounded,
              'Gagal Memuat Laporan',
              logsErrorMessage!,
            )
          else if (dosenLogs.isEmpty)
            buildEmptyState(
              Icons.description_outlined,
              'Belum Ada Laporan',
              'Laporan aktivitas mahasiswa yang sudah dikirim akan muncul di sini.',
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    color: primaryColor,
                    size: 25,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${dosenLogs.length} Laporan Terkirim',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1D4ED8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            ...dosenLogs.map((item) {
              final log = Map<String, dynamic>.from(item);
              return buildDosenLogCard(log);
            }),
          ],
        ],
      ),
    );
  }

  // Kartu laporan aktivitas mahasiswa
  Widget buildDosenLogCard(Map<String, dynamic> log) {
    final assignment = log['assignment'] ?? {};
    final student = assignment['student'] ?? {};
    final profile = student['student_profile'] ?? {};

    final date = log['activity_date']?.toString() ?? '-';
    final comments = log['comments'] as List? ?? [];
    final hasComments = comments.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Terkirim',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                date.length >= 10 ? date.substring(0, 10) : date,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Text(
            log['title'] ?? '-',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(Icons.person_outline, size: 17, color: primaryColor),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  student['name'] ?? '-',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),

          Row(
            children: [
              const Icon(Icons.badge_outlined, size: 17, color: primaryColor),
              const SizedBox(width: 7),
              Text(
                'NIM: ${profile['nim'] ?? '-'}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Icon(
                hasComments
                    ? Icons.check_circle_outline
                    : Icons.chat_bubble_outline,
                size: 16,
                color: hasComments
                    ? const Color(0xFF16A34A)
                    : const Color(0xFFD97706),
              ),
              const SizedBox(width: 7),
              Text(
                hasComments
                    ? 'Sudah dikomentari (${comments.length})'
                    : 'Belum dikomentari',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: hasComments
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFD97706),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                final logId = int.tryParse(log['id'].toString());

                if (logId == null) return;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DosenLogDetailPage(logId: logId),
                  ),
                );
              },
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text('Lihat Detail Laporan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: const BorderSide(color: primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildReportSummary(
    String title,
    dynamic value,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
          ),
        ],
      ),
    );
  }

  // =========================
  // HALAMAN PROFIL
  // =========================

  Widget buildProfilePage() {
    final user = dashboardData?['user'] ?? {};
    final profile = user['profile'] ?? {};

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profil Dosen',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 22),

        Center(
          child: Column(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: primaryColor,
                  size: 52,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                user['name'] ?? '-',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Dosen Pembimbing',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              buildProfileRow('Nama', user['name'] ?? '-'),
              buildProfileRow('NIDN', profile['nidn'] ?? '-'),
              buildProfileRow('Email', user['email'] ?? '-'),
              buildProfileRow('Program Studi', profile['program_studi'] ?? '-'),
              buildProfileRow(
                'Fakultas',
                profile['fakultas'] ?? '-',
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildProfileRow(String title, String value, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 105,
                child: Text(
                  title,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (!isLast)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Divider(height: 1),
            ),
        ],
      ),
    );
  }

  // =========================
  // KOMPONEN UMUM
  // =========================

  Widget buildEmptyState(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.grey.shade400, size: 48),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget buildStudentPreview() {
    final students = dashboardData?['students'] as List? ?? [];

    if (students.isEmpty) {
      return buildEmptyState(
        Icons.people_outline,
        'Belum Ada Mahasiswa',
        'Mahasiswa bimbingan belum tersedia.',
      );
    }

    return Column(
      children: students.take(2).map((item) {
        final student = item['student'] ?? {};
        final profile = student['profile'] ?? {};

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFEFF6FF),
                child: Icon(Icons.person, color: primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student['name'] ?? '-',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIM: ${profile['nim'] ?? '-'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget buildErrorPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 55, color: Colors.grey),
            const SizedBox(height: 15),
            const Text(
              'Gagal Memuat Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: loadDashboard,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
