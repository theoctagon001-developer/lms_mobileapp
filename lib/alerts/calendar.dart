import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:intl/intl.dart';
import 'package:lmsv2/api/ApiConfig.dart';

class AcademicCalendarScreen extends StatefulWidget {
  const AcademicCalendarScreen({Key? key}) : super(key: key);
  @override
  State<AcademicCalendarScreen> createState() => _AcademicCalendarScreenState();
}

class _AcademicCalendarScreenState extends State<AcademicCalendarScreen> {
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

  DateTime _currentMonth = DateTime.now();
  late Future<Map<String, dynamic>> _calendarData;
  List<dynamic> _sessionData = [];
  List<dynamic> _excludedDays = [];
  DateTime? _selectedDate;
  bool _showFullListView = false;
  late ScrollController _scrollController;
  final GlobalKey _refreshIndicatorKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _calendarData = _fetchCalendarData();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetchCalendarData() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.apiBaseUrl}Students/calendar'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _sessionData = data['session_data'] ?? [];
          _excludedDays = data['exculded_days'] ?? [];
        });
        return data;
      } else {
        throw Exception('Failed to load calendar data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _calendarData = _fetchCalendarData();
    });
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
      _selectedDate = null;
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
      _selectedDate = null;
    });
  }

  // void _selectMonthYear() async {
  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: _currentMonth,
  //     firstDate: DateTime(2020),
  //     lastDate: DateTime(2030),
  //     initialDatePickerMode: DatePickerMode.year,
  //     builder: (context, child) {
  //       return Theme(
  //         data: ThemeData.light().copyWith(
  //           colorScheme: const ColorScheme.light(
  //             primary: primaryColor,
  //             onPrimary: Colors.white,
  //             surface: cardBackground,
  //             onSurface: textPrimary,
  //           ),
  //           dialogBackgroundColor: cardBackground,
  //         ),
  //         child: child!,
  //       );
  //     },
  //   );
  //
  //   if (picked != null && picked != _currentMonth) {
  //     setState(() {
  //       _currentMonth = DateTime(picked.year, picked.month, 1);
  //       _selectedDate = null;
  //     });
  //   }
  // }
  void _selectMonthYear() async {
    final DateTime? picked = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBackground,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: _MonthYearPickerContent(
              initialDate: _currentMonth,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            ),
          ),
        );
      },
    );

    if (picked != null && picked != _currentMonth) {
      setState(() {
        _currentMonth = DateTime(picked.year, picked.month, 1);
        _selectedDate = null;
      });
    }
  }

  Color _getEventColor(String type) {
    switch (type.toLowerCase()) {
      case 'exam':
        return dangerColor;
      case 'holiday':
        return successColor;
      case 'reschedule':
        return warningColor;
      case 'session':
        return primaryColor;
      default:
        return previousColor;
    }
  }

  String _getMonthName(int month) {
    return DateFormat('MMMM').format(DateTime(2020, month, 1));
  }

  List<String> _getWeekdays() {
    return ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  }

  List<DateTime?> _getDaysInMonth() {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);

    final days = <DateTime?>[];
    for (int i = 0; i < firstDay.weekday; i++) {
      days.add(null);
    }

    for (int i = 1; i <= lastDay.day; i++) {
      days.add(DateTime(_currentMonth.year, _currentMonth.month, i));
    }

    return days;
  }

  List<Map<String, dynamic>> _getEventsForDate(DateTime date) {
    final events = <Map<String, dynamic>>[];
    final formattedDate = DateFormat('yyyy-MM-dd').format(date);

    for (var event in _excludedDays) {
      if (event['date'] == formattedDate) {
        events.add({
          'type': event['type'],
          'name': event['Reason'],
          'date': event['date'],
          'isSession': false
        });
      }
    }

    for (var session in _sessionData) {
      final startDate = DateTime.parse(session['start_date']);
      final endDate = DateTime.parse(session['end_date']);

      if (date.isAtSameMomentAs(startDate) || date.isAtSameMomentAs(endDate)) {
        events.add({
          'type': 'session',
          'name': session['name'],
          'date':
              date == startDate ? session['start_date'] : session['end_date'],
          'isStart': date == startDate,
          'isSession': true
        });
      }
    }

    return events;
  }

  bool _isDateInSession(DateTime date) {
    for (var session in _sessionData) {
      final startDate = DateTime.parse(session['start_date']);
      final endDate = DateTime.parse(session['end_date']);
      if (date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          date.isBefore(endDate.add(const Duration(days: 1)))) {
        return true;
      }
    }
    return false;
  }

  List<Map<String, dynamic>> _getEventsForCurrentMonth() {
    final events = <Map<String, dynamic>>[];
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);

    for (var event in _excludedDays) {
      final eventDate = DateTime.parse(event['date']);
      if (eventDate.isAfter(firstDay.subtract(const Duration(days: 1))) &&
          eventDate.isBefore(lastDay.add(const Duration(days: 1)))) {
        events.add({
          'type': event['type'],
          'name': event['Reason'],
          'date': event['date'],
          'isSession': false
        });
      }
    }

    for (var session in _sessionData) {
      final startDate = DateTime.parse(session['start_date']);
      final endDate = DateTime.parse(session['end_date']);

      if (startDate.isAfter(firstDay.subtract(const Duration(days: 1))) &&
          startDate.isBefore(lastDay.add(const Duration(days: 1)))) {
        events.add({
          'type': 'session',
          'name': '${session['name']} Start',
          'date': session['start_date'],
          'isStart': true,
          'isSession': true
        });
      }

      if (endDate.isAfter(firstDay.subtract(const Duration(days: 1))) &&
          endDate.isBefore(lastDay.add(const Duration(days: 1)))) {
        events.add({
          'type': 'session',
          'name': '${session['name']} End',
          'date': session['end_date'],
          'isStart': false,
          'isSession': true
        });
      }
    }

    events.sort((a, b) =>
        DateTime.parse(a['date']).compareTo(DateTime.parse(b['date'])));

    final groupedEvents = <Map<String, dynamic>>[];
    Map<String, dynamic>? currentExamGroup;

    for (var event in events) {
      if (event['type'] == 'exam') {
        final eventDate = DateTime.parse(event['date']);
        if (currentExamGroup == null) {
          currentExamGroup = {
            ...event,
            'start_date': eventDate,
            'end_date': eventDate,
            'grouped': true
          };
        } else {
          final lastDate = currentExamGroup['end_date'] as DateTime;
          if (eventDate.difference(lastDate).inDays == 1) {
            currentExamGroup['end_date'] = eventDate;
            currentExamGroup['name'] = 'Exams (Multiple Days)';
          } else {
            groupedEvents.add(currentExamGroup);
            currentExamGroup = {
              ...event,
              'start_date': eventDate,
              'end_date': eventDate,
              'grouped': true
            };
          }
        }
      } else {
        if (currentExamGroup != null) {
          groupedEvents.add(currentExamGroup);
          currentExamGroup = null;
        }
        groupedEvents.add(event);
      }
    }

    if (currentExamGroup != null) {
      groupedEvents.add(currentExamGroup);
    }

    return groupedEvents;
  }

  Widget _buildCalendarHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: primaryColor.withOpacity(0.2)),
            ),
            child: IconButton(
              icon: Icon(Bootstrap.chevron_left, color: primaryColor, size: 18),
              onPressed: _previousMonth,
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
          InkWell(
            onTap: _selectMonthYear,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primaryColor.withOpacity(0.3)),
              ),
              child: Text(
                '${_getMonthName(_currentMonth.month)} ${_currentMonth.year}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: primaryColor,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: primaryColor.withOpacity(0.2)),
            ),
            child: IconButton(
              icon:
                  Icon(Bootstrap.chevron_right, color: primaryColor, size: 18),
              onPressed: _nextMonth,
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildWeekdayHeaders() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: _getWeekdays().map((day) {
          return Expanded(
            child: Center(
              child: Text(
                day,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalendarDay(DateTime? date, bool isInSession) {
    if (date == null) return const SizedBox.shrink();

    final today = DateTime.now();
    final isToday = date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
    final events = _getEventsForDate(date);
    final hasEvent = events.isNotEmpty;

    return GestureDetector(
      onTap: () {
        if (hasEvent) {
          _showEventDetails(events);
        }
        setState(() {
          _selectedDate = date;
        });
      },
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color:
              isInSession ? primaryColor.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isToday
                ? primaryColor
                : (_selectedDate == date
                    ? primaryColor.withOpacity(0.5)
                    : Colors.transparent),
            width: isToday ? 1.5 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                date.day.toString(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  color: isToday ? primaryColor : textPrimary,
                ),
              ),
            ),
            if (hasEvent)
              Positioned(
                bottom: 4,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color:
                          _getEventColor(events.first['type']).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      events.first['type'] == 'session'
                          ? (events.first['isStart'] ? 'Start' : 'End')
                          : events.first['type'],
                      style: TextStyle(
                        fontSize: 8,
                        color: _getEventColor(events.first['type']),
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventListTile(Map<String, dynamic> event) {
    final eventDate = DateTime.parse(event['date']);
    final isGrouped = event['grouped'] == true;
    final startDate = isGrouped ? event['start_date'] as DateTime : eventDate;
    final endDate = isGrouped ? event['end_date'] as DateTime : eventDate;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: _getEventColor(event['type']),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        title: Text(
          event['name'],
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
        ),
        subtitle: Text(
          isGrouped
              ? '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, y').format(endDate)}'
              : DateFormat('MMM d, y').format(eventDate),
          style: TextStyle(
            fontSize: 12,
            color: textSecondary,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getEventColor(event['type']).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            event['type'].toString().toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: _getEventColor(event['type']),
            ),
          ),
        ),
      ),
    );
  }

  void _showEventDetails(List<Map<String, dynamic>> events) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...events.map((event) {
                final eventDate = DateTime.parse(event['date']);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 24,
                            decoration: BoxDecoration(
                              color: _getEventColor(event['type']),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            event['type'].toString().toUpperCase(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow('Event:', event['name']),
                      _buildDetailRow(
                        'Date:',
                        DateFormat('MMMM d, y').format(eventDate),
                      ),
                      if (event['isSession'])
                        _buildDetailRow(
                          'Session:',
                          event['isStart'] ? 'Start Date' : 'End Date',
                        ),
                      const SizedBox(height: 12),
                    ],
                  ),
                );
              }).toList(),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(color: Colors.white),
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
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: 42,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      },
    )
        .animate(
          onPlay: (controller) => controller.repeat(),
        )
        .shimmer(duration: 1000.ms);
  }

  Widget _buildCalendarView() {
    final monthEvents = _getEventsForCurrentMonth();

    return Column(
      children: [
        // Calendar Header
        _buildCalendarHeader(),
        const SizedBox(height: 12),

        // Weekday Headers
        _buildWeekdayHeaders(),

        // Calendar Grid
        FutureBuilder<Map<String, dynamic>>(
          future: _calendarData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildSkeletonLoader();
            }

            if (snapshot.hasError) {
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
                    const Text(
                      'Failed to load calendar',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _refreshData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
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

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: _getDaysInMonth().length,
              itemBuilder: (context, index) {
                final date = _getDaysInMonth()[index];
                final isInSession = date != null && _isDateInSession(date);
                return _buildCalendarDay(date, isInSession);
              },
            );
          },
        ),

        // Events List Header
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_getMonthName(_currentMonth.month)} Events',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Events List Preview
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 200),
          child: monthEvents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Bootstrap.calendar_x,
                        size: 40,
                        color: textSecondary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No events this month',
                        style: TextStyle(
                          fontSize: 16,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: monthEvents.length,
                  itemBuilder: (context, index) {
                    return _buildEventListTile(monthEvents[index]);
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text(
          'Academic Calendar',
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
        key: _refreshIndicatorKey,
        onRefresh: _refreshData,
        color: primaryColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildCalendarView(),
          ),
        ),
      ),
    );
  }
}

