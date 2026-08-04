import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/api_service.dart';

class LeaveRequestController extends GetxController {
  final ApiService _api = ApiService();
  
  var isLoading = false.obs;
  var selectedType = 'Izin'.obs; // Izin / Sakit
  
  final reasonCtrl = TextEditingController();
  var selectedFile = Rxn<XFile>();

  @override
  void onClose() {
    reasonCtrl.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      selectedFile.value = file;
    }
  }

  Future<void> submitRequest() async {
    if (isLoading.value) return;

    if (reasonCtrl.text.trim().isEmpty) {
      Get.snackbar(
        "Form Belum Lengkap",
        "Mohon tuliskan alasan pengajuan izin/sakit.",
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    try {
      isLoading.value = true;
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

      final fields = {
        'type': selectedType.value.toLowerCase(),
        'start_date': todayStr,
        'end_date': todayStr,
        'reason': reasonCtrl.text.trim(),
      };

      FormData formData;
      if (selectedFile.value != null) {
        formData = await _api.buildFormData(
          fields: fields,
          fileField: 'attachment',
          filePath: selectedFile.value!.path,
          fileName: selectedFile.value!.name,
        );
      } else {
        formData = FormData.fromMap(fields);
      }

      final response = await _api.postFormData('/api/leave-requests', formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.defaultDialog(
          title: "Berhasil",
          titleStyle: const TextStyle(color: Color(0xFF009688), fontWeight: FontWeight.bold),
          middleText: "Pengajuan ${selectedType.value} berhasil dikirim dan telah diteruskan ke Admin.",
          backgroundColor: Colors.white,
          barrierDismissible: false,
          confirm: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF009688),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Get.back(); // tutup dialog
              Get.back(); // kembali ke halaman sebelumnya
            },
            child: const Text("Tutup", style: TextStyle(color: Colors.white)),
          )
        );
      } else {
        Get.snackbar(
          "Gagal",
          response.data['message'] ?? 'Gagal mengirim pengajuan',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
      }
    } catch (e) {
      if (e is DioException) {
        Get.snackbar(
          "Gagal",
          e.response?.data['message'] ?? e.message ?? 'Terjadi kesalahan jaringan',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
      } else {
        Get.snackbar(
          "Error",
          "Terjadi kesalahan: $e",
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
}
