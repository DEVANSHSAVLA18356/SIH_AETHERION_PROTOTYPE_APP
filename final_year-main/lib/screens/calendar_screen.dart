import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'custom_drawer.dart';

class CalendarScreen extends StatefulWidget {
  final ValueNotifier<bool> isNavBarVisible; // Notifier to control bottom nav visibility
  final String sapId;
  CalendarScreen({required this.isNavBarVisible, required this.sapId});

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> with SingleTickerProviderStateMixin{
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, String>>> _events = {};
  late Animation<double> _animation;
  late AnimationController _ellipseAnimationController;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;

    // Normalize the current day to use as key
    DateTime today = _normalizeDate(DateTime.now());
    _events = {
      today: [
        {'title': 'Basic Mathematics', 'time': '08:00 AM - 08:45 AM'},
        {'title': 'English Grammar', 'time': '10:00 AM - 11:10 AM'},
        {'title': 'Science', 'time': '12:00 PM - 12:45 PM'},
        {'title': 'World History', 'time': '01:00 PM - 01:50 PM'},
      ],
    };
    _ellipseAnimationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(
        parent: _ellipseAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  /// Helper function to normalize a DateTime object (set time to midnight)
  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Returns events for a given day by normalizing the date
  List<Map<String, String>> _getEventsForDay(DateTime day) {
    return _events[_normalizeDate(day)] ?? [];
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginScreen()),
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Calendar',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0x88BFEDFF),
        iconTheme: IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      drawer: CustomDrawer(
        onDrawerOpen: () => widget.isNavBarVisible.value = false, // Hide Bottom NavBar
        onDrawerClose: () => widget.isNavBarVisible.value = true,  // Show Bottom NavBar
        onLogout: () {
          Navigator.of(context).pop(); // Close the drawer
          widget.isNavBarVisible.value = false;
          _logout();
        }, sapId: widget.sapId,
      ),
      body: Stack(
        children: [
          // Animated Ellipse Backgrounds similar to HomeScreen
          Positioned(
            top: -100,
            left: -150,
            child: ScaleTransition(
              scale: _animation,
              child: Container(
              width: 375,
              height: 375,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x88BFEDFF).withOpacity(0.5), // Wine with opacity
              ),
            ),
          ),
      ),
          Positioned(
            bottom: -150,
            right: -200,
            child: ScaleTransition(
    scale: _animation,
    child: Container(
              width: 425,
              height: 425,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFFCCEA).withOpacity(0.6), // Darker Wine
              ),
            ),
          ),
          ),
          Container(
            child: Column(
              children: [
                _buildCalendar(),
                SizedBox(height: 10),
                Expanded(child: _buildEventList()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // Header with title and toggle button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Calendar View",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              IconButton(
                icon: Icon(Icons.swap_horiz, color: Colors.black),
                onPressed: () {
                  setState(() {
                    _calendarFormat = _calendarFormat == CalendarFormat.week ? CalendarFormat.month : CalendarFormat.week;
                  });
                },
              ),
            ],
          ),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 5,
            child: TableCalendar(
              firstDay: DateTime.utc(2023, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                todayDecoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                outsideTextStyle: TextStyle(color: Colors.grey),
                weekendTextStyle: TextStyle(color: Colors.redAccent),
              ),
              headerStyle: HeaderStyle(
                titleCentered: true,
                formatButtonVisible: false,
                titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventList() {
    // Build a list similar to a Google Calendar style timeline
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: 24,
      itemBuilder: (context, index) {
        String timeLabel = '${index.toString().padLeft(2, '0')}:00';
        final events = _getEventsForDay(_selectedDay ?? DateTime.now());
        final event = events.firstWhere(
              (e) => e['time']!.startsWith(timeLabel),
          orElse: () => {},
        );

        return Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 50,
                child: Text(timeLabel, style: TextStyle(color: Colors.grey, fontSize: 14)),
              ),
              if (event.isNotEmpty)
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      // Show detailed info on tap
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(event['title']!),
                          content: Text("Time: ${event['time']!}"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text("Close"),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.only(left: 10),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        event['title']!,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