class _MonthYearPickerContent extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const _MonthYearPickerContent({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_MonthYearPickerContent> createState() =>
      _MonthYearPickerContentState();
}

class _MonthYearPickerContentState extends State<_MonthYearPickerContent> {
  late int selectedYear;
  late int selectedMonth;

  final List<String> months = [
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

  @override
  void initState() {
    super.initState();
    selectedYear = widget.initialDate.year;
    selectedMonth = widget.initialDate.month;
  }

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
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            'Select Month & Year',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Year Selection
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: primaryColor.withOpacity(0.2)),
                ),
                child: IconButton(
                  icon: Icon(Icons.chevron_left, color: primaryColor, size: 18),
                  onPressed: selectedYear > widget.firstDate.year
                      ? () => setState(() => selectedYear--)
                      : null,
                  padding: const EdgeInsets.all(8),
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: Text(
                  selectedYear.toString(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: primaryColor,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: primaryColor.withOpacity(0.2)),
                ),
                child: IconButton(
                  icon:
                      Icon(Icons.chevron_right, color: primaryColor, size: 18),
                  onPressed: selectedYear < widget.lastDate.year
                      ? () => setState(() => selectedYear++)
                      : null,
                  padding: const EdgeInsets.all(8),
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Month Grid
        Container(
          constraints: const BoxConstraints(maxHeight: 200),
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final monthIndex = index + 1;
              final isSelected = monthIndex == selectedMonth;

              return InkWell(
                onTap: () => setState(() => selectedMonth = monthIndex),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primaryColor
                        : primaryColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? primaryColor
                          : primaryColor.withOpacity(0.2),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      months[index].substring(0, 3),
                      style: TextStyle(
                        color: isSelected ? Colors.white : primaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // Action Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: textSecondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: textSecondary.withOpacity(0.3)),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    color: textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: () {
                Navigator.of(context)
                    .pop(DateTime(selectedYear, selectedMonth, 1));
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Select',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
