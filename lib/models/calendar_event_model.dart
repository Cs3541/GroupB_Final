
class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final String date;
  final String startTime;
  final String endTime;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  // Converter for Firebase data into a CalendarEvent object
  factory CalendarEvent.fromMap(
      String id, Map<dynamic, dynamic> data) {
    return CalendarEvent(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      date: data['date'] ?? '',
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
    );
  }

  // Converter for converting a CalendarEvent object into Firebase data
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}
