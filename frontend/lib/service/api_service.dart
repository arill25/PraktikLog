import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Proses login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('token', data['token']);
        await prefs.setString('role', data['user']['role']);
        await prefs.setString('name', data['user']['name']);
        await prefs.setString('email', data['user']['email']);

        return {
          'success': true,
          'message': data['message'],
          'user': data['user'],
        };
      }

      return {
        'success': false,
        'message':
            data['message'] ?? 'Login gagal. Periksa email dan password.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }

  // Mengambil token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Mengambil role
  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  // Mengambil data dashboard berdasarkan endpoint
  static Future<Map<String, dynamic>> getDashboard(String endpoint) async {
    try {
      final token = await getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan. Silakan login kembali.',
        };
      }

      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil data dashboard.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat mengambil data dashboard: $e',
      };
    }
  }

  // Dashboard mahasiswa
  static Future<Map<String, dynamic>> getMahasiswaDashboard() {
    return getDashboard('mahasiswa/dashboard');
  }

  // Dashboard dosen
  static Future<Map<String, dynamic>> getDosenDashboard() {
    return getDashboard('dosen/dashboard');
  }

  // Proses logout
  static Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } catch (_) {
        // Token tetap dihapus meskipun server tidak dapat dihubungi.
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Mengambil riwayat laporan mahasiswa
  static Future<Map<String, dynamic>> getMahasiswaLogs() async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/logs'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil riwayat laporan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Membuat laporan aktivitas beserta lampirannya
  static Future<Map<String, dynamic>> createDailyLog({
    required String activityDate,
    required String title,
    required String description,
    required String startTime,
    required String endTime,
    required String status,
    List<PlatformFile> attachments = const [],
  }) async {
    try {
      final token = await getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan. Silakan login kembali.',
        };
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/mahasiswa/logs'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      // Data laporan
      request.fields.addAll({
        'activity_date': activityDate,
        'title': title,
        'description': description,
        'start_time': startTime,
        'end_time': endTime,
        'status': status,
      });

      // Lampiran aktivitas

      for (final file in attachments) {
        final bytes = await file.readAsBytes();

        request.files.add(
          http.MultipartFile.fromBytes(
            'attachments[]',
            bytes,
            filename: file.name,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal menyimpan laporan.',
        'errors': data['errors'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }

  // Mengambil detail laporan
  static Future<Map<String, dynamic>> getDailyLog(int id) async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/mahasiswa/logs/$id'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil detail laporan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Memperbarui laporan draft beserta lampirannya
  static Future<Map<String, dynamic>> updateDailyLog({
    required int id,
    required String activityDate,
    required String title,
    required String description,
    required String startTime,
    required String endTime,
    required String status,
    List<PlatformFile> attachments = const [],
    List<int> removeAttachmentIds = const [],
  }) async {
    try {
      final token = await getToken();

      if (token == null) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan. Silakan login kembali.',
        };
      }

      // Gunakan POST dengan method spoofing agar multipart terbaca Laravel.
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/mahasiswa/logs/$id'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      request.fields.addAll({
        '_method': 'PUT',
        'activity_date': activityDate,
        'title': title,
        'description': description,
        'start_time': startTime,
        'end_time': endTime,
        'status': status,
      });

      // ID lampiran lama yang ingin dihapus.
      for (int i = 0; i < removeAttachmentIds.length; i++) {
        request.fields['remove_attachment_ids[$i]'] = removeAttachmentIds[i]
            .toString();
      }

      // File lampiran baru.
      for (final file in attachments) {
        final bytes = await file.readAsBytes();

        request.files.add(
          http.MultipartFile.fromBytes(
            'attachments[]',
            bytes,
            filename: file.name,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal memperbarui laporan.',
        'errors': data['errors'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server: $e',
      };
    }
  }

  // Mengambil seluruh laporan terkirim mahasiswa bimbingan dosen
  static Future<Map<String, dynamic>> getDosenLogs() async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/dosen/logs'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil laporan dosen.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Mengambil detail laporan mahasiswa
  static Future<Map<String, dynamic>> getDosenLogDetail(int id) async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse('$baseUrl/dosen/logs/$id'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil detail laporan.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Mengirim komentar dosen pada laporan
  static Future<Map<String, dynamic>> sendDosenComment({
    required int logId,
    required String comment,
  }) async {
    try {
      final token = await getToken();

      final response = await http.post(
        Uri.parse('$baseUrl/dosen/logs/$logId/comments'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'comment': comment}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return data;
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengirim komentar.',
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
