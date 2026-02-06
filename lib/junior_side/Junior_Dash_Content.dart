import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/junior_side/Attendance/contest_attendance.dart';
import 'package:lmsv2/junior_side/Attendance/junior_today_classes.dart';
import 'package:lmsv2/junior_side/Junior_Profile.dart';
import 'package:lmsv2/junior_side/course/Junior_CourseContent.dart';
import 'package:lmsv2/junior_side/course/junior_course.dart';
import 'package:lmsv2/junior_side/send_notification.dart';
import 'package:lmsv2/junior_side/task/Junior_Assign_Task.dart';
import 'package:lmsv2/junior_side/task/add_consideration_summary.dart';
import 'package:lmsv2/junior_side/task/add_coursecontent_task.dart';
import 'package:lmsv2/junior_side/task/junior_task_info.dart';
import 'package:lmsv2/junior_side/timetable_junior.dart';
import 'package:lmsv2/provider/instructor_provider.dart';
import 'package:provider/provider.dart';

import '../alerts/calendar.dart';
import '../api/ApiConfig.dart';
import '../file_view/offilne_view.dart';
import 'Attendance/add_seating_plan.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({Key? key}) : super(key: key);
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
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
    return Consumer<InstructorProvider>(
      builder: (context, instructorProvider, _) {
        final instructor = instructorProvider.instructor;
        if (instructor == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final now = DateTime.now();
        final day = _getDayName(now.weekday);
        final todayClasses = instructor.timetable;
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStudentInfoCard(instructor),
                const SizedBox(height: 24),
                _buildTodayTimetableSection(todayClasses, day, now),
                const SizedBox(height: 24),
                _buildQuickAccessSections(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStudentInfoCard(TeacherInfo instructor) {
    return Container(
      constraints: BoxConstraints(minHeight: 130), // Optimal height
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, activeColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative elements
          Positioned(
            right: 10,
            top: 10,
            child: Icon(BoxIcons.bx_user_circle,
                size: 60, color: Colors.white.withOpacity(0.1)),
          ),

          // Content Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile image with semi-circle cutout
                Container(
                  width: 80,
                  height: 100,
                  margin: const EdgeInsets.only(right: 16),
                  child: Stack(
                    children: [
                      // Semi-circle background
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20),
                              bottomLeft: Radius.circular(20),
                            ),
                          ),
                        ),
                      ),
                      // Profile image
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 60,
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: Offset(2, 3),
                                )
                              ],
                            ),
                            child: instructor.image != null
                                ? Image.network(
                                    instructor.image!,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                      color: Colors.grey.shade300,
                                      child: Icon(
                                        Icons.person,
                                        size: 40,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.grey.shade300,
                                    child: Icon(
                                      Icons.person,
                                      size: 40,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Student info
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        instructor.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 2,
                              offset: Offset(1, 1),
                            )
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      _buildInfoChip(BoxIcons.bx_id_card, instructor.username),
                      const SizedBox(height: 4),
                      _buildInfoChip(BoxIcons.bx_group, instructor.session),
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => JuniorProfileScreen()),
                          );
                        },
                        child: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: primaryColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            'Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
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
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 250.ms,
          curve: Curves.easeOutQuad,
        );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white.withOpacity(0.9)),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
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
                Text(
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
                      builder: (context) => JuniorTimetableScreen()),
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
        const SizedBox(height: 12),
        _buildNoticeSection()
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
                      child: Text('SECTION',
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

            String instructor = classInfo['section'] ?? '';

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
    return Consumer<InstructorProvider>(
      builder: (context, provider, _) {
        final notice = provider.instructor?.notice ?? '';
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
        'icon': BoxIcons.bx_book_open,
        'color': const Color(0xFF3F51B5), // Indigo
      },
      {
        'title': 'Course Content',
        'icon': BoxIcons.bx_folder,
        'color': const Color(0xFFE91E63), // Pink
      },
      {
        'title': 'Send Notification',
        'icon': BoxIcons.bx_bell,
        'color': const Color(0xFFFF5722), // Deep Orange
      },
      {
        'title': 'Mark Attendance',
        'icon': BoxIcons.bx_user_check,
        'color': const Color(0xFF4CAF50), // Green
      },
      {
        'title': 'Seating Plan',
        'icon': BoxIcons.bx_grid_alt,
        'color': const Color(0xFF009688), // Teal
      },
      {
        'title': 'Contest Attendance',
        'icon': BoxIcons.bx_check_circle,
        'color': const Color(0xFF795548), // Brown
      },
      {
        'title': 'Mark Task',
        'icon': BoxIcons.bx_task,
        'color': const Color(0xFF673AB7), // Deep Purple
      },
      {
        'title': 'Assign Task',
        'icon': BoxIcons.bx_send,
        'color': const Color(0xFF2196F3), // Blue
      },
      {
        'title': 'Create New Task',
        'icon': BoxIcons.bx_plus_circle,
        'color': const Color(0xFF4CAF50), // Green
      },
      {
        'title': 'Considerations',
        'icon': BoxIcons.bx_bulb,
        'color': const Color(0xFFFF9800), // Orange
      },
      {
        'title': 'Downloads',
        'icon': BoxIcons.bx_download,
        'color': const Color(0xFF607D8B), // Blue Grey
      },
      {
        'title': 'Calendar',
        'icon': BoxIcons.bx_calendar_event,
        'color': const Color(0xFF009688), // Teal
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
            final insturctorProvider =
            Provider.of<InstructorProvider>(context, listen: false);
            if (item['title'] == 'Seating Plan') {
              SeatingPlanPrompt.showActiveCourses(
                context,
                insturctorProvider.instructor!.id,
              );
            } else if (item['title'] == 'Contest Attendance') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => JuniorContestAttendanceScreen()));
            } else if (item['title'] == 'Mark Attendance') {
              ClassPrompts.showTodayClasses(
                context,
                insturctorProvider.instructor!.id,
              );
            } else if (item['title'] == 'Courses') {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const JuniorCoursesScreen()),
              );
            } else if (item['title'] == 'Mark Task') {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => JuniorTaskDetailsScreen(
                          teacherId: insturctorProvider.instructor!.id,
                        )),
              );
            } else if (item['title'] == 'Considerations') {
              SeatingPlanPrompts.showActiveCourses(
                context,
                insturctorProvider.instructor!.id,
              );
            } else if (item['title'] == 'Course Content') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => JuniorCourseContent()),
              );
            } else if (item['title'] == 'Assign Task') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => JuniorTaskScreen()),
              );
            } else if (item['title'] == 'Create New Task') {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => JuniorCreateCourseContentScreen(
                          teacherId:
                          insturctorProvider.instructor!.id.toString(),
                        )),
              );
            } else if (item['title'] == 'Send Notification') {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => SendNotificationScreen()),
              );
            } else if (item['title'] == 'Downloads') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DownloadsViewerScreen()));
            } else if (item['title'] == 'Calendar') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AcademicCalendarScreen()));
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
              crossAxisCount: 3, children: [
              _buildQuickActionItem(context, BoxIcons.bx_grid_alt,
                  'Seating\nPlan', Color(0xFF009688)),
              _buildQuickActionItem(context, BoxIcons.bx_check_circle,
                  'Contest\nAttendance', Color(0xFF795548)),
              _buildQuickActionItem(context, BoxIcons.bx_user_check,
                  'Mark\nAttendance', Color(0xFF4CAF50)),
              _buildQuickActionItem(
                  context, BoxIcons.bx_book_open, 'Courses', Color(0xFF3F51B5)),
              _buildQuickActionItem(context, BoxIcons.bx_bulb, 'Considerations',
                  Color(0xFFFF9800)),
              _buildQuickActionItem(
                  context, BoxIcons.bx_task, 'Mark\nTask', Color(0xFF673AB7)),
              _buildQuickActionItem(
                  context, BoxIcons.bx_send, 'Assign\nTask', Color(0xFF2196F3)),
              _buildQuickActionItem(context, BoxIcons.bx_folder,
                  'Course\nContent', Color(0xFFE91E63)),
              _buildQuickActionItem(context, BoxIcons.bx_plus_circle,
                  'Create\nNew Task', Color(0xFF4CAF50)),
              _buildQuickActionItem(context, BoxIcons.bx_download, 'Downloads',
                  Color(0xFF607D8B)),
              _buildQuickActionItem(context, BoxIcons.bx_calendar_event,
                  'Calendar', Color(0xFF009688)),
              _buildQuickActionItem(context, BoxIcons.bx_bell,
                  'Send\nNotification', Color(0xFFFF5722)),
            ]),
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

  Widget _buildQuickActionItem(
      BuildContext context, IconData icon, String label, Color color) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        final instructorProvider =
            Provider.of<InstructorProvider>(context, listen: false);

        // Navigation logic based on label (same as quickAccess)
        if (label.contains('Seating')) {
          SeatingPlanPrompt.showActiveCourses(
            context,
            instructorProvider.instructor!.id,
          );
        } else if (label.contains('Contest Attendance')) {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => JuniorContestAttendanceScreen()),
          );
        } else if (label.contains('Mark') && label.contains('Attendance')) {
          ClassPrompts.showTodayClasses(
            context,
            instructorProvider.instructor!.id,
          );
        } else if (label == 'Courses') {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const JuniorCoursesScreen()),
          );
        } else if (label.contains('Mark') && label.contains('Task')) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => JuniorTaskDetailsScreen(
                teacherId: instructorProvider.instructor!.id,
              ),
            ),
          );
        } else if (label.contains('Considerations')) {
          SeatingPlanPrompts.showActiveCourses(
            context,
            instructorProvider.instructor!.id,
          );
        } else if (label.contains('Course Content')) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => JuniorCourseContent()),
          );
        } else if (label.contains('Assign Task')) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => JuniorTaskScreen()),
          );
        } else if (label.contains('Create') && label.contains('Task')) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => JuniorCreateCourseContentScreen(
                teacherId: instructorProvider.instructor!.id.toString(),
              ),
            ),
          );
        } else if (label.contains('Send Notification')) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SendNotificationScreen()),
          );
        } else if (label.contains('Downloads')) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DownloadsViewerScreen()),
          );
        } else if (label.contains('Calendar')) {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const AcademicCalendarScreen()),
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

