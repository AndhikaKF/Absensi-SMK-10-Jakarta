import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            controller.loadProfile();
            controller.loadTodayStatus();
            controller.checkSystemStatus();
          },
          color: const Color(0xFF1A7A3C),
          backgroundColor: Colors.white,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeader(),
                    const SizedBox(height: 32),
                    _buildAttendanceStatus(),
                    const SizedBox(height: 24),
                    _buildMainContent(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => Text(
                  'Halo, ${controller.studentName.value.split(' ').first}!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                )),
            const SizedBox(height: 4),
            Obx(() => Text(
                  'NIS: ${controller.studentNis.value}',
                  style: const TextStyle(
                      fontSize: 14, color: Color(0xFF888888)),
                )),
          ],
        ),
        GestureDetector(
          onTap: () {
            Get.defaultDialog(
              title: "Logout",
              middleText: "Yakin ingin keluar?",
              textConfirm: "Ya",
              textCancel: "Batal",
              confirmTextColor: Colors.white,
              buttonColor: const Color(0xFFE65100),
              onConfirm: () {
                Get.back();
                controller.logout();
              },
            );
          },
          child: const Row(
            children: [
              Icon(Icons.logout_rounded, color: Color(0xFFE65100), size: 20),
              SizedBox(width: 4),
              Text(
                'Logout',
                style: TextStyle(
                  color: Color(0xFFE65100),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceStatus() {
    return Obx(() {
      final att = controller.todayAttendance.value;
      
      String statusText = 'Belum Absen Masuk';
      Color statusColor = const Color(0xFFD32F2F);
      Color bgColor = const Color(0xFFFFEBEE);

      if (att != null) {
        final status = att['status']?.toString().toLowerCase();
        if (status == 'izin') {
          statusText = 'Izin';
          statusColor = const Color(0xFFF57C00);
          bgColor = const Color(0xFFFFF3E0);
        } else if (status == 'sakit') {
          statusText = 'Sakit';
          statusColor = const Color(0xFF1976D2);
          bgColor = const Color(0xFFE3F2FD);
        } else if (att['check_in_time'] != null) {
          statusText = 'Sudah Absen';
          statusColor = const Color(0xFF1A7A3C);
          bgColor = const Color(0xFFE8F5EE);
        }
      }

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.access_time_filled_rounded,
                        color: Color(0xFF1A7A3C), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Jadwal Hari ini',
                      style: TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'Jam Masuk: 06:30',
                  style: TextStyle(
                    color: Color(0xFF1A1A1A),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildMainContent() {
    return Obx(() {
      if (!controller.systemActive.value) {
        // Sistem nonaktif: tampilkan banner, hilangkan tombol menu
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBEE),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFCDD2)),
          ),
          child: Column(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFD32F2F), size: 48),
              const SizedBox(height: 16),
              const Text(
                'Aplikasi Dinonaktifkan',
                style: TextStyle(
                  color: Color(0xFFD32F2F),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                controller.systemInactiveReason.value.isNotEmpty
                    ? controller.systemInactiveReason.value
                    : 'Aplikasi dinonaktifkan, karena hari libur.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFB71C1C),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      }

      // Sistem aktif: tampilkan tombol menu
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Aktivitas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.1,
            children: [
              _ActivityCard(
                title: 'Absen Wajah',
                icon: Icons.face_rounded,
                iconColor: const Color(0xFF1A7A3C),
                iconBg: const Color(0xFFE8F5EE),
                onTap: () => Get.toNamed('/attendance'),
              ),
              _ActivityCard(
                title: 'Izin / Sakit',
                icon: Icons.edit_document,
                iconColor: const Color(0xFFF57C00),
                iconBg: const Color(0xFFFFF3E0),
                onTap: () => Get.toNamed('/leave-request'),
              ),
              _ActivityCard(
                title: 'Absen QR',
                icon: Icons.qr_code_scanner_rounded,
                iconColor: const Color(0xFF1976D2),
                iconBg: const Color(0xFFE3F2FD),
                onTap: () {
                  // Fallback QR Logic Check
                  if (controller.failCount.value >= 3) {
                    Get.toNamed('/qr-scan');
                  } else {
                    Get.snackbar(
                      "Perhatian",
                      "Gunakan Absen Wajah terlebih dahulu. QR hanya tersedia jika absen wajah gagal.",
                      backgroundColor: Colors.orange.shade100,
                      colorText: Colors.orange.shade900,
                      icon: Icon(Icons.info_outline, color: Colors.orange.shade900),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      );
    });
  }
}

class _ActivityCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
