
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/calendar_event_model.dart';

class CalendarPresenter {
  final DatabaseReference _database =
      FirebaseDatabase.instance.ref();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get all events belonging to the logged-in user.
  Future<List<CalendarEvent>> loadEvents() async {
    final user = _auth.currentUser;

    if (user == null) {
      return [];
    }

    final snapshot = await _database
        .child('calendar_events/${user.uid}')
        .get();

    if (!snapshot.exists || snapshot.value == null) {
      return [];
    }

    final data = snapshot.value as Map<dynamic, dynamic>;

    return data.entries.map((entry) {
      return CalendarEvent.fromMap(
        entry.key.toString(),
        entry.value as Map<dynamic, dynamic>,
      );
    }).toList();
  }

  // Add a new event.
  Future<void> addEvent({
    required String title,
    required String description,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    final eventReference = _database
        .child('calendar_events/${user.uid}')
        .push();

    final event = CalendarEvent(
      id: eventReference.key!,
      title: title,
      description: description,
      date: date,
      startTime: startTime,
      endTime: endTime,
    );

    await eventReference.set(event.toMap());
  }

  // Delete an event.
  Future<void> deleteEvent(String eventId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await _database
        .child('calendar_events/${user.uid}/$eventId')
        .remove();
  }

  // Get events for a selected date.
  Future<List<CalendarEvent>> getEventsForDate(
    String date,
  ) async {
    final events = await loadEvents();

    final filteredEvents = events.where((event) {
      return event.date == date;
    }).toList();

    // HH:mm format sorts chronologically as text.
    filteredEvents.sort(
      (a, b) => a.startTime.compareTo(b.startTime),
    );

    return filteredEvents;
  }
}
