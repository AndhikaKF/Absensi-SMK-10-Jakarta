import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/providers/api_service.dart';
import '../controllers/class_detail_controller.dart';

class ClassDetailView extends GetView<ClassDetailController> {
  const ClassDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0E1F),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A0E1F),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text(
            controller.className,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFF10B981),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white38,
            tabs: [
              Tab(icon: Icon(Icons.people_rounded), text: 'Siswa'),
              Tab(icon: Icon(Icons.description_rounded), text: 'Izin'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildSiswaTab(context),
            _buildIzinTab(),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────── TAB SISWA ───────────────────────────

  Widget _buildSiswaTab(BuildContext context) {
    return Obx(() {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Stats Row
            if (controller.isHarian.value) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(children: [
                  _miniStat('${controller.totalStudentsCount.value}', 'Siswa',
                      const Color(0xFF3B82F6)),
                  _miniStat('${controller.totalHadirCount.value}', 'Hadir',
                      const Color(0xFF10B981)),
                  _miniStat('${controller.totalIzinCount.value}', 'Izin',
                      const Color(0xFFF59E0B)),
                  _miniStat('${controller.totalSakitCount.value}', 'Sakit',
                      const Color(0xFFEF4444)),
                  _miniStat('${controller.totalAlfaCount.value}', 'Alfa',
                      Colors.purple),
                ]),
              ),
              const SizedBox(height: 14),
            ],

            // Toggle Harian / Bulanan
            Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(children: [
                _toggleBtn('Harian', controller.isHarian.value, () {
                  controller.onToggleView(true);
                }),
                _toggleBtn('Bulanan', !controller.isHarian.value, () {
                  controller.onToggleView(false);
                }),
              ]),
            ),
            const SizedBox(height: 14),

            // Filters
            if (controller.isHarian.value)
              _buildHarianFilters(context)
            else
              _buildBulananFilters(),
            const SizedBox(height: 14),

            // Table
            if (controller.isLoading.value)
              const Expanded(
                child: Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF10B981))),
              )
            else
              Expanded(
                child: controller.isHarian.value
                    ? _buildHarianTable()
                    : _buildBulananTable(),
              ),
          ],
        ),
      );
    });
  }

  Widget _toggleBtn(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF10B981) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : Colors.white60,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHarianFilters(BuildContext context) {
    return Row(
      children: [
        // Date Picker
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: controller.selectedDate.value,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              builder: (ctx, child) => Theme(
                data: Theme.of(ctx).copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Color(0xFF10B981),
                    onPrimary: Colors.white,
                    surface: Color(0xFF1A1F36),
                    onSurface: Colors.white,
                  ),
                ),
                child: child!,
              ),
            );
            if (picked != null) {
              controller.selectedDate.value = picked;
              controller.loadDailySummary();
            }
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.calendar_month_rounded,
                  color: Color(0xFF10B981), size: 16),
              const SizedBox(width: 6),
              Obx(() => Text(
                    '${controller.selectedDate.value.day} ${controller.months[controller.selectedDate.value.month - 1]} ${controller.selectedDate.value.year}',
                    style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  )),
            ]),
          ),
        ),
        const SizedBox(width: 8),

        // Search
        Expanded(
          child: Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              onChanged: (v) => controller.searchQuery.value = v,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'Cari nama...',
                hintStyle: TextStyle(color: Colors.white30, fontSize: 12),
                prefixIcon: Icon(Icons.search_rounded,
                    color: Colors.white38, size: 16),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Status filter
        Obx(() => Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButton<String>(
                value: controller.selectedStatusFilter.value,
                dropdownColor: const Color(0xFF1A1F36),
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down_rounded,
                    color: Colors.white38),
                style:
                    const TextStyle(color: Colors.white, fontSize: 12),
                items: const [
                  DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                  DropdownMenuItem(value: 'Hadir', child: Text('Hadir')),
                  DropdownMenuItem(value: 'Izin', child: Text('Izin')),
                  DropdownMenuItem(value: 'Sakit', child: Text('Sakit')),
                  DropdownMenuItem(value: 'Alfa', child: Text('Alfa')),
                ],
                onChanged: (v) {
                  if (v != null) controller.selectedStatusFilter.value = v;
                },
              ),
            )),
      ],
    );
  }

  Widget _buildBulananFilters() {
    return Obx(() => Row(children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: controller.selectedMonth.value,
                  dropdownColor: const Color(0xFF1A1F36),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  items: List.generate(
                      12,
                      (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text(controller.months[i]))),
                  onChanged: (v) {
                    if (v != null) {
                      controller.selectedMonth.value = v;
                      controller.loadMonthlyRecap();
                    }
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: controller.selectedYear.value,
                  dropdownColor: const Color(0xFF1A1F36),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  items: List.generate(5, (i) {
                    final yr = DateTime.now().year - 2 + i;
                    return DropdownMenuItem(value: yr, child: Text('$yr'));
                  }),
                  onChanged: (v) {
                    if (v != null) {
                      controller.selectedYear.value = v;
                      controller.loadMonthlyRecap();
                    }
                  },
                ),
              ),
            ),
          ),
        ]));
  }

  Widget _buildHarianTable() {
    final query = controller.searchQuery.value.toLowerCase();
    final filter = controller.selectedStatusFilter.value.toLowerCase();

    final filtered = controller.dailyStudentList.where((s) {
      final nameOk =
          (s['name'] as String? ?? '').toLowerCase().contains(query);
      final status = (s['status'] as String? ?? 'alfa').toLowerCase();
      bool statusOk = true;
      if (filter != 'semua') {
        statusOk = filter == 'hadir'
            ? (status == 'hadir' || status == 'hadir pulang')
            : status == filter;
      }
      return nameOk && statusOk;
    }).toList();

    if (filtered.isEmpty) {
      return const Center(
        child: Text('Tidak ada siswa yang sesuai filter',
            style: TextStyle(color: Colors.white38, fontSize: 13)),
      );
    }

    return Column(children: [
      // Header
      Container(
        padding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white10)),
        ),
        child: const Row(children: [
          SizedBox(
              width: 30,
              child: Text('No',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      fontWeight: FontWeight.bold))),
          Expanded(
              child: Text('Nama',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      fontWeight: FontWeight.bold))),
          SizedBox(
              width: 60,
              child: Text('Status',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.right)),
        ]),
      ),
      // Rows
      Expanded(
        child: ListView.builder(
          itemCount: filtered.length,
          itemBuilder: (ctx, i) {
            final s = filtered[i];
            final status = s['status'] as String? ?? 'alfa';
            return InkWell(
              onTap: () => Get.toNamed('/admin-student-detail',
                  arguments: s),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 16),
                decoration: const BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: Color(0x0DFFFFFF))),
                ),
                child: Row(children: [
                  SizedBox(
                      width: 30,
                      child: Text('${i + 1}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13))),
                  Expanded(
                      child: Text(s['name'] ?? '-',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500))),
                  SizedBox(
                    width: 60,
                    child: Align(
                        alignment: Alignment.centerRight,
                        child: _statusChip(status)),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }

  Widget _buildBulananTable() {
    if (controller.monthlyStudentList.isEmpty) {
      return const Center(
        child: Text('Tidak ada data rekap bulanan',
            style: TextStyle(color: Colors.white38, fontSize: 13)),
      );
    }

    return Column(children: [
      Container(
        padding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white10)),
        ),
        child: const Row(children: [
          SizedBox(
              width: 30,
              child: Text('No',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold))),
          Expanded(
              child: Text('Nama',
                  style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.bold))),
          SizedBox(
              width: 30,
              child: Text('H',
                  style: TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
          SizedBox(
              width: 30,
              child: Text('I',
                  style: TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
          SizedBox(
              width: 30,
              child: Text('S',
                  style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
          SizedBox(
              width: 30,
              child: Text('A',
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: controller.monthlyStudentList.length,
          itemBuilder: (ctx, i) {
            final s = controller.monthlyStudentList[i];
            final args = {
              'id': s['student_id'],
              'name': s['name'],
              'class': s['class'],
              'nis': '-',
              'attendance_number': s['attendance_number'] ?? 0,
            };
            return InkWell(
              onTap: () =>
                  Get.toNamed('/admin-student-detail', arguments: args),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 16),
                decoration: const BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: Color(0x0DFFFFFF))),
                ),
                child: Row(children: [
                  SizedBox(
                      width: 30,
                      child: Text('${i + 1}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13))),
                  Expanded(
                      child: Text(s['name'] ?? '-',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500))),
                  SizedBox(
                      width: 30,
                      child: Text('${s['total_hadir']}',
                          style: const TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center)),
                  SizedBox(
                      width: 30,
                      child: Text('${s['total_izin']}',
                          style: const TextStyle(
                              color: Colors.blue, fontSize: 12),
                          textAlign: TextAlign.center)),
                  SizedBox(
                      width: 30,
                      child: Text('${s['total_sakit']}',
                          style: const TextStyle(
                              color: Colors.orange, fontSize: 12),
                          textAlign: TextAlign.center)),
                  SizedBox(
                      width: 30,
                      child: Text('${s['total_alfa']}',
                          style: const TextStyle(
                              color: Colors.red, fontSize: 12),
                          textAlign: TextAlign.center)),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }

  // ─────────────────────────── TAB IZIN ───────────────────────────

  Widget _buildIzinTab() {
    return Obx(() {
      if (controller.isLeaveLoading.value) {
        return const Center(
            child: CircularProgressIndicator(color: Color(0xFF10B981)));
      }

      if (controller.todayLeaveList.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline_rounded,
                  size: 60, color: Colors.white.withValues(alpha: 0.1)),
              const SizedBox(height: 16),
              const Text('Tidak ada pengajuan izin untuk kelas ini',
                  style: TextStyle(color: Colors.white38, fontSize: 14)),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: const Color(0xFF10B981),
        onRefresh: controller.loadTodayLeave,
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: controller.todayLeaveList.length,
          itemBuilder: (ctx, i) {
            final req = controller.todayLeaveList[i];
            final status = req['status'] as String? ?? 'pending';
            final type = req['type'] as String? ?? 'izin';
            final reason = req['reason'] as String? ?? '-';
            final proofUrl = req['proof_url'] as String?;

            // Support both enriched format (student object) and flat format
            final student = req['student'] as Map<String, dynamic>?;
            final studentName = student?['name'] ?? req['student_name'] as String? ?? '-';
            final studentNis = student?['nis'] ?? req['student_nis'] as String? ?? '-';

            // Date display: support start_date/end_date or single date
            String dateText = req['start_date'] as String? ?? req['date'] as String? ?? '-';
            final endDate = req['end_date'] as String?;
            if (endDate != null && endDate != dateText) {
              dateText = '$dateText s/d $endDate';
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.07)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Student info row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            const Color(0xFF10B981).withValues(alpha: 0.15),
                        child: Text(
                          studentName.isNotEmpty ? studentName[0].toUpperCase() : '?',
                          style: const TextStyle(
                              color: Color(0xFF10B981),
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(studentName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14)),
                            Text('NIS: $studentNis',
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ),
                      _statusChip(status),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Type badge + date
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: type.toLowerCase() == 'sakit'
                              ? Colors.orange.withValues(alpha: 0.15)
                              : Colors.blue.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          type.toUpperCase(),
                          style: TextStyle(
                              color: type.toLowerCase() == 'sakit'
                                  ? Colors.orange
                                  : Colors.blue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.calendar_today_rounded,
                          size: 12, color: Colors.white.withValues(alpha: 0.4)),
                      const SizedBox(width: 4),
                      Text(dateText,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Reason
                  Text('Alasan: $reason',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13)),

                  // Proof photo
                  if (proofUrl != null && proofUrl.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text('Foto Bukti:',
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () {
                        final url = proofUrl.startsWith('http')
                            ? proofUrl
                            : '${ApiService.baseUrl}/$proofUrl';
                        showDialog(
                          context: Get.context!,
                          builder: (_) => Dialog(
                            backgroundColor: Colors.black,
                            insetPadding: const EdgeInsets.all(8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: InteractiveViewer(
                                child: Image.network(url, fit: BoxFit.contain),
                              ),
                            ),
                          ),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Stack(children: [
                          Image.network(
                            proofUrl.startsWith('http')
                                ? proofUrl
                                : '${ApiService.baseUrl}/$proofUrl',
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 100,
                              color: Colors.white.withValues(alpha: 0.05),
                              child: const Center(
                                child: Icon(Icons.broken_image_rounded,
                                    color: Colors.white24, size: 28),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.zoom_in_rounded,
                                        color: Colors.white, size: 12),
                                    SizedBox(width: 4),
                                    Text('Tap untuk perbesar',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9)),
                                  ]),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ],

                  // Approve / Reject buttons
                  if (status == 'pending') ...[
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => controller
                              .rejectLeaveRequest(req['id'].toString()),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.redAccent),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Tolak',
                              style: TextStyle(color: Colors.redAccent)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => controller
                              .approveLeaveRequest(req['id'].toString()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Setujui',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ]),
                  ],
                ],
              ),
            );
          },
        ),
      );
    });
  }

  // ─────────────────────────── HELPERS ───────────────────────────

  Widget _miniStat(String count, String label, Color color) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(count,
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                color: color.withValues(alpha: 0.8),
                fontSize: 11,
                fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _statusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'hadir':
      case 'hadir pulang':
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
      case 'alfa':
        color = Colors.red;
        break;
      case 'izin':
        color = Colors.blue;
        break;
      case 'sakit':
        color = Colors.orange;
        break;
      default:
        color = Colors.orange;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
