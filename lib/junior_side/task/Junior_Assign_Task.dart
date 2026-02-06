import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:convert';
import '../../file_view/pdf_word_file_viewer.dart';
import '../../provider/instructor_provider.dart';
import '../../alerts/custom_alerts.dart';

class JuniorTaskScreen extends StatefulWidget {
  const JuniorTaskScreen({Key? key}) : super(key: key);

  @override
  State<JuniorTaskScreen> createState() => _JuniorTaskScreenState();
}

class _JuniorTaskScreenState extends State<JuniorTaskScreen>
    with SingleTickerProviderStateMixin {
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

  late String? teacherId;
  Map<String, dynamic>? tasksData;
  bool isLoading = true;
  String? errorMessage;
  String? selectedCourse;
  String? selectedType = 'All';
  String? selectedWeek = 'All';
  String? selectedSection = 'All';
  final TextEditingController searchController = TextEditingController();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    final instructor =
        Provider.of<InstructorProvider>(context, listen: false).instructor;
    teacherId = instructor?.id.toString();
    _fetchTasks();
  }

  @override
  void dispose() {
    _animationController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchTasks() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}JuniorLec/task/un-assigned?teacher_id=${int.parse(teacherId ?? '0')}'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == true) {
          // Ensure data['data'] is properly formatted
          Map<String, dynamic> processedData = {};
          if (data['data'] is Map) {
            processedData = Map<String, dynamic>.from(data['data']);

            // Process each course to ensure sections is always a List
            processedData.forEach((courseId, courseList) {
              if (courseList is List && courseList.isNotEmpty) {
                final courseData = courseList[0];
                if (courseData['sections'] is Map) {
                  courseData['sections'] =
                      courseData['sections'].values.toList();
                }
              }
            });
          }

          setState(() {
            tasksData = processedData;
            if (tasksData != null && tasksData!.isNotEmpty) {
              selectedCourse = tasksData!.keys.first;
            }
          });
        } else {
          throw Exception(data['message'] ?? 'Failed to load tasks');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Map<String, int> _getTaskTypeCounts() {
    final counts = <String, int>{};
    if (selectedCourse == null ||
        tasksData == null ||
        !tasksData!.containsKey(selectedCourse)) {
      return counts;
    }

    final courseData = tasksData![selectedCourse][0];
    final taskDetails = courseData['task_details'];

    taskDetails.forEach((week, tasks) {
      for (var task in tasks) {
        if (task['un_assigned_to'].isEmpty) continue;
        if (selectedWeek != 'All' && week != selectedWeek) continue;
        if (selectedSection != 'All' &&
            !task['un_assigned_to'].any((s) =>
                s['teacher_offered_course_id'].toString() == selectedSection)) {
          continue;
        }
        counts[task['type']] = (counts[task['type']] ?? 0) + 1;
      }
    });

    return counts;
  }

  List<DropdownMenuItem<String>> _buildCourseDropdownItems() {
    if (tasksData == null || tasksData!.isEmpty) return [];

    return tasksData!.keys.map<DropdownMenuItem<String>>((courseId) {
      final course = tasksData![courseId][0];
      return DropdownMenuItem<String>(
        value: courseId,
        child: Text(
          '${course['course_name']} ${course['course_lab'] == 'Yes' ? '(Lab)' : ''}',
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
      );
    }).toList();
  }

  List<DropdownMenuItem<String>> _buildTypeDropdownItems() {
    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem(
        value: 'All',
        child: Text(
          'All Types',
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
      ),
    ];

    if (selectedCourse == null ||
        tasksData == null ||
        !tasksData!.containsKey(selectedCourse)) {
      return items;
    }

    final types = <String>{};
    final courseData = tasksData![selectedCourse][0];
    final taskDetails = courseData['task_details'];

    taskDetails.forEach((week, tasks) {
      for (var task in tasks) {
        types.add(task['type']);
      }
    });

    items.addAll(types.map<DropdownMenuItem<String>>((type) {
      return DropdownMenuItem<String>(
        value: type,
        child: Text(
          type,
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
      );
    }));

    return items;
  }

  List<DropdownMenuItem<String>> _buildWeekDropdownItems() {
    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem(
        value: 'All',
        child: Text(
          'All Weeks',
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
      ),
    ];

    if (selectedCourse == null ||
        tasksData == null ||
        !tasksData!.containsKey(selectedCourse)) {
      return items;
    }

    final courseData = tasksData![selectedCourse][0];
    final taskDetails = courseData['task_details'];
    final weeks = taskDetails.keys.toList();

    items.addAll(weeks.map<DropdownMenuItem<String>>((week) {
      return DropdownMenuItem<String>(
        value: week,
        child: Text(
          'Week $week',
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
      );
    }));

    return items;
  }

  List<DropdownMenuItem<String>> _buildSectionDropdownItems() {
    final items = <DropdownMenuItem<String>>[
      DropdownMenuItem(
        value: 'All',
        child: Text(
          'All Sections',
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
      ),
    ];

    if (selectedCourse == null ||
        tasksData == null ||
        !tasksData!.containsKey(selectedCourse)) {
      return items;
    }

    final courseData = tasksData![selectedCourse][0];
    dynamic sectionsData = courseData['sections'];

    // Convert to List if it's a Map
    List<dynamic> sections = [];
    if (sectionsData is Map) {
      sections = sectionsData.values.toList();
    } else if (sectionsData is List) {
      sections = sectionsData;
    }

    items.addAll(sections.map<DropdownMenuItem<String>>((section) {
      return DropdownMenuItem<String>(
        value: section['teacher_offered_course_id'].toString(),
        child: Text(
          section['section_name'],
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
          ),
        ),
      );
    }));

    return items;
  }
  List<Map<String, dynamic>> _getFilteredTasks() {
    if (selectedCourse == null ||
        tasksData == null ||
        !tasksData!.containsKey(selectedCourse)) {
      return [];
    }

    final courseData = tasksData![selectedCourse][0];
    final taskDetails = courseData['task_details'];
    final filteredTasks = <Map<String, dynamic>>[];

    taskDetails.forEach((week, tasks) {
      if (selectedWeek != 'All' && week != selectedWeek) return;

      for (var task in tasks) {
        if (selectedType != 'All' && task['type'] != selectedType) continue;
        if (searchController.text.isNotEmpty &&
            !task['title']
                .toString()
                .toLowerCase()
                .contains(searchController.text.toLowerCase())) {
          continue;
        }

        if (selectedSection != 'All' &&
            !task['un_assigned_to'].any((s) =>
                s['teacher_offered_course_id'].toString() == selectedSection)) {
          continue;
        }

        if (task['un_assigned_to'].isNotEmpty) {
          filteredTasks.add(task);
        }
      }
    });

    return filteredTasks;
  }

  void _openFile(String url) async {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => PdfViewerScreen(
                  fileUrl: url,
                )));
  }

  void _showMCQs(List<dynamic> mcqs) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'MCQ Questions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: mcqs.length,
            itemBuilder: (context, index) {
              final mcq = mcqs[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: cardBackground,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${index + 1}: ${mcq['Question']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Points: ${mcq['Points']}',
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '1. ${mcq['Option 1']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        '2. ${mcq['Option 2']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        '3. ${mcq['Option 3']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        '4. ${mcq['Option 4']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Correct Answer: ${mcq['Answer']}',
                        style: TextStyle(
                          color: successColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAssignTaskDialog(Map<String, dynamic> task) async {
    final sections = task['un_assigned_to'] as List;
    final selectedSections = <String>[];
    final pointsController = TextEditingController();
    final startDateController = TextEditingController();
    final endDateController = TextEditingController();
    DateTime? startDate;
    DateTime? endDate;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: BoxDecoration(
              color: cardBackground,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Assign Task',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              color: Colors.white.withOpacity(0.9),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Task Card
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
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
                                Expanded(
                                  child: Text(
                                    task['title'],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _getTypeColor(task['type'])
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    task['type'],
                                    style: TextStyle(
                                      color: _getTypeColor(task['type']),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    size: 18, color: textSecondary),
                                const SizedBox(width: 8),
                                Text(
                                  'Week ${task['week']}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Sections Selection
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Sections to Assign',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: primaryColor.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: sections.map((section) {
                              return FilterChip(
                                label: Text(
                                  section['section_name'],
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: selectedSections.contains(
                                            section['teacher_offered_course_id']
                                                .toString())
                                        ? Colors.white
                                        : textPrimary,
                                  ),
                                ),
                                selected: selectedSections.contains(
                                    section['teacher_offered_course_id']
                                        .toString()),
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      selectedSections.add(
                                          section['teacher_offered_course_id']
                                              .toString());
                                    } else {
                                      selectedSections.remove(
                                          section['teacher_offered_course_id']
                                              .toString());
                                    }
                                  });
                                },
                                selectedColor: primaryColor,
                                backgroundColor: lightBackground,
                                shape: StadiumBorder(
                                  side: BorderSide(
                                    color: selectedSections.contains(
                                            section['teacher_offered_course_id']
                                                .toString())
                                        ? primaryColor
                                        : textSecondary.withOpacity(0.3),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Points Field
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Task Points',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: pointsController,
                          decoration: InputDecoration(
                            hintText: 'Enter points for this task',
                            prefixIcon: Icon(Icons.star, color: primaryColor),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                  color: primaryColor.withOpacity(0.3)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                  color: primaryColor.withOpacity(0.3)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: primaryColor),
                            ),
                            filled: true,
                            fillColor: cardBackground,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),

                  // Date Time Pickers
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Task Timeline',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Start Date & Time',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now()
                                            .add(const Duration(days: 365)),
                                        builder: (context, child) {
                                          return Theme(
                                            data: ThemeData.light().copyWith(
                                              colorScheme: ColorScheme.light(
                                                primary: primaryColor,
                                              ),
                                              dialogBackgroundColor:
                                                  cardBackground,
                                            ),
                                            child: child!,
                                          );
                                        },
                                      );
                                      if (date != null) {
                                        final time = await showTimePicker(
                                          context: context,
                                          initialTime: TimeOfDay.now(),
                                          builder: (context, child) {
                                            return Theme(
                                              data: ThemeData.light().copyWith(
                                                colorScheme: ColorScheme.light(
                                                  primary: primaryColor,
                                                ),
                                                dialogBackgroundColor:
                                                    cardBackground,
                                              ),
                                              child: child!,
                                            );
                                          },
                                        );
                                        if (time != null) {
                                          setState(() {
                                            startDate = DateTime(
                                              date.year,
                                              date.month,
                                              date.day,
                                              time.hour,
                                              time.minute,
                                            );
                                            startDateController
                                                .text = DateFormat(
                                                    'MMM dd, yyyy - hh:mm a')
                                                .format(startDate!);
                                          });
                                        }
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: TextField(
                                        controller: startDateController,
                                        decoration: InputDecoration(
                                          hintText:
                                              'Select start date and time',
                                          prefixIcon: Icon(Icons.calendar_today,
                                              size: 20, color: primaryColor),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: primaryColor
                                                    .withOpacity(0.3)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: primaryColor
                                                    .withOpacity(0.3)),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide:
                                                BorderSide(color: primaryColor),
                                          ),
                                          filled: true,
                                          fillColor: cardBackground,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 14),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'End Date & Time',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            startDate ?? DateTime.now(),
                                        firstDate: startDate ?? DateTime.now(),
                                        lastDate: DateTime.now()
                                            .add(const Duration(days: 365)),
                                        builder: (context, child) {
                                          return Theme(
                                            data: ThemeData.light().copyWith(
                                              colorScheme: ColorScheme.light(
                                                primary: primaryColor,
                                              ),
                                              dialogBackgroundColor:
                                                  cardBackground,
                                            ),
                                            child: child!,
                                          );
                                        },
                                      );
                                      if (date != null) {
                                        final time = await showTimePicker(
                                          context: context,
                                          initialTime: TimeOfDay.now(),
                                          builder: (context, child) {
                                            return Theme(
                                              data: ThemeData.light().copyWith(
                                                colorScheme: ColorScheme.light(
                                                  primary: primaryColor,
                                                ),
                                                dialogBackgroundColor:
                                                    cardBackground,
                                              ),
                                              child: child!,
                                            );
                                          },
                                        );
                                        if (time != null) {
                                          setState(() {
                                            endDate = DateTime(
                                              date.year,
                                              date.month,
                                              date.day,
                                              time.hour,
                                              time.minute,
                                            );
                                            endDateController.text = DateFormat(
                                                    'MMM dd, yyyy - hh:mm a')
                                                .format(endDate!);
                                          });
                                        }
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: TextField(
                                        controller: endDateController,
                                        decoration: InputDecoration(
                                          hintText: 'Select end date and time',
                                          prefixIcon: Icon(Icons.calendar_today,
                                              size: 20, color: primaryColor),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: primaryColor
                                                    .withOpacity(0.3)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide(
                                                color: primaryColor
                                                    .withOpacity(0.3)),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide:
                                                BorderSide(color: primaryColor),
                                          ),
                                          filled: true,
                                          fillColor: cardBackground,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 14),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Submit Button
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        minimumSize: const Size(double.infinity, 50),
                        elevation: 3,
                      ),
                      onPressed: () async {
                        if (selectedSections.isEmpty) {
                          CustomAlert.error(context, 'Error',
                              'Please select at least one section');
                          return;
                        }
                        if (pointsController.text.isEmpty) {
                          CustomAlert.error(
                              context, 'Error', 'Please enter points');
                          return;
                        }
                        if (startDate == null || endDate == null) {
                          CustomAlert.error(context, 'Error',
                              'Please select both start and end dates');
                          return;
                        }
                        if (endDate!.isBefore(startDate!)) {
                          CustomAlert.error(context, 'Error',
                              'End date must be after start date');
                          return;
                        }

                        try {
                          CustomAlert.loading(context, 'Assigning Task',
                              'Processing ${selectedSections.length} sections...');

                          final results = await _assignTaskToSections(
                            task: task,
                            sectionIds: selectedSections,
                            points: pointsController.text,
                            startDate: startDate!,
                            endDate: endDate!,
                          );

                          Navigator.pop(context); // Close loading
                          Navigator.pop(context); // Close dialog

                          _showAssignmentResults(
                            context: context,
                            results: results,
                            taskTitle: task['title'],
                          );

                          _fetchTasks(); // Refresh data
                        } catch (e) {
                          Navigator.pop(context); // Close loading
                          CustomAlert.error(context, 'Error',
                              'Failed to assign task: ${e.toString()}');
                        }
                      },
                      child: Text(
                        'Assign to ${selectedSections.length} Section(s)',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _assignTaskToSections({
    required Map<String, dynamic> task,
    required List<String> sectionIds,
    required String points,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final results = <Map<String, dynamic>>[];

    for (final sectionId in sectionIds) {
      try {
        final response = await http.post(
          Uri.parse('${ApiConfig.apiBaseUrl}JuniorLec/create/task'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: json.encode({
            'coursecontent_id': task['id'],
            'points': points,
            'start_date': DateFormat('yyyy-MM-dd HH:mm:ss').format(startDate),
            'due_date': DateFormat('yyyy-MM-dd HH:mm:ss').format(endDate),
            'teacher_offered_course_id': sectionId,
          }),
        );

        final responseData = json.decode(response.body);
        final sectionName = task['un_assigned_to'].firstWhere(
          (s) => s['teacher_offered_course_id'].toString() == sectionId,
        )['section_name'];

        if (response.statusCode == 200) {
          if (responseData['status'] == 'success') {
            results.add({
              'sectionId': sectionId,
              'sectionName': sectionName,
              'success': true,
              'message': responseData['data']['status'] ??
                  'Task processed successfully',
            });
          } else {
            results.add({
              'sectionId': sectionId,
              'sectionName': sectionName,
              'success': false,
              'message': responseData['message'] ?? 'Failed to assign task',
            });
          }
        } else if (response.statusCode == 422) {
          final errorMessage = responseData['error'] ?? 'Validation failed';
          results.add({
            'sectionId': sectionId,
            'sectionName': sectionName,
            'success': false,
            'message': errorMessage,
          });
        } else {
          results.add({
            'sectionId': sectionId,
            'sectionName': sectionName,
            'success': false,
            'message': responseData['message'] ??
                'Server error: ${response.statusCode}',
          });
        }
      } catch (e) {
        final sectionName = task['un_assigned_to'].firstWhere(
          (s) => s['teacher_offered_course_id'].toString() == sectionId,
        )['section_name'];

        results.add({
          'sectionId': sectionId,
          'sectionName': sectionName,
          'success': false,
          'message': e.toString(),
        });
      }
    }

    return results;
  }

  void _showAssignmentResults({
    required BuildContext context,
    required List<Map<String, dynamic>> results,
    required String taskTitle,
  }) {
    final successful = results.where((r) => r['success'] == true).length;
    final failed = results.length - successful;
    final allUpdates = results.every((r) =>
        r['success'] == true &&
        r['message'].toString().contains('Updated Successfully'));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          allUpdates ? 'Tasks Updated' : 'Assignment Results',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Task: $taskTitle',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (allUpdates)
                Text(
                  '✅ All selected sections were already assigned this task and have been updated',
                  style: TextStyle(color: successColor),
                )
              else ...[
                Text(
                  '${successful + failed} sections processed:',
                  style: TextStyle(color: textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  '✅ $successful successful',
                  style: TextStyle(color: successColor),
                ),
                const SizedBox(height: 4),
                Text(
                  '❌ $failed failed',
                  style: TextStyle(color: dangerColor),
                ),
              ],
              const SizedBox(height: 16),
              if (failed > 0 && !allUpdates) ...[
                Text(
                  'Failed assignments:',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...results.where((r) => !r['success']).map((result) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Section ${result['sectionName']}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            result['message'],
                            style: TextStyle(color: dangerColor, fontSize: 12),
                          ),
                        ],
                      ),
                    )),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: TextStyle(color: primaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Quiz':
        return Colors.blue;
      case 'Assignment':
        return successColor;
      case 'Quiz ( MCQS )':
        return Colors.indigo;
      case 'LabTask':
        return warningColor;
      default:
        return primaryColor;
    }
  }

  Widget _buildSkeletonLoader() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Search Field Skeleton
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.only(bottom: 16),
        ),

        // Dropdown Skeletons
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.only(bottom: 16),
        ),

        Container(
          height: 50,
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.only(bottom: 16),
        ),

        Container(
          height: 50,
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.only(bottom: 16),
        ),

        // Task Summary Skeleton
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.only(bottom: 16),
        ),

        // Task Cards Skeletons
        ...List.generate(
            3,
            (index) => Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: cardBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                )),
      ],
    ).animate(
      effects: [
        ShimmerEffect(
          duration: const Duration(seconds: 1),
          angle: 0.5,
          size: 1.5,
          delay: const Duration(milliseconds: 300),
        )
      ],
      controller: _animationController,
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
            'Failed to load tasks',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage ?? 'Unknown error occurred',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchTasks,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 48,
            color: textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'There are currently no tasks to display',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters or search term',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      color: cardBackground,
      margin: const EdgeInsets.all(16),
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
                    task['title'],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getTypeColor(task['type']).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    task['type'],
                    style: TextStyle(
                      color: _getTypeColor(task['type']),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 18, color: textSecondary),
                const SizedBox(width: 8),
                Text(
                  'Week ${task['week']}',
                  style: TextStyle(
                    fontSize: 15,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.group, size: 18, color: textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sections without this task:',
                        style: TextStyle(
                          fontSize: 14,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: task['un_assigned_to'].map<Widget>((section) {
                          return Chip(
                            label: Text(
                              section['section_name'],
                              style: const TextStyle(fontSize: 13),
                            ),
                            backgroundColor: primaryColor.withOpacity(0.1),
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: primaryColor.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (task['content'] is String && task['content'].isNotEmpty)
                  ElevatedButton(
                    onPressed: () => _openFile(task['content']),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.file_open, size: 18),
                        SizedBox(width: 6),
                        Text('View File'),
                      ],
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                if (task['content'] is List && task['content'].isNotEmpty)
                  ElevatedButton(
                    onPressed: () => _showMCQs(task['content']),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.quiz, size: 18),
                        SizedBox(width: 6),
                        Text('View MCQs'),
                      ],
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                ElevatedButton(
                  onPressed: () => _showAssignTaskDialog(task),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.assignment_add, size: 18),
                      SizedBox(width: 6),
                      Text('Assign'),
                    ],
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 250.ms,
          curve: Curves.easeOutQuad,
        );
  }

  @override
  Widget build(BuildContext context) {
    final taskTypeCounts = _getTaskTypeCounts();
    final filteredTasks = _getFilteredTasks();

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          'Assign Task',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(
          color: Colors.white, // This changes the pop/back icon color to white
        ),
      ),
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: _fetchTasks,
        color: primaryColor,
        child: Builder(
          builder: (context) {
            if (isLoading) {
              return _buildSkeletonLoader();
            }
            if (errorMessage != null) {
              return _buildErrorState();
            }
            if (tasksData == null || tasksData!.isEmpty) {
              return _buildEmptyState();
            }

            // if (filteredTasks.isEmpty) {
            //   return _buildNoResultsState();
            // }
            return SingleChildScrollView(
              child: Column(
                children: [
                  // Search Field
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by task title...',
                        prefixIcon: Icon(Icons.search, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor),
                        ),
                        filled: true,
                        fillColor: cardBackground,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                      onChanged: (value) => setState(() {}),
                    ),
                  ),

                  // Course Dropdown
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        canvasColor:
                            cardBackground, // 🔧 This sets the dropdown panel background
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedCourse,
                        items: _buildCourseDropdownItems(),
                        onChanged: (value) {
                          setState(() {
                            selectedCourse = value;
                            selectedType = 'All';
                            selectedWeek = 'All';
                            selectedSection = 'All';
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Select Course',
                          labelStyle: TextStyle(
                            color: textSecondary,
                            fontSize: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: primaryColor.withOpacity(0.3)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: primaryColor.withOpacity(0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: primaryColor),
                          ),
                          filled: true,
                          fillColor: cardBackground,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          color: textPrimary,
                        ),
                        icon: Icon(Icons.arrow_drop_down, color: primaryColor),
                      ),
                    ),
                  ),

// Type Dropdown (only for lab courses)
                  if (selectedCourse != null &&
                      tasksData![selectedCourse][0]['course_lab'] == 'Yes')
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: DropdownButtonFormField<String>(
                        value: selectedType,
                        items: _buildTypeDropdownItems(),
                        onChanged: (value) {
                          setState(() {
                            selectedType = value;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Filter by Type',
                          labelStyle: TextStyle(
                            color: textSecondary,
                            fontSize: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: primaryColor.withOpacity(0.3)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                                color: primaryColor.withOpacity(0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                BorderSide(color: primaryColor, width: 1.5),
                          ),
                          filled: true,
                          fillColor: cardBackground,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          color: textPrimary,
                        ),
                        icon: Icon(Icons.arrow_drop_down, color: primaryColor),
                        dropdownColor: cardBackground,
                        borderRadius: BorderRadius.circular(12),
                        menuMaxHeight: 300,
                        isExpanded: true,
                        elevation: 2,
                      ),
                    ),

// Week Dropdown
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: DropdownButtonFormField<String>(
                      value: selectedWeek,
                      items: _buildWeekDropdownItems(),
                      onChanged: (value) {
                        setState(() {
                          selectedWeek = value;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Filter by Week',
                        labelStyle: TextStyle(
                          color: textSecondary,
                          fontSize: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor, width: 1.5),
                        ),
                        filled: true,
                        fillColor: cardBackground,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: textPrimary,
                      ),
                      icon: Icon(Icons.arrow_drop_down, color: primaryColor),
                      dropdownColor: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      menuMaxHeight: 300,
                      isExpanded: true,
                      elevation: 2,
                    ),
                  ),

// Section Dropdown
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: DropdownButtonFormField<String>(
                      value: selectedSection,
                      items: _buildSectionDropdownItems(),
                      onChanged: (value) {
                        setState(() {
                          selectedSection = value;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Filter by Section',
                        labelStyle: TextStyle(
                          color: textSecondary,
                          fontSize: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: primaryColor, width: 1.5),
                        ),
                        filled: true,
                        fillColor: cardBackground,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: textPrimary,
                      ),
                      icon: Icon(Icons.arrow_drop_down, color: primaryColor),
                      dropdownColor: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      menuMaxHeight: 300,
                      isExpanded: true,
                      elevation: 2,
                    ),
                  ),
                  // Task Type Counts
                  if (taskTypeCounts.isNotEmpty)
                    if (taskTypeCounts.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Container(
                          width: double.infinity, // Expanded width
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: primaryColor.withOpacity(0.2),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Task Summary',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Improved chip display
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: taskTypeCounts.entries.map((entry) {
                                  final typeColor = _getTypeColor(entry.key);
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: typeColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: typeColor.withOpacity(0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: typeColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${entry.key}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: textPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: typeColor.withOpacity(0.2),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '${entry.value}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: typeColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                              // Optional total count
                              if (taskTypeCounts.length > 1) ...[
                                const SizedBox(height: 12),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Total: ${taskTypeCounts.values.reduce((a, b) => a + b)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  // Task List
                  ...filteredTasks.map((task) => _buildTaskCard(task)).toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
