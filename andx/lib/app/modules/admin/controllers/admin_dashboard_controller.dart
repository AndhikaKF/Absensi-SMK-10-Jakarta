import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/notification_service.dart';

class AdminDashboardController extends GetxController {
  final ApiService _api = ApiService();
  final NotificationService _notifService = NotificationService();

  var isLoading = false.obs;
  var systemActive = true.obs;
  var systemInactiveReason = ''.obs;
  var isWeekend = false.obs;

  // Toggle state
  var isHarian = true.obs;

  // Grade and Major dropdown states
  var selectedGrade = ''.obs;
  var selectedMajor = ''.obs;

  // Daily recap states
  var selectedDate = DateTime.now().obs;
  var dailyStudentList = <Map<String, dynamic>>[].obs;
  var totalStudentsCount = 0.obs;
  var totalHadirCount = 0.obs;
  var totalIzinCount = 0.obs;
  var totalSakitCount = 0.obs;
  var totalAlfaCount = 0.obs;
  var searchQuery = ''.obs;
  var selectedStatusFilter = 'Semua'.obs;

  // Monthly recap states
  var selectedMonth = (DateTime.now().month).obs;
  var selectedYear = (DateTime.now().year).obs;
  var monthlyStudentList = <Map<String, dynamic>>[].obs;

  final reasonCtrl = TextEditingController();

  final List<String> grades = const ['X', 'XI', 'XII'];
  final List<String> majors = const [
    'Rekayasa Perangkat Lunak',
    'Bisnis Digital',
    'Bisnis Retail',
    'Akuntansi',
    'Management Perkantoran',
    'Management Logistik'
  ];

  final List<String> months = const [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  void onInit() {
    super.onInit();
    loadSystemStatus();
  }

  Future<void> loadSystemStatus() async {
    try {
      final response = await _api.get('/api/settings/status');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        systemActive.value = data['is_active'] ?? true;
        systemInactiveReason.value = data['inactive_reason'] ?? '';
        isWeekend.value = data['is_weekend'] ?? false;
      }
    } catch (e) {
      // silent
    }
  }

  Future<void> toggleSystemStatus({required bool activate, String reason = ''}) async {
    isLoading.value = true;
    try {
      final response = await _api.post('/api/settings/status', data: {
        'is_active': activate,
        'inactive_reason': activate ? '' : reason,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        systemActive.value = activate;
        systemInactiveReason.value = activate ? '' : reason;

        if (!activate) {
          // Batalkan semua notifikasi jika sistem dinonaktifkan
          await _notifService.cancelAllNotifications();
        }

        Get.snackbar(
          activate ? 'Sistem Aktif' : 'Sistem Dinonaktifkan',
          activate
              ? 'Sistem absensi telah diaktifkan.'
              : 'Sistem absensi telah dinonaktifkan. Alasan: $reason',
          backgroundColor: activate ? Colors.green : Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengubah status sistem: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  void onClassChanged() {
    if (selectedGrade.value.isNotEmpty && selectedMajor.value.isNotEmpty) {
      final gradeVal = selectedGrade.value;
      final majorVal = selectedMajor.value;
      
      // Reset dropdown values so user can choose again next time
      selectedGrade.value = '';
      selectedMajor.value = '';
      
      Get.toNamed('/admin-class-detail', arguments: {
        'grade': gradeVal,
        'major': majorVal,
      });
    }
  }

  Future<void> loadDailySummary() async {
    if (selectedGrade.value.isEmpty || selectedMajor.value.isEmpty) return;

    isLoading.value = true;
    try {
      final className = "${selectedGrade.value} ${selectedMajor.value}";
      final dateStr = "${selectedDate.value.year}-${selectedDate.value.month.toString().padLeft(2, '0')}-${selectedDate.value.day.toString().padLeft(2, '0')}";

      final response = await _api.get('/api/reports/daily', queryParameters: {
        'class': className,
        'date': dateStr,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final stats = data['stats'];
        final list = data['students'] as List<dynamic>? ?? [];

        dailyStudentList.value = list.map((e) => Map<String, dynamic>.from(e)).toList();
        totalStudentsCount.value = list.length;
        totalHadirCount.value = stats['hadir'] ?? 0;
        totalIzinCount.value = stats['izin'] ?? 0;
        totalSakitCount.value = stats['sakit'] ?? 0;
        totalAlfaCount.value = stats['alfa'] ?? 0;
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat absensi harian: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMonthlyRecap() async {
    if (selectedGrade.value.isEmpty || selectedMajor.value.isEmpty) return;

    isLoading.value = true;
    try {
      final className = "${selectedGrade.value} ${selectedMajor.value}";
      final response = await _api.get('/api/reports/class-monthly-recap', queryParameters: {
        'classPrefix': className,
        'year': selectedYear.value,
        'month': selectedMonth.value,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List<dynamic>? ?? [];
        monthlyStudentList.value = list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat rekap bulanan: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _notifService.cancelAllNotifications();
    Get.offAllNamed('/admin-login');
  }

  @override
  void onClose() {
    reasonCtrl.dispose();
    super.onClose();
  }
}
