import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/providers/api_service.dart';

class LoginController extends GetxController {
  final ApiService _api = ApiService();
  final nameCtrl = TextEditingController();
  final nisCtrl = TextEditingController();
  final classCtrl = TextEditingController();
  final attendanceNumberCtrl = TextEditingController();

  var isLoading = false.obs;

  Future<void> loginSiswa() async {
    if (nameCtrl.text.isEmpty || nisCtrl.text.isEmpty ||
        classCtrl.text.isEmpty || attendanceNumberCtrl.text.isEmpty) {
      Get.snackbar('Error', 'Semua kolom harus diisi',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }
    isLoading.value = true;
    try {
      final response = await _api.post('/api/auth/login', data: {
        'name': nameCtrl.text.trim(),
        'nis': nisCtrl.text.trim(),
        'class': classCtrl.text.trim(),
        'attendance_number': int.tryParse(attendanceNumberCtrl.text.trim()) ?? 0,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final token = response.data['data']['token'];
        final user = response.data['data']['user'];
        final role = user != null ? (user['role'] ?? 'siswa') : 'siswa';
        final faceRegistered = user != null ? (user['face_registered'] ?? false) : false;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('role', role);
        await prefs.setBool('face_registered', faceRegistered);

        if (!faceRegistered) {
          // Belum registrasi wajah → arahkan ke halaman registrasi wajah
          Get.offAllNamed('/face-register');
        } else {
          // Sudah registrasi → langsung ke dashboard
          Get.offAllNamed('/dashboard');
        }
      } else {
        Get.snackbar('Gagal Login', response.data['message'] ?? 'Login gagal',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginGuru(String username, String password) async {
    isLoading.value = true;
    try {
      final response = await _api.post('/api/auth/login', data: {
        'nip': username.trim(),
        'password': password.trim(),
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final token = response.data['data']['token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('role', 'guru');

        Get.offAllNamed('/admin-dashboard');
      } else {
        Get.snackbar('Gagal Login', response.data['message'] ?? 'Login gagal',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    nisCtrl.dispose();
    classCtrl.dispose();
    attendanceNumberCtrl.dispose();
    super.onClose();
  }
}
