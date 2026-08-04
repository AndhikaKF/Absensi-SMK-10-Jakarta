import 'dart:async';
import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/mlkit_utils.dart';

class FaceRegisterController extends GetxController {
  final ApiService _apiService = ApiService();

  CameraController? cameraController;
  var isCameraInitialized = false.obs;
  var isLoading = false.obs;
  var isFaceDetected = false.obs;
  var instructionMessage = 'Arahkan wajah anda ke kamera'.obs;
  var registrationStep = 0.obs; // 0=idle, 1=processing, 2=success, 3=fail

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: false,
      enableClassification: false,
      enableTracking: true,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  bool _isProcessingImage = false;
  Timer? _faceCheckTimer;

  @override
  void onInit() {
    super.onInit();
    _checkAlreadyRegistered();
  }

  /// Cek apakah siswa sudah melakukan registrasi wajah sebelumnya.
  /// Jika sudah, langsung redirect ke dashboard.
  Future<void> _checkAlreadyRegistered() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final faceRegistered = prefs.getBool('face_registered') ?? false;
      if (faceRegistered) {
        // Verifikasi ke server untuk memastikan
        final response = await _apiService.get('/api/profile');
        final serverRegistered =
            response.statusCode == 200 &&
            response.data['success'] == true &&
            (response.data['data']['face_registered'] ?? false) == true;
        if (serverRegistered) {
          Get.snackbar(
            'Info',
            'Wajah kamu sudah terdaftar. Tidak perlu mendaftar ulang.',
            backgroundColor: const Color(0xFF1A7A3C),
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
            duration: const Duration(seconds: 3),
          );
          await Future.delayed(const Duration(milliseconds: 500));
          Get.offAllNamed('/dashboard');
          return;
        }
      }
    } catch (_) {
      // Lanjutkan ke halaman registrasi jika pengecekan gagal
    }
    initCamera();
  }

  Future<void> initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        instructionMessage.value = 'Kamera tidak ditemukan';
        return;
      }
      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await cameraController!.initialize();
      isCameraInitialized.value = true;
      instructionMessage.value = 'Arahkan wajah anda ke kamera';
      cameraController!.startImageStream(_processCameraImage);
    } catch (e) {
      instructionMessage.value = 'Error kamera: $e';
    }
  }

  /// Memilih wajah terdekat dari kamera (ukuran area terbesar)
  /// dan memastikan wajah dalam pose tampak depan penuh (full face).
  Face? _getBestFrontalFace(List<Face> faces) {
    if (faces.isEmpty) return null;

    // Sort berdasarkan area bounding box terbesar (wajah paling dekat kamera)
    faces.sort((a, b) {
      final areaA = a.boundingBox.width * a.boundingBox.height;
      final areaB = b.boundingBox.width * b.boundingBox.height;
      return areaB.compareTo(areaA);
    });

    final largestFace = faces.first;

    // Cek sudut rotasi/orientasi wajah (Yaw = geleng kiri/kanan, Pitch = tengadah/menunduk, Roll = miring)
    final yaw = largestFace.headEulerAngleY ?? 0.0;
    final pitch = largestFace.headEulerAngleX ?? 0.0;
    final roll = largestFace.headEulerAngleZ ?? 0.0;

    // Batas toleransi pose lurus tampak depan:
    // Yaw max 16 derajat, Pitch max 18 derajat, Roll max 18 derajat
    if (yaw.abs() > 16.0 || pitch.abs() > 18.0 || roll.abs() > 18.0) {
      return null; // Wajah tampak samping/miring, ditolak
    }

    return largestFace;
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessingImage || isLoading.value) return;
    _isProcessingImage = true;
    try {
      final inputImage = MLKitUtils.inputImageFromCameraImage(image, cameraController!);
      if (inputImage == null) {
        _isProcessingImage = false;
        return;
      }
      final faces = await _faceDetector.processImage(inputImage);
      if (faces.isEmpty) {
        isFaceDetected.value = false;
        instructionMessage.value = 'Arahkan wajah anda ke kamera';
      } else {
        final bestFace = _getBestFrontalFace(faces);
        if (bestFace != null) {
          isFaceDetected.value = true;
          instructionMessage.value = 'Wajah terdeteksi — siap diambil!';
        } else {
          isFaceDetected.value = false;
          instructionMessage.value = 'Tatap lurus ke depan (bukan miring/samping)';
        }
      }
    } catch (_) {
      // silent fail
    }
    _isProcessingImage = false;
  }

  /// Dipanggil saat siswa menekan tombol "Simpan Wajah"
  Future<void> registerFace() async {
    if (isLoading.value) return;

    if (!isFaceDetected.value) {
      Get.snackbar(
        'Wajah Tidak Valid',
        'Posisikan wajah menghadap lurus ke depan kamera (tampak depan penuh).',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    try {
      isLoading.value = true;
      registrationStep.value = 1;
      instructionMessage.value = 'Mengambil foto...';

      if (cameraController != null && cameraController!.value.isStreamingImages) {
        await cameraController!.stopImageStream();
      }
      final picture = await cameraController!.takePicture();

      instructionMessage.value = 'Mengirim data ke server...';

      final formData = FormData.fromMap({
        'face_image': await MultipartFile.fromFile(picture.path, filename: 'face.jpg'),
      });

      final response = await _apiService.post('/api/students/face-register', data: formData);

      if (response.statusCode == 200 && response.data['success'] == true) {
        // Simpan status face_registered ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('face_registered', true);

        registrationStep.value = 2;
        instructionMessage.value = 'Wajah berhasil disimpan!';
        await Future.delayed(const Duration(milliseconds: 800));
        Get.defaultDialog(
          title: 'Registrasi Berhasil!',
          titleStyle: const TextStyle(
            color: Color(0xFF1A7A3C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
          middleText:
              'Data wajah kamu telah tersimpan di sistem.\nSekarang kamu bisa menggunakan Scan Wajah untuk absen setiap hari.',
          middleTextStyle: const TextStyle(color: Color(0xFF444444), fontSize: 13, height: 1.5),
          backgroundColor: Colors.white,
          barrierDismissible: false,
          confirm: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A7A3C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            onPressed: () {
              Get.back();
              Get.offAllNamed('/dashboard');
            },
            child: const Text('Masuk Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        );
      } else {
        _handleFailure(response.data['message'] ?? 'Gagal menyimpan wajah');
      }
    } catch (e) {
      String msg = 'Gagal mendaftarkan wajah';
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        final serverMsg = e.response?.data is Map
            ? (e.response?.data['message'] as String?)
            : null;
        if (statusCode == 409) {
          // Sudah terdaftar atau wajah dipakai akun lain — redirect ke dashboard
          msg = serverMsg ?? 'Wajah sudah terdaftar. Tidak perlu mendaftar ulang.';
          _handleFailure(msg);
          // Jika sudah terdaftar di akun sendiri, redirect ke dashboard setelah delay
          if (serverMsg != null && serverMsg.contains('sudah terdaftar sebelumnya')) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('face_registered', true);
            await Future.delayed(const Duration(seconds: 3));
            Get.offAllNamed('/dashboard');
          }
          return;
        }
        msg = serverMsg ?? e.message ?? msg;
      }
      _handleFailure(msg);
    } finally {
      isLoading.value = false;
    }
  }

  void _handleFailure(String message) {
    registrationStep.value = 3;
    Get.snackbar(
      'Gagal',
      message,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 4),
    );
    Future.delayed(const Duration(seconds: 1), () {
      registrationStep.value = 0;
      instructionMessage.value = 'Arahkan wajah anda ke kamera';
      if (cameraController != null && cameraController!.value.isInitialized) {
        cameraController!.startImageStream(_processCameraImage);
      }
    });
  }

  @override
  void onClose() {
    _faceCheckTimer?.cancel();
    _faceDetector.close();
    if (cameraController != null && cameraController!.value.isStreamingImages) {
      cameraController!.stopImageStream();
    }
    cameraController?.dispose();
    super.onClose();
  }
}
