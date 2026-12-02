// ignore_for_file: avoid_print
import 'package:dio/dio.dart';
import 'package:campusconnect/models/announcement.dart';
import 'package:campusconnect/models/event.dart';
import 'package:campusconnect/models/schedule.dart';
import 'package:campusconnect/models/notification.dart';

void main() async {
  print("========================================");
  print("Testing Live API Connectivity (Laravel)");
  print("========================================");

  final dio = Dio(BaseOptions(
    baseUrl: "http://127.0.0.1:8000/api/v1",
    headers: {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": "Bearer 25|iZ2eibvZPHvrxubXmHErzJbeawtBWGZopXTYZFiTd8b51a85",
    },
  ));

  // 1. Checkpoint A: Health check
  final healthRes = await dio.get("/health");
  print("[Checkpoint A] Health Check: ${healthRes.data}");

  // 2. Checkpoint B & D: Announcements
  final annRes = await dio.get("/announcements");
  final announcements = (annRes.data["data"] as List)
      .map((j) => Announcement.fromJson(j as Map<String, dynamic>))
      .toList();
  print("[Checkpoint B/D] Announcements fetched: ${announcements.length}");
  for (final a in announcements.take(2)) {
    print("  -> ID: ${a.id}, Title: '${a.title}', Priority: ${a.priority}, Pinned: ${a.isPinned}");
  }

  // 3. Checkpoint D: Events
  final evRes = await dio.get("/events");
  final events = (evRes.data["data"] as List)
      .map((j) => Event.fromJson(j as Map<String, dynamic>))
      .toList();
  print("[Checkpoint D] Events fetched: ${events.length}");
  for (final e in events.take(2)) {
    print("  -> ID: ${e.id}, Title: '${e.title}', RSVPs: ${e.rsvpCount}/${e.capacity}");
  }

  // 4. Checkpoint E: Schedule
  final schedRes = await dio.get("/schedules");
  final schedule = ScheduleData.fromJson(schedRes.data["data"] as Map<String, dynamic>);
  print("[Checkpoint E] Schedule student: ${schedule.student["name"]}, Days: ${schedule.weeklySchedule.length}");
  print("  -> Summary: ${schedule.summary["total_subjects"]} subjects, ${schedule.summary["total_units"]} units");

  // 5. Checkpoint E: Notifications
  final notifRes = await dio.get("/notifications");
  final notifData = notifRes.data["data"] as Map<String, dynamic>;
  final notifications = (notifData["notifications"] as List)
      .map((j) => AppNotification.fromJson(j as Map<String, dynamic>))
      .toList();
  print("[Checkpoint E] Notifications fetched: ${notifications.length}, Unread Count: ${notifData["unread_count"]}");

  print("========================================");
  print("ALL LIVE ENDPOINTS TESTED & DESERIALIZED SUCCESSFULLY (100%)");
  print("========================================");
}
