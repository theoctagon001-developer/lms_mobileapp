import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lmsv2/teacher_side/MarkAttendance/add_seating_plan.dart';
import '../../api/ApiConfig.dart';

// Color Constants
const Color primaryColor = Color(0xFF4361EE);
const Color activeColor = Color(0xFF4CC9F0);
const Color previousColor = Color(0xFF6C757D);
const Color lightBackground = Color(0xFFF8F9FA);
const Color textPrimary = Color(0xFF212529);
const Color textSecondary = Color(0xFF6C757D);
const Color successColor = Color(0xFF28A745);
const Color warningColor = Color(0xFFFFC107);
const Color dangerColor = Color(0xFFDC3545);
const Color cardBackground = Colors.white;

class SeatingPlanPrompts {
  static Future<void> showActiveCourses(
      BuildContext context, int teacherId) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SeatingPlanBottomSheet(teacherId: teacherId),
    );
  }
}

class _SeatingPlanBottomSheet extends StatefulWidget {
  final int teacherId;

  const _SeatingPlanBottomSheet({required this.teacherId});

  @override
  State<_SeatingPlanBottomSheet> createState() =>
      _SeatingPlanBottomSheetState();
}

class _SeatingPlanBottomSheetState extends State<_SeatingPlanBottomSheet> {
  late Future<List<CourseModel>> _coursesFuture;
  bool _isLoading = true;
  String? _errorMessage;
  final Map<int, String> _selectedTypes = {};

  @override
  void initState() {
    super.initState();
    _coursesFuture = _fetchCourses();
  }

  Future<List<CourseModel>> _fetchCourses() async {
    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Teachers/your-courses?teacher_id=${widget.teacherId}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data']['active_courses'] as List)
            .map((e) => CourseModel.fromJson(e))
            .toList();
      } else {
        throw Exception('Failed to load courses: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _retryFetch() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _coursesFuture = _fetchCourses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Arrange Seating Plan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 22),
                      color: Colors.white.withOpacity(0.9),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Select a course to continue',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          // Content Area
          Expanded(
            child: FutureBuilder<List<CourseModel>>(
              future: _coursesFuture,
              builder: (context, snapshot) {
                if (_isLoading) {
                  return _buildSkeletonLoader();
                }

                if (snapshot.hasError) {
                  return _buildErrorState(snapshot.error.toString());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                final courses = snapshot.data!;
                return _buildCourseList(courses);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Card(
            elevation: 0,
            color: cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: textSecondary.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Skeleton(height: 24, width: 4),
                      SizedBox(width: 12),
                      Expanded(child: Skeleton(height: 20, width: 4)),
                      SizedBox(width: 8),
                      Skeleton(height: 24, width: 60),
                    ],
                  ),
                  SizedBox(height: 12),
                  Skeleton(height: 16, width: double.infinity),
                  SizedBox(height: 8),
                  Skeleton(height: 16, width: double.infinity),
                  SizedBox(height: 8),
                  Skeleton(height: 16, width: 200),
                  SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Skeleton(height: 36, width: 150),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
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
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _retryFetch,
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
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.class_outlined,
            size: 40,
            color: textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No active courses available',
            style: TextStyle(
              fontSize: 16,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseList(List<CourseModel> courses) {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      itemCount: courses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final course = courses[index];
        _selectedTypes.putIfAbsent(
            course.teacherOfferedCourseId, () => 'Class');
        return _CourseCard(
          course: course,
          isLab: course.lab == 'Yes',
          selectedType: _selectedTypes[course.teacherOfferedCourseId]!,
          onTypeChanged: (newValue) {
            setState(() {
              _selectedTypes[course.teacherOfferedCourseId] = newValue;
            });
          },
        );
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final bool isLab;
  final String selectedType;
  final ValueChanged<String> onTypeChanged;

  const _CourseCard({
    required this.course,
    required this.isLab,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Card(
        elevation: 0,
        color: cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: textSecondary.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _navigateToSeatingPlan(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        course.courseName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: primaryColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        course.courseCode,
                        style: const TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                    Icons.class_outlined, 'Section: ${course.sectionName}'),
                const SizedBox(height: 8),
                _buildDetailRow(Icons.people_outline,
                    'Students: ${course.totalEnrollments}'),
                const SizedBox(height: 8),
                _buildDetailRow(Icons.description_outlined, course.description),
                if (isLab) ...[
                  const SizedBox(height: 12),
                  _buildTypeSelector(),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => _navigateToSeatingPlan(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Arrange Seating',
                          style: TextStyle(color: Colors.white),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward,
                            size: 18, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Row(
      children: [
        Icon(Icons.location_on_outlined, size: 18, color: textSecondary),
        const SizedBox(width: 8),
        Text(
          'Type:',
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: textSecondary.withOpacity(0.3),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedType,
              icon: const Icon(Icons.arrow_drop_down, size: 20),
              style: TextStyle(
                fontSize: 14,
                color: textPrimary,
              ),
              items: ['Class', 'Lab'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) {
                if (newValue != null) {
                  onTypeChanged(newValue);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  void _navigateToSeatingPlan(BuildContext context) {
    Navigator.pop(context);
    // Uncomment and implement your navigation
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SeatingPlanScreen(
          teacherOfferedCourseId: course.teacherOfferedCourseId,
          type: isLab ? selectedType : 'Class',
        ),
      ),
    );
  }
}

class CourseModel {
  final String courseName;
  final String courseCode;
  final String description;
  final String sectionName;
  final int totalEnrollments;
  final int teacherOfferedCourseId;
  final String lab;

  CourseModel({
    required this.courseName,
    required this.courseCode,
    required this.description,
    required this.sectionName,
    required this.totalEnrollments,
    required this.teacherOfferedCourseId,
    required this.lab,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      courseName: json['course_name'] ?? 'No Name',
      courseCode: json['course_code'] ?? 'N/A',
      description: json['description'] ?? 'No Description',
      sectionName: json['section_name'] ?? 'N/A',
      totalEnrollments: json['total_enrollments'] ?? 0,
      teacherOfferedCourseId: json['teacher_offered_course_id'],
      lab: json['lab'] ?? 'No',
    );
  }
}

class Skeleton extends StatelessWidget {
  final double height;
  final double width;
  final BorderRadius? borderRadius;

  const Skeleton({
    super.key,
    required this.height,
    required this.width,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: textSecondary.withOpacity(0.1),
        borderRadius: borderRadius ?? BorderRadius.circular(4),
      ),
    );
  }
}
