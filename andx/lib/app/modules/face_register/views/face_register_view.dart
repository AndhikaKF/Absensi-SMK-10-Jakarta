import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/face_register_controller.dart';

class FaceRegisterView extends GetView<FaceRegisterController> {
  const FaceRegisterView({super.key});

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
            // 1. Full-Screen Camera Preview
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.cameraController!.value.previewSize?.height ?? 1,
                height: controller.cameraController!.value.previewSize?.width ?? 1,
                child: CameraPreview(controller.cameraController!),
              ),
            ),

            // 2. Face Guide Overlay (oval bingkai wajah)
            _buildFaceGuide(),

            // 3. Header Area
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                              onPressed: () => Get.back(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Registrasi Wajah',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(width: 44), // balance with back button
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Lakukan ini 1 kali saja untuk mengaktifkan\nfitur Scan Wajah saat absensi',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Bottom Sheet
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, -5))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Status row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (controller.isLoading.value)
                          const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(color: Color(0xFF1A7A3C), strokeWidth: 2),
                          )
                        else
                          Icon(
                            controller.isFaceDetected.value
                                ? Icons.check_circle_rounded
                                : Icons.face_outlined,
                            color: controller.isFaceDetected.value
                                ? const Color(0xFF1A7A3C)
                                : Colors.grey,
                            size: 20,
                          ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            controller.isLoading.value
                                ? controller.instructionMessage.value
                                : controller.isFaceDetected.value
                                    ? 'Wajah terdeteksi — siap diambil!'
                                    : 'Arahkan wajah ke kamera',
                            style: TextStyle(
                              color: controller.isFaceDetected.value && !controller.isLoading.value
                                  ? const Color(0xFF1A7A3C)
                                  : const Color(0xFF555555),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Simpan Wajah Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : () => controller.registerFace(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A7A3C),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: controller.isLoading.value
                            ? const SizedBox(
                                width: 22, height: 22,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save_rounded, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Simpan Wajah',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    const Text(
                      'Pastikan wajah Anda berada di dalam bingkai oval\nsebelum menekan tombol',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 12, height: 1.4),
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

  Widget _buildFaceGuide() {
    return Obx(() {
      final detected = controller.isFaceDetected.value;
      final loading = controller.isLoading.value;
      return Center(
        child: SizedBox(
          width: 220,
          height: 290,
          child: CustomPaint(
            painter: _OvalGuidePainter(
              borderColor: loading
                  ? Colors.white54
                  : detected
                      ? const Color(0xFF4ADE80)
                      : Colors.white70,
              isDashed: !detected && !loading,
            ),
          ),
        ),
      );
    });
  }
}

/// Painter untuk oval guide dengan efek border
class _OvalGuidePainter extends CustomPainter {
  final Color borderColor;
  final bool isDashed;

  _OvalGuidePainter({required this.borderColor, required this.isDashed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawOval(rect, paint);

    // Corner accents
    final accentPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    const arcLen = 0.35;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = size.width / 2;
    final ry = size.height / 2;

    // Top
    canvas.drawArc(rect, -1.5707 - arcLen / 2, arcLen, false, accentPaint);
    // Bottom
    canvas.drawArc(rect, 1.5707 - arcLen / 2, arcLen, false, accentPaint);
    // Left
    canvas.drawArc(rect, 3.1416 - arcLen / 2, arcLen, false, accentPaint);
    // Right
    canvas.drawArc(rect, 0 - arcLen / 2, arcLen, false, accentPaint);
    
    // ignore: unused_local_variable
    final _ = (cx, cy, rx, ry); // suppress unused warning
  }

  @override
  bool shouldRepaint(_OvalGuidePainter oldDelegate) =>
      oldDelegate.borderColor != borderColor || oldDelegate.isDashed != isDashed;
}
