import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lmsv2/file_view/pdf_word_file_viewer.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import '../../provider/student_provider.dart';
import '../../alerts/custom_alerts.dart';

class CourseContentScreen extends StatefulWidget {
  final int studentId;

  const CourseContentScreen({
    Key? key,
    required this.studentId,
  }) : super(key: key);

  @override
  State<CourseContentScreen> createState() => _CourseContentScreenState();
}

class _CourseContentScreenState extends State<CourseContentScreen> {
  late Future<Map<String, dynamic>> _courseContentData;
  String? _selectedCourse;
  String? _selectedWeek;
  bool _includePrevious = false;
  bool _onlyNotes = false;
  List<String> _courseOptions = [];
  Map<String, String> _courseSessionMap = {};
  final List<String> _weekOptions =
      List.generate(16, (index) => (index + 1).toString());
  bool _isInitialLoad = true;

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

  @override
  void initState() {
    super.initState();
    // Handle null/0 week values by defaulting to week 1
    final studentWeek = Provider.of<StudentProvider>(context, listen: false)
        .student
        ?.currentWeek;
    _selectedWeek = (studentWeek == null || studentWeek <= 0)
        ? '1'
        : studentWeek.toString();

    _courseContentData = _fetchCourseContentData().then((data) {
      _processCourseData(data);
      if (mounted) {
        setState(() {
          _isInitialLoad = false;
        });
      }
      return data;
    });
  }

  Future<Map<String, dynamic>> _fetchCourseContentData() async {
    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Students/getStudentCourseContent?student_id=${widget.studentId}'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      } else {
        throw Exception('Failed to load course content');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  void _processCourseData(Map<String, dynamic> data) {
    final activeCourses = data['Active'] ?? [];
    final previousCourses = _includePrevious ? (data['Previous'] ?? []) : [];

    _courseOptions = [];
    _courseSessionMap = {};

    for (var course in [...activeCourses, ...previousCourses]) {
      final key = '${course['course_name']} (${course['session']})';
      _courseOptions.add(key);
      _courseSessionMap[key] = course['session'];
    }

    if (_courseOptions.isNotEmpty && _selectedCourse == null) {
      _selectedCourse = _courseOptions.first;
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isInitialLoad = true;
      _courseContentData = _fetchCourseContentData().then((data) {
        _processCourseData(data);
        if (mounted) {
          setState(() {
            _isInitialLoad = false;
          });
        }
        return data;
      });
    });
  }

