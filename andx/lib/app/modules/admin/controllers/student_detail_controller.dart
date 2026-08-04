import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/providers/api_service.dart';

class StudentDetailController extends GetxController {
  final ApiService _api = ApiService();

  late Map<String, dynamic> student;
  var isLoading = false.obs;
  var isLeaveLoading = false.obs;
  
  // Attendance recap data
  var attendanceHistory = <Map<String, dynamic>>[].obs;
  var totalHadir = 0.obs;
  var totalAlfa = 0.obs;
  var totalIzin = 0.obs;
  var totalSakit = 0.obs;
  var attendancePercentage = 0.0.obs;

  // Leave requests data
  var leaveRequests = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      student = Map<String, dynamic>.from(Get.arguments);
      loadStudentRecap();
      loadStudentLeaveRequests();
    }
  }

  Future<void> loadStudentRecap() async {
    isLoading.value = true;
    try {
      final studentId = student['id'];
      final response = await _api.get('/api/reports/student-recap/$studentId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List<dynamic>? ?? [];
        attendanceHistory.value = list.map((e) => Map<String, dynamic>.from(e)).toList();
        
        // Calculate statistics
        int hadir = 0;
        int alfa = 0;
        int izin = 0;
        int sakit = 0;

        for (var rec in attendanceHistory) {
          final status = (rec['status'] as String? ?? 'alfa').toLowerCase();
          if (status == 'hadir' || status == 'hadir pulang') {
            hadir++;
          } else if (status == 'alfa') {
            alfa++;
          } else if (status == 'izin') {
            izin++;
          } else if (status == 'sakit') {
            sakit++;
          }
        }

        totalHadir.value = hadir;
        totalAlfa.value = alfa;
        totalIzin.value = izin;
        totalSakit.value = sakit;

        int totalDays = hadir + alfa + izin + sakit;
        if (totalDays > 0) {
          attendancePercentage.value = (hadir / totalDays) * 100.0;
        } else {
          attendancePercentage.value = 0.0;
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat rekap absensi: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadStudentLeaveRequests() async {
    isLeaveLoading.value = true;
    try {
      final studentId = student['id'];
      final response = await _api.get('/api/leave-requests/student/$studentId');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List<dynamic>? ?? [];
        leaveRequests.value = list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat permohonan izin: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLeaveLoading.value = false;
    }
  }

  Future<void> approveLeaveRequest(String id) async {
    try {
      final response = await _api.patch('/api/leave-requests/$id/status', data: {'status': 'approved'});
      if (response.statusCode == 200) {
        Get.snackbar('Berhasil', 'Permohonan izin disetujui.',
            backgroundColor: Colors.green, colorText: Colors.white);
        loadStudentLeaveRequests();
        loadStudentRecap(); // Reload recap to update stats
      } else {
        Get.snackbar('Gagal', response.data['message'] ?? 'Gagal memproses permohonan.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyetujui: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> rejectLeaveRequest(String id) async {
    try {
      final response = await _api.patch('/api/leave-requests/$id/status', data: {'status': 'rejected'});
      if (response.statusCode == 200) {
        Get.snackbar('Berhasil', 'Permohonan izin ditolak.',
            backgroundColor: Colors.orange, colorText: Colors.white);
        loadStudentLeaveRequests();
        loadStudentRecap(); // Reload recap to update stats
      } else {
        Get.snackbar('Gagal', response.data['message'] ?? 'Gagal memproses permohonan.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal menolak: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}
