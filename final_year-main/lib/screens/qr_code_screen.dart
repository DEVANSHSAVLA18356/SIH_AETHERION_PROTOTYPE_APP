import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';


class QRCodeScreen extends StatefulWidget {
  final String sapId;
  QRCodeScreen({required this.sapId});// Receive SAP ID from previous screen
  @override
  _QRCodeScreenState createState() => _QRCodeScreenState();
}

class _QRCodeScreenState extends State<QRCodeScreen> {
  String studentName = "Fetching...";
  String qrData  = "";
  ScreenshotController screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    fetchStudentData();
  }

  /// Fetch SAP ID & Name from Firestore
  Future<void> fetchStudentData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        QuerySnapshot querySnapshot = await FirebaseFirestore.instance
            .collection('students')
            .where('sapId', isEqualTo: widget.sapId) // 🔥 Query by sapId
            .limit(1)
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          var student = querySnapshot.docs.first;
          setState(() {
            studentName = student['name']; // Fetch student name
            qrData = "SAP ID: ${widget.sapId}, Name: $studentName"; // Store QR data
          });
        } else {
          setState(() {
            studentName = "Not Found";
            qrData = "No data available";
          });
        }
      }} catch (e) {
      print("Error fetching student details: $e");
      setState(() {
        studentName = "Error";
        qrData = "Failed to fetch data";
      });
    }
  }

    @override
    Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(title: Text("QR Code"), backgroundColor: Color(0x88BFEDFF)),
    body: Center(
    child: qrData.isEmpty
    ? CircularProgressIndicator() // Show loading while fetching data
        : Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Text(
    "Student: $studentName",
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
    SizedBox(height: 20),
    QrImageView(
    data: qrData, // Use fetched data
    version: QrVersions.auto,
    size: 200.0,
    ),
    SizedBox(height: 20),
    Text(
    "SAP ID: ${widget.sapId}",
    style: TextStyle(fontSize: 16, color: Colors.grey),
    ),
    ],
    ),
    ),
    );
    }
  }