  Widget _buildCourseDropdown() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textSecondary.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCourse,
          icon: Icon(Bootstrap.chevron_down, size: 14, color: textSecondary),
          isExpanded: true,
          hint: Text('Select Course', style: TextStyle(fontSize: 13)),
          items: _courseOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Container(
                constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.7),
                child: Text(
                  value,
                  style: TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedCourse = newValue;
            });
          },
          dropdownColor: Colors.white,
          menuMaxHeight: 300,
          underline: SizedBox(),
        ),
      ),
    );
  }

  // Widget _buildWeekDropdown() {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 12),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(8),
  //       border: Border.all(color: textSecondary.withOpacity(0.2)),
  //     ),
  //     child: DropdownButtonHideUnderline(
  //       child: DropdownButton<String>(
  //         value: _selectedWeek,
  //         icon: Icon(Bootstrap.chevron_down, size: 14, color: textSecondary),
  //         isExpanded: true,
  //         hint: Text('Select Week', style: TextStyle(fontSize: 13)),
  //         items: _weekOptions.map((String value) {
  //           return DropdownMenuItem<String>(
  //             value: value,
  //             child: Text('Week $value', style: TextStyle(fontSize: 13)),
  //           );
  //         }).toList(),
  //         onChanged: (String? newValue) {
  //           setState(() {
  //             _selectedWeek = newValue;
  //           });
  //         },
  //         dropdownColor: Colors.white,
  //         menuMaxHeight: 300,
  //         underline: SizedBox(),
  //       ),
  //     ),
  //   );
  // }
  Widget _buildWeekDropdown() {
    // Ensure _weekOptions is not empty and contains valid strings
    final validWeekOptions =
        _weekOptions.where((week) => week.isNotEmpty).toList();
    if (validWeekOptions.isEmpty) {
      validWeekOptions.add('1'); // fallback
    }

    // Ensure selected week is valid
    if (!validWeekOptions.contains(_selectedWeek)) {
      _selectedWeek = validWeekOptions.first;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textSecondary.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedWeek,
          icon: Icon(Bootstrap.chevron_down, size: 14, color: textSecondary),
          isExpanded: true,
          hint: Text('Select Week', style: TextStyle(fontSize: 13)),
          items: validWeekOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text('Week $value', style: TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedWeek = newValue;
              });
            }
          },
          dropdownColor: Colors.white,
          menuMaxHeight: 300,
          underline: SizedBox(),
        ),
      ),
    );
  }
  Widget _buildFilterOptions() {
    return Row(
      children: [
        _buildFilterChip(
          label: 'Include Previous Courses',
          selected: _includePrevious,
          onSelected: (value) {
            setState(() {
              _includePrevious = value;
              _refreshData();
            });
          },
        ),
        SizedBox(width: 8),
        _buildFilterChip(
          label: 'Only Notes',
          selected: _onlyNotes,
          onSelected: (value) {
            setState(() {
              _onlyNotes = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Function(bool) onSelected,
  }) {
    return FilterChip(
      label: Text(label, style: TextStyle(fontSize: 12)),
      selected: selected,
      onSelected: onSelected,
      backgroundColor: Colors.white,
      selectedColor: primaryColor.withOpacity(0.1),
      checkmarkColor: primaryColor,
      labelStyle: TextStyle(
        color: selected ? primaryColor : textSecondary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? primaryColor : textSecondary.withOpacity(0.2),
        ),
      ),
    );
  }

  Widget _buildContentList() {
    if (_isInitialLoad) {
      return _buildFullScreenSkeleton();
    }

    if (_selectedCourse == null) {
      return _buildNoContentCard(
        icon: Bootstrap.book,
        title: 'No Course Selected',
        message: 'Please select a course to view content',
      );
    }

    return FutureBuilder<Map<String, dynamic>>(
      future: _courseContentData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildFullScreenSkeleton();
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return _buildNoContentCard(
            icon: Bootstrap.exclamation_triangle,
            title: 'Failed to load content',
            message: 'An error occurred while loading course content',
            isError: true,
          );
        }

        final courseName = _selectedCourse!.split(' (').first;
        final session = _courseSessionMap[_selectedCourse!];

        final allCourses = [...(snapshot.data!['Active'] ?? [])];
        if (_includePrevious) {
          allCourses.addAll(snapshot.data!['Previous'] ?? []);
        }

        final selectedCourse = allCourses.firstWhere(
          (course) =>
              course['course_name'] == courseName &&
              course['session'] == session,
          orElse: () => {},
        );

        if (selectedCourse.isEmpty ||
            selectedCourse['course_content'] == null) {
          return _buildNoContentCard(
            icon: Bootstrap.file_earmark_text,
            title: 'No Content Available',
            message: 'No content found for selected course',
          );
        }
        var weekContent = [];
        if (selectedCourse['course_content'] is List &&
            selectedCourse['course_content'].isEmpty) {
          weekContent = [];
        } else {
          weekContent = selectedCourse['course_content'][_selectedWeek] ?? [];
        }

        final filteredContent = _onlyNotes
            ? weekContent.where((item) => item['type'] == 'Notes').toList()
            : weekContent;

        if (filteredContent.isEmpty) {
          return _buildNoContentCard(
            icon: Bootstrap.file_earmark_text,
            title: _onlyNotes ? 'No Notes Available' : 'No Content Available',
            message: _onlyNotes
                ? 'No notes found for week $_selectedWeek'
                : 'No content found for week $_selectedWeek',
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: filteredContent.length,
          itemBuilder: (context, index) {
            return _buildContentCard(filteredContent[index]);
          },
        );
      },
    );
  }

  Widget _buildFullScreenSkeleton() {
    return Column(
      children: [
        Container(
          height: 50,
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
        ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
        Container(
          height: 50,
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
        ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 40,
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 40,
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
            ),
          ],
        ),
        ...List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
          ),
        ),
      ],
    );
  }

  Widget _buildContentCard(Map<String, dynamic> content) {
    final type = content['type']?.toString() ?? 'Unknown';
    final title = content['title']?.toString() ?? 'Untitled';
    final fileUrl = content['File']?.toString();
    final topics = content['topics'] as List?;
    final mcqs = content['MCQS'] as List?;

    Color typeColor;
    switch (type.toLowerCase()) {
      case 'notes':
        typeColor = primaryColor;
        break;
      case 'assignment':
        typeColor = successColor;
        break;
      case 'quiz':
        typeColor = warningColor;
        break;
      case 'mcqs':
        typeColor = Color(0xFF6F42C1);
        break;
      case 'labtask':
        typeColor = Color(0xFFFD7E14);
        break;
      default:
        typeColor = textSecondary;
    }

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    type.toUpperCase(),
                    style: TextStyle(
                      color: typeColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (fileUrl != null)
              _buildFileActions(fileUrl, title)
            else if (type.toLowerCase() == 'notes')
              _buildNoFileAttached(),
            if (topics != null && topics.isNotEmpty)
              _buildTopicsSection(topics)
            else if (type.toLowerCase() == 'notes')
              _buildNoTopicsAvailable(),
            if (mcqs != null && mcqs.isNotEmpty) _buildMcqsSection(mcqs),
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

  Widget _buildFileActions(String fileUrl, String filename) {
    return Column(
      children: [
        Row(
          children: [
            Icon(Bootstrap.file_earmark, size: 16, color: primaryColor),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                filename,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(
              icon: Bootstrap.eye,
              label: 'View',
              onPressed: () => _viewFile(fileUrl, filename),
              color: primaryColor,
            ),
            _buildActionButton(
              icon: Bootstrap.download,
              label: 'Download',
              onPressed: () => _downloadFile(fileUrl, filename),
              color: successColor,
            ),
            _buildActionButton(
              icon: Bootstrap.share,
              label: 'Share',
              onPressed: () => _shareFile(fileUrl, filename),
              color: warningColor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.05),
        foregroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: color.withOpacity(0.3)),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        elevation: 0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildNoFileAttached() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Bootstrap.file_excel, size: 16, color: dangerColor),
          SizedBox(width: 8),
          Text(
            'No file attached',
            style: TextStyle(
              color: textSecondary,
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoTopicsAvailable() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Bootstrap.file_text, size: 16, color: textSecondary),
          SizedBox(width: 8),
          Text(
            'No topics listed',
            style: TextStyle(
              color: textSecondary,
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicsSection(List<dynamic> topics) {
    return ExpansionTile(
      title: Text(
        'Topics Covered',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      children: topics.map((topic) {
        final status = topic['status']?.toString() ?? 'Unknown';
        final isCovered = status == 'Covered';
        Color statusColor = isCovered
            ? successColor
            : dangerColor; // Using dangerColor for Un-Covered
        IconData statusIcon = isCovered
            ? Bootstrap.check_circle
            : Bootstrap.x_circle; // Different icons
        String statusText = topic['status']?.toString() ?? 'Unknown';

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            statusIcon,
            size: 16,
            color: statusColor,
          ),
          title: Text(
            topic['topic_name']?.toString() ?? 'Unknown Topic',
            style: TextStyle(
              fontSize: 13,
              color: isCovered
                  ? textPrimary
                  : dangerColor, // Different text color for Un-Covered
            ),
          ),
          trailing: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: statusColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMcqsSection(List<dynamic> mcqs) {
    return ExpansionTile(
      title: Text(
        'MCQs (${mcqs.length})',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: primaryColor,
        ),
      ),
      initiallyExpanded: true,
      children: mcqs.map((mcq) {
        return Card(
          margin: EdgeInsets.only(bottom: 12),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Q${mcq['Question NO']}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        mcq['Question'] ?? 'No question text',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),

                // Options
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMcqOption(1, mcq['Option 1'], mcq['Answer']),
                    _buildMcqOption(2, mcq['Option 2'], mcq['Answer']),
                    _buildMcqOption(3, mcq['Option 3'], mcq['Answer']),
                    _buildMcqOption(4, mcq['Option 4'], mcq['Answer']),
                  ],
                ),
                SizedBox(height: 12),

                // Answer
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Bootstrap.check_circle,
                        size: 16,
                        color: successColor,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Correct Answer: ${mcq['Answer']}',
                        style: TextStyle(
                          color: successColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMcqOption(int number, String? option, String? correctAnswer) {
    final isCorrect = option == correctAnswer;
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCorrect
                  ? successColor.withOpacity(0.1)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCorrect
                    ? successColor.withOpacity(0.3)
                    : Colors.grey.shade300,
              ),
            ),
            child: Text(
              '$number.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isCorrect ? successColor : textSecondary,
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              option ?? 'No option text',
              style: TextStyle(
                fontSize: 13,
                color: isCorrect ? successColor : textPrimary,
                fontWeight: isCorrect ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoContentCard({
    required IconData icon,
    required String title,
    required String message,
    bool isError = false,
  }) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        margin: EdgeInsets.all(16),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: isError ? dangerColor : primaryColor.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isError ? dangerColor : textSecondary.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: textSecondary.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
            if (isError) ...[
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: _refreshData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Try Again',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ).animate().fadeIn(delay: 100.ms),
    );
  }

  Future<void> _viewFile(String url, String filename) async {
    Navigator.push(context,
        MaterialPageRoute(builder: (context) => PdfViewerScreen(fileUrl: url)));
  }

  Future<void> _downloadFile(String url, String filename) async {
    try {
      CustomAlert.loading(context, 'Downloading', 'Please wait...');

      final dir = Directory('/storage/emulated/0/LMS');
      if (!await dir.exists()) await dir.create(recursive: true);

      final fileExtension = url.split('.').last;
      final filePath = '${dir.path}/$filename.$fileExtension';

      await Dio().download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {}
        },
      );
      Navigator.pop(context); // Close loading
      CustomAlert.success(context, 'File downloaded successfully');
    } catch (e) {
      Navigator.pop(context); // Close loading
      CustomAlert.error(context, 'Error', 'Failed to download file');
    }
  }

  Future<void> _shareFile(String url, String filename) async {
    try {
      CustomAlert.loading(context, 'Preparing', 'Please wait...');

      final tempDir = await getTemporaryDirectory();
      final fileExtension = url.split('.').last;
      final filePath =
          '${tempDir.path}/${filename.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}.$fileExtension';

      await Dio().download(url, filePath);

      Navigator.pop(context); // Close loading
      await Share.shareXFiles([XFile(filePath)],
          text: 'Shared from LMS: $filename');
    } catch (e) {
      Navigator.pop(context); // Close loading
      CustomAlert.error(context, 'Error', 'Failed to share file');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          'Course Content',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: primaryColor,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCourseDropdown(),
              SizedBox(height: 12),
              _buildWeekDropdown(),
              SizedBox(height: 16),
              _buildFilterOptions(),
              SizedBox(height: 16),
              _buildContentList(),
            ],
          ),
        ),
      ),
    );
  }
}
