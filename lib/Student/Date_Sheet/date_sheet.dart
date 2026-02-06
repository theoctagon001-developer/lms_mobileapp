import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:provider/provider.dart';

import '../../alerts/custom_alerts.dart';
import '../../api/ApiConfig.dart';
import '../../provider/student_provider.dart';

class DateSheetScreen extends StatefulWidget {
  const DateSheetScreen({Key? key}) : super(key: key);

  @override
  State<DateSheetScreen> createState() => _DateSheetScreenState();
}

class _DateSheetScreenState extends State<DateSheetScreen> {
  late Future<Map<String, dynamic>> _dateSheetData;
  String _selectedExamType = 'Mid';
  bool _isLoading = false;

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
  static const Color todayHighlightColor = Color(0xFFE8F5E9);
  static const Color borderColor = Color(0xFFE0E0E0);

  @override
  void initState() {
    super.initState();
    final student =
        Provider.of<StudentProvider>(context, listen: false).student;
    if (student != null && student.currentSession != 'N/A') {
      _dateSheetData = _fetchDateSheetData(student.id);
    } else {
      _dateSheetData = Future.value({});
    }
  }

  Future<Map<String, dynamic>> _fetchDateSheetData(int studentId) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.apiBaseUrl}Students/datesheet/$studentId'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        CustomAlert.error(context, 'Error!', 'Failed to load date sheet');
        throw Exception('Failed to load date sheet');
      }
    } catch (e) {
      CustomAlert.error(
          context, 'Error!', 'An error occurred: ${e.toString()}');
      throw Exception('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshData() async {
    final student =
        Provider.of<StudentProvider>(context, listen: false).student;
    if (student != null && student.currentSession != 'N/A') {
      setState(() {
        _dateSheetData = _fetchDateSheetData(student.id);
      });
    }
  }

  Widget _buildExamTypeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textSecondary.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedExamType,
          icon: Icon(Bootstrap.chevron_down, size: 14, color: textSecondary),
          items: ['Mid', 'Final'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  color: textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedExamType = newValue;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildDateSheetTable(List<dynamic> exams) {
    if (exams.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Bootstrap.calendar_x,
              size: 40,
              color: textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No ${_selectedExamType} Term exams scheduled',
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return Table(
      border: TableBorder.all(
        color: borderColor,
        width: 1.0,
        borderRadius: BorderRadius.circular(4),
      ),
      columnWidths: const {
        0: FlexColumnWidth(1.5), // Date/Time column
        1: FlexColumnWidth(3.0), // Course column
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        // Header row
        TableRow(
          decoration: BoxDecoration(
            color: lightBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Text(
                'Date & Time',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Text(
                'Course',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ),
          ],
        ),
        // Data rows
        ...exams.map((exam) {
          final isToday = exam['isToday'] == 'Yes';

          return TableRow(
            decoration: BoxDecoration(
              color: isToday ? todayHighlightColor : cardBackground,
            ),
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam['Date'],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday ? successColor : textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exam['Day'],
                      style: TextStyle(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${exam['Start Time'].toString().substring(0, 5)} - ${exam['End Time'].toString().substring(0, 5)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam['Course Name'],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${exam['Course Code']} • ${exam['Section Name']}',
                      style: TextStyle(
                        fontSize: 11,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView(
      children: [
        Container(
          height: 180,
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 400,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context).student;

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text(
          'Date Sheet',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: student?.currentSession == 'N/A'
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Bootstrap.calendar_x,
                    size: 40,
                    color: textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No active session found',
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _refreshData,
              color: primaryColor,
              child: FutureBuilder<Map<String, dynamic>>(
                future: _dateSheetData,
                builder: (context, snapshot) {
                  if (_isLoading) {
                    return _buildSkeletonLoader();
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Bootstrap.exclamation_triangle,
                            size: 40,
                            color: dangerColor,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Failed to load date sheet',
                            style: TextStyle(
                              fontSize: 14,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _refreshData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Retry',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Bootstrap.calendar_x,
                            size: 40,
                            color: textSecondary.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No date sheet available',
                            style: TextStyle(
                              fontSize: 14,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final sessionName =
                      snapshot.data!['session'] ?? 'Current Session';
                  final midExams = snapshot.data!['mid'] ?? [];
                  final finalExams = snapshot.data!['final'] ?? [];
                  final currentExams =
                      _selectedExamType == 'Mid' ? midExams : finalExams;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Session: $sessionName',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: textPrimary,
                              ),
                            ),
                            _buildExamTypeSelector(),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Date Sheet - $_selectedExamType Term',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDateSheetTable(currentExams)
                            .animate()
                            .fadeIn(delay: 100.ms)
                            .slideY(
                              begin: 0.1,
                              end: 0,
                              duration: 250.ms,
                              curve: Curves.easeOutQuad,
                            ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
