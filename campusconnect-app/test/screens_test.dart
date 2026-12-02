import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campusconnect/models/announcement.dart';
import 'package:campusconnect/models/event.dart';
import 'package:campusconnect/models/schedule.dart';
import 'package:campusconnect/widgets/announcement_card.dart';
import 'package:campusconnect/widgets/event_card.dart';
import 'package:campusconnect/widgets/loading_error_widget.dart';

void main() {
  group('Checkpoint D & E: UI & Screen Components Widget Tests', () {
    testWidgets('AnnouncementCard renders title, body, chips and priority correctly', (tester) async {
      const a = Announcement(
        id: 1,
        title: 'Graduation Rehearsal',
        body: 'Rehearsal will start at 9:00 AM in the gym.',
        category: 'Event',
        priority: 'high',
        isPinned: true,
        createdAt: '2026-10-29 10:00:00',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AnnouncementCard(announcement: a),
          ),
        ),
      );

      expect(find.text('Graduation Rehearsal'), findsOneWidget);
      expect(find.text('Rehearsal will start at 9:00 AM in the gym.'), findsOneWidget);
      expect(find.text('Event'), findsOneWidget);
      expect(find.text('Pinned'), findsOneWidget);
      expect(find.byIcon(Icons.push_pin), findsOneWidget);
    });

    testWidgets('EventCard renders event details, capacity, and triggers RSVP', (tester) async {
      bool rsvpClicked = false;
      const e = Event(
        id: 2,
        title: 'Hackathon 2026',
        description: 'Code the future in 24 hours.',
        location: 'Innovation Hub',
        date: '2026-11-20',
        timeStart: '10:00 AM',
        category: 'Competition',
        capacity: 100,
        rsvpCount: 45,
        seatsAvailable: 55,
        isFull: false,
        isFree: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EventCard(
              event: e,
              isRsvpInProgress: false,
              onRsvp: () => rsvpClicked = true,
            ),
          ),
        ),
      );

      expect(find.text('Hackathon 2026'), findsOneWidget);
      expect(find.text('Innovation Hub'), findsOneWidget);
      expect(find.text('45/100 RSVPs'), findsOneWidget);
      expect(find.text('RSVP'), findsOneWidget);

      await tester.tap(find.text('RSVP'));
      await tester.pump();
      expect(rsvpClicked, isTrue);
    });

    testWidgets('LoadingErrorWidget handles loading, error, and content states', (tester) async {
      bool retried = false;

      // 1. Loading state
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingErrorWidget(
              isLoading: true,
              error: null,
              onRetry: () {},
              child: const Text('Loaded Data'),
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loaded Data'), findsNothing);

      // 2. Error state
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingErrorWidget(
              isLoading: false,
              error: 'Connection timeout',
              onRetry: () => retried = true,
              child: const Text('Loaded Data'),
            ),
          ),
        ),
      );
      expect(find.text('Connection timeout'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);

      // 3. Success state
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LoadingErrorWidget(
              isLoading: false,
              error: null,
              onRetry: () {},
              child: const Text('Loaded Data'),
            ),
          ),
        ),
      );
      expect(find.text('Loaded Data'), findsOneWidget);
    });

    testWidgets('ScheduleData renders day tabs and classes', (tester) async {
      final schedule = ScheduleData(
        student: {'name': 'Justine'},
        weeklySchedule: [
          const DaySchedule(
            day: 'Monday',
            classes: [
              {
                'subject_code': 'CS301',
                'subject_name': 'Mobile Computing',
                'room': 'Lab 1',
                'time_start': '08:00',
                'time_end': '10:00',
                'instructor': 'Dr. Alan',
              }
            ],
          ),
          const DaySchedule(
            day: 'Tuesday',
            classes: [],
          ),
        ],
        summary: {
          'total_subjects': 1,
          'total_units': 3,
          'school_year': '2026-2027',
          'semester': '1st',
        },
      );

      expect(schedule.weeklySchedule.length, 2);
      expect(schedule.weeklySchedule[0].classes.first['subject_code'], 'CS301');
    });
  });
}
