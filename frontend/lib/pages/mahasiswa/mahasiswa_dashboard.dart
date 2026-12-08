import 'package:flutter/material.dart';

import '../../service/api_service.dart';
import 'aktivitas_page.dart';
import 'riwayat_page.dart';

class MahasiswaDashboardPage extends StatefulWidget {
  const MahasiswaDashboardPage({super.key});

  @override
  State<MahasiswaDashboardPage> createState() => _MahasiswaDashboardPageState();
}

class _MahasiswaDashboardPageState extends State<MahasiswaDashboardPage> {
  Map<String, dynamic>? dashboardData;

  bool isLoading = true;
  String? errorMessage;

  int selectedIndex = 0;

  static const Color primaryColor = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result = await ApiService.getMahasiswaDashboard();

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

  Future<void> handleLogout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHomePage(),
      AktivitasPage(onLogSaved: loadDashboard),
      const RiwayatPage(),
      buildComingSoonPage(
        Icons.person_outline_rounded,
        'Profil Saya',
        'Informasi lengkap profil mahasiswa akan tersedia di sini.',
      ),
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
            icon: Icon(Icons.edit_note_rounded),
            label: 'Aktivitas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // Halaman utama mahasiswa
  Widget buildHomePage() {
    final user = dashboardData?['user'] ?? {};
    final profile = user['profile'] ?? {};
    final assignment = dashboardData?['assignment'];
    final statistics = dashboardData?['statistics'] ?? {};

    final internship = assignment?['internship'] ?? {};
    final company = internship['company'] ?? {};
    final lecturer = assignment?['lecturer'] ?? {};
    final lecturerProfile = lecturer['profile'] ?? {};

    return RefreshIndicator(
      onRefresh: loadDashboard,
      color: primaryColor,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Sapaan pengguna
          Text(
            'Selamat datang,',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),

          const SizedBox(height: 5),

          Text(
            user['name'] ?? 'Mahasiswa',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Pantau kegiatan magangmu di sini.',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),

          const SizedBox(height: 24),

          // Kartu informasi magang
          if (assignment != null)
            buildInternshipCard(internship, company)
          else
            buildEmptyAssignmentCard(),

          const SizedBox(height: 25),

          // Statistik laporan
          const Text(
            'Ringkasan Aktivitas',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: buildStatisticCard(
                  'Total',
                  statistics['total_logs'] ?? 0,
                  Icons.description_outlined,
                  const Color(0xFF2563EB),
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
              const SizedBox(width: 10),
              Expanded(
                child: buildStatisticCard(
                  'Terkirim',
                  statistics['submitted_logs'] ?? 0,
                  Icons.check_circle_outline,
                  const Color(0xFF10B981),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // Informasi dosen
          const Text(
            'Dosen Pembimbing',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),

          const SizedBox(height: 13),

          if (lecturer.isNotEmpty)
            buildLecturerCard(lecturer, lecturerProfile)
          else
            buildInfoCard(Icons.person_outline, 'Belum ada dosen pembimbing.'),

          const SizedBox(height: 25),

          // Informasi profil mahasiswa
          const Text(
            'Informasi Mahasiswa',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),

          const SizedBox(height: 13),

          buildProfileCard(user, profile),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Kartu informasi program magang
  Widget buildInternshipCard(Map<String, dynamic> internship, dynamic company) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.work_outline_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                'PROGRAM MAGANG AKTIF',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Text(
            internship['name'] ?? '-',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 7),

          Row(
            children: [
              const Icon(
                Icons.business_outlined,
                color: Colors.white70,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  company?['name'] ?? '-',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Divider(color: Colors.white30),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: buildDateInfo(
                  'Tanggal Mulai',
                  formatDate(internship['start_date']),
                ),
              ),
              Expanded(
                child: buildDateInfo(
                  'Tanggal Selesai',
                  formatDate(internship['end_date']),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildDateInfo(String title, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 5),
        Text(
          date,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Kartu statistik
  Widget buildStatisticCard(
    String title,
    dynamic value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // Kartu dosen pembimbing
  Widget buildLecturerCard(Map<String, dynamic> lecturer, dynamic profile) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: primaryColor,
              size: 27,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lecturer['name'] ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'NIDN: ${profile?['nidn'] ?? '-'}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                Text(
                  profile?['program_studi'] ?? '-',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Kartu profil mahasiswa
  Widget buildProfileCard(Map<String, dynamic> user, dynamic profile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          buildProfileRow('Nama', user['name'] ?? '-'),
          buildProfileRow('NIM', profile?['nim'] ?? '-'),
          buildProfileRow('Email', user['email'] ?? '-'),
          buildProfileRow('Program Studi', profile?['program_studi'] ?? '-'),
          buildProfileRow(
            'Fakultas',
            profile?['fakultas'] ?? '-',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget buildProfileRow(String title, String value, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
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

  Widget buildEmptyAssignmentCard() {
    return buildInfoCard(
      Icons.work_outline,
      'Informasi penempatan magang belum tersedia.',
    );
  }

  Widget buildInfoCard(IconData icon, String message) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryColor),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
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

  Widget buildComingSoonPage(IconData icon, String title, String description) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 65, color: primaryColor),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
