import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/Parent/parent_attendance_card.dart';
import 'package:lmsv2/Parent/parent_courses.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../provider/student_provider.dart';
import '../Task/task_info.dart';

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
  static const Color successColor = Color(0xFF28A745);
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
                    MaterialPageRoute(builder: (context) => YourTasksScreen()),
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
