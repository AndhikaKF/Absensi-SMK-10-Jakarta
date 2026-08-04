import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/modules/login/views/admin_login_view.dart';
import 'app/modules/login/controllers/login_controller.dart';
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
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ANDX Admin Desktop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0A0E1F),
        fontFamily: 'Roboto',
      ),
      initialRoute: '/admin-login',
      getPages: [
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
