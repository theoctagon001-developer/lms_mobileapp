import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import '../../provider/student_provider.dart';
import '../../alerts/custom_alerts.dart';
import '../../file_view/pdf_word_file_viewer.dart';

class GeneralPurposeCourseContent extends StatefulWidget {
  const GeneralPurposeCourseContent({Key? key}) : super(key: key);

  @override
  State<GeneralPurposeCourseContent> createState() =>
      _GeneralPurposeCourseContentState();
}

class _GeneralPurposeCourseContentState
    extends State<GeneralPurposeCourseContent> {
  late Future<Map<String, dynamic>> _courseContentData;
  String? _selectedSession;
  String? _selectedCourse;
  String? _selectedWeek;
  bool _onlyNotes = false;
  List<String> _sessionOptions = [];
  Map<String, List<String>> _sessionCourseMap = {};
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
    _selectedWeek = '1';
    _courseContentData = _fetchCourseContentData().then((data) {
      _processSessionData(data);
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
        Uri.parse('${ApiConfig.apiBaseUrl}Hod/content'),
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

  void _processSessionData(Map<String, dynamic> data) {
    _sessionOptions = data.keys.toList();
    _sessionCourseMap = {};

    for (var session in data.keys) {
      _sessionCourseMap[session] = data[session].keys.toList();
    }

    if (_sessionOptions.isNotEmpty) {
      _selectedSession = _sessionOptions.first;
      if (_sessionCourseMap[_selectedSession]!.isNotEmpty) {
        _selectedCourse = _sessionCourseMap[_selectedSession]!.first;
      }
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isInitialLoad = true;
      _courseContentData = _fetchCourseContentData().then((data) {
        _processSessionData(data);
        if (mounted) {
          setState(() {
            _isInitialLoad = false;
          });
        }
        return data;
      });
    });
  }

  Widget _buildSessionDropdown() {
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
          value: _selectedSession,
          icon: Icon(Bootstrap.chevron_down, size: 14, color: textSecondary),
          isExpanded: true,
          hint: Text('Select Session', style: TextStyle(fontSize: 13)),
          items: _sessionOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedSession = newValue;
              _selectedCourse = _sessionCourseMap[_selectedSession]!.isNotEmpty
                  ? _sessionCourseMap[_selectedSession]!.first
                  : null;
            });
          },
          dropdownColor: Colors.white,
          menuMaxHeight: 300,
          underline: SizedBox(),
        ),
      ),
    );
  }

  Widget _buildCourseDropdown() {
    if (_selectedSession == null ||
        _sessionCourseMap[_selectedSession] == null) {
      return Container();
    }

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
          items: _sessionCourseMap[_selectedSession]!.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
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

  Widget _buildWeekDropdown() {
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
          items: _weekOptions.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text('Week $value', style: TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedWeek = newValue;
            });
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
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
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

    if (_selectedSession == null || _selectedCourse == null) {
      return _buildNoContentCard(
        icon: Bootstrap.book,
        title: 'No Course Selected',
        message: 'Please select a session and course to view content',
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

        final sessionData = snapshot.data![_selectedSession];
        if (sessionData == null || sessionData[_selectedCourse] == null) {
          return _buildNoContentCard(
            icon: Bootstrap.file_earmark_text,
            title: 'No Content Available',
            message: 'No content found for selected course',
          );
        }

        final courseData = sessionData[_selectedCourse];
        if (courseData is List && courseData.isEmpty) {
          return _buildNoContentCard(
            icon: Bootstrap.file_earmark_text,
            title: 'No Content Available',
            message: 'No content found for selected course',
          );
        }

        final weekData = courseData[_selectedWeek] as List?;
        if (weekData == null || weekData.isEmpty) {
          return _buildNoContentCard(
            icon: Bootstrap.file_earmark_text,
            title: 'No Content Available',
            message: 'No content found for week $_selectedWeek',
          );
        }

        final filteredContent = _onlyNotes
            ? weekData.where((item) => item['type'] == 'Notes').toList()
            : weekData;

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
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Bootstrap.check_circle,
            size: 16,
            color: successColor,
          ),
          title: Text(
            topic['topic_name']?.toString() ?? 'Unknown Topic',
            style: TextStyle(
              fontSize: 13,
              color: textPrimary,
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
                        'Correct Answer: ${mcq['Answer'] ?? 'Not specified'}',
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfViewerScreen(fileUrl: url, filename: filename),
      ),
    );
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
      Navigator.pop(context);
      CustomAlert.success(context, 'File downloaded successfully');
    } catch (e) {
      Navigator.pop(context);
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

      Navigator.pop(context);
      await Share.shareXFiles([XFile(filePath)],
          text: 'Shared from LMS: $filename');
    } catch (e) {
      Navigator.pop(context);
      CustomAlert.error(context, 'Error', 'Failed to share file');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text(
          'General Purpose Course Content',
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
              _buildSessionDropdown(),
              SizedBox(height: 12),
              _buildCourseDropdown(),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildWeekDropdown()),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(), // Empty container to maintain layout
                  ),
                ],
              ),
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