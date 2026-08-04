import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:geolocator/geolocator.dart';
import '../../../data/providers/api_service.dart';

class QrScanController extends GetxController with WidgetsBindingObserver {
  final ApiService _api = ApiService();
  var isProcessing = false.obs;
  var statusMessage = "Arahkan kamera ke QR Code Sekolah".obs;
  var cameraReady = false.obs;

  late MobileScannerController scannerController;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initScanner();
  }

  void _initScanner() {
    scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
      autoStart: false,
    );
  }

  @override
  void onReady() {
    super.onReady();
    startScanner();
  }

  Future<void> startScanner() async {
    cameraReady.value = false;
    int retries = 0;
    while (retries < 4) {
      try {
        await scannerController.stop();
      } catch (_) {}

      // Increasing delay to allow native camera hardware to be released by previous views
      await Future.delayed(Duration(milliseconds: 250 * (retries + 1)));

      try {
        await scannerController.start();
        cameraReady.value = true;
        debugPrint('[QrScan] Kamera berhasil dinyalakan (attempt ${retries + 1})');
        return;
      } catch (e) {
        retries++;
        debugPrint('[QrScan] Gagal start kamera (attempt $retries): $e');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        scannerController.stop();
        break;
      case AppLifecycleState.resumed:
        if (!isProcessing.value) {
          startScanner();
        }
        break;
      default:
        break;
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    scannerController.dispose();
    super.onClose();
  }

  Future<Position?> _getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> onDetect(BarcodeCapture capture) async {
    if (isProcessing.value) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    if (barcode.rawValue == null) return;

    isProcessing.value = true;
    await scannerController.stop();

    try {
      statusMessage.value = "Mendapatkan lokasi...";
      final position = await _getLocation();

      statusMessage.value = "Memverifikasi QR Code...";

      final Map<String, dynamic> data = {
        "qr_token": barcode.rawValue,
      };
      if (position != null) {
        data["latitude"] = position.latitude;
        data["longitude"] = position.longitude;
      }

      final response = await _api.post('/api/attendance/qr', data: data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.defaultDialog(
          title: "Berhasil ✅",
          titleStyle: const TextStyle(
              color: Color(0xFF1A7A3C), fontWeight: FontWeight.bold),
          middleText: response.data['message'] ?? 'Absensi QR berhasil!',
          backgroundColor: Colors.white,
          barrierDismissible: false,
          confirm: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A7A3C),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Get.back();
              Get.offAllNamed('/dashboard');
            },
            child: const Text("Tutup", style: TextStyle(color: Colors.white)),
          ),
        );
      } else {
        _handleFailure("Gagal: ${response.data['message']}");
      }
    } catch (e) {
      if (e is DioException) {
        _handleFailure(
            "Gagal absen QR: ${e.response?.data['message'] ?? e.message}");
      } else {
        _handleFailure("Terjadi kesalahan: $e");
      }
    }
  }

  void _handleFailure(String errorMessage) {
    Get.snackbar(
      "Gagal",
      errorMessage,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      snackPosition: SnackPosition.TOP,
    );
    Future.delayed(const Duration(seconds: 2), () {
      isProcessing.value = false;
      statusMessage.value = "Arahkan kamera ke QR Code Sekolah";
      startScanner();
    });
  }
}
