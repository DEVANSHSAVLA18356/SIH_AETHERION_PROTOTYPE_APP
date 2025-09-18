import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/rendering.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'CoursesScreen.dart';
import 'SubmissionsScreen.dart';
import 'custom_drawer.dart';
import 'custom_bottom_nav.dart';
import 'calendar_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin{
  String? sapId;
  PersistentTabController _controller = PersistentTabController(initialIndex: 0);
  // Create a ValueNotifier to control navbar visibility
  ValueNotifier<bool> _isNavBarVisible = ValueNotifier<bool>(true);

  // Function to toggle the navbar visibility
  void toggleNavBar(bool isVisible) {
    _isNavBarVisible.value = isVisible;
  }
  ScrollController _scrollController = ScrollController();
  bool _isAppBarVisible = true;
  double presentPercentage = 0.0;
  double absentPercentage = 0.0;
  String attendanceMessage = "";
  int unreadCount = 0;
  String selectedMonth = DateTime.now().month.toString().padLeft(2, '0');
  Map<String, Map<String, dynamic>> attendanceData = {};
  late Animation<double> _animation;
  late AnimationController _ellipseAnimationController;


  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    _fetchUserSapId();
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

  void _handleScroll() {
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      if (_isAppBarVisible) setState(() => _isAppBarVisible = false);
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (!_isAppBarVisible) setState(() => _isAppBarVisible = true);
    }
  }
  @override
  void dispose() {
    _ellipseAnimationController.dispose();
    super.dispose();
  }


  Future<void> _fetchUserSapId() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        // Step 1: Fetch user document using UID (recommended)
        QuerySnapshot query = await FirebaseFirestore.instance
            .collection('students')
            .where('uid', isEqualTo: user.uid) // 🔍 Use UID instead of SAP ID
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {
          String fetchedSapId = query.docs.first['sapId'] ?? "";

          if (fetchedSapId.isNotEmpty) {
            setState(() {
              sapId = fetchedSapId; // ✅ Set SAP ID
            });

            print("✅ SAP ID Found: $sapId");

            // Fetch attendance and notifications after SAP ID is set
            _fetchUnreadNotifications();
            _fetchAttendanceByMonth();
          } else {
            print("❌ SAP ID field is empty in Firestore!");
          }
        } else {
          print("❌ No student record found for UID: ${user.uid}");
        }
      } catch (e) {
        print("❌ Error fetching SAP ID: $e");
      }
    } else {
      print("❌ No user logged in.");
    }
  }

  Future<void> _fetchAttendanceByMonth() async {
    if (sapId == null) return;

    try {
      DocumentSnapshot userDoc =
      await FirebaseFirestore.instance.collection('users').doc(sapId).get();

      if (userDoc.exists && userDoc.data() != null) {
        var userData = userDoc.data() as Map<String, dynamic>;
        if (userData['attendance'] is DocumentReference) {
          _fetchAttendanceData(userData['attendance']);
        }
      }
    } catch (e) {
      print("❌ Error fetching user data: $e");
    }
  }

  Future<void> _fetchAttendanceData(DocumentReference attendanceRef) async {
      try {
        if (sapId == null || sapId!.isEmpty) {
          print("❌ Error: SAP ID is empty!");
          return;
        }

        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('students')
            .where('sapId', isEqualTo: sapId)
            .limit(1)
            .get();

        if (querySnapshot.docs.isEmpty) {
          print("❌ No student record found for SAP ID: $sapId");
          setState(() {
            presentPercentage = 0;
            absentPercentage = 0;
            attendanceMessage = "No attendance data available";
          });
          return;
        }

        DocumentSnapshot studentDoc = querySnapshot.docs.first;
        Map<String, dynamic>? data = studentDoc.data() as Map<String, dynamic>?;

        if (data == null || !data.containsKey("attendance")) {
          print("❌ No attendance data found.");
          setState(() {
            presentPercentage = 0;
            absentPercentage = 0;
            attendanceMessage = "No attendance data available"; // ✅ Update message

          });
          return;
        }

        Map<String, dynamic> attendance = data["attendance"];
        int presentCount = 0;
        int totalCount = 0;

        String selectedMonthFormatted = "2025-$selectedMonth";
        // ✅ Filter Attendance by Selected Month (yyyy-MM)
        attendance.forEach((subject, subjectData) {
          if (subjectData is Map<String, dynamic>) {
            // ✅ Loop through dates within the subject
            subjectData.forEach((date, timeSlots) {
              if (date.startsWith(selectedMonthFormatted)) { // Matches YYYY-MM
                if (timeSlots is Map<String, dynamic>) {
                  timeSlots.forEach((time, status) {
                    totalCount++;
                    if (status == "present") presentCount++;
                  });
                }
              }
            });
          }
        });
        if (totalCount == 0) {
          print("❌ No attendance data found for $selectedMonthFormatted");
          setState(() {
            presentPercentage = 0;
            absentPercentage = 0;
            attendanceMessage = "No attendance data available for this month"; // ✅ Message for UI
          });
          return;
        }
        double presentPercentageCalc = totalCount > 0
            ? (presentCount / totalCount) * 100
            : 0;

        double absentPercentageCalc = 100 - presentPercentageCalc;

        print("✅ Attendance Data for $selectedMonthFormatted: Present = $presentCount, Total = $totalCount");

        setState(() {
          presentPercentage = presentPercentageCalc;
          absentPercentage = absentPercentageCalc;
          attendanceMessage = "";
        });
      } catch (e) {
        print("❌ Error fetching attendance: $e");
        setState(() {
          attendanceMessage = "Error fetching attendance data"; // ✅ Error message
        });
      }
  }

    Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    // Navigate to Login Screen and remove all previous routes
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginScreen()),
          (Route<dynamic> route) => false,
    );
  }


  void _fetchUnreadNotifications() {
    if (sapId == null) return;

    FirebaseFirestore.instance
        .collection('notifications')
        .where('sapId', isEqualTo: sapId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .listen((snapshot) {
      setState(() {
        unreadCount = snapshot.docs.length;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<bool>(
        valueListenable: _isNavBarVisible,
        builder: (context, isVisible, child) {
          return isVisible
              ? CustomBottomNavBar(
            controller: _controller,
            screens: _buildScreens(),
          )
              : _buildScreens()[_controller.index]; // Show only the selected screen when navbar is hidden
        },
      ), // Show only the selected screen when navbar is hidden
    );
  }

  List<Widget> _buildScreens() {
    return [
      _buildStudentDashboard(),
      CalendarScreen(isNavBarVisible: _isNavBarVisible, sapId: sapId ?? ''),
      CoursesScreen(),
      SubmissionsScreen(),
    ];
  }

  Widget _buildStudentDashboard() {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _isAppBarVisible
          ? AppBar(
        title: Text('Dashboard', style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold)),
        backgroundColor: Color(0x88BFEDFF),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications, color: Colors.black),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (context) => NotificationScreen()),
                  );
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(minWidth: 20, minHeight: 20),
                    child: Text(
                      '$unreadCount',
                      style: TextStyle(color: Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      )
          : null,
      drawer: CustomDrawer(
        onDrawerOpen: () {
          setState(() {
            _isNavBarVisible.value = false; // Hide navbar when drawer opens
          });
        },
        onDrawerClose: () {
          setState(() {
            _isNavBarVisible.value = true; // Show navbar when drawer closes
          });
        }, // Show navbar when drawer closes
    onLogout: () {
    toggleNavBar(false); // Hide navbar when logging out
    Future.delayed(Duration(milliseconds: 200), () {
    Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (context) => LoginScreen()),
    (Route<dynamic> route) => false, // Clears everything before LoginScreen
    );
    });
    },sapId: sapId ?? ''),
      body: Stack(
        children: [
          // Ellipse Background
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
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: ListView(
                controller: _scrollController,
                physics: BouncingScrollPhysics(),
                children: [
                  _buildMonthSelector(),
                  _buildAttendanceSummary(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: DropdownButton<String>(
        value: selectedMonth,
        dropdownColor: Color(0xFFFFFFFF),
        style: TextStyle(color: Color(0xFF000000), fontSize: 16),
        onChanged: (String? newValue) {
          setState(() {
            selectedMonth = newValue!;
            _fetchAttendanceByMonth();
          });
        },
        items: List.generate(12, (index) {
          String monthNum = (index + 1).toString().padLeft(2, '0');
          return DropdownMenuItem(
            value: monthNum,
            child: Text("Month $monthNum"),
          );
        }),
      ),
    );
  }

  Widget _buildAttendanceSummary() {
    return Card(
      color: Color(0xFFFFFFFF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              attendanceMessage.isNotEmpty
                  ? attendanceMessage
                  : "Attendance Summary - Month $selectedMonth",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF000000),
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: SfCircularChart(
                legend: Legend(
                    isVisible: true, position: LegendPosition.bottom),
                tooltipBehavior: TooltipBehavior(enable: true),
                series: <CircularSeries>[
                  DoughnutSeries<ChartData, String>(
                    dataSource: [
                      ChartData('Present', presentPercentage, Colors.teal),
                      ChartData('Absent', absentPercentage, Colors.amber),
                    ],
                    xValueMapper: (ChartData data, _) => data.label,
                    yValueMapper: (ChartData data, _) => data.value,
                    pointColorMapper: (ChartData data, _) => data.color,
                    explode: true,
                    explodeIndex: 0,
                    dataLabelSettings: DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(
                        fontSize: 14,
                        color: Colors.black, // Change label color here
                      ),
                    ),
              dataLabelMapper: (ChartData data, _) =>
              "${data.value.toStringAsFixed(2)}%", // Format to 2 decimal places
              ),
              ],
            ),
      ),
      ],
    ),
    ),
    );
  }

}

class ChartData {
  final String label;
  final double value;
  final Color color;
  ChartData(this.label, this.value, this.color);
}