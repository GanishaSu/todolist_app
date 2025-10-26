import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:todolist_app/data/todo_data.dart';
import 'package:todolist_app/widgets/detail_todo.dart';
import 'package:todolist_app/widgets/dialog_box.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _todobox = Hive.box('todo');
  TodoDatabase db = TodoDatabase();

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, List<dynamic>> _events = {};
  List<dynamic> _selectedEvents = [];

  final _controller = TextEditingController();


  @override
  void initState() {
    super.initState();
    // Memuat data dari Hive
    if (_todobox.get("TODOLIST") == null) {
      db.createInitialData();
    } else {
      db.loadData();
    }
    _selectedDay = _focusedDay;
    _loadEvents();
  }

  // Mengubah list [Judul, Selesai, Tanggal, ...] menjadi Map<DateTime, List>
  void _loadEvents() {
    _events = {};
    for (var item in db.todo) {
      // Normalisasi tanggal (abaikan jam)
      DateTime eventDate = DateTime(item[2].year, item[2].month, item[2].day);

      if (_events[eventDate] == null) {
        _events[eventDate] = [];
      }
      _events[eventDate]!.add(item);
    }
    // Perbarui event untuk hari yang dipilih
    _selectedEvents = _getEventsForDay(_selectedDay!);
    setState(() {});
  }

  // Fungsi yang dipanggil oleh TableCalendar
  List<dynamic> _getEventsForDay(DateTime day) {
    DateTime normalizedDay = DateTime(day.year, day.month, day.day);
    return _events[normalizedDay] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
        _selectedEvents = _getEventsForDay(selectedDay);
      });
    }
  }


  void _sortTasks() {
    db.todo.sort((a, b) => a[2].compareTo(b[2]));
    _loadEvents();
  }

  void saveTask(String taskName, DateTime taskDate, bool isAllDay, int priority, String? imagePath){
    setState(() {
      db.todo.add([taskName, false, taskDate, isAllDay, priority, imagePath]);
    });
    Navigator.of(context).pop();
    _sortTasks();
    db.updateDatabase();

    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Tugas baru berhasil disimpan."),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void saveEditedTask(List item, String newTaskName, DateTime newTaskDate, bool newIsAllDay, int newPriority, String? newImagePath) {
    setState(() {
      item[0] = newTaskName;
      item[2] = newTaskDate;
      item[3] = newIsAllDay;
      item[4] = newPriority;
      item[5] = newImagePath; // Update image
    });
    Navigator.of(context).pop();
    _sortTasks();
    db.updateDatabase();

    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Tugas berhasil diperbarui."),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void editTask(List item) {
    _controller.text = item[0];
    DateTime initialDate = item[2];
    bool initialIsAllDay = item[3];
    int initialPriority = item[4];
    String? initialImagePath = item[5];

    showDialog(
        context: context,
        builder: (context) {
          return DialogBox(
            controller: _controller,
            initialDate: initialDate,
            initialIsAllDay: initialIsAllDay,
            initialPriority: initialPriority,
            initialImagePath: initialImagePath,
            onSave: (newTaskName, newTaskDate, isAllDay, priority, imagePath) {
              saveEditedTask(item, newTaskName, newTaskDate, isAllDay, priority, imagePath);
            },
            onCancel: () => Navigator.of(context).pop(),
          );
        });
  }

  void deleteTask(List item){
    setState(() {
      db.todo.remove(item);
    });
    _loadEvents();
    db.updateDatabase();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Tugas berhasil dihapus."),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void showTaskDetails(List item) {
    showDialog(
      context: context,
      builder: (context) {
        return DetailTodo(
          item: item,
          onEdit: () {
            Navigator.of(context).pop();
            editTask(item);
          },
          onDelete: () {
            Navigator.of(context).pop();
            deleteTask(item);
          },
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: const Text("Kalender Tugas"),
        elevation: 1,
        backgroundColor: Colors.orange.shade300,
      ),
      body: Column(
        children: [
          TableCalendar(
            locale: 'id_ID', // Menggunakan bahasa Indonesia
            firstDay: DateTime.utc(2010, 1, 1),
            lastDay: DateTime.utc(2040, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            eventLoader: _getEventsForDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: _onDaySelected,
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() {
                  _calendarFormat = format;
                });
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            // Style Kalender
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.orange.shade300,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.orange.shade800,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.orange.shade700,
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: const HeaderStyle(
              formatButtonShowsNext: false,
              titleCentered: true,
            ),
          ),
          const SizedBox(height: 8.0),
          // Judul untuk list event
          Text(
            "Tugas untuk ${DateFormat('d MMMM yyyy', 'id_ID').format(_selectedDay!)}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          // List event
          Expanded(
            child: ListView.builder(
              itemCount: _selectedEvents.length,
              itemBuilder: (context, index) {
                final event = _selectedEvents[index];
                // Kita gunakan ListTile sederhana di sini
                // Saat diklik, akan memicu detail dialog
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange.shade200),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: ListTile(
                    onTap: () => showTaskDetails(event),
                    leading: Icon(
                      event[1] // isCompleted
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: event[1] ? Colors.green : Colors.grey,
                    ),
                    title: Text(
                      event[0], // taskName
                      style: TextStyle(
                        decoration: event[1] ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(
                      event[3] // isAllDay
                          ? 'Seharian'
                          : DateFormat('HH:mm', 'id_ID').format(event[2]), // taskDate
                    ),
                    trailing: _buildPriorityIcon(event[4]), // priority
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Helper untuk ikon prioritas (copy dari todo_widget)
  Widget _buildPriorityIcon(int priority) {
    switch (priority) {
      case 1:
        return Icon(Icons.flag, color: Colors.blue[600], size: 20);
      case 2:
        return Icon(Icons.flag, color: Colors.red[600], size: 20);
      default:
        return const SizedBox.shrink();
    }
  }
}
