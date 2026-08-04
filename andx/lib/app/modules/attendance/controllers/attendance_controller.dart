import 'dart:async';
import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:geolocator/geolocator.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/mlkit_utils.dart';
import '../../dashboard/controllers/dashboard_controller.dart';

class AttendanceController extends GetxController {
  final ApiService _api = ApiService();

  CameraController? cameraController;
  var isCameraInitialized = false.obs;
  var isLoading = false.obs;
  
  var isWithinRange = false.obs;
  var locationText = "".obs;
  var currentPosition = Rxn<Position>();
  
  var isFaceDetected = false.obs;
  var instructionMessage = "Arahkan wajah anda".obs;

  double schoolLat = -6.0641867;
  double schoolLon = 106.5957947;
  double allowedRadius = 50.0;

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: false,
      enableClassification: true,
      enableTracking: true,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  bool _isProcessingImage = false;
  Timer? _timer;
  StreamSubscription<Position>? _positionStream;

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

  @override
  void onInit() {
    super.onInit();
    _fetchLocationConfig();
    initCamera();
    _startClockTimer();
    _startLocationStream();
  }

  Future<void> _fetchLocationConfig() async {
    try {
      final response = await _api.get('/api/attendance/status');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        schoolLat = (data['school_lat'] ?? schoolLat).toDouble();
        schoolLon = (data['school_lon'] ?? schoolLon).toDouble();
        allowedRadius = (data['allowed_radius'] ?? allowedRadius).toDouble();
      }
    } catch (e) {
      // Use defaults if fetch fails
    }
  }

  void _startClockTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateLocationText();
    });
  }

  void _updateLocationText() {
    final now = DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy HH:mm:ss').format(now);
    
    if (currentPosition.value != null) {
      locationText.value = "$formattedDate\n${currentPosition.value!.latitude} ${currentPosition.value!.longitude}";
    } else {
      locationText.value = formattedDate;
    }
  }

  Future<void> _startLocationStream() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    // Get initial position quickly
    currentPosition.value = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
    _checkGeofence();

    // Listen for updates
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      currentPosition.value = position;
      _checkGeofence();
    });
  }

  void _checkGeofence() {
    if (currentPosition.value == null) return;
    
    double distanceInMeters = Geolocator.distanceBetween(
      currentPosition.value!.latitude,
      currentPosition.value!.longitude,
      schoolLat,
      schoolLon,
    );
    
    isWithinRange.value = distanceInMeters <= allowedRadius;
    _updateLocationText();
  }

  Future<void> initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        instructionMessage.value = "Kamera tidak ditemukan";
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
      instructionMessage.value = "Arahkan wajah anda";
      
      cameraController!.startImageStream(_processCameraImage);
    } catch (e) {
      instructionMessage.value = "Error Kamera: $e";
    }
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
        instructionMessage.value = "Arahkan wajah anda";
      } else {
        final bestFace = _getBestFrontalFace(faces);
        if (bestFace != null) {
          isFaceDetected.value = true;
          instructionMessage.value = "Wajah terdeteksi — siap absen";
        } else {
          isFaceDetected.value = false;
          instructionMessage.value = "Tatap lurus ke depan (bukan miring/samping)";
        }
      }
    } catch (e) {
      // silent fail
    }

    _isProcessingImage = false;
  }

  Future<void> takePictureAndAttend() async {
    if (!isWithinRange.value) {
      Get.snackbar(
        "Di Luar Area", 
        "Anda di luar lingkungan sekolah",
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (!isFaceDetected.value) {
      Get.snackbar(
        "Wajah Tidak Valid", 
        "Posisikan wajah Anda berada dalam bingkai dan menghadap lurus ke depan.",
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (isLoading.value) return;
    
    try {
      isLoading.value = true;
      if (cameraController != null && cameraController!.value.isStreamingImages) {
        await cameraController!.stopImageStream();
      }
      instructionMessage.value = "Memproses foto...";

      final picture = await cameraController!.takePicture();

      final formData = await _api.buildFormData(
        fields: {
          'face_detected': isFaceDetected.value ? 'true' : 'false',
          if (currentPosition.value != null) ...{
            'latitude': '${currentPosition.value!.latitude}',
            'longitude': '${currentPosition.value!.longitude}',
          },
        },
        fileField: 'face_image',
        filePath: picture.path,
        fileName: 'face.jpg',
      );

      instructionMessage.value = "Mencocokkan wajah...";
      final response = await _api.postFormData('/api/attendance/face', formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.defaultDialog(
          title: "Berhasil",
          titleStyle: const TextStyle(color: Color(0xFF1A7A3C), fontWeight: FontWeight.bold),
          middleText: response.data['data']['message'] ?? response.data['message'] ?? 'Absensi berhasil!',
          backgroundColor: Colors.white,
          barrierDismissible: false,
          confirm: ElevatedButton(
             style: ElevatedButton.styleFrom(
               backgroundColor: const Color(0xFF1A7A3C),
             ),
             onPressed: () {
               Get.back();
               Get.offAllNamed('/dashboard');
             },
             child: const Text("Tutup", style: TextStyle(color: Colors.white)),
          )
        );
      } else {
        _handleFailure("Gagal: ${response.data['message']}");
      }
    } catch (e) {
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;
        final serverMsg = data is Map ? (data['message'] as String?) : null;
        final failReason = data is Map ? (data['face_fail_reason'] as String?) : null;
        final matchScore = data is Map ? data['face_match_score'] : null;

        if (statusCode == 422 && failReason == 'face_mismatch') {
          final scoreStr = matchScore != null
              ? ' (Kemiripan: ${(matchScore * 100).toStringAsFixed(1)}%)'
              : '';
          _handleFailure('Wajah tidak cocok$scoreStr. Coba posisikan wajah lebih jelas.');
        } else if (statusCode == 422 && failReason == 'no_face_detected') {
          _handleFailure('Wajah tidak terdeteksi. Pastikan wajah terlihat jelas dan pencahayaan cukup.');
        } else {
          _handleFailure(serverMsg ?? e.message ?? 'Terjadi kesalahan saat absensi.');
        }
      } else {
        _handleFailure('Terjadi kesalahan: $e');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> stopCamera() async {
    try {
      if (cameraController != null) {
        if (cameraController!.value.isStreamingImages) {
          await cameraController!.stopImageStream();
        }
        await cameraController!.dispose();
        cameraController = null;
        isCameraInitialized.value = false;
      }
    } catch (e) {
      debugPrint('[AttendanceController] Error stopping camera: $e');
    }
  }

  void _handleFailure(String errorMessage) {
     final dashCtrl = Get.find<DashboardController>();
     dashCtrl.failCount.value++;

     if (dashCtrl.failCount.value >= 3) {
        Get.defaultDialog(
          title: "Gagal 3 Kali",
          middleText: "$errorMessage\n\nFace scan telah gagal 3 kali. Silakan gunakan Scan QR Code.",
          confirm: ElevatedButton(
            onPressed: () async {
              Get.back();
              await stopCamera();
              await Future.delayed(const Duration(milliseconds: 200));
              Get.offNamed('/qr-scan');
            },
            child: const Text("Scan QR"),
          )
        );
     } else {
        Get.defaultDialog(
          title: "Gagal",
          titleStyle: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold),
          middleText: errorMessage,
          backgroundColor: Colors.white,
          confirm: ElevatedButton(
             style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
             onPressed: () {
               Get.back();
               _resetCamera();
             },
             child: const Text("Coba Lagi", style: TextStyle(color: Colors.white)),
          )
        );
     }
  }

  void _resetCamera() {
     instructionMessage.value = "Arahkan wajah anda";
     if (cameraController != null && cameraController!.value.isInitialized) {
        cameraController!.startImageStream(_processCameraImage);
     }
  }

  @override
  void onClose() {
    _timer?.cancel();
    _positionStream?.cancel();
    _faceDetector.close();
    stopCamera();
    super.onClose();
  }
}
