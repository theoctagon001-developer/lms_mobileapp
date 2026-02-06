import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/Parent/parent_attendance_card.dart';
import 'package:lmsv2/Parent/parent_courses.dart';
import 'package:lmsv2/Parent/parent_exam.dart';
import 'package:lmsv2/Parent/task_list.dart';
import 'package:provider/provider.dart';

import '../../provider/student_provider.dart';
import '../Student/Attendance/Overall_Attendance.dart';
import '../Student/Degree_Courses.dart';
import '../Student/Timetable.dart';
import '../Student/Transcript/transcipt.dart';
import '../junior_side/Attendance/add_seating_plan.dart';
import 'Attendance_Parent/Overall_Attendance.dart';

class ParentHomeTab extends StatefulWidget {
  const ParentHomeTab({Key? key}) : super(key: key);

  @override
  State<ParentHomeTab> createState() => _ParentHomeTabState();
}

class _ParentHomeTabState extends State<ParentHomeTab> {
  Timer? _timer;
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color previousColor = Color(0xFF6C757D);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color successColor = Color(0xFF28A745);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color dangerColor = Color(0xFFDC3545);
  static const Color cardBackground = Colors.white;
  static const Color lightBackground = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    // Refresh the UI every minute to update current class highlighting
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentProvider>(
      builder: (context, instructorProvider, _) {
        final student = instructorProvider.student;
        if (student == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final now = DateTime.now();
        final day = _getDayName(now.weekday);
        final todayClasses = student.timetable;
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStudentBasicInfo(student),
                const SizedBox(height: 24),
                _buildTodayTimetableSection(todayClasses, day, now),
                const SizedBox(height: 24),
                AttendanceSummaryCard(attendanceData: student.attendance),
                const SizedBox(height: 24),
                DueTasksCard(taskInfo: student.taskInfo),
                const SizedBox(height: 24),
                _buildQuickAccessSections(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStudentBasicInfo(StudentInfo student) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.grey.shade100,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with name and image
          Row(
            children: [
              // Profile image
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primaryColor.withOpacity(0.1),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.2),
                    width: 2,
                  ),
                ),
                child: student.image?.isNotEmpty ?? false
                    ? ClipOval(
                        child: Image.network(
                          student.image!,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _buildDefaultAvatar(student.gender),
                        ),
                      )
                    : _buildDefaultAvatar(student.gender),
              ),
              const SizedBox(width: 12),
              // Name and RegNo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      student.regNo,
                      style: TextStyle(
                        fontSize: 13,
                        color: textSecondary.withOpacity(0.8),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Academic details in compact grid
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                    'Section', student.section, Bootstrap.people),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildInfoCard('CGPA', student.cgpa, Bootstrap.trophy),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                    'Program', student.program, Bootstrap.mortarboard),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Academic progress section
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: primaryColor.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Academic Progress',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      student.currentSession,
                      style: TextStyle(
                        fontSize: 13,
                        color: textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Week ${student.currentWeek}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 50.ms).slideY(
          begin: -0.05,
          end: 0,
          duration: 200.ms,
          curve: Curves.easeOutQuad,
        );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: textSecondary.withOpacity(0.7),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: textSecondary.withOpacity(0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(String gender) {
    return Icon(
      gender.toLowerCase() == 'female'
          ? Bootstrap.person_fill
          : Bootstrap.person_fill,
      size: 20,
      color: primaryColor.withOpacity(0.6),
    );
  }

  Widget _buildTodayTimetableSection(
      List todayClasses, String day, DateTime now) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Classes",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight
                        .w600, // Semi-bold instead of bold for modern look
                    color: textPrimary, // Using your theme's primary text color
                    letterSpacing: -0.3, // Slightly tighter letter spacing
                  ),
                ),
                const SizedBox(
                    height: 2), // Reduced spacing for tighter grouping
                Row(
                  children: [
                    Icon(
                      Bootstrap
                          .calendar3, // Calendar icon for visual enhancement
                      size: 14,
                      color: textSecondary.withOpacity(0.7),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$day, ${now.day} ${_getMonthName(now.month)} ${now.year}',
                      style: TextStyle(
                        fontSize: 13,
                        color: textSecondary
                            .withOpacity(0.8), // Using your theme color
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ],
            ).animate().fadeIn(delay: 50.ms).slideY(
                  begin: -4,
                  end: 0,
                  duration: 200.ms,
                ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const StudentTimetableScreen()),
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        todayClasses.isEmpty
            ? _buildNoClassesCard()
            : _buildCompactTimetable(todayClasses),
      ],
    );
  }

  Widget _buildCompactTimetable(List todayClasses) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Table(
        border: TableBorder(
          horizontalInside: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        columnWidths: const {
          0: FixedColumnWidth(90), // Time (slightly wider)
          1: FixedColumnWidth(60), // Code (wider with padding)
          2: FixedColumnWidth(80), // Venue (dedicated width)
          3: FlexColumnWidth(), // Instructor (takes remaining space)
        },
        children: [
          // Header row with improved spacing
          TableRow(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Center(
                    child: Text('TIME',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12))),
              ),
              Padding(
                padding:
                    EdgeInsets.only(left: 12, right: 8, top: 10, bottom: 10),
                child: Center(
                    child: Text('CODE',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12))),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Center(
                    child: Text('VENUE',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12))),
              ),
              Padding(
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  child: Center(
                      child: Text('INSTRUCTOR',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12)))),
            ],
          ),
          // Data rows
          ...todayClasses.map((classInfo) {
            final isCurrentClass = isCurrentTimeSlot(
              classInfo['start_time'].toString(),
              classInfo['end_time'].toString(),
            );

            String instructor = '';
            if (classInfo['teachername'] != "N/A" &&
                classInfo['juniorlecturer'] != "N/A") {
              instructor =
                  '${classInfo['teachername']}\n${classInfo['juniorlecturer']}';
            } else if (classInfo['teachername'] != "N/A") {
              instructor = classInfo['teachername'].toString();
            } else if (classInfo['juniorlecturer'] != "N/A") {
              instructor = classInfo['juniorlecturer'].toString();
            }

            return TableRow(
              decoration: BoxDecoration(
                color: isCurrentClass
                    ? primaryColor.withOpacity(0.1)
                    : Colors.white,
                border: isCurrentClass
                    ? Border.all(color: primaryColor.withOpacity(0.3))
                    : null,
              ),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Center(
                    child: Text(
                      '${classInfo['start_time'].toString().substring(0, 5)}\n${classInfo['end_time'].toString().substring(0, 5)}',
                      style: TextStyle(
                        color: isCurrentClass
                            ? primaryColor
                            : Colors.grey.shade700,
                        fontWeight: isCurrentClass
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                      left: 12, right: 8, top: 12, bottom: 12),
                  child: Center(
                    child: Text(
                      classInfo['description'].toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        color: Colors.grey.shade800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Center(
                    child: Text(
                      classInfo['venue'].toString(),
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Center(
                    child: Text(
                      instructor,
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildNoClassesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey.shade100,
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              BoxIcons.bx_calendar_heart, // More thematic icon
              size: 48,
              color: primaryColor.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No classes scheduled',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textSecondary.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Enjoy your free time!',
              style: TextStyle(
                fontSize: 13,
                color: textSecondary.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildNoticeSection() {
    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        final notice = provider.student?.notice ?? '';
        if (notice.isEmpty) return SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: Colors.grey.shade100,
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Bootstrap.info_circle,
                      size: 20,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Important Notice',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          notice,
                          style: TextStyle(
                            fontSize: 13,
                            color: textSecondary.withOpacity(0.8),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 150.ms).slideY(
                  begin: 0.1,
                  end: 0,
                  duration: 250.ms,
                  curve: Curves.easeOutQuad,
                ),
          ],
        );
      },
    );
  }

  String _getDayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }

  bool isCurrentTimeSlot(String startTime, String endTime) {
    try {
      final now = DateTime.now();
      final hm = now.hour % 12 == 0 ? 12 : now.hour % 12;
      final current = hm * 3600 + now.minute * 60 + now.second;
      int parseTime(String t) {
        final parts = t.split(':').map(int.parse).toList();
        return parts[0] * 3600 + parts[1] * 60 + parts[2];
      }

      final start = parseTime(startTime);
      final end = parseTime(endTime);

      return start <= end
          ? current >= start && current <= end
          : current >= start || current <= end;
    } catch (_) {
      return false;
    }
  }

/////////////////////////////////fault////////////////////////////////////

  Widget _buildQuickAccessSections() {
    final List<Map<String, dynamic>> quickAccess = [
      {
        'title': 'Courses',
        'icon': BoxIcons.bx_book_alt,
        'color': const Color(0xFF2196F3),
      },
      {
        'title': 'Attendance',
        'icon': BoxIcons.bx_user_check,
        'color': const Color(0xFF9C27B0),
      },
      {
        'title': 'Task Summary',
        'icon': BoxIcons.bxs_detail,
        'color': const Color(0xFF2196F3),
      },
      {
        'title': 'Transcript',
        'icon': BoxIcons.bx_file,
        'color': primaryColor,
      },
      {
        'title': 'Exams',
        'icon': BoxIcons.bx_edit_alt,
        'color': const Color(0xFFF44336),
      },
      {
        'title': 'Degree Courses',
        'icon': BoxIcons.bx_archive,
        'color': const Color(0xFFFFC107),
      },
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Quick Access',
                    style: TextStyle(
                      fontSize: 17, // Slightly smaller for better hierarchy
                      fontWeight: FontWeight.w600, // Semi-bold instead of bold
                      color:
                          textPrimary, // Using your theme's primary text color
                      letterSpacing: -0.3, // Tighter letter spacing
                    ),
                  ),
                  const SizedBox(width: 8), // Spacing between text and icon
                  Icon(
                    Bootstrap
                        .thunderbolt, // Lightning bolt icon for "quick" concept
                    size: 16,
                    color: activeColor, // Using your activeColor for accent
                  ),
                ],
              ).animate().fadeIn(delay: 50.ms).slideY(
                    begin: -4,
                    end: 0,
                    duration: 200.ms,
                  ),
              TextButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (context) => _buildQuickActionsSheet(),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: primaryColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: quickAccess.length,
          itemBuilder: (context, index) {
            final item = quickAccess[index];
            return _buildQuickAccessCards(item);
          },
        ),
      ],
    );
  }

  static const Color cardColor = Colors.white;

  Widget _buildQuickAccessCards(Map<String, dynamic> item) {
    return SizedBox(
      width: 110, // Fixed width
      height: 100, // Increased height to prevent overflow
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            final studentProvider =
                Provider.of<StudentProvider>(context, listen: false);
            if (item['title'] == 'Exams') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ExamResultsScreenParent(
                            studentId: studentProvider.student!.id,
                          )));
            } else if (item['title'] == 'Task Summary') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => EvaluatedTasksScreenParent()));
            } else if (item['title'] == 'Transcript') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => StudentTranscriptScreen(
                            studentId: studentProvider.student!.id,
                          )));
            } else if (item['title'] == 'Courses') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ParentCoursesScreen(
                            studentId: studentProvider.student!.id,
                          )));
            } else if (item['title'] == 'Degree Courses') {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const DegreeCoursesScreen()),
              );
            } else if (item['title'] == 'Attendance') {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => ParentAttendanceOverviewScreen()),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(8), // Reduced padding
            child: Column(
              mainAxisSize: MainAxisSize.min, // Added to prevent overflow
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10), // Reduced padding
                  decoration: BoxDecoration(
                    color: item['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: item['color'].withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    item['icon'],
                    color: item['color'],
                    size: 20, // Reduced icon size
                  ),
                ),
                const SizedBox(height: 6), // Reduced spacing
                Text(
                  item['title'],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11, // Reduced font size
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionsSheet() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: textSecondary,
                borderRadius: BorderRadius.all(
                  Radius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              children: [
                _buildQuickActionItem(
                    BoxIcons.bx_book_alt, 'Courses', const Color(0xFF2196F3)),
                _buildQuickActionItem(BoxIcons.bx_user_check, 'Attendance',
                    const Color(0xFF9C27B0)),
                _buildQuickActionItem(BoxIcons.bxs_detail, 'Task\nSummary',
                    const Color(0xFF2196F3)),
                _buildQuickActionItem(
                    BoxIcons.bx_file, 'Transcript', primaryColor),
                _buildQuickActionItem(
                    BoxIcons.bx_edit_alt, 'Exams', const Color(0xFFF44336)),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideY(
          begin: 1.0,
          end: 0.0,
          duration: 300.ms,
          curve: Curves.easeOutQuad,
        );
  }

  Widget _buildQuickActionItem(IconData icon, String label, Color color) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        final studentProvider =
            Provider.of<StudentProvider>(context, listen: false);

        if (label == 'Exams') {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => ExamResultsScreenParent(
                        studentId: studentProvider.student!.id,
                      )));
        } else if (label == 'Task\nSummary' || label == 'Task Summary') {
          Navigator.push(context,
              MaterialPageRoute(
                  builder: (context) => EvaluatedTasksScreenParent()));
        } else if (label == 'Transcript') {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => StudentTranscriptScreen(
                        studentId: studentProvider.student!.id,
                      )));
        } else if (label == 'Courses') {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => ParentCoursesScreen(
                        studentId: studentProvider.student!.id,
                      )));
        } else if (label == 'Attendance') {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const AttendanceOverviewScreen()),
          );
        }
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
        ],
      ).animate().fadeIn(delay: 100.ms).slideY(
            begin: 0.2,
            end: 0,
            delay: 100.ms,
            duration: 300.ms,
            curve: Curves.easeOutQuad,
          ),
    );
  }
}

