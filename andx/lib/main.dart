import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/services/notification_service.dart';
import 'app/modules/login/views/student_login_view.dart';
import 'app/modules/login/views/admin_login_view.dart';
import 'app/modules/login/controllers/login_controller.dart';
import 'app/modules/dashboard/views/dashboard_view.dart';
import 'app/modules/dashboard/controllers/dashboard_controller.dart';
import 'app/modules/attendance/views/attendance_view.dart';
import 'app/modules/attendance/controllers/attendance_controller.dart';
import 'app/modules/qr_scan/views/qr_scan_view.dart';
import 'app/modules/qr_scan/controllers/qr_scan_controller.dart';
import 'app/modules/leave_request/views/leave_request_view.dart';
import 'app/modules/leave_request/controllers/leave_request_controller.dart';
import 'app/modules/face_register/views/face_register_view.dart';
import 'app/modules/face_register/controllers/face_register_controller.dart';
import 'app/modules/admin/views/admin_dashboard_view.dart';
import 'app/modules/admin/controllers/admin_dashboard_controller.dart';
import 'app/modules/admin/views/student_detail_view.dart';
import 'app/modules/admin/controllers/student_detail_controller.dart';
import 'app/modules/admin/views/class_detail_view.dart';
import 'app/modules/admin/controllers/class_detail_controller.dart';
import 'app/modules/admin/views/notification_settings_view.dart';
import 'app/modules/admin/controllers/notification_settings_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Notifikasi
  final notifService = NotificationService();
  await notifService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktopWindows = !kIsWeb && Platform.isWindows;
    final String initialRoute = isDesktopWindows ? '/admin-login' : '/login';

    return GetMaterialApp(
      title: isDesktopWindows ? 'ANDX Admin Desktop' : 'ANDX Absensi Siswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: isDesktopWindows ? const Color(0xFF10B981) : const Color(0xFF1A7A3C),
          brightness: isDesktopWindows ? Brightness.dark : Brightness.light,
        ),
        scaffoldBackgroundColor: isDesktopWindows ? const Color(0xFF0A0E1F) : null,
        fontFamily: 'Roboto',
      ),
      initialRoute: initialRoute,
      getPages: [
        // Rute Siswa (Mobile)
        GetPage(
          name: '/login',
          page: () => const StudentLoginView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
        ),
        GetPage(
          name: '/dashboard',
          page: () => const DashboardView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => DashboardController())),
        ),
        GetPage(
          name: '/attendance',
          page: () => const AttendanceView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => AttendanceController())),
        ),
        GetPage(
          name: '/qr-scan',
          page: () => const QrScanView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => QrScanController())),
        ),
        GetPage(
          name: '/leave-request',
          page: () => const LeaveRequestView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => LeaveRequestController())),
        ),
        GetPage(
          name: '/face-register',
          page: () => const FaceRegisterView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => FaceRegisterController())),
        ),
        // Rute Admin (Desktop)
        GetPage(
          name: '/admin-login',
          page: () => const AdminLoginView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
        ),
        GetPage(
          name: '/admin-dashboard',
          page: () => const AdminDashboardView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => AdminDashboardController())),
        ),
        GetPage(
          name: '/admin-student-detail',
          page: () => const StudentDetailView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => StudentDetailController())),
        ),
        GetPage(
          name: '/admin-class-detail',
          page: () => const ClassDetailView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => ClassDetailController())),
        ),
        GetPage(
          name: '/admin-notification-settings',
          page: () => const NotificationSettingsView(),
          binding: BindingsBuilder(() => Get.lazyPut(() => NotificationSettingsController())),
        ),
      ],
    );
  }
}

// Inline _StudentLoginView removed

