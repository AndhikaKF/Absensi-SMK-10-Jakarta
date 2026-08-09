import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/providers/api_service.dart';
import '../../../services/notification_service.dart';

class DashboardController extends GetxController {
  final ApiService _api = ApiService();
  final NotificationService _notificationService = NotificationService();

  var isLoading = false.obs;
  var studentName = ''.obs;
  var studentNis = ''.obs;
  var studentClass = ''.obs;
  var faceRegistered = false.obs;
  var failCount = 0.obs;
  var todayAttendance = Rxn<Map<String, dynamic>>();
  var systemActive = true.obs;
  var systemInactiveReason = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
    loadTodayStatus();
    checkSystemStatus();
    checkSmartNotifications();
  }

  Future<void> loadProfile() async {
    try {
      final response = await _api.get('/api/profile');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        studentName.value = data['name'] ?? '';
        studentNis.value = data['nis'] ?? '';
        studentClass.value = data['class'] ?? '';
        faceRegistered.value = data['face_registered'] ?? false;
      }
    } catch (e) {
      // silent fail
    }
  }

  Future<void> loadTodayStatus() async {
    try {
      final response = await _api.get('/api/attendance/today');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        todayAttendance.value = data;

        // Smart Cancel Notifications
        if (data != null) {
          if (data['check_in_time'] != null) {
            await _notificationService.cancelMorningNotifications();
          }
          if (data['check_out_time'] != null) {
            await _notificationService.cancelEveningNotifications();
          }
        }
      }
    } catch (e) {
      // silent fail
    }
  }

  Future<void> checkSystemStatus() async {
    try {
      final response = await _api.get('/api/attendance/status');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        systemActive.value = data['is_system_active'] ?? true;
        systemInactiveReason.value = data['system_inactive_reason'] ?? '';

        // Handle active/inactive UI state
        if (!systemActive.value) {
          // Batalkan notifikasi jika sistem tidak aktif
          await _notificationService.cancelAllNotifications();
        }
      }
    } catch (e) {
      // silent fail
    }
  }

  Future<void> checkSmartNotifications() async {
    try {
      final response = await _api.get('/api/attendance/notification-check');
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        await _notificationService.scheduleSmartNotifications(data);
      }
    } catch (e) {
      // silent fail
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _notificationService.cancelAllNotifications();
    Get.offAllNamed('/login');
  }
}
