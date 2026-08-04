import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../../data/providers/api_service.dart';

class NotificationSettingsController extends GetxController {
  final ApiService _api = ApiService();

  var isLoading = true.obs;
  var isSaving = false.obs;

  final formKey = GlobalKey<FormState>();

  final morningStartCtrl = TextEditingController();
  final morningEndCtrl = TextEditingController();
  final eveningStartCtrl = TextEditingController();
  final eveningEndCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchSettings();
  }

  Future<void> fetchSettings() async {
    try {
      isLoading.value = true;
      final response = await _api.get('/api/settings/notification');
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        morningStartCtrl.text = data['morning_start'] ?? '05:30';
        morningEndCtrl.text = data['morning_end'] ?? '06:30';
        eveningStartCtrl.text = data['evening_start'] ?? '16:00';
        eveningEndCtrl.text = data['evening_end'] ?? '17:00';
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Gagal memuat pengaturan notifikasi.",
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String? validateTimeFormat(String? value) {
    if (value == null || value.isEmpty) {
      return 'Tidak boleh kosong';
    }
    final regex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');
    if (!regex.hasMatch(value)) {
      return 'Format HH:MM';
    }
    return null;
  }

  Future<void> updateSettings() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    try {
      isSaving.value = true;
      
      final data = {
        'morning_start': morningStartCtrl.text,
        'morning_end': morningEndCtrl.text,
        'evening_start': eveningStartCtrl.text,
        'evening_end': eveningEndCtrl.text,
      };

      final response = await _api.post('/api/settings/notification', data: data);

      if (response.statusCode == 200 && response.data['success'] == true) {
        Get.snackbar(
          "Berhasil",
          "Pengaturan notifikasi berhasil disimpan.",
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.9),
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      } else {
        throw Exception("Gagal menyimpan");
      }
    } catch (e) {
      String msg = "Gagal menyimpan pengaturan.";
      if (e is DioException) {
        msg = e.response?.data['message'] ?? msg;
      }
      Get.snackbar(
        "Error",
        msg,
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    morningStartCtrl.dispose();
    morningEndCtrl.dispose();
    eveningStartCtrl.dispose();
    eveningEndCtrl.dispose();
    super.onClose();
  }
}
