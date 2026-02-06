import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:lmsv2/alerts/custom_alerts.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:lmsv2/junior_side/Attendance/junior_ReTakeOrUpdateAttendance.dart';

import '../../teacher_side/today_classes.dart';

class SpecialAttendanceScreen extends StatefulWidget {
  final int teacherId;

  const SpecialAttendanceScreen({Key? key, required this.teacherId})
      : super(key: key);

  @override
  State<SpecialAttendanceScreen> createState() =>
      _SpecialAttendanceScreenState();
}

class _SpecialAttendanceScreenState extends State<SpecialAttendanceScreen> {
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

  // Form state
  DateTime? _selectedDate;
  TimeOfDay? _selectedStartTime;
  List<CourseModel> _courses = [];
  List<VenueModel> _venues = [];
  CourseModel? _selectedCourse;
  VenueModel? _selectedVenue;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // Load courses and venues in parallel
      final coursesFuture = _fetchCourses();
      final venuesFuture = _fetchVenues();

      final results = await Future.wait([coursesFuture, venuesFuture]);

      setState(() {
        _courses = results[0] as List<CourseModel>;
        _venues = results[1] as List<VenueModel>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<List<CourseModel>> _fetchCourses() async {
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
  }

  Future<List<VenueModel>> _fetchVenues() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.apiBaseUrl}Teachers/venues'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List;
      return data.map((e) => VenueModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load venues: ${response.statusCode}');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: textPrimary,
            ),
            timePickerTheme: TimePickerThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedStartTime) {
      setState(() {
        _selectedStartTime = picked;
      });
    }
  }

  String _formatDateTime(DateTime date, TimeOfDay time) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
  }

  void _submitForm() {
    if (_selectedCourse == null ||
        _selectedVenue == null ||
        _selectedDate == null ||
        _selectedStartTime == null) {
      CustomAlert.error(context, 'Incomplete Form', 'Please fill all fields');
      return;
    }

    final fixedDate = _formatDateTime(_selectedDate!, _selectedStartTime!);
    final endTime = TimeOfDay(
      hour: _selectedStartTime!.hour + 1,
      minute: _selectedStartTime!.minute,
    );

    final classRecord = ClassModel(
      teacherOfferedCourseId: _selectedCourse!.teacherOfferedCourseId,
      attendanceStatus: 'Unmarked',
      fixedDate: fixedDate,
      coursename: _selectedCourse!.courseName,
      description: _selectedCourse!.description,
      courseId: _selectedCourse!.offeredCourseId,
      sectionId: 0,
      // Will be set by backend
      teachername: 'N/A',
      juniorlecturername: 'N/A',
      section: _selectedCourse!.sectionName,
      venue: _selectedVenue!.venue,
      venueId: _selectedVenue!.id,
      startTime:
          '${_selectedStartTime!.hour.toString().padLeft(2, '0')}:${_selectedStartTime!.minute.toString().padLeft(2, '0')}',
      endTime:
          '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}',
      formattedData: '',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            JuniorAttendanceUpdateScreen(classRecord: classRecord),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text('Mark Previous/Rescheduled Class',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: primaryColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoading) _buildSkeletonLoader(),
              if (_errorMessage != null) _buildErrorState(),
              if (!_isLoading && _errorMessage == null) ...[
                _buildCourseDropdown(),
                const SizedBox(height: 16),
                _buildVenueDropdown(),
                const SizedBox(height: 16),
                _buildDatePicker(),
                const SizedBox(height: 16),
                _buildTimePicker(),
                const SizedBox(height: 24),
                _buildSubmitButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Course',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: textSecondary.withOpacity(0.2)),
          ),
          child: DropdownButton<CourseModel>(
            value: _selectedCourse,
            isExpanded: true,
            underline: const SizedBox(),
            hint:
                Text('Select a course', style: TextStyle(color: textSecondary)),
            items: _courses.map((CourseModel course) {
              return DropdownMenuItem<CourseModel>(
                value: course,
                child: Text(
                  '${course.courseName} (${course.sectionName})',
                  style: TextStyle(color: textPrimary),
                ),
              );
            }).toList(),
            onChanged: (CourseModel? newValue) {
              setState(() {
                _selectedCourse = newValue;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVenueDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Venue',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: textSecondary.withOpacity(0.2)),
          ),
          child: DropdownButton<VenueModel>(
            value: _selectedVenue,
            isExpanded: true,
            underline: const SizedBox(),
            hint:
                Text('Select a venue', style: TextStyle(color: textSecondary)),
            items: _venues.map((VenueModel venue) {
              return DropdownMenuItem<VenueModel>(
                value: venue,
                child: Text(
                  venue.venue,
                  style: TextStyle(color: textPrimary),
                ),
              );
            }).toList(),
            onChanged: (VenueModel? newValue) {
              setState(() {
                _selectedVenue = newValue;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Date',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectDate(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: cardBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: textSecondary.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 20, color: textSecondary),
                const SizedBox(width: 12),
                Text(
                  _selectedDate == null
                      ? 'Select date'
                      : DateFormat('MMMM d, y').format(_selectedDate!),
                  style: TextStyle(
                      color:
                          _selectedDate == null ? textSecondary : textPrimary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Start Time',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectStartTime(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: cardBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: textSecondary.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, size: 20, color: textSecondary),
                const SizedBox(width: 12),
                Text(
                  _selectedStartTime == null
                      ? 'Select time'
                      : _selectedStartTime!.format(context),
                  style: TextStyle(
                      color: _selectedStartTime == null
                          ? textSecondary
                          : textPrimary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Text('Mark Attendance',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Column(
      children: List.generate(
          4,
          (index) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: cardBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: textSecondary.withOpacity(0.1)),
                  ),
                ),
              )),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: dangerColor),
          const SizedBox(height: 16),
          Text(
            'Failed to load data',
            style: TextStyle(
                fontSize: 16, color: textPrimary, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(color: textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadData,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Retry', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class CourseModel {
  final String courseName;
  final String courseCode;
  final String sectionName;
  final String description;
  final int offeredCourseId;
  final int teacherOfferedCourseId;

  CourseModel({
    required this.courseName,
    required this.courseCode,
    required this.sectionName,
    required this.description,
    required this.offeredCourseId,
    required this.teacherOfferedCourseId,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      courseName: json['course_name'] ?? 'No Name',
      courseCode: json['course_code'] ?? 'N/A',
      sectionName: json['section_name'] ?? 'N/A',
      description: json['description'] ?? 'No Description',
      offeredCourseId: json['offered_course_id'] ?? 0,
      teacherOfferedCourseId: json['teacher_offered_course_id'] ?? 0,
    );
  }
}

class VenueModel {
  final int id;
  final String venue;

  VenueModel({required this.id, required this.venue});

  factory VenueModel.fromJson(Map<String, dynamic> json) {
    return VenueModel(
      id: json['id'] ?? 0,
      venue: json['venue'] ?? 'N/A',
    );
  }
}
