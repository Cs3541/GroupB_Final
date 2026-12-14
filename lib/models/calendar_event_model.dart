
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

  factory CalendarEvent.fromMap(
    String id,
    Map<dynamic, dynamic> data,
  ) {
    return CalendarEvent(
      id: id,
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      date: data['date']?.toString() ?? '',
      startTime: data['startTime']?.toString() ?? '',
      endTime: data['endTime']?.toString() ?? '',
    );
  }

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