class SeatingPlanPrompt {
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

  @override
  void initState() {
    super.initState();
    _coursesFuture = _fetchCourses();
  }

  Future<List<CourseModel>> _fetchCourses() async {
    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}JuniorLec/your-courses?teacher_id=${widget.teacherId}'),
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
                  // Skeleton for header
                  Row(
                    children: [
                      Skeleton(height: 24, width: 4),
                      SizedBox(width: 12),
                      Expanded(
                          child: Skeleton(
                        height: 20,
                        width: 4,
                      )),
                      SizedBox(width: 8),
                      Skeleton(height: 24, width: 60),
                    ],
                  ),
                  SizedBox(height: 12),
                  // Skeleton for details
                  Skeleton(height: 16, width: double.infinity),
                  SizedBox(height: 8),
                  Skeleton(height: 16, width: double.infinity),
                  SizedBox(height: 8),
                  Skeleton(height: 16, width: 200),
                  SizedBox(height: 12),
                  // Skeleton for button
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
        return _CourseCard(course: courses[index]);
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;

  const _CourseCard({required this.course});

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
                // Course header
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
                // Course details
                _buildDetailRow(
                    Icons.class_outlined, 'Section: ${course.sectionName}'),
                const SizedBox(height: 8),
                _buildDetailRow(Icons.people_outline,
                    'Students: ${course.totalEnrollments}'),
                const SizedBox(height: 8),
                _buildDetailRow(Icons.description_outlined, course.description),
                const SizedBox(height: 12),
                // Action button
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

  void _navigateToSeatingPlan(BuildContext context) {
    Navigator.pop(context); // Close the bottom sheet
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SeatingPlanScreen(
          teacherOfferedCourseId: course.teacherOfferedCourseId,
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

  CourseModel({
    required this.courseName,
    required this.courseCode,
    required this.description,
    required this.sectionName,
    required this.totalEnrollments,
    required this.teacherOfferedCourseId,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      courseName: json['course_name'] ?? 'No Name',
      courseCode: json['course_code'] ?? 'N/A',
      description: json['description'] ?? 'No Description',
      sectionName: json['section_name'] ?? 'N/A',
      totalEnrollments: json['total_enrollments'] ?? 0,
      teacherOfferedCourseId: json['teacher_offered_course_id'],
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
