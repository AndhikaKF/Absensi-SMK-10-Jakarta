import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_dashboard_controller.dart';

class AdminDashboardView extends GetView<AdminDashboardController> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0E1F),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A0E1F),
          elevation: 0,
          title: const Text('Dashboard Admin',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_rounded, color: Colors.white70),
              onPressed: () => Get.toNamed('/admin-notification-settings'),
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.white70),
              onPressed: () => controller.logout(),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFF10B981),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white38,
            tabs: [
              Tab(icon: Icon(Icons.dashboard_rounded), text: 'Status'),
              Tab(icon: Icon(Icons.people_rounded), text: 'Siswa'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildStatusTab(),
            _buildStudentsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kontrol Sistem Absensi',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          const SizedBox(height: 16),
          Obx(() => Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text('Status Sistem',
                                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                                if (controller.isWeekend.value) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Libur Akhir Pekan',
                                      style: TextStyle(
                                          color: Colors.orangeAccent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              controller.systemActive.value
                                  ? '✅ AKTIF'
                                  : '🔴 NON-AKTIF',
                              style: TextStyle(
                                color: controller.systemActive.value
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: controller.systemActive.value,
                          activeThumbColor: Colors.green,
                          inactiveTrackColor: Colors.red.withOpacity(0.3),
                          onChanged: (val) {
                            if (controller.isWeekend.value) {
                              Get.snackbar(
                                'Libur Akhir Pekan',
                                'Hari ini (Sabtu/Minggu) adalah hari libur sekolah. Sistem otomatis nonaktif dan akan otomatis aktif kembali pada hari Senin.',
                                backgroundColor: Colors.orange.shade800,
                                colorText: Colors.white,
                                duration: const Duration(seconds: 4),
                              );
                              return;
                            }
                            if (val) {
                              controller.toggleSystemStatus(activate: true);
                            } else {
                              _showDeactivateDialog();
                            }
                          },
                        ),
                      ],
                    ),
                    if (!controller.systemActive.value &&
                        controller.systemInactiveReason.value.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.orange.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.orange, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Alasan: ${controller.systemInactiveReason.value}',
                                style: const TextStyle(
                                    color: Colors.orangeAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              )),
          const SizedBox(height: 20),
          const Text('Panduan Penggunaan',
              style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          _infoRow('Sistem otomatis NON-AKTIF setiap Sabtu & Minggu (Libur Sekolah).'),
          _infoRow('Sistem otomatis AKTIF kembali setiap hari Senin tanpa perlu diaktifkan manual.'),
          _infoRow('Gunakan switch untuk menonaktifkan manual pada hari kerja jika ada libur nasional/darurat.'),
        ],
      ),
    );
  }

  Widget _infoRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.circle, color: Color(0xFF10B981), size: 8),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white60, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  void _showDeactivateDialog() {
    final reasonCtrl = TextEditingController();
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1A1F36),
        title: const Text('Nonaktifkan Sistem',
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Masukkan alasan penonaktifan:',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Contoh: Libur Nasional Hari Raya',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.07),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.toggleSystemStatus(
                activate: false,
                reason: reasonCtrl.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Nonaktifkan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dropdowns Kelas (Tingkat & Jurusan)
          Row(
            children: [
              Expanded(
                child: Obx(() => DropdownButtonFormField<String>(
                      initialValue: controller.selectedGrade.value.isEmpty ? null : controller.selectedGrade.value,
                      hint: const Text('Tingkat', style: TextStyle(color: Colors.white54, fontSize: 13)),
                      dropdownColor: const Color(0xFF1A1F36),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: controller.grades
                          .map((g) => DropdownMenuItem(
                                value: g,
                                child: Text(g, style: const TextStyle(color: Colors.white, fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (val) {
                        controller.selectedGrade.value = val ?? '';
                        controller.onClassChanged();
                      },
                    )),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Obx(() => DropdownButtonFormField<String>(
                      initialValue: controller.selectedMajor.value.isEmpty ? null : controller.selectedMajor.value,
                      hint: const Text('Pilih Jurusan', style: TextStyle(color: Colors.white54, fontSize: 13)),
                      dropdownColor: const Color(0xFF1A1F36),
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: controller.majors
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(
                                  m,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        controller.selectedMajor.value = val ?? '';
                        controller.onClassChanged();
                      },
                    )),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.school_rounded,
                    size: 64,
                    color: Colors.white24,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Silakan pilih Tingkatan Kelas dan Jurusan\nuntuk melihat data absensi dan izin kelas.',
                    style: TextStyle(color: Colors.white38, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildMiniStatCard(String count, String label, Color color) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count,
            style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ignore: unused_element
  Widget _buildHarianFilters() {
    final context = Get.context!;
    return Row(
      children: [
        // Date Selector Button
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: controller.selectedDate.value,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: Color(0xFF10B981),
                      onPrimary: Colors.white,
                      surface: Color(0xFF1A1F36),
                      onSurface: Colors.white,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              controller.selectedDate.value = picked;
              controller.loadDailySummary();
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, color: Color(0xFF10B981), size: 16),
                const SizedBox(width: 6),
                Text(
                  "${controller.selectedDate.value.day} ${_getMonthName(controller.selectedDate.value.month)} ${controller.selectedDate.value.year}",
                  style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Search Input
        Expanded(
          child: Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              onChanged: (val) => controller.searchQuery.value = val,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Cari nama...',
                hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.white38, size: 16),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Status Filter Dropdown
        Container(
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
            icon: const Icon(Icons.arrow_drop_down_rounded, color: Colors.white38),
            style: const TextStyle(color: Colors.white, fontSize: 12),
            items: const [
              DropdownMenuItem(value: 'Semua', child: Text('Semua')),
              DropdownMenuItem(value: 'Hadir', child: Text('Hadir')),
              DropdownMenuItem(value: 'Izin', child: Text('Izin')),
              DropdownMenuItem(value: 'Sakit', child: Text('Sakit')),
              DropdownMenuItem(value: 'Alfa', child: Text('Alfa')),
            ],
            onChanged: (val) {
              if (val != null) controller.selectedStatusFilter.value = val;
            },
          ),
        ),
      ],
    );
  }

  // ignore: unused_element
  Widget _buildBulananFilters() {
    return Row(
      children: [
        // Month Dropdown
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
                  (index) => DropdownMenuItem(
                    value: index + 1,
                    child: Text(controller.months[index]),
                  ),
                ),
                onChanged: (val) {
                  if (val != null) {
                    controller.selectedMonth.value = val;
                    controller.loadMonthlyRecap();
                  }
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Year Dropdown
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
                items: List.generate(
                  5,
                  (index) {
                    final yr = DateTime.now().year - 2 + index;
                    return DropdownMenuItem(
                      value: yr,
                      child: Text('$yr'),
                    );
                  },
                ),
                onChanged: (val) {
                  if (val != null) {
                    controller.selectedYear.value = val;
                    controller.loadMonthlyRecap();
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ignore: unused_element
  Widget _buildHarianTable() {
    // Filter list locally based on search query and status filter
    final query = controller.searchQuery.value.toLowerCase();
    final filter = controller.selectedStatusFilter.value.toLowerCase();

    final filteredList = controller.dailyStudentList.where((stud) {
      final nameMatches = (stud['name'] as String? ?? '').toLowerCase().contains(query);
      
      final String status = (stud['status'] as String? ?? 'alfa').toLowerCase();
      bool statusMatches = true;
      if (filter != 'semua') {
        if (filter == 'hadir') {
          statusMatches = (status == 'hadir' || status == 'hadir pulang');
        } else {
          statusMatches = (status == filter);
        }
      }
      return nameMatches && statusMatches;
    }).toList();

    if (filteredList.isEmpty) {
      return const Center(
        child: Text('Tidak ada siswa yang sesuai filter', style: TextStyle(color: Colors.white38, fontSize: 13)),
      );
    }

    return Column(
      children: [
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white10)),
          ),
          child: const Row(
            children: [
              SizedBox(width: 30, child: Text('No', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold))),
              Expanded(child: Text('Nama', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold))),
              SizedBox(width: 80, child: Text('Kelas', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold))),
              SizedBox(width: 60, child: Text('Status', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
            ],
          ),
        ),

        // Table Rows
        Expanded(
          child: ListView.builder(
            itemCount: filteredList.length,
            itemBuilder: (context, index) {
              final student = filteredList[index];
              final status = student['status'] as String? ?? 'alfa';

              return InkWell(
                onTap: () => Get.toNamed('/admin-student-detail', arguments: student),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0x0DFFFFFF))),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text('${index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ),
                      Expanded(
                        child: Text(
                          student['name'] ?? '-',
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          student['class'] ?? '-',
                          style: const TextStyle(color: Colors.white54, fontSize: 12),
                        ),
                      ),
                      SizedBox(
                        width: 60,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _statusDotOrChip(status),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ignore: unused_element
  Widget _buildBulananTable() {
    if (controller.monthlyStudentList.isEmpty) {
      return const Center(
        child: Text('Tidak ada data rekap bulanan', style: TextStyle(color: Colors.white38, fontSize: 13)),
      );
    }

    return Column(
      children: [
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white10)),
          ),
          child: const Row(
            children: [
              SizedBox(width: 30, child: Text('No', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold))),
              Expanded(child: Text('Nama', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold))),
              SizedBox(width: 30, child: Text('H', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              SizedBox(width: 30, child: Text('I', style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              SizedBox(width: 30, child: Text('S', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              SizedBox(width: 30, child: Text('A', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
            ],
          ),
        ),

        // Table Rows
        Expanded(
          child: ListView.builder(
            itemCount: controller.monthlyStudentList.length,
            itemBuilder: (context, index) {
              final student = controller.monthlyStudentList[index];
              
              // Standardize key formats for mapping arguments to detail view
              final detailsArgs = {
                'id': student['student_id'],
                'name': student['name'],
                'class': student['class'],
                'nis': '-', // Default placeholder since recap API may not return NIS
                'attendance_number': student['attendance_number'] ?? 0,
              };

              return InkWell(
                onTap: () => Get.toNamed('/admin-student-detail', arguments: detailsArgs),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0x0DFFFFFF))),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text('${index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ),
                      Expanded(
                        child: Text(
                          student['name'] ?? '-',
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      SizedBox(
                        width: 30,
                        child: Text('${student['total_hadir']}', style: const TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      ),
                      SizedBox(
                        width: 30,
                        child: Text('${student['total_izin']}', style: const TextStyle(color: Colors.blue, fontSize: 12), textAlign: TextAlign.center),
                      ),
                      SizedBox(
                        width: 30,
                        child: Text('${student['total_sakit']}', style: const TextStyle(color: Colors.orange, fontSize: 12), textAlign: TextAlign.center),
                      ),
                      SizedBox(
                        width: 30,
                        child: Text('${student['total_alfa']}', style: const TextStyle(color: Colors.red, fontSize: 12), textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _statusDotOrChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'hadir':
      case 'hadir pulang':
        color = Colors.green;
        break;
      case 'izin':
        color = Colors.blue;
        break;
      case 'sakit':
        color = Colors.orange;
        break;
      case 'alfa':
      default:
        color = Colors.red;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _getMonthName(int month) {
    if (month >= 1 && month <= 12) {
      return controller.months[month - 1];
    }
    return '';
  }
}
