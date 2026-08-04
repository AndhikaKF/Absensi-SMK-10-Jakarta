import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/attendance_controller.dart';

class AttendanceView extends GetView<AttendanceController> {
  const AttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (!controller.isCameraInitialized.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF1A7A3C)),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            // 1. Full Screen Camera Preview
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.cameraController!.value.previewSize?.height ?? 1,
                height: controller.cameraController!.value.previewSize?.width ?? 1,
                child: CameraPreview(controller.cameraController!),
              ),
            ),
            
            // 2. Custom App Bar over camera
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                          onPressed: () => Get.back(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Face Scan Absensi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. Location Watermark (Visible only if in range)
            if (controller.isWithinRange.value && controller.locationText.value.isNotEmpty)
              Positioned(
                bottom: 160, // Above bottom sheet
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    controller.locationText.value,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ),

            // 4. White Bottom Sheet
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Instruction Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (controller.isLoading.value)
                          const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(color: Color(0xFF1A7A3C), strokeWidth: 2),
                          )
                        else
                          Icon(
                            controller.isWithinRange.value ? Icons.face_retouching_natural : Icons.location_off,
                            color: controller.isWithinRange.value ? const Color(0xFF1A7A3C) : Colors.red,
                            size: 20
                          ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            controller.isLoading.value 
                              ? controller.instructionMessage.value
                              : controller.isWithinRange.value
                                ? (controller.isFaceDetected.value ? "Wajah terdeteksi" : "Arahkan wajah anda")
                                : "Anda di luar lingkungan sekolah",
                            style: TextStyle(
                              color: controller.isWithinRange.value ? const Color(0xFF1A1A1A) : Colors.red,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Scan Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: controller.isLoading.value 
                            ? null 
                            : () => controller.takePictureAndAttend(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF19B219), // Green color matching mock
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Scan Wajah',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
