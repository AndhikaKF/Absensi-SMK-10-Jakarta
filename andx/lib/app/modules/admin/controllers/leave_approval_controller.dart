import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/providers/api_service.dart';

class LeaveApprovalController extends GetxController {
  final ApiService _api = ApiService();
  var isLoading = false.obs;
  var pendingRequests = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchPendingRequests();
  }

  Future<void> fetchPendingRequests() async {
    try {
      isLoading.value = true;
      final response = await _api.get('/api/leave-requests/pending');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        pendingRequests.value = data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat pengajuan izin: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      isLoading.value = true;
      final response = await _api.patch('/api/leave-requests/$id/status', data: {
        'status': status
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        Get.snackbar(
          'Berhasil',
          'Pengajuan berhasil di-$status.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        fetchPendingRequests(); // Reload data
      } else {
        Get.snackbar(
          'Gagal',
          response.data['message'] ?? 'Gagal mengubah status',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }
}
