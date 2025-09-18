import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class SubmissionsScreen extends StatefulWidget {
  @override
  _SubmissionsScreenState createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends State<SubmissionsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> fetchAssignments() async {
    List<Map<String, dynamic>> assignments = [];

    try {
      QuerySnapshot subjectsSnapshot =
      await FirebaseFirestore.instance.collection('assignments').get();

      for (var subjectDoc in subjectsSnapshot.docs) {
        String subjectName = subjectDoc.id;

        Map<String, dynamic> assignmentData =
        subjectDoc.data() as Map<String, dynamic>;

        assignmentData.forEach((assignmentId, data) {
          if (data is Map<String, dynamic>) {
            assignments.add({
              'id': assignmentId,
              'subject': subjectName,
              'description': data['description'] ?? 'No Description',
              'dueDate': data['dueDate'] ?? 'N/A',
              'fileURL': data['fileURL'] ?? '',
              'classId': data['classId'] ?? '',
              'teacherId': data['teacherId'] ?? '',
            });
          }
        });
      }
    } catch (e) {
      print("Error fetching assignments: $e");
    }

    return assignments;
  }

  String fixUrlEncoding(String url) {
    try {
      String decodedUrl = Uri.decodeFull(url);
      RegExp regex = RegExp(r'\/o\/(.*?)\?alt=media');
      String? filePath = regex.firstMatch(decodedUrl)?.group(1);

      if (filePath != null) {
        String encodedPath =
        Uri.encodeComponent(filePath).replaceAll('%2F', '/');
        String fixedUrl = decodedUrl.replaceFirst(filePath, encodedPath);

        return fixedUrl;
      }

      return decodedUrl;
    } catch (e) {
      print("Error fixing Firebase URL: $e");
      return url;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Submissions")),
      body: Stack(
    children: [
    // Animated Ellipses
    Positioned(
    top: -100,
      left: -150,
      child: ScaleTransition(
        scale: _animation,
        child: Container(
          width: 400,
          height: 400,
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
    width: 450,
    height: 450,
    decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: Color(0xFFFFCCEA).withOpacity(0.6), // Darker Wine
    ),
    ),
    ),
    ),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchAssignments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error loading assignments"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No assignments available"));
          }

          List<Map<String, dynamic>> assignments = snapshot.data!;

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              var assignment = assignments[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 5,
                margin: EdgeInsets.only(bottom: 20),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blueAccent, Colors.lightBlueAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assignment['subject'] ?? 'No Subject',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          assignment['description'] ?? 'No Description',
                          style: TextStyle(color: Colors.white70),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Due: ${assignment['dueDate'] ?? 'N/A'}",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.yellowAccent,
                          ),
                        ),
                        SizedBox(height: 10),
                        GestureDetector(
                          onTap: () async {
                            String? url = assignment['fileURL'];

                            if (url == null || url.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text("File URL is missing")),
                              );
                              return;
                            }

                            String finalUrl = fixUrlEncoding(url);
                            print("Final Fixed URL: $finalUrl");

                            Uri uri = Uri.parse(finalUrl);
                            bool isValidUrl = await canLaunch(uri.toString());
                            if (!isValidUrl) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text("Invalid file URL")),
                              );
                              return;
                            }

                            await launchUrl(uri,
                                mode: LaunchMode.externalApplication);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "Download File",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      ]),
    );
  }
}
