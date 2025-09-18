import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class MarksChartScreen extends StatefulWidget {
  final String sapId;

  const MarksChartScreen({super.key, required this.sapId});

  @override
  _MarksChartScreenState createState() => _MarksChartScreenState();
}

class _MarksChartScreenState extends State<MarksChartScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<MarksData> marksList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMarks();
  }

  Future<void> fetchMarks() async {
    DocumentSnapshot marksDoc = await _firestore
        .collection('users')
        .doc(widget.sapId)
        .collection('marks')
        .doc('pt1') // Change this for different tests (e.g., 'pt2', 'pt3')
        .get();

    if (marksDoc.exists) {
      Map<String, dynamic> data = marksDoc.data() as Map<String, dynamic>;
      List<MarksData> tempList = [];

      data.forEach((key, value) {
        tempList.add(MarksData(key, value));
      });

      setState(() {
        marksList = tempList;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Marks Chart')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : marksList.isEmpty
          ? Center(child: Text('No marks found.'))
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: SfCartesianChart(
          primaryXAxis: CategoryAxis(title: AxisTitle(text: 'Questions')),
          primaryYAxis: NumericAxis(title: AxisTitle(text: 'Marks')),
          series: <CartesianSeries<MarksData, String>>[
            ColumnSeries<MarksData, String>(
              dataSource: marksList,
              xValueMapper: (MarksData marks, _) => marks.question,
              yValueMapper: (MarksData marks, _) => marks.marks,
              dataLabelSettings: DataLabelSettings(isVisible: true),
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }
}

class MarksData {
  final String question;
  final int marks;

  MarksData(this.question, this.marks);
}
