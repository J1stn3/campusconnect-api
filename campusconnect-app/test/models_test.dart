import 'package:flutter_test/flutter_test.dart';
import 'package:campusconnect/models/announcement.dart';
import 'package:campusconnect/models/event.dart';
import 'package:campusconnect/models/schedule.dart';
import 'package:campusconnect/models/notification.dart';

void main() {
  group('Checkpoint C: Model Classes fromJson() tests', () {
    test('Announcement.fromJson correctly parses fields and defaults', () {
      final json = {
        "id": 1,
        "title": "Exam Schedule Released",
        "body": "Midterm exams will start on Monday.",
        "category": "Academic",
        "priority": "high",
        "is_pinned": true,
        "expires_at": "2026-11-01",
        "user": {"id": 10, "name": "Dean Office", "role": "admin"},
        "created_at": "2026-10-29 08:00:00",
      };

      final a = Announcement.fromJson(json);

      expect(a.id, 1);
      expect(a.title, "Exam Schedule Released");
      expect(a.body, "Midterm exams will start on Monday.");
      expect(a.category, "Academic");
      expect(a.priority, "high");
      expect(a.isPinned, isTrue);
      expect(a.expiresAt, "2026-11-01");
      expect(a.user?["name"], "Dean Office");
      expect(a.createdAt, "2026-10-29 08:00:00");
    });

    test('Announcement.fromJson handles nullables and fallback defaults', () {
      final json = {
        "id": 2,
        "title": "General Assembly",
        "body": "All students welcome.",
        "category": "General",
        "created_at": "2026-10-29 09:00:00",
      };

      final a = Announcement.fromJson(json);

      expect(a.priority, "medium");
      expect(a.isPinned, isFalse);
      expect(a.expiresAt, isNull);
      expect(a.user, isNull);
    });

    test('Event.fromJson correctly parses fields, defaults, and booleans', () {
      final json = {
        "id": 5,
        "title": "Tech Summit 2026",
        "description": "Annual student technology conference.",
        "location": "Auditorium A",
        "date": "2026-11-15",
        "time_start": "09:00 AM",
        "category": "Technology",
        "capacity": 200,
        "rsvp_count": 50,
        "seats_available": 150,
        "is_full": false,
        "is_free": true,
        "organizer": {"id": 2, "name": "CS Department"},
      };

      final e = Event.fromJson(json);

      expect(e.id, 5);
      expect(e.title, "Tech Summit 2026");
      expect(e.description, "Annual student technology conference.");
      expect(e.location, "Auditorium A");
      expect(e.date, "2026-11-15");
      expect(e.timeStart, "09:00 AM");
      expect(e.category, "Technology");
      expect(e.capacity, 200);
      expect(e.rsvpCount, 50);
      expect(e.seatsAvailable, 150);
      expect(e.isFull, isFalse);
      expect(e.isFree, isTrue);
      expect(e.organizer?["name"], "CS Department");
    });

    test('ScheduleData and DaySchedule correctly parse nested structure', () {
      final json = {
        "student": {
          "id": 1,
          "student_id": "2026-0001",
          "name": "Justine Vasquez",
          "course": "BSCS",
        },
        "weekly_schedule": [
          {
            "day": "Monday",
            "classes": [
              {
                "subject_code": "CS301",
                "subject_name": "Mobile Computing",
                "room": "Lab 3",
                "time_start": "08:00 AM",
                "time_end": "11:00 AM",
                "instructor": "Prof. Smith",
              }
            ],
          },
          {
            "day": "Tuesday",
            "classes": <Map<String, dynamic>>[],
          }
        ],
        "summary": {
          "total_subjects": 6,
          "total_units": 18,
          "school_year": "2026-2027",
          "semester": "1st",
        },
      };

      final s = ScheduleData.fromJson(json);

      expect(s.student["student_id"], "2026-0001");
      expect(s.summary["total_units"], 18);
      expect(s.weeklySchedule.length, 2);
      expect(s.weeklySchedule[0].day, "Monday");
      expect(s.weeklySchedule[0].classes.length, 1);
      expect(s.weeklySchedule[0].classes[0]["subject_code"], "CS301");
      expect(s.weeklySchedule[1].classes.isEmpty, isTrue);
    });

    test('AppNotification.fromJson parses fields and read status', () {
      final json = {
        "id": 101,
        "title": "Grade Posted",
        "message": "Your grade for Mobile Computing has been submitted.",
        "type": "academic",
        "is_read": false,
        "read_at": null,
        "created_at": "2026-10-29 10:00:00",
      };

      final n = AppNotification.fromJson(json);

      expect(n.id, 101);
      expect(n.title, "Grade Posted");
      expect(n.message, "Your grade for Mobile Computing has been submitted.");
      expect(n.type, "academic");
      expect(n.isRead, isFalse);
      expect(n.readAt, isNull);
      expect(n.createdAt, "2026-10-29 10:00:00");
    });
  });
}
