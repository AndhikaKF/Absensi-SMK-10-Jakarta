import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/providers/api_service.dart';

class ClassDetailController extends GetxController {
  final ApiService _api = ApiService();

  late String className;
  late String grade;
  late String major;

  var isLoading = false.obs;
  var isLeaveLoading = false.obs;
  var isHarian = true.obs;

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

  // Today's leave requests
  var todayLeaveList = <Map<String, dynamic>>[].obs;

  final List<String> months = const [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      grade = args['grade'] ?? '';
      major = args['major'] ?? '';
      className = '$grade $major';
    }
    loadDailySummary();
    loadTodayLeave();
  }

  Future<void> loadDailySummary() async {
    isLoading.value = true;
    try {
      final dateStr =
          '${selectedDate.value.year}-${selectedDate.value.month.toString().padLeft(2, '0')}-${selectedDate.value.day.toString().padLeft(2, '0')}';

      final response = await _api.get('/api/reports/daily', queryParameters: {
        'class': className,
        'date': dateStr,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final stats = data['stats'];
        final list = data['students'] as List<dynamic>? ?? [];

        dailyStudentList.value =
            list.map((e) => Map<String, dynamic>.from(e)).toList();
        totalStudentsCount.value = list.length;
        totalHadirCount.value = stats['hadir'] ?? 0;
        totalIzinCount.value = stats['izin'] ?? 0;
        totalSakitCount.value = stats['sakit'] ?? 0;
        totalAlfaCount.value = stats['alfa'] ?? 0;
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat absensi: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMonthlyRecap() async {
    isLoading.value = true;
    try {
      final response =
          await _api.get('/api/reports/class-monthly-recap', queryParameters: {
        'classPrefix': className,
        'year': selectedYear.value,
        'month': selectedMonth.value,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List<dynamic>? ?? [];
        monthlyStudentList.value =
            list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat rekap bulanan: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadTodayLeave() async {
    isLeaveLoading.value = true;
    try {
      final response = await _api.get('/api/leave-requests/pending',
          queryParameters: {'classPrefix': className});
      if (response.statusCode == 200 && response.data['success'] == true) {
        final list = response.data['data'] as List<dynamic>? ?? [];
        todayLeaveList.value =
            list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat izin: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLeaveLoading.value = false;
    }
  }

  void onToggleView(bool harian) {
    isHarian.value = harian;
    if (harian) {
      loadDailySummary();
    } else {
      loadMonthlyRecap();
    }
  }

  Future<void> approveLeaveRequest(String id) async {
    try {
      final response = await _api
          .patch('/api/leave-requests/$id/status', data: {'status': 'approved'});
      if (response.statusCode == 200) {
        Get.snackbar('Berhasil', 'Permohonan izin disetujui.',
            backgroundColor: Colors.green, colorText: Colors.white);
        loadTodayLeave();
      } else {
        Get.snackbar('Gagal', response.data['message'] ?? 'Gagal memproses.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal menyetujui: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> rejectLeaveRequest(String id) async {
    try {
      final response = await _api
          .patch('/api/leave-requests/$id/status', data: {'status': 'rejected'});
      if (response.statusCode == 200) {
        Get.snackbar('Berhasil', 'Permohonan izin ditolak.',
            backgroundColor: Colors.orange, colorText: Colors.white);
        loadTodayLeave();
      } else {
        Get.snackbar('Gagal', response.data['message'] ?? 'Gagal memproses.',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal menolak: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}
