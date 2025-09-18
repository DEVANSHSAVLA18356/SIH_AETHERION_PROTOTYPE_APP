import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'attendance_screen.dart';
import 'marks_screen.dart';
import 'qr_code_screen.dart';

class CustomDrawer extends StatelessWidget {
  final VoidCallback onDrawerOpen;
  final VoidCallback onDrawerClose;
  final VoidCallback onLogout;
  final String sapId;

  CustomDrawer({
    required this.onDrawerOpen,
    required this.onDrawerClose,
    required this.onLogout,
    required this.sapId,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.7, // 70% of screen width
      child: Drawer(
        backgroundColor: Color(0xFFFFFFFF), // White background
        child: Column(
          children: [
            // Flat Header (No Curves)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              color: Color(0x88BFEDFF), // Background color
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Align text to left
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Color(0xFF000000)),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "User Name",
                    style: TextStyle(
                      color: Color(0xFF000000),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    FirebaseAuth.instance.currentUser?.email ?? "No Email",
                    style: TextStyle(color: Color(0xFF000000), fontSize: 14),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // Drawer Items
            _buildDrawerItem(
              icon: Icons.home,
              text: "Home",
              onTap: () {
                Navigator.pop(context);
              },
            ),
            _buildDrawerItem(
              icon: Icons.assignment,
              text: "Attendance",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AttendanceScreen(sapId: sapId)),
                );
              },
            ),
            _buildDrawerItem(
              icon: Icons.bar_chart,
              text: "Marks",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MarksChartScreen(sapId: sapId)),
                );
              },
            ),
            _buildDrawerItem(
              icon: Icons.qr_code,
              text: "Generate QR Code",
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => QRCodeScreen(sapId: sapId))
                );// Close drawer
              },
            ),
            _buildDrawerItem(
              icon: Icons.settings,
              text: "Settings",
              onTap: () {
                Navigator.pop(context);
              },
            ),

            Spacer(),

            // Logout Button (Flat Design)
            Container(
              width: double.infinity,
              color: Color(0xFFFFFFFF), // Background color
              child: TextButton(
                onPressed: () async {
                  Navigator.pop(context); // Close drawer
                  onLogout(); // Call logout function

                  await FirebaseAuth.instance.signOut();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                  );
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: Colors.black),
                    SizedBox(width: 10),
                    Text("Logout", style: TextStyle(color: Colors.black, fontSize: 16)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Function to Build Drawer Items
  Widget _buildDrawerItem({required IconData icon, required String text, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        leading: Icon(icon, color: Color(0xFF000000)), // Icon color
        title: Text(
          text,
          style: TextStyle(
            color: Color(0xFF000000),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
