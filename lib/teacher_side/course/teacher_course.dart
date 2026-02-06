import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:lmsv2/teacher_side/course/section_details.dart';
import 'package:provider/provider.dart';

import '../../alerts/custom_alerts.dart';
import '../../provider/instructor_provider.dart';
import 'Audit_Report.dart';

class TeacherCoursesScreen extends StatefulWidget {
  const TeacherCoursesScreen({super.key});

  @override
  _TeacherCoursesScreenState createState() => _TeacherCoursesScreenState();
}

class _TeacherCoursesScreenState extends State<TeacherCoursesScreen>
    with SingleTickerProviderStateMixin {
  final String _apiUrl = "${ApiConfig.apiBaseUrl}Teachers/your-courses";
  List<dynamic> _activeCourses = [];
  Map<String, dynamic> _previousCourses = {};
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _searchQuery = '';
  String? _selectedSession = 'All';
  String _currentSession = 'Spring-2025';
  String? _errorMessage;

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
  static const Color labColor = Color(0xFF20C997);
  static const Color theoryColor = Color(0xFF6F42C1);

  @override
  void initState() {
    super.initState();
    _fetchCoursesData();
  }

  Future<void> _fetchCoursesData() async {
    try {
      final instructorProvider =
          Provider.of<InstructorProvider>(context, listen: false);
      final teacherId = instructorProvider.instructor?.id;

      if (!_isRefreshing) setState(() => _isLoading = true);
      _errorMessage = null;

      final response = await http.get(
        Uri.parse('$_apiUrl?teacher_id=$teacherId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _activeCourses = data['data']['active_courses'] ?? [];
          _previousCourses = data['data']['previous_courses'] ?? {};
          _currentSession = _activeCourses.isNotEmpty
              ? _activeCourses.first['session_name'] ?? 'Spring-2025'
              : 'Spring-2025';
          _selectedSession = 'All';
        });
      } else {
        throw Exception('Failed to load courses: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
      CustomAlert.error(context, 'Error', 'Failed to load courses data');
    } finally {
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _refreshData() async {
    setState(() => _isRefreshing = true);
    await _fetchCoursesData();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: lightBackground,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Your Courses',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: primaryColor,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withOpacity(0.7),
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Current'),
                    if (_activeCourses.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: Text(
                            _activeCourses.length.toString(),
                            style: TextStyle(
                              fontSize: 10,
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Previous'),
                    if (_previousCourses.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: Text(
                            _previousCourses.values
                                .fold<int>(0,
                                    (sum, list) => sum + (list as List).length)
                                .toString(),
                            style: TextStyle(
                              fontSize: 10,
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: _isLoading && !_isRefreshing
            ? _buildSkeletonLoader()
            : _errorMessage != null
                ? _buildErrorState()
                : Column(
                    children: [
                      const SizedBox(height: 8),
                      _buildSearchField(),
                      const SizedBox(height: 8),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildCurrentCourses(),
                            _buildPreviousCourses(),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildCurrentCourses() {
    final filtered = _activeCourses
        .where((course) =>
            course['course_name']
                .toString()
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            course['section_name']
                .toString()
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
        .toList();

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: primaryColor,
      child: filtered.isEmpty
          ? _buildEmptyState('No current courses found')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (context, index) =>
                  _buildCourseCard(filtered[index], true)
                      .animate()
                      .fadeIn(delay: (100 * index).ms)
                      .slideY(
                          begin: 0.1,
                          end: 0,
                          duration: 300.ms,
                          curve: Curves.easeOutQuad),
            ),
    );
  }

  Widget _buildPreviousCourses() {
    final allCourses = _selectedSession == 'All'
        ? _previousCourses
        : {_selectedSession!: _previousCourses[_selectedSession] ?? []};

    final filteredSessions = allCourses.entries.where((entry) {
      final courses = entry.value as List;
      return courses.any((course) =>
          course['course_name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          course['section_name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()));
    }).toList();

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: primaryColor,
      child: filteredSessions.isEmpty
          ? _buildEmptyState('No previous courses found')
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: _buildSessionDropdown(),
                  ),
                ),
                ...filteredSessions.map((entry) {
                  final session = entry.key;
                  final courses = entry.value as List;
                  final filteredCourses = courses
                      .where((course) =>
                          course['course_name']
                              .toString()
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase()) ||
                          course['section_name']
                              .toString()
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase()))
                      .toList();

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(top: 16, bottom: 8),
                              child: Text(
                                session,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: primaryColor,
                                ),
                              ),
                            );
                          }
                          return _buildCourseCard(
                                  filteredCourses[index - 1], false)
                              .animate()
                              .fadeIn(delay: (100 * index).ms)
                              .slideY(
                                  begin: 0.1,
                                  end: 0,
                                  duration: 300.ms,
                                  curve: Curves.easeOutQuad);
                        },
                        childCount: filteredCourses.length + 1,
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
    );
  }

  Widget _buildSessionDropdown() {
    final sessions = ['All', ..._previousCourses.keys.toList()];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textSecondary.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSession,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: const TextStyle(color: textPrimary, fontSize: 14),
          items: sessions.map((session) {
            final count = session == 'All'
                ? _previousCourses.values
                    .fold<int>(0, (sum, list) => sum + (list as List).length)
                : (_previousCourses[session]?.length ?? 0);
            return DropdownMenuItem<String>(
              value: session,
              child: Text('$session ($count)'),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedSession = value),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          filled: true,
          fillColor: cardBackground,
          hintText: 'Search courses...',
          prefixIcon: const Icon(Icons.search, size: 20, color: textSecondary),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: textSecondary.withOpacity(0.1)),
          ),
        ),
        onChanged: (value) => setState(() => _searchQuery = value),
      ),
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course, bool isCurrent) {
    final isLab = course['lab'] == 'Yes';
    final hasJunior = isLab &&
        course['junior_name'] != null &&
        course['junior_name'] != 'N/A';
    final teacher_offered_course_id = course['teacher_offered_course_id'];
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardBackground,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Navigate to course details
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      course['course_name'] ?? 'No Name',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isLab
                          ? labColor.withOpacity(0.1)
                          : theoryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isLab
                            ? labColor.withOpacity(0.3)
                            : theoryColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      isLab ? 'LAB' : 'THEORY',
                      style: TextStyle(
                        color: isLab ? labColor : theoryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                  Icons.code, 'Code: ${course['course_code'] ?? 'N/A'}'),
              _buildDetailRow(Icons.credit_score,
                  'Credits: ${course['credit_hours'] ?? '0'}'),
              _buildDetailRow(
                  Icons.class_, 'Section: ${course['section_name'] ?? 'N/A'}'),
              _buildDetailRow(Icons.people,
                  'Enrollments: ${course['total_enrollments'] ?? '0'}'),
              if (hasJunior) ...[
                const SizedBox(height: 8),
                _buildJuniorLecturerRow(course),
              ],
              const SizedBox(height: 12),
              const SizedBox(height: 12),
              Row(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => CourseAuditScreen(
                                      teacherOfferedCourseId:
                                          teacher_offered_course_id,
                                    )));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                      ),
                      child: const Text(
                        'View Audit Report',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => SectionInfoScreen(
                                      teacherOfferedCourseId:
                                          teacher_offered_course_id,
                                    )));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                      ),
                      child: const Text(
                        'Section Details',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: textSecondary),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJuniorLecturerRow(Map<String, dynamic> course) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: lightBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: primaryColor.withOpacity(0.1),
            backgroundImage: course['junior_image'] != null
                ? NetworkImage(course['junior_image'])
                : null,
            child: course['junior_image'] == null
                ? Icon(Icons.person, size: 14, color: textSecondary)
                : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Junior Lecturer',
                  style: TextStyle(
                    fontSize: 10,
                    color: textSecondary,
                  ),
                ),
                Text(
                  course['junior_name'] ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 13,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.class_outlined,
            size: 48,
            color: textSecondary.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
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
            _errorMessage ?? 'Unknown error',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchCoursesData,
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

  Widget _buildSkeletonLoader() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: cardBackground,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 150,
                      height: 20,
                      decoration: BoxDecoration(
                        color: textSecondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      width: 60,
                      height: 24,
                      decoration: BoxDecoration(
                        color: textSecondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSkeletonDetailRow(),
                _buildSkeletonDetailRow(),
                _buildSkeletonDetailRow(),
                _buildSkeletonDetailRow(),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: 100,
                    height: 36,
                    decoration: BoxDecoration(
                      color: textSecondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonDetailRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: textSecondary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 200,
            height: 14,
            decoration: BoxDecoration(
              color: textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
