import '../utils/json_helpers.dart';

class Event {
  final int id;
  final String title;
  final String description;
  final String location;
  final String date;
  final String timeStart;
  final String category;
  final int capacity;
  final int rsvpCount;
  final int seatsAvailable;
  final bool isFull;
  final bool isFree;
  final Map<String, dynamic>? organizer;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.date,
    required this.timeStart,
    required this.category,
    required this.capacity,
    required this.rsvpCount,
    required this.seatsAvailable,
    required this.isFull,
    required this.isFree,
    this.organizer,
  });

  String get displayDate {
    if (date.length >= 10) return date.substring(0, 10);
    return date;
  }

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: asInt(json['id']),
        title: asString(json['title']),
        description: asString(json['description']),
        location: asString(json['location']),
        date: asString(json['date']),
        timeStart: asString(json['time_start']),
        category: asString(json['category']),
        capacity: asInt(json['capacity']),
        rsvpCount: asInt(json['rsvp_count']),
        seatsAvailable: asInt(json['seats_available']),
        isFull: asBool(json['is_full']),
        isFree: asBool(json['is_free'], fallback: true),
        organizer: asStringMap(json['organizer']),
      );
}
