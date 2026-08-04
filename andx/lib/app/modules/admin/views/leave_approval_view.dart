import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/leave_approval_controller.dart';
import '../../../data/providers/api_service.dart';

class LeaveApprovalView extends GetView<LeaveApprovalController> {
  const LeaveApprovalView({super.key});

  @override
  Widget build(BuildContext context) {
    // Put controller in memory so GetView can find it
    Get.put(LeaveApprovalController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1A1A1A), size: 20),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Persetujuan Izin',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.pendingRequests.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF1A7A3C)));
        }

        if (controller.pendingRequests.isEmpty) {
          return const Center(
            child: Text(
              'Tidak ada pengajuan izin.',
              style: TextStyle(color: Color(0xFF888888)),
            ),
          );
        }

        return RefreshIndicator(
          color: const Color(0xFF1A7A3C),
          onRefresh: controller.fetchPendingRequests,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.pendingRequests.length,
            itemBuilder: (context, index) {
              final request = controller.pendingRequests[index];
              final student = request['student'] ?? {};
              
              String dateText = request['start_date'] ?? '-';
              if (request['start_date'] != request['end_date']) {
                dateText = '${request['start_date']} s/d ${request['end_date']}';
              }

              final type = (request['type'] ?? '').toString().toUpperCase();

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8E8E8)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              student['name'] ?? 'Anonim',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: type == 'IZIN' ? Colors.blue.shade50 : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              type,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: type == 'IZIN' ? Colors.blue.shade700 : Colors.red.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Kelas: ${student['class'] ?? '-'}', style: const TextStyle(color: Color(0xFF666666))),
                      const SizedBox(height: 4),
                      Text('Tanggal: $dateText', style: const TextStyle(color: Color(0xFF666666))),
                      const SizedBox(height: 8),
                      const Text('Alasan:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      Text(request['reason'] ?? '-', style: const TextStyle(color: Color(0xFF444444))),
                      
                      if (request['proof_url'] != null && request['proof_url'].toString().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () {
                            _showProofImage(context, request['proof_url']);
                          },
                          child: const Row(
                            children: [
                              Icon(Icons.image, size: 16, color: Color(0xFF1A7A3C)),
                              SizedBox(width: 4),
                              Text(
                                'Lihat Lampiran',
                                style: TextStyle(color: Color(0xFF1A7A3C), fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => controller.updateStatus(request['id'], 'rejected'),
                              child: const Text('Tolak', style: TextStyle(color: Colors.red)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A7A3C),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              onPressed: () => controller.updateStatus(request['id'], 'approved'),
                              child: const Text('Setujui', style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  void _showProofImage(BuildContext context, String path) {
    String imageUrl = path;
    if (!path.startsWith('http')) {
      final baseUrl = ApiService.baseUrl;
      imageUrl = '$baseUrl/$path';
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text('Gagal memuat gambar', style: TextStyle(color: Colors.red)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }
}
