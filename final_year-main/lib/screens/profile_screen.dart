import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F0F8),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Profile"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person, size: 100, color: Colors.black),
            SizedBox(height: 20),
            Text(
              "User Profile",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.black),
            ),
            SizedBox(height: 10),
            Text(
              "SAP ID: 12345678", // Replace with actual user data
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.grey[600]),
            ),
            Text(
              "Email: user@example.com", // Replace with actual user email
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