////////////dure tab

class DueTasksCard extends StatefulWidget {
  final List<dynamic> taskInfo;

  const DueTasksCard({Key? key, required this.taskInfo}) : super(key: key);

  @override
  _DueTasksCardState createState() => _DueTasksCardState();
}

class _DueTasksCardState extends State<DueTasksCard> {
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color dangerColor = Color(0xFFDC3545);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color cardBackground = Colors.white;

  late Timer _timer;
  List<Map<String, dynamic>> _dueTasks = [];

  @override
  void initState() {
    super.initState();
    _filterDueTasks();
    // Update timer every second for countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _filterDueTasks() {
    final now = DateTime.now();
    final dueDate = now.add(const Duration(days: 1));

    _dueTasks = widget.taskInfo
        .where((task) {
          try {
            final dueDateStr = task['due_date']?.toString();
            if (dueDateStr == null || dueDateStr.isEmpty) return false;

            final taskDueDate = DateTime.parse(dueDateStr);
            return taskDueDate.isAfter(now) && taskDueDate.isBefore(dueDate);
          } catch (e) {
            return false;
          }
        })
        .map((task) => task as Map<String, dynamic>)
        .toList();
  }

  String _formatTimeRemaining(DateTime dueDate) {
    final now = DateTime.now();
    if (dueDate.isBefore(now)) return "Overdue";

    final remaining = dueDate.difference(now);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);
    final seconds = remaining.inSeconds.remainder(60);

