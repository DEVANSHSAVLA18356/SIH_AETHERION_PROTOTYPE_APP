import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> with SingleTickerProviderStateMixin {
  final User? user = FirebaseAuth.instance.currentUser;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _controller = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
      lowerBound: 0.5,
      upperBound: 1.0,
    )..repeat(reverse: true);

    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Function to check if a date is tomorrow
  bool isDueTomorrow(String dueDate) {
    DateTime now = DateTime.now();
    DateTime tomorrow = now.add(Duration(days: 1));
    DateTime assignmentDueDate = DateTime.parse(dueDate);

    return assignmentDueDate.year == tomorrow.year &&
        assignmentDueDate.month == tomorrow.month &&
        assignmentDueDate.day == tomorrow.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Notifications"),
        backgroundColor: Color(0x88BFEDFF),
      ),
      body: Stack(
        children: [
          // Background Animations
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
                  color: Color(0x88BFEDFF).withOpacity(0.5),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -180,
            child: ScaleTransition(
              scale: _animation,
              child: Container(
                width: 425,
                height: 425,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFFCCEA).withOpacity(0.6),
                ),
              ),
            ),
          ),

          // Fetch Assignments
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('assignments').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error fetching notifications"));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text("No assignments found"));
              }

              var notifications = snapshot.data!.docs.where((doc) {
                var data = doc.data() as Map<String, dynamic>;
                return isDueTomorrow(data['dueDate']);
              }).toList();

              if (notifications.isEmpty) {
                return Center(child: Text("No upcoming due dates"));
              }

              return ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  var assignment = notifications[index].data() as Map<String, dynamic>;
                  return Card(
                    margin: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    color: Colors.white,
                    child: ListTile(
                      title: Text("Assignment Due Tomorrow!", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                      subtitle: Text("${assignment['subject']} - ${assignment['experimentNo']}\nDue Date: ${assignment['dueDate']}"),
                      trailing: Icon(Icons.warning, color: Colors.orange),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
