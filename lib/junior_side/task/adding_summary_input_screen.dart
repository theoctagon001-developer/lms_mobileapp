import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:quickalert/quickalert.dart';
import 'dart:convert';

class JuniorConsiderationSummaryScreen extends StatefulWidget {
  final int teacherOfferedCourseId;
  final bool isLab;

  const JuniorConsiderationSummaryScreen({
    Key? key,
    required this.teacherOfferedCourseId,
    required this.isLab,
  }) : super(key: key);

  @override
  State<JuniorConsiderationSummaryScreen> createState() => _JuniorConsiderationSummaryScreenState();
}

class _JuniorConsiderationSummaryScreenState extends State<JuniorConsiderationSummaryScreen> {
  // Color Scheme
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color previousColor = Color(0xFF6C757D);
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color successColor = Color(0xFF28A745);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color dangerColor = Color(0xFFDC3545);
  static const Color cardBackground = Colors.white;

  late Future<Map<String, dynamic>> _summaryData;

  @override
  void initState() {
    super.initState();
    _summaryData = _fetchSummaryData();
  }

  Future<Map<String, dynamic>> _fetchSummaryData() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.apiBaseUrl}Teachers/summary?teacher_offered_course_id=${widget.teacherOfferedCourseId}'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load summary data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _summaryData = _fetchSummaryData();
    });
  }

  Widget _buildSummaryCard(String type, Map<String, dynamic> data) {
    final total = data['Total'] ?? 0;
    final teacher = data['Teacher'] ?? 0;
    final junior = data['Junior Lecturer'];
    final includeJunior = junior != null;

    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              type,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Consideration Summary:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 6),
            Text(
              '• Best $total submissions will be considered',
              style: TextStyle(
                fontSize: 12,
                color: textSecondary,
              ),
            ),
            if (includeJunior) ...[
              Text(
                '• $teacher from teacher',
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
              Text(
                '• $junior from junior lecturer',
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
            ] else if (teacher > 0) ...[
              Text(
                '• All $teacher from teacher',
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: List.generate(
        widget.isLab ? 3 : 2,
            (index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100,
                    height: 16,
                    color: lightBackground,
                  ),
                  SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    height: 12,
                    color: lightBackground,
                  ),
                  SizedBox(height: 6),
                  Container(
                    width: 200,
                    height: 12,
                    color: lightBackground,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          'Task Considerations',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: primaryColor,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _summaryData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildSkeletonLoader();
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Bootstrap.exclamation_triangle,
                      size: 32,
                      color: dangerColor,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Failed to load summary',
                      style: TextStyle(
                        fontSize: 14,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _refreshData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final summary = snapshot.data!['summary'] is Map ? snapshot.data!['summary'] : {};
            final types = widget.isLab ? ['Quiz', 'Assignment', 'LabTask'] : ['Quiz', 'Assignment'];
            final hasData = summary.isNotEmpty;

            return SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!hasData)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'No consideration data available',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                    ),
                  ...types.where((type) => summary.containsKey(type))
                      .map((type) => _buildSummaryCard(type, summary[type]))
                      .toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}