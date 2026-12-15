
import 'package:flutter/material.dart';

import '../models/calendar_event_model.dart';
import '../presenters/calendar_presenter.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final CalendarPresenter _presenter = CalendarPresenter();

  DateTime _currentMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  List<CalendarEvent> _events = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  // Convert a DateTime into yyyy-MM-dd.
  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Convert TimeOfDay into HH:mm.
  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  // Convert stored HH:mm into a readable time.
  String _displayTime(String time) {
    final parts = time.split(':');

    if (parts.length != 2) {
      return time;
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null || minute == null ||
        hour < 0 || hour > 23 ||
        minute < 0 || minute > 59) {
      return time;
    }

    return TimeOfDay(
      hour: hour,
      minute: minute,
    ).format(context);
  }

  // Load events for the selected date.
  Future<void> _loadEvents() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final events = await _presenter.getEventsForDate(
        _formatDate(_selectedDate),
      );

      if (!mounted) return;

      setState(() {
        _events = events;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading events: $e')),
      );
    }
  }

  // Move to the previous month.
  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month - 1,
      );
    });
  }

  // Move to the next month.
  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + 1,
      );
    });
  }

  // Select a calendar date.
  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });

    _loadEvents();
  }

  // Display the Add Event dialog.
  
Future<void> _showAddEventDialog() async {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  TimeOfDay startTime = TimeOfDay.now();

  TimeOfDay endTime = TimeOfDay(
    hour: (startTime.hour + 1) % 24,
    minute: startTime.minute,
  );

  bool isSaving = false;

  try {
    final eventAdded = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Add Event'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Event Title',
                        hintText: 'Enter event title',
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Enter event description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time),
                      title: const Text('Start Time'),
                      subtitle: Text(startTime.format(dialogContext)),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final pickedTime = await showTimePicker(
                            context: dialogContext,
                            initialTime: startTime,
                          );

                          if (pickedTime != null) {
                            setDialogState(() {
                              startTime = pickedTime;
                            });
                          }
                        },
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time_filled),
                      title: const Text('End Time'),
                      subtitle: Text(endTime.format(dialogContext)),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final pickedTime = await showTimePicker(
                            context: dialogContext,
                            initialTime: endTime,
                          );

                          if (pickedTime != null) {
                            setDialogState(() {
                              endTime = pickedTime;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final title = titleController.text.trim();
                          final description =
                              descriptionController.text.trim();

                          if (title.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter an event title.',
                                ),
                              ),
                            );
                            return;
                          }

                          final start =
                              startTime.hour * 60 + startTime.minute;
                          final end =
                              endTime.hour * 60 + endTime.minute;

                          if (end <= start) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'End time must be later than start time.',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            await _presenter.addEvent(
                              title: title,
                              description: description,
                              date: _formatDate(_selectedDate),
                              startTime: _formatTime(startTime),
                              endTime: _formatTime(endTime),
                            );

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext, true);
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() {
                              isSaving = false;
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error adding event: $e'),
                              ),
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) return;

    if (eventAdded == true) {
      await _loadEvents();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event added successfully!'),
        ),
      );
    }
  } finally {
    titleController.dispose();
    descriptionController.dispose();
  }
}


  // Delete an event.
  Future<void> _deleteEvent(String eventId) async {
    try {
      await _presenter.deleteEvent(eventId);

      await _loadEvents();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting event: $e')),
      );
    }
  }

  // Build the monthly calendar.
  Widget _buildCalendar() {
    final daysInMonth = DateUtils.getDaysInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );

    final firstWeekday = DateTime(
      _currentMonth.year,
      _currentMonth.month,
      1,
    ).weekday % 7;

    return Column(
      children: [
        Row(
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),

        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: firstWeekday + daysInMonth,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            if (index < firstWeekday) {
              return const SizedBox();
            }

            final day = index - firstWeekday + 1;

            final date = DateTime(
              _currentMonth.year,
              _currentMonth.month,
              day,
            );

            final isSelected =
                date.year == _selectedDate.year &&
                date.month == _selectedDate.month &&
                date.day == _selectedDate.day;

            final now = DateTime.now();

            final isToday =
                date.year == now.year &&
                date.month == now.month &&
                date.day == now.day;

            return GestureDetector(
              onTap: () => _selectDate(date),
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.blue
                      : isToday
                          ? Colors.blue.withOpacity(0.15)
                          : null,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: isSelected ? Colors.white : null,
                      fontWeight: isToday || isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month navigation.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _previousMonth,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  '${_monthName(_currentMonth.month)} '
                  '${_currentMonth.year}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _nextMonth,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Monthly calendar.
            _buildCalendar(),

            const Divider(height: 35),

            // Selected date.
            Text(
              'Events for ${_selectedDate.month}/'
              '${_selectedDate.day}/${_selectedDate.year}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // Events list.
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (_events.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No events scheduled for this day.',
                  ),
                ),
              )
            else
              ..._events.map(
                (event) => Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.event,
                      color: Colors.blue,
                    ),
                    title: Text(event.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (event.description.isNotEmpty)
                          Text(event.description),

                        const SizedBox(height: 5),

                        Text(
                          '${_displayTime(event.startTime)} - '
                          '${_displayTime(event.endTime)}',
                        ),
                      ],
                    ),
                    isThreeLine: event.description.isNotEmpty,
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () => _deleteEvent(event.id),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Add event button.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showAddEventDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Event'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Convert month number into a readable name.
  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }
}