    return '${hours}h ${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Due Task",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              TextButton(
                onPressed: () {
                  // Navigate to task summary screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => EvaluatedTasksScreenParent()),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: primaryColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _dueTasks.isEmpty ? _buildNoTasksCard() : _buildTasksTable(),
      ],
    ).animate().fadeIn(delay: 100.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 250.ms,
          curve: Curves.easeOutQuad,
        );
  }

  Widget _buildNoTasksCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey.shade100,
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              BoxIcons.bx_check_circle,
              size: 48,
              color: successColor.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No tasks due in 24 hours',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textSecondary.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "You're all caught up!",
              style: TextStyle(
                fontSize: 13,
                color: textSecondary.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksTable() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Table(
        border: TableBorder(
          horizontalInside: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        columnWidths: const {
          0: FixedColumnWidth(100), // Type
          1: FlexColumnWidth(), // Title
          2: FixedColumnWidth(100), // Time remaining
        },
        children: [
          // Header row
          TableRow(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Center(
                  child: Text(
                    'TYPE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Center(
                  child: Text(
                    'TITLE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Center(
                  child: Text(
                    'DUE IN',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Data rows
          ..._dueTasks.map((task) {
            DateTime dueDate;
            try {
              dueDate = DateTime.parse(task['due_date'].toString());
            } catch (e) {
              dueDate = DateTime.now().add(const Duration(days: 1));
            }

            final isOverdue = dueDate.isBefore(DateTime.now());
            final timeRemaining = _formatTimeRemaining(dueDate);

            return TableRow(
              decoration: BoxDecoration(
                color: isOverdue ? dangerColor.withOpacity(0.1) : Colors.white,
              ),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getTaskTypeColor(task['type']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              _getTaskTypeColor(task['type']).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        task['type']?.toString() ?? 'Task',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _getTaskTypeColor(task['type']),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Center(
                    child: Text(
                      task['title']?.toString() ?? 'Untitled Task',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isOverdue ? dangerColor : textPrimary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  child: Center(
                    child: Text(
                      timeRemaining,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isOverdue ? dangerColor : warningColor,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  Color _getTaskTypeColor(String? type) {
    switch (type?.toUpperCase()) {
      case 'ASSIGNMENT':
        return const Color(0xFF2196F3);
      case 'QUIZ':
        return const Color(0xFF9C27B0);
      case 'MCQS':
        return const Color(0xFF4CAF50);
      case 'PROJECT':
        return const Color(0xFFFF9800);
      default:
        return primaryColor;
    }
  }
}
