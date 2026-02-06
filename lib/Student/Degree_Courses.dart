import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../api/ApiConfig.dart';
import '../../alerts/custom_alerts.dart';
import '../provider/student_provider.dart';

class DegreeCoursesScreen extends StatefulWidget {
  const DegreeCoursesScreen({Key? key}) : super(key: key);

  @override
  State<DegreeCoursesScreen> createState() => _DegreeCoursesScreenState();
}

class _DegreeCoursesScreenState extends State<DegreeCoursesScreen> {
  late Future<Map<String, dynamic>> _coursesData;
  String _selectedSemester = 'All';
  final List<String> _semesterOptions = ['All'];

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
  static const Color tableHeaderColor = Color(0xFFF1F3F5);

  @override
  void initState() {
    super.initState();
    final student =
        Provider.of<StudentProvider>(context, listen: false).student;
    if (student != null &&
        student.program != 'N/A' &&
        student.intake != 'N/A') {
      _coursesData = _fetchCoursesData(student.program, student.intake);
      // Initialize semester options (1-12)
      _semesterOptions
          .addAll(List.generate(12, (index) => (index + 1).toString()));
    } else {
      _coursesData = Future.value({});
    }
  }

  Future<Map<String, dynamic>> _fetchCoursesData(
      String program, String session) async {
    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Insertion/getYourDegreeCourses/$program/$session'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        CustomAlert.error(context, 'Failed!', 'Failed to load degree courses');
        throw Exception('Failed to load degree courses');
      }
    } catch (e) {
      CustomAlert.error(
          context, 'Error!', 'An error occurred while fetching data');
      throw Exception('Error: $e');
    }
  }

  Future<void> _refreshData() async {
    final student =
        Provider.of<StudentProvider>(context, listen: false).student;
    if (student != null &&
        student.program != 'N/A' &&
        student.intake != 'N/A') {
      setState(() {
        _coursesData = _fetchCoursesData(student.program, student.intake);
      });
    }
  }

  String _getProgramFullName(String programCode) {
    switch (programCode.toUpperCase()) {
      case 'BCS':
        return 'Bachelor in Computer Science';
      case 'BSE':
        return 'Software Engineering';
      case 'BAI':
        return 'Artificial Intelligence';
      case 'BIT':
        return 'Information Technology';
      default:
        return programCode;
    }
  }

  Widget _buildNotEnrolledPlaceholder() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Bootstrap.exclamation_triangle,
            size: 48,
            color: warningColor,
          ),
          SizedBox(height: 16),
          Text(
            'Not Enrolled in Any Program',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'You are currently not enrolled in any degree program.',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSemesterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: textSecondary.withOpacity(0.2),
        ),
      ),
      child: Theme(
        data: ThemeData(
          canvasColor: Colors.white,
        ), // sets dropdown list background
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedSemester,
            icon: Icon(
              Bootstrap.chevron_down,
              size: 14,
              color: textSecondary,
            ),
            items: _semesterOptions.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value == 'All' ? 'All Semesters' : 'Semester $value',
                  style: const TextStyle(
                    fontSize: 13,
                    color: textPrimary,
                  ),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedSemester = newValue!;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProgramHeader(String program) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getProgramFullName(program),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Degree Courses Structure',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoursesTable(List<dynamic> allCourses) {
    // Filter courses based on selected semester
    List<dynamic> filteredCourses = [];
    if (_selectedSemester == 'All') {
      filteredCourses = allCourses;
    } else {
      filteredCourses = allCourses
          .where((course) => course['semester'].toString() == _selectedSemester)
          .toList();
    }

    // Group by semester for All view
    final coursesBySemester = <int, List<dynamic>>{};
    for (var course in filteredCourses) {
      final semester = course['semester'] as int;
      coursesBySemester.putIfAbsent(semester, () => []).add(course);
    }

    // Sort semesters
    final sortedSemesters = coursesBySemester.keys.toList()..sort();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        horizontalMargin: 16,
        headingRowHeight: 48,
        dataRowHeight: 56,
        headingRowColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => tableHeaderColor,
        ),
        border: TableBorder(
          horizontalInside: BorderSide(
            color: textSecondary.withOpacity(0.1),
            width: 1,
          ),
          verticalInside: BorderSide(
            color: textSecondary.withOpacity(0.1),
            width: 1,
          ),
          top: BorderSide(
            color: textSecondary.withOpacity(0.2),
            width: 1,
          ),
          bottom: BorderSide(
            color: textSecondary.withOpacity(0.2),
            width: 1,
          ),
          left: BorderSide(
            color: textSecondary.withOpacity(0.2),
            width: 1,
          ),
          right: BorderSide(
            color: textSecondary.withOpacity(0.2),
            width: 1,
          ),
        ),
        columns: const [
          DataColumn(
            label: Text(
              '#',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            numeric: true,
          ),
          DataColumn(
            label: Text(
              'Course Code',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          ),
          DataColumn(
            label: Expanded(
              child: Text(
                'Course Name',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ),
          ),
        ],
        rows: _buildTableRows(sortedSemesters, coursesBySemester),
      ),
    );
  }

  List<DataRow> _buildTableRows(
      List<int> semesters, Map<int, List<dynamic>> coursesBySemester) {
    final rows = <DataRow>[];

    if (_selectedSemester == 'All') {
      // Show all semesters with headers
      for (final semester in semesters) {
        // Add semester header row
        rows.add(DataRow(
          cells: [
            const DataCell(SizedBox()),
            DataCell(
              Container(
                padding: const EdgeInsets.all(8),
                color: primaryColor.withOpacity(0.05),
                child: Text(
                  'Semester $semester',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
            ),
            const DataCell(SizedBox()),
          ],
        ));

        // Add courses for this semester
        for (var course in coursesBySemester[semester]!) {
          rows.add(DataRow(
            cells: [
              DataCell(
                Text(
                  course['course_no'].toString(),
                  style: const TextStyle(
                    color: textPrimary,
                  ),
                ),
              ),
              DataCell(
                Text(
                  course['course_code'],
                  style: const TextStyle(
                    color: textPrimary,
                  ),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 145, // set appropriate width to avoid overflow
                  child: Text(
                    course['course_name'],
                    style: const TextStyle(
                      color: textPrimary,
                    ),
                    maxLines: null,
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),
            ],
          ));
        }
      }
    } else {
      // Show only selected semester courses
      if (semesters.isNotEmpty) {
        final semester = semesters.first;
        for (var course in coursesBySemester[semester]!) {
          rows.add(DataRow(
            cells: [
              DataCell(
                Text(
                  (rows.length + 1).toString(),
                  style: const TextStyle(
                    color: textPrimary,
                  ),
                ),
              ),
              DataCell(
                Text(
                  course['course_code'],
                  style: const TextStyle(
                    color: textPrimary,
                  ),
                ),
              ),
              DataCell(
                SizedBox(
                  width: 145, // set appropriate width to avoid overflow
                  child: Text(
                    course['course_name'],
                    style: const TextStyle(
                      color: textPrimary,
                    ),
                    maxLines: null,
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),
            ],
          ));
        }
      }
    }

    return rows;
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        horizontalMargin: 16,
        headingRowHeight: 48,
        dataRowHeight: 56,
        columns: const [
          DataColumn(label: Text('#')),
          DataColumn(label: Text('Course Code')),
          DataColumn(label: Expanded(child: Text('Course Name'))),
        ],
        rows: List.generate(
          5,
          (index) => DataRow(
            cells: [
              DataCell(Container(
                height: 16,
                width: 16,
                color: textSecondary.withOpacity(0.1),
              )),
              DataCell(Container(
                height: 16,
                width: 80,
                color: textSecondary.withOpacity(0.1),
              )),
              DataCell(Container(
                height: 16,
                width: 200,
                color: textSecondary.withOpacity(0.1),
              )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context).student;

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text(
          'Degree Courses',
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
      body: student == null || student.program == 'N/A'
          ? _buildNotEnrolledPlaceholder()
          : RefreshIndicator(
              onRefresh: _refreshData,
              color: primaryColor,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProgramHeader(student.program),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildSemesterDropdown(),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FutureBuilder<Map<String, dynamic>>(
                      future: _coursesData,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return _buildSkeletonLoader();
                        } else if (snapshot.hasError) {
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
                                Text(
                                  'Failed to load courses',
                                  style: TextStyle(
                                    fontSize: 16,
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
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty ||
                            !snapshot.data!
                                .containsKey('courses_by_semester')) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Bootstrap.file_earmark_text,
                                  size: 40,
                                  color: textSecondary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No courses available',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        // Flatten the nested courses array
                        final allCourses = <dynamic>[];
                        for (var semesterCourses
                            in snapshot.data!['courses_by_semester']) {
                          allCourses.addAll(semesterCourses);
                        }

                        return _buildCoursesTable(allCourses);
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
