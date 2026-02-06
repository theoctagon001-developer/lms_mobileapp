import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/api/ApiConfig.dart';

class CourseAuditScreen extends StatefulWidget {
  final int teacherOfferedCourseId;

  const CourseAuditScreen({Key? key, required this.teacherOfferedCourseId})
      : super(key: key);

  @override
  State<CourseAuditScreen> createState() => _CourseAuditScreenState();
}

class _CourseAuditScreenState extends State<CourseAuditScreen> {
  late Future<Map<String, dynamic>> _auditData;
  String _selectedReportType = 'Full Report';
  String _selectedWeek = 'All';
  bool _showLabTaskSection = false;
  final ScrollController _scrollController = ScrollController();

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
  static const Color infoColor = Color(0xFF17A2B8);

  // Fixed column widths
  final double firstColumnWidth = 180.0;
  final double dataColumnWidth = 150.0;

  @override
  void initState() {
    super.initState();
    _auditData = _fetchAuditData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetchAuditData() async {
    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Teachers/audit?teacher_offered_course_id=${widget.teacherOfferedCourseId}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _showLabTaskSection = data['Course_Info']?['Course_Has_Lab'] == 'Yes';
        });
        return data;
      } else {
        throw Exception('Failed to load audit data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _auditData = _fetchAuditData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          'Audit Report',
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
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: primaryColor,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _auditData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildSkeletonLoader();
            } else if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            } else if (!snapshot.hasData) {
              return _buildEmptyState();
            }

            final auditData = snapshot.data!;
            final courseInfo = auditData['Course_Info'] ?? {};
            final contentReport = auditData['Course_Content_Report'] ?? {};
            final taskReport = auditData['Task_Report'] ?? {};

            return SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Course Info Card at the top
                  _buildCourseInfoCard(courseInfo),
                  SizedBox(height: 16),

                  // Report Type Selector
                  _buildReportTypeSelector(),
                  SizedBox(height: 16),

                  // Content Report Section
                  if ((_selectedReportType == 'Full Report' ||
                          _selectedReportType == 'Course Content Covered') &&
                      contentReport.isNotEmpty) ...[
                    Text(
                      'Course Content Report',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: 8),
                    _buildWeekSelector(contentReport),
                    SizedBox(height: 8),
                    _buildContentReportTable(contentReport),
                    SizedBox(height: 16),
                  ],

                  // Task Report Section
                  if ((_selectedReportType == 'Full Report' ||
                          _selectedReportType == 'Task Conducted Report') &&
                      taskReport.isNotEmpty) ...[
                    Text(
                      'Task Conducted Report',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: 8),
                    _buildTaskReportSection(taskReport),
                  ],
                ],
              ).animate().fadeIn(duration: 300.ms),
            );
          },
        ),
      ),
    );
  }

  Widget _buildReportTypeSelector() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedReportType,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color: primaryColor),
          iconSize: 24,
          elevation: 4,
          dropdownColor: cardBackground,
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
          items: [
            'Full Report',
            'Course Content Covered',
            'Task Conducted Report'
          ].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(value),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedReportType = newValue!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildCourseInfoCard(Map<String, dynamic> courseInfo) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardBackground,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Course Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 12),
            _buildInfoRow('Session:', courseInfo['Session Name'] ?? 'N/A'),
            _buildInfoRow('Course:', courseInfo['Course Name'] ?? 'N/A'),
          ],
        ),
      ),
    ).animate().slideX(begin: -20, duration: 300.ms);
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                value,
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSelector(Map<String, dynamic> contentReport) {
    List<String>? weeks = [];
    if (contentReport.isNotEmpty) {
      final firstSection = contentReport.values.first;
      if (firstSection is Map && firstSection['content'] != null) {
        weeks = (firstSection['content'] as Map).keys.cast<String>().toList();
      }
    }
    weeks.insert(0, 'All');

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedWeek,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color: primaryColor),
          iconSize: 24,
          elevation: 4,
          dropdownColor: cardBackground,
          style: TextStyle(
            fontSize: 14,
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
          items: [
            DropdownMenuItem<String>(
              value: 'All',
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('All Weeks'),
              ),
            ),
            ...weeks.where((w) => w != 'All').map((week) {
              return DropdownMenuItem<String>(
                value: week,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Text('Week $week'),
                ),
              );
            }).toList(),
          ],
          onChanged: (String? newValue) {
            setState(() {
              _selectedWeek = newValue!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildContentReportTable(Map<String, dynamic> contentReport) {
    final sections = contentReport.keys.toList();
    Map<String, List<dynamic>> allTopicsBySection = {};

    // Calculate all topics for percentage calculation
    contentReport.forEach((section, data) {
      allTopicsBySection[section] = [];
      if (data['content'] != null) {
        data['content'].forEach((week, contents) {
          if (contents != null) {
            contents.forEach((content) {
              if (content['topics'] != null) {
                allTopicsBySection[section]!.addAll(content['topics']);
              }
            });
          }
        });
      }
    });

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DataTable(
          columnSpacing: 0,
          horizontalMargin: 0,
          headingRowHeight: 60,
          dataRowHeight: 50,
          headingRowColor: MaterialStateProperty.resolveWith<Color>(
            (Set<MaterialState> states) => Colors.grey.shade100,
          ),
          columns: [
            DataColumn(
              label: Container(
                width: firstColumnWidth,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Colors.grey.shade200),
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Topics',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            ...sections.map((section) {
              final sectionData = contentReport[section];
              return DataColumn(
                label: Container(
                  width: dataColumnWidth,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade200),
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Text(
                              section,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Text(
                              sectionData['teacher_name'] ?? 'N/A',
                              style: TextStyle(
                                fontSize: 8,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
          rows: _buildContentReportRows(contentReport, allTopicsBySection),
        ),
      ),
    ).animate().slideX(begin: 20, duration: 300.ms);
  }

  List<DataRow> _buildContentReportRows(
    Map<String, dynamic> contentReport,
    Map<String, List<dynamic>> allTopicsBySection,
  ) {
    final sections = contentReport.keys.toList();
    List<DataRow> rows = [];

    if (_selectedWeek == 'All') {
      // Show all weeks with dividers
      final firstSection = contentReport.values.first;
      final weeks = firstSection['content']?.keys.toList() ?? [];

      for (var week in weeks) {
        // Add week divider
        rows.add(DataRow(
          cells: [
            DataCell(
              Container(
                width: firstColumnWidth,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Colors.grey.shade200),
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                  color: Colors.grey.shade50,
                ),
                child: Center(
                  child: Text(
                    'Week $week',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ),
            ),
            ...List.generate(
                sections.length,
                (_) => DataCell(
                      Container(
                        width: dataColumnWidth,
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(color: Colors.grey.shade200),
                            bottom: BorderSide(color: Colors.grey.shade200),
                          ),
                          color: Colors.grey.shade50,
                        ),
                      ),
                    )),
          ],
        ));

        // Get unique topics for this week across all sections
        Set<String> weekTopics = {};
        contentReport.forEach((section, data) {
          final weekContents = data['content']?[week] ?? [];
          weekContents.forEach((content) {
            (content['topics'] ?? []).forEach((topic) {
              weekTopics.add('${topic['topic_name']}');
            });
          });
        });

        // Add rows for each topic
        for (var topicName in weekTopics) {
          rows.add(DataRow(
            cells: [
              DataCell(
                Container(
                  width: firstColumnWidth,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade200),
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(topicName),
                    ),
                  ),
                ),
              ),
              ...sections.map((section) {
                final sectionData = contentReport[section];
                final weekContents = sectionData['content']?[week] ?? [];
                bool isCovered = false;

                for (var content in weekContents) {
                  for (var topic in content['topics'] ?? []) {
                    if (topic['topic_name'] == topicName) {
                      isCovered = topic['status'] == 'Covered';
                      break;
                    }
                  }
                }

                return DataCell(
                  Container(
                    width: dataColumnWidth,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: Colors.grey.shade200),
                        bottom: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        isCovered
                            ? Bootstrap.check_circle_fill
                            : Bootstrap.x_circle_fill,
                        color: isCovered ? successColor : dangerColor,
                        size: 20,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
          ));
        }
      }
    } else {
      // Show only selected week
      Set<String> weekTopics = {};
      contentReport.forEach((section, data) {
        final weekContents = data['content']?[_selectedWeek] ?? [];
        weekContents.forEach((content) {
          (content['topics'] ?? []).forEach((topic) {
            weekTopics.add('${topic['topic_name']}');
          });
        });
      });

      // Add rows for each topic
      for (var topicName in weekTopics) {
        rows.add(DataRow(
          cells: [
            DataCell(
              Container(
                width: firstColumnWidth,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Colors.grey.shade200),
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(topicName),
                  ),
                ),
              ),
            ),
            ...sections.map((section) {
              final sectionData = contentReport[section];
              final weekContents = sectionData['content']?[_selectedWeek] ?? [];
              bool isCovered = false;

              for (var content in weekContents) {
                for (var topic in content['topics'] ?? []) {
                  if (topic['topic_name'] == topicName) {
                    isCovered = topic['status'] == 'Covered';
                    break;
                  }
                }
              }

              return DataCell(
                Container(
                  width: dataColumnWidth,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade200),
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      isCovered
                          ? Bootstrap.check_circle_fill
                          : Bootstrap.x_circle_fill,
                      color: isCovered ? successColor : dangerColor,
                      size: 20,
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ));
      }
    }

    // Add percentage row at the end
    rows.add(DataRow(
      cells: [
        DataCell(
          Container(
            width: firstColumnWidth,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: Colors.grey.shade200),
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
              color: Colors.grey.shade50,
            ),
            child: Center(
              child: Text(
                'Coverage %',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        ...sections.map((section) {
          List<dynamic> topics = [];

          if (_selectedWeek == 'All') {
            topics = allTopicsBySection[section] ?? [];
          } else {
            contentReport[section]['content']?[_selectedWeek]
                ?.forEach((content) {
              topics.addAll(content['topics'] ?? []);
            });
          }

          if (topics.isEmpty) {
            return DataCell(
              Container(
                width: dataColumnWidth,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Colors.grey.shade200),
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                  color: Colors.grey.shade50,
                ),
                child: Center(child: Text('0%')),
              ),
            );
          }

          final coveredCount =
              topics.where((t) => t['status'] == 'Covered').length;
          final percentage = (coveredCount / topics.length * 100).round();

          return DataCell(
            Container(
              width: dataColumnWidth,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: Colors.grey.shade200),
                  bottom: BorderSide(color: Colors.grey.shade200),
                ),
                color: Colors.grey.shade50,
              ),
              child: Center(
                child: Text(
                  '$percentage%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: percentage >= 80
                        ? successColor
                        : percentage >= 50
                            ? warningColor
                            : dangerColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ],
    ));

    return rows;
  }

  Widget _buildTaskReportSection(Map<String, dynamic> taskReport) {
    final sections = taskReport.keys.toList();
    final taskTypes = ['Quiz', 'Assignment'];
    if (_showLabTaskSection) taskTypes.add('LabTask');

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DataTable(
          columnSpacing: 0,
          horizontalMargin: 0,
          headingRowHeight: 60,
          dataRowHeight: 60,
          headingRowColor: MaterialStateProperty.resolveWith<Color>(
            (Set<MaterialState> states) => Colors.grey.shade100,
          ),
          columns: [
            DataColumn(
              label: Container(
                width: firstColumnWidth,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: Colors.grey.shade200),
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Section',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            ...taskTypes.map((type) {
              return DataColumn(
                label: Container(
                  width: dataColumnWidth,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade200),
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Center(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Text(
                                type,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: Center(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Text(
                                taskReport[sections.first]?['tasks']?[type]
                                            ?['limit'] !=
                                        null
                                    ? 'Limit: ${taskReport[sections.first]?['tasks']?[type]?['limit']}'
                                    : 'Limit: ∞',
                                style: TextStyle(
                                  fontSize: 8,
                                  color: textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
          rows: sections.map((section) {
            final sectionData = taskReport[section];
            return DataRow(
              cells: [
                DataCell(
                  Container(
                    width: firstColumnWidth,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: Colors.grey.shade200),
                        bottom: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Center(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(section),
                              ),
                            ),
                          ),
                          SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            child: Center(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(
                                  sectionData['name'] ?? 'N/A',
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ...taskTypes.map((type) {
                  final taskData = sectionData['tasks']?[type];
                  final total = taskData?['total_count'] ?? 0;
                  final limit = taskData?['limit'];
                  final isBelowLimit = limit != null && total < limit;
                  final isLimitless = limit == null;

                  Color cellColor = Colors.transparent;
                  if (isBelowLimit) {
                    cellColor =
                        Color(0xFFFFF3CD).withOpacity(0.5); // Light yellow
                  } else if (isLimitless) {
                    cellColor =
                        Color(0xFFE7F5FF).withOpacity(0.5); // Light blue
                  }

                  return DataCell(
                    Container(
                      width: dataColumnWidth,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cellColor,
                        border: Border(
                          right: BorderSide(color: Colors.grey.shade200),
                          bottom: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: InkWell(
                        onTap: _showLabTaskSection
                            ? () => _showTaskBreakdownDialog(
                                  sectionData['name'],
                                  taskData?['ByTeacher'] ?? 0,
                                  taskData?['ByJunior'] ?? 0,
                                )
                            : null,
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$total',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color:
                                      isBelowLimit ? warningColor : textPrimary,
                                ),
                              ),
                              if (_showLabTaskSection)
                                Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Bootstrap.info_circle,
                                    size: 16,
                                    color: primaryColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            );
          }).toList(),
        ),
      ),
    ).animate().slideY(begin: 20, duration: 300.ms);
  }

  void _showTaskBreakdownDialog(
      String teacherName, int byTeacher, int byJunior) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: cardBackground,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Task Breakdown',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'For $teacherName',
                  style: TextStyle(
                    fontSize: 14,
                    color: textSecondary,
                  ),
                ),
                SizedBox(height: 16),
                _buildBreakdownRow('By Teacher', byTeacher),
                SizedBox(height: 8),
                _buildBreakdownRow('By Junior Lecturer', byJunior),
                SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: primaryColor,
                    ),
                    child: Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale();
      },
    ).then((_) {});
  }

  Widget _buildBreakdownRow(String label, int count) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Bootstrap.exclamation_triangle_fill,
              size: 48,
              color: dangerColor,
            ),
            SizedBox(height: 16),
            Text(
              'Failed to load audit data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refreshData,
              icon: Icon(Bootstrap.arrow_clockwise, size: 16),
              label: Text('Reload Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Bootstrap.file_earmark_text,
              size: 48,
              color: textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              'No audit data available',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'There is no audit data to display for this course',
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // Course info card skeleton
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          SizedBox(height: 16),

          // Report type selector skeleton
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          SizedBox(height: 16),

          // Content report skeleton
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          SizedBox(height: 16),

          // Task report skeleton
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}

