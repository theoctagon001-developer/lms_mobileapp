// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:icons_plus/icons_plus.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'dart:convert';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import 'package:lmsv2/api/ApiConfig.dart';
// import '../../provider/student_provider.dart';
// import '../../alerts/custom_alerts.dart';
// import '../provider/parent_provider.dart';
//
// class EvaluatedTasksScreenParent extends StatefulWidget {
//   const EvaluatedTasksScreenParent({Key? key}) : super(key: key);
//
//   @override
//   State<EvaluatedTasksScreenParent> createState() =>
//       _EvaluatedTasksScreenParentState();
// }
//
// class _EvaluatedTasksScreenParentState
//     extends State<EvaluatedTasksScreenParent> {
//   late Future<Map<String, dynamic>> _evaluatedTasksData;
//   String? _selectedCourse;
//   bool _onlyConsidered = false;
//   List<String> _courseOptions = [];
//   bool _isLoading = false;
//   bool _isTableView = false; // New state for view toggle
//
//   // Color Scheme
//   static const Color primaryColor = Color(0xFF4361EE);
//   static const Color activeColor = Color(0xFF4CC9F0);
//   static const Color previousColor = Color(0xFF6C757D);
//   static const Color lightBackground = Color(0xFFF8F9FA);
//   static const Color textPrimary = Color(0xFF212529);
//   static const Color textSecondary = Color(0xFF6C757D);
//   static const Color successColor = Color(0xFF28A745);
//   static const Color warningColor = Color(0xFFFFC107);
//   static const Color dangerColor = Color(0xFFDC3545);
//   static const Color cardBackground = Colors.white;
//   static const Color quizColor = Color(0xFF6F42C1);
//   static const Color assignmentColor = Color(0xFF20C997);
//   static const Color labTaskColor = Color(0xFFFD7E14);
//
//   @override
//   void initState() {
//     super.initState();
//     _evaluatedTasksData = _fetchEvaluatedTasksData();
//   }
//
//   Future<Map<String, dynamic>> _fetchEvaluatedTasksData() async {
//     try {
//       final studentId =
//           Provider.of<StudentProvider>(context, listen: false).student?.id;
//       if (studentId == null) throw Exception('Student ID not available');
//       final parentProvider =
//           Provider.of<ParentProvider>(context, listen: false);
//       final response = await http.get(
//         Uri.parse(
//             '${ApiConfig.apiBaseUrl}Students/Parents/task/evaluated?student_id=$studentId&parent_id=${parentProvider.parent?.id}'),
//       );
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['status'] == 'success') {
//           _processCourseOptions(data['data']);
//           return data;
//         } else {
//           throw Exception('Failed to load evaluated tasks');
//         }
//       } else {
//         throw Exception('Failed to load evaluated tasks');
//       }
//     } catch (e) {
//       throw Exception('Error: $e');
//     }
//   }
//
//   void _processCourseOptions(List<dynamic> courses) {
//     _courseOptions = courses
//         .map((course) => '${course['course_name']} - ${course['section']}')
//         .toList();
//
//     if (_courseOptions.isNotEmpty && _selectedCourse == null) {
//       _selectedCourse = _courseOptions.first;
//     }
//   }
//
//   Future<void> _refreshData() async {
//     setState(() {
//       _isLoading = true;
//       _evaluatedTasksData = _fetchEvaluatedTasksData().then((data) {
//         setState(() => _isLoading = false);
//         return data;
//       }).catchError((e) {
//         setState(() => _isLoading = false);
//         throw e;
//       });
//     });
//   }
//
//   Color _getTaskTypeColor(String type) {
//     switch (type.toLowerCase()) {
//       case 'quiz':
//         return quizColor;
//       case 'assignment':
//         return assignmentColor;
//       case 'labtask':
//         return labTaskColor;
//       default:
//         return primaryColor;
//     }
//   }
//
//   Widget _buildCourseDropdown(List<dynamic> courses) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: textSecondary.withOpacity(0.2)),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: _selectedCourse,
//           icon: Icon(Bootstrap.chevron_down, size: 14, color: textSecondary),
//           isExpanded: true,
//           hint: Text('Select Course', style: TextStyle(fontSize: 13)),
//           items: _courseOptions.map((String value) {
//             return DropdownMenuItem<String>(
//               value: value,
//               child: Text(value, style: TextStyle(fontSize: 13)),
//             );
//           }).toList(),
//           onChanged: (String? newValue) {
//             setState(() {
//               _selectedCourse = newValue;
//             });
//           },
//         ),
//       ),
//     ).animate().fadeIn(delay: 100.ms).slideY(
//           begin: 0.1,
//           end: 0,
//           duration: 250.ms,
//           curve: Curves.easeOutQuad,
//         );
//   }
//
//   Widget _buildFilterOptions() {
//     return Row(
//       children: [
//         _buildFilterChip(
//           label: 'Only Considered',
//           selected: _onlyConsidered,
//           onSelected: (value) {
//             setState(() {
//               _onlyConsidered = value;
//             });
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildFilterChip({
//     required String label,
//     required bool selected,
//     required Function(bool) onSelected,
//   }) {
//     return FilterChip(
//       label: Text(label, style: TextStyle(fontSize: 12)),
//       selected: selected,
//       onSelected: onSelected,
//       backgroundColor: Colors.white,
//       selectedColor: primaryColor.withOpacity(0.1),
//       checkmarkColor: primaryColor,
//       labelStyle: TextStyle(
//         color: selected ? primaryColor : textSecondary,
//       ),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//         side: BorderSide(
//           color: selected ? primaryColor : textSecondary.withOpacity(0.2),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildConsiderationSummaryCard(
//       Map<String, dynamic> considerationSummary, bool isLab) {
//     final quizSummary = considerationSummary['Quiz'] ?? {};
//     final assignmentSummary = considerationSummary['Assignment'] ?? {};
//     final labTaskSummary = considerationSummary['LabTask'] ?? {};
//
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: cardBackground,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Consideration Summary',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: textPrimary,
//               ),
//             ),
//             SizedBox(height: 12),
//             if (quizSummary.isNotEmpty)
//               _buildConsiderationSummaryItem(
//                   'Quiz', quizSummary, quizColor, isLab),
//             if (assignmentSummary.isNotEmpty)
//               _buildConsiderationSummaryItem(
//                   'Assignment', assignmentSummary, assignmentColor, isLab),
//             if (labTaskSummary.isNotEmpty)
//               _buildConsiderationSummaryItem(
//                   'LabTask', labTaskSummary, labTaskColor, isLab),
//           ],
//         ),
//       ),
//     ).animate().fadeIn(delay: 200.ms).slideY(
//           begin: 0.1,
//           end: 0,
//           duration: 250.ms,
//           curve: Curves.easeOutQuad,
//         );
//   }
//
//   Widget _buildConsiderationSummaryItem(
//       String type, Map<String, dynamic> summary, Color color, bool isLab) {
//     final total = summary['Total'] ?? 0;
//     final teacher = summary['Teacher'] ?? 0;
//     final junior = summary['Junior Lecturer'] ?? 0;
//
//     return Padding(
//       padding: EdgeInsets.only(bottom: 12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   type.toUpperCase(),
//                   style: TextStyle(
//                     color: color,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               SizedBox(width: 8),
//               Text(
//                 'Total: $total',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 8),
//           Row(
//             children: [
//               if (isLab) ...[
//                 _buildSummaryBadge('Teacher: $teacher', color),
//                 SizedBox(width: 8),
//                 _buildSummaryBadge('Junior: $junior', color),
//               ] else ...[
//                 _buildSummaryBadge('Tasks: $total', color),
//               ],
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSummaryBadge(String text, Color color) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Text(
//         text,
//         style: TextStyle(
//           fontSize: 12,
//           color: textPrimary,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSummaryCard({
//     required String title,
//     required int totalTasks,
//     required int totalPoints,
//     required int obtainedPoints,
//     required Color color,
//   }) {
//     final percentage =
//         totalPoints > 0 ? (obtainedPoints / totalPoints) * 100 : 0;
//
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: cardBackground,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: textPrimary,
//               ),
//             ),
//             SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildCircularProgress(percentage as double, color),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildSummaryRow('Total Tasks', totalTasks.toString()),
//                     _buildSummaryRow('Total Points', totalPoints.toString()),
//                     _buildSummaryRow(
//                         'Obtained Points', obtainedPoints.toString()),
//                     _buildSummaryRow(
//                         'Percentage', '${percentage.toStringAsFixed(1)}%'),
//                   ],
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     ).animate().fadeIn(delay: 200.ms).slideY(
//           begin: 0.1,
//           end: 0,
//           duration: 250.ms,
//           curve: Curves.easeOutQuad,
//         );
//   }
//
//   Widget _buildCircularProgress(double percentage, Color color) {
//     return Stack(
//       alignment: Alignment.center,
//       children: [
//         SizedBox(
//           width: 80,
//           height: 80,
//           child: CircularProgressIndicator(
//             value: percentage / 100,
//             strokeWidth: 8,
//             backgroundColor: color.withOpacity(0.1),
//             valueColor: AlwaysStoppedAnimation<Color>(color),
//           ),
//         ),
//         Text(
//           '${percentage.toStringAsFixed(0)}%',
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSummaryRow(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           SizedBox(
//             width: 100,
//             child: Text(
//               label,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: textSecondary,
//               ),
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//               color: textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTaskTypeSection({
//     required String type,
//     required List<dynamic> tasks,
//     required bool isLab,
//     required Map<String, dynamic>? consideredSummary,
//   }) {
//     final color = _getTaskTypeColor(type);
//     final typeTasks = tasks
//         .where((task) =>
//             task['type'].toString().toLowerCase() == type.toLowerCase())
//         .toList();
//     final totalCount = typeTasks.length;
//     final consideredCount = _onlyConsidered
//         ? (consideredSummary?[type]?['Teacher']?.length ?? 0) +
//             (consideredSummary?[type]?['Junior Lecturer']?.length ?? 0)
//         : 0;
//
//     if (typeTasks.isEmpty &&
//         (consideredSummary == null || consideredSummary.isEmpty)) {
//       return SizedBox();
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.symmetric(vertical: 8),
//           child: Row(
//             children: [
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   type.toUpperCase(),
//                   style: TextStyle(
//                     color: color,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               SizedBox(width: 8),
//               Text(
//                 _onlyConsidered
//                     ? '$consideredCount/$totalCount Tasks'
//                     : '$totalCount Tasks',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: textSecondary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (isLab && consideredSummary != null) ...[
//           _buildTeacherJuniorBreakdown(type, consideredSummary, color),
//         ],
//         _isTableView
//             ? _buildTaskTable(typeTasks, color)
//             : Column(
//                 children: typeTasks
//                     .map((task) => _buildTaskCard(task, color))
//                     .toList()),
//       ],
//     );
//   }
//
//   Widget _buildTaskTable(List<dynamic> tasks, Color color) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: DataTable(
//         columnSpacing: 16,
//         horizontalMargin: 12,
//         headingRowHeight: 40,
//         dataRowHeight: 48,
//         columns: [
//           DataColumn(
//             label: Text('Title', style: TextStyle(fontWeight: FontWeight.bold)),
//           ),
//           DataColumn(
//             label:
//                 Text('Points', style: TextStyle(fontWeight: FontWeight.bold)),
//           ),
//           DataColumn(
//             label:
//                 Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold)),
//           ),
//           DataColumn(
//             label:
//                 Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
//           ),
//         ],
//         rows: tasks.map((task) {
//           final obtained = task['obtained_points'] ?? 0;
//           final total = task['points'] ?? 1;
//           final percentage = (obtained / total) * 100;
//
//           return DataRow(
//             cells: [
//               DataCell(
//                 ConstrainedBox(
//                   constraints: BoxConstraints(maxWidth: 200),
//                   child: Text(
//                     task['title'] ?? 'Untitled Task',
//                     style: TextStyle(fontSize: 13),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ),
//               DataCell(
//                 Text(
//                   '$obtained/$total',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: percentage >= 50 ? successColor : dangerColor,
//                   ),
//                 ),
//               ),
//               DataCell(
//                 Text(_formatDateTime(task['due_date']),
//                     style: TextStyle(fontSize: 12)),
//               ),
//               DataCell(
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     '${percentage.toStringAsFixed(1)}%',
//                     style: TextStyle(
//                       color: color,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         }).toList(),
//       ),
//     );
//   }
//
//   Widget _buildTeacherJuniorBreakdown(
//       String type, Map<String, dynamic> summary, Color color) {
//     final teacherTasks = summary[type]?['Teacher'] ?? [];
//     final juniorTasks = summary[type]?['Junior Lecturer'] ?? [];
//     final totalTasks = (teacherTasks.length + juniorTasks.length);
//
//     if (totalTasks == 0) return SizedBox();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.only(top: 8, bottom: 4),
//           child: Text(
//             'Breakdown by Evaluator',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: textPrimary,
//             ),
//           ),
//         ),
//         Row(
//           children: [
//             Expanded(
//               child: _buildEvaluatorCard(
//                 title: 'Teacher',
//                 count: teacherTasks.length,
//                 color: color,
//               ),
//             ),
//             SizedBox(width: 8),
//             Expanded(
//               child: _buildEvaluatorCard(
//                 title: 'Junior Lecturer',
//                 count: juniorTasks.length,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   Widget _buildEvaluatorCard({
//     required String title,
//     required int count,
//     required Color color,
//   }) {
//     return Card(
//       margin: EdgeInsets.only(bottom: 8),
//       elevation: 0,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//         side: BorderSide(color: color.withOpacity(0.2)),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w500,
//                 color: textPrimary,
//               ),
//             ),
//             SizedBox(height: 4),
//             Text(
//               count.toString(),
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTaskCard(Map<String, dynamic> task, Color color) {
//     final obtained = task['obtained_points'] ?? 0;
//     final total = task['points'] ?? 1;
//     final percentage = (obtained / total) * 100;
//
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: cardBackground,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(
//                     task['title'] ?? 'Untitled Task',
//                     style: TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w600,
//                       color: textPrimary,
//                     ),
//                   ),
//                 ),
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     task['created_by'] ?? 'Unknown',
//                     style: TextStyle(
//                       color: color,
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildTaskDetail(
//                         'Start Date', _formatDateTime(task['start_date'])),
//                     _buildTaskDetail(
//                         'Due Date', _formatDateTime(task['due_date'])),
//                   ],
//                 ),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       '$obtained/$total',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: percentage >= 50 ? successColor : dangerColor,
//                       ),
//                     ),
//                     Text(
//                       '${percentage.toStringAsFixed(1)}%',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             SizedBox(height: 8),
//             LinearProgressIndicator(
//               value: percentage / 100,
//               backgroundColor: color.withOpacity(0.1),
//               valueColor: AlwaysStoppedAnimation<Color>(
//                 percentage >= 50 ? successColor : dangerColor,
//               ),
//               minHeight: 6,
//               borderRadius: BorderRadius.circular(3),
//             ),
//           ],
//         ),
//       ),
//     ).animate().fadeIn(delay: 100.ms).slideY(
//           begin: 0.1,
//           end: 0,
//           duration: 250.ms,
//           curve: Curves.easeOutQuad,
//         );
//   }
//
//   Widget _buildTaskDetail(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Text(
//             '$label: ',
//             style: TextStyle(
//               fontSize: 12,
//               color: textSecondary,
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _formatDateTime(String? dateTimeStr) {
//     if (dateTimeStr == null) return 'N/A';
//     try {
//       final dateTime = DateTime.parse(dateTimeStr);
//       return DateFormat('d MMM y, h:mm a').format(dateTime);
//     } catch (e) {
//       return dateTimeStr;
//     }
//   }
//
//   Widget _buildSkeletonLoader() {
//     return Column(
//       children: [
//         Container(
//           height: 50,
//           margin: EdgeInsets.only(bottom: 12),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//         Container(
//           height: 40,
//           margin: EdgeInsets.only(bottom: 16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//         Container(
//           height: 180,
//           margin: EdgeInsets.only(bottom: 16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//         ...List.generate(
//           3,
//           (index) => Padding(
//             padding: const EdgeInsets.only(bottom: 12),
//             child: Container(
//               height: 120,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildNoTasksCard() {
//     return Center(
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         margin: EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: primaryColor.withOpacity(0.05),
//               blurRadius: 10,
//               spreadRadius: 2,
//               offset: const Offset(0, 4),
//             ),
//           ],
//           border: Border.all(
//             color: Colors.grey.shade100,
//             width: 1,
//           ),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Bootstrap.file_earmark_text,
//               size: 48,
//               color: primaryColor.withOpacity(0.3),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'No Tasks Available',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//                 color: textSecondary.withOpacity(0.8),
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               _onlyConsidered
//                   ? 'No considered tasks found for selected course'
//                   : 'No tasks found for selected course',
//               style: TextStyle(
//                 fontSize: 13,
//                 color: textSecondary.withOpacity(0.6),
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: lightBackground,
//       appBar: AppBar(
//         title: Text(
//           'Evaluated Tasks',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         backgroundColor: primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: Icon(
//               _isTableView ? Bootstrap.grid_3x3 : Bootstrap.list_ul,
//               color: Colors.white,
//             ),
//             onPressed: () {
//               setState(() {
//                 _isTableView = !_isTableView;
//               });
//             },
//             tooltip:
//                 _isTableView ? 'Switch to Card View' : 'Switch to Table View',
//           ),
//         ],
//       ),
//       body: RefreshIndicator(
//         onRefresh: _refreshData,
//         color: primaryColor,
//         child: FutureBuilder<Map<String, dynamic>>(
//           future: _evaluatedTasksData,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting ||
//                 _isLoading) {
//               return SingleChildScrollView(
//                 padding: EdgeInsets.all(16),
//                 child: _buildSkeletonLoader(),
//               );
//             }
//
//             if (snapshot.hasError) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Bootstrap.exclamation_triangle,
//                       size: 40,
//                       color: dangerColor,
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       'Failed to load tasks',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: textPrimary,
//                       ),
//                     ),
//                     SizedBox(height: 8),
//                     ElevatedButton(
//                       onPressed: _refreshData,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: primaryColor,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                       child: Text(
//                         'Retry',
//                         style: TextStyle(
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             if (!snapshot.hasData || snapshot.data!['data'] == null) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Bootstrap.file_earmark_text,
//                       size: 40,
//                       color: textSecondary,
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       'No tasks data available',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: textPrimary,
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             final courses = snapshot.data!['data'] as List<dynamic>;
//             final selectedCourse = _selectedCourse != null
//                 ? courses.firstWhere(
//                     (course) =>
//                         '${course['course_name']} - ${course['section']}' ==
//                         _selectedCourse,
//                     orElse: () => null,
//                   )
//                 : null;
//
//             if (selectedCourse == null) {
//               return Center(
//                 child: Text(
//                   'No course selected',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: textPrimary,
//                   ),
//                 ),
//               );
//             }
//
//             final tasks = _onlyConsidered
//                 ? _getConsideredTasks(selectedCourse)
//                 : selectedCourse['Tasks'] ?? [];
//
//             final isLab = selectedCourse['IsLab'] ?? false;
//             final considerationSummary =
//                 selectedCourse['Consideration_Summary'];
//             final consideredSummary = selectedCourse['Considered'];
//
//             final quizTasks = tasks
//                 .where((t) => t['type'].toString().toLowerCase() == 'quiz')
//                 .toList();
//             final assignmentTasks = tasks
//                 .where(
//                     (t) => t['type'].toString().toLowerCase() == 'assignment')
//                 .toList();
//             final labTasks = tasks
//                 .where((t) => t['type'].toString().toLowerCase() == 'labtask')
//                 .toList();
//
//             final totalPoints =
//                 tasks.fold(0, (sum, task) => sum + (task['points'] ?? 0));
//             final obtainedPoints = tasks.fold(
//                 0, (sum, task) => sum + (task['obtained_points'] ?? 0));
//
//             return SingleChildScrollView(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildCourseDropdown(courses),
//                   SizedBox(height: 16),
//                   _buildFilterOptions(),
//                   SizedBox(height: 16),
//                   if (_onlyConsidered && considerationSummary != null) ...[
//                     _buildConsiderationSummaryCard(considerationSummary, isLab),
//                     SizedBox(height: 16),
//                   ],
//                   if (tasks.isNotEmpty) ...[
//                     _buildSummaryCard(
//                       title: _onlyConsidered
//                           ? 'Considered Summary'
//                           : 'Overall Summary',
//                       totalTasks: tasks.length,
//                       totalPoints: totalPoints,
//                       obtainedPoints: obtainedPoints,
//                       color: primaryColor,
//                     ),
//                     if (quizTasks.isNotEmpty ||
//                         (consideredSummary?['Quiz'] != null && _onlyConsidered))
//                       _buildTaskTypeSection(
//                         type: 'Quiz',
//                         tasks: tasks,
//                         isLab: isLab,
//                         consideredSummary: _onlyConsidered
//                             ? (consideredSummary?['Quiz'])
//                             : considerationSummary?['Quiz'],
//                       ),
//                     if (assignmentTasks.isNotEmpty ||
//                         (consideredSummary?['Assignment'] != null &&
//                             _onlyConsidered))
//                       _buildTaskTypeSection(
//                         type: 'Assignment',
//                         tasks: tasks,
//                         isLab: isLab,
//                         consideredSummary: _onlyConsidered
//                             ? (consideredSummary?['Assignment'])
//                             : considerationSummary?['Assignment'],
//                       ),
//                     if (labTasks.isNotEmpty ||
//                         (consideredSummary?['LabTask'] != null &&
//                             _onlyConsidered))
//                       _buildTaskTypeSection(
//                         type: 'LabTask',
//                         tasks: tasks,
//                         isLab: isLab,
//                         consideredSummary: _onlyConsidered
//                             ? (consideredSummary?['LabTask'])
//                             : considerationSummary?['LabTask'],
//                       ),
//                   ] else ...[
//                     _buildNoTasksCard(),
//                   ],
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   List<dynamic> _getConsideredTasks(Map<String, dynamic> course) {
//     final considered = course['Considered'] ?? {};
//     List<dynamic> tasks = [];
//
//     considered.forEach((type, data) {
//       if (data is Map) {
//         data.forEach((key, value) {
//           if (value is List) {
//             tasks.addAll(value);
//           }
//         });
//       }
//     });
//
//     return tasks;
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:icons_plus/icons_plus.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'dart:convert';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import 'package:lmsv2/api/ApiConfig.dart';
// import '../../provider/student_provider.dart';
// import '../../alerts/custom_alerts.dart';
//
// class EvaluatedTasksScreen extends StatefulWidget {
//   const EvaluatedTasksScreen({Key? key}) : super(key: key);
//
//   @override
//   State<EvaluatedTasksScreen> createState() => _EvaluatedTasksScreenState();
// }
//
// class _EvaluatedTasksScreenState extends State<EvaluatedTasksScreen> {
//   late Future<Map<String, dynamic>> _evaluatedTasksData;
//   String? _selectedCourse;
//   bool _onlyConsidered = false;
//   List<String> _courseOptions = [];
//   bool _isLoading = false;
//   bool _isTableView = false; // New state for view toggle
//
//   // Color Scheme
//   static const Color primaryColor = Color(0xFF4361EE);
//   static const Color activeColor = Color(0xFF4CC9F0);
//   static const Color previousColor = Color(0xFF6C757D);
//   static const Color lightBackground = Color(0xFFF8F9FA);
//   static const Color textPrimary = Color(0xFF212529);
//   static const Color textSecondary = Color(0xFF6C757D);
//   static const Color successColor = Color(0xFF28A745);
//   static const Color warningColor = Color(0xFFFFC107);
//   static const Color dangerColor = Color(0xFFDC3545);
//   static const Color cardBackground = Colors.white;
//   static const Color quizColor = Color(0xFF6F42C1);
//   static const Color assignmentColor = Color(0xFF20C997);
//   static const Color labTaskColor = Color(0xFFFD7E14);
//
//   @override
//   void initState() {
//     super.initState();
//     _evaluatedTasksData = _fetchEvaluatedTasksData();
//   }
//
//   Future<Map<String, dynamic>> _fetchEvaluatedTasksData() async {
//     try {
//       final studentId = Provider.of<StudentProvider>(context, listen: false).student?.id;
//       if (studentId == null) throw Exception('Student ID not available');
//
//       final response = await http.get(
//         Uri.parse('${ApiConfig.apiBaseUrl}Students/task/evaluated?student_id=$studentId'),
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['status'] == 'success') {
//           _processCourseOptions(data['data']);
//           return data;
//         } else {
//           throw Exception('Failed to load evaluated tasks');
//         }
//       } else {
//         throw Exception('Failed to load evaluated tasks');
//       }
//     } catch (e) {
//       throw Exception('Error: $e');
//     }
//   }
//
//   void _processCourseOptions(List<dynamic> courses) {
//     _courseOptions = courses.map((course) =>
//     '${course['course_name']} - ${course['section']}'
//     ).toList();
//
//     if (_courseOptions.isNotEmpty && _selectedCourse == null) {
//       _selectedCourse = _courseOptions.first;
//     }
//   }
//
//   Future<void> _refreshData() async {
//     setState(() {
//       _isLoading = true;
//       _evaluatedTasksData = _fetchEvaluatedTasksData().then((data) {
//         setState(() => _isLoading = false);
//         return data;
//       }).catchError((e) {
//         setState(() => _isLoading = false);
//         throw e;
//       });
//     });
//   }
//
//   Color _getTaskTypeColor(String type) {
//     switch (type.toLowerCase()) {
//       case 'quiz': return quizColor;
//       case 'assignment': return assignmentColor;
//       case 'labtask': return labTaskColor;
//       default: return primaryColor;
//     }
//   }
//
//   Widget _buildCourseDropdown(List<dynamic> courses) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: textSecondary.withOpacity(0.2)),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: _selectedCourse,
//           icon: Icon(Bootstrap.chevron_down, size: 14, color: textSecondary),
//           isExpanded: true,
//           hint: Text('Select Course', style: TextStyle(fontSize: 13)),
//           items: _courseOptions.map((String value) {
//             return DropdownMenuItem<String>(
//               value: value,
//               child: Text(value, style: TextStyle(fontSize: 13)),
//             );
//           }).toList(),
//           onChanged: (String? newValue) {
//             setState(() {
//               _selectedCourse = newValue;
//             });
//           },
//         ),
//       ),
//     ).animate().fadeIn(delay: 100.ms).slideY(
//       begin: 0.1,
//       end: 0,
//       duration: 250.ms,
//       curve: Curves.easeOutQuad,
//     );
//   }
//
//   Widget _buildFilterOptions() {
//     return Row(
//       children: [
//         _buildFilterChip(
//           label: 'Only Considered',
//           selected: _onlyConsidered,
//           onSelected: (value) {
//             setState(() {
//               _onlyConsidered = value;
//             });
//           },
//         ),
//       ],
//     );
//   }
//
//   Widget _buildFilterChip({
//     required String label,
//     required bool selected,
//     required Function(bool) onSelected,
//   }) {
//     return FilterChip(
//       label: Text(label, style: TextStyle(fontSize: 12)),
//       selected: selected,
//       onSelected: onSelected,
//       backgroundColor: Colors.white,
//       selectedColor: primaryColor.withOpacity(0.1),
//       checkmarkColor: primaryColor,
//       labelStyle: TextStyle(
//         color: selected ? primaryColor : textSecondary,
//       ),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//         side: BorderSide(
//           color: selected ? primaryColor : textSecondary.withOpacity(0.2),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildConsiderationSummaryCard(Map<String, dynamic> considerationSummary, bool isLab) {
//     final quizSummary = considerationSummary['Quiz'] ?? {};
//     final assignmentSummary = considerationSummary['Assignment'] ?? {};
//     final labTaskSummary = considerationSummary['LabTask'] ?? {};
//
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: cardBackground,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Consideration Summary',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: textPrimary,
//               ),
//             ),
//             SizedBox(height: 12),
//             if (quizSummary.isNotEmpty)
//               _buildConsiderationSummaryItem('Quiz', quizSummary, quizColor, isLab),
//             if (assignmentSummary.isNotEmpty)
//               _buildConsiderationSummaryItem('Assignment', assignmentSummary, assignmentColor, isLab),
//             if (labTaskSummary.isNotEmpty)
//               _buildConsiderationSummaryItem('LabTask', labTaskSummary, labTaskColor, isLab),
//           ],
//         ),
//       ),
//     ).animate().fadeIn(delay: 200.ms).slideY(
//       begin: 0.1,
//       end: 0,
//       duration: 250.ms,
//       curve: Curves.easeOutQuad,
//     );
//   }
//
//   Widget _buildConsiderationSummaryItem(String type, Map<String, dynamic> summary, Color color, bool isLab) {
//     final total = summary['Total'] ?? 0;
//     final teacher = summary['Teacher'] ?? 0;
//     final junior = summary['Junior Lecturer'] ?? 0;
//
//     return Padding(
//       padding: EdgeInsets.only(bottom: 12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   type.toUpperCase(),
//                   style: TextStyle(
//                     color: color,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               SizedBox(width: 8),
//               Text(
//                 'Total: $total',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 8),
//           Row(
//             children: [
//               if (isLab) ...[
//                 _buildSummaryBadge('Teacher: $teacher', color),
//                 SizedBox(width: 8),
//                 _buildSummaryBadge('Junior: $junior', color),
//               ] else ...[
//                 _buildSummaryBadge('Tasks: $total', color),
//               ],
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSummaryBadge(String text, Color color) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Text(
//         text,
//         style: TextStyle(
//           fontSize: 12,
//           color: textPrimary,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSummaryCard({
//     required String title,
//     required int totalTasks,
//     required int totalPoints,
//     required int obtainedPoints,
//     required Color color,
//   }) {
//     final percentage = totalPoints > 0 ? (obtainedPoints / totalPoints) * 100 : 0;
//
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: cardBackground,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: textPrimary,
//               ),
//             ),
//             SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildCircularProgress(percentage as double, color),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildSummaryRow('Total Tasks', totalTasks.toString()),
//                     _buildSummaryRow('Total Points', totalPoints.toString()),
//                     _buildSummaryRow('Obtained Points', obtainedPoints.toString()),
//                     _buildSummaryRow('Percentage', '${percentage.toStringAsFixed(1)}%'),
//                   ],
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     ).animate().fadeIn(delay: 200.ms).slideY(
//       begin: 0.1,
//       end: 0,
//       duration: 250.ms,
//       curve: Curves.easeOutQuad,
//     );
//   }
//
//   Widget _buildCircularProgress(double percentage, Color color) {
//     return Stack(
//       alignment: Alignment.center,
//       children: [
//         SizedBox(
//           width: 80,
//           height: 80,
//           child: CircularProgressIndicator(
//             value: percentage / 100,
//             strokeWidth: 8,
//             backgroundColor: color.withOpacity(0.1),
//             valueColor: AlwaysStoppedAnimation<Color>(color),
//           ),
//         ),
//         Text(
//           '${percentage.toStringAsFixed(0)}%',
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSummaryRow(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           SizedBox(
//             width: 100,
//             child: Text(
//               label,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: textSecondary,
//               ),
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//               color: textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTaskTypeSection({
//     required String type,
//     required List<dynamic> tasks,
//     required bool isLab,
//     required Map<String, dynamic>? consideredSummary,
//   }) {
//     final color = _getTaskTypeColor(type);
//     final typeTasks = tasks.where((task) => task['type'].toString().toLowerCase() == type.toLowerCase()).toList();
//     final totalCount = typeTasks.length;
//     final consideredCount = _onlyConsidered ? (consideredSummary?[type]?['Teacher']?.length ?? 0) +
//         (consideredSummary?[type]?['Junior Lecturer']?.length ?? 0) : 0;
//
//     if (typeTasks.isEmpty && (consideredSummary == null || consideredSummary.isEmpty)) {
//       return SizedBox();
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.symmetric(vertical: 8),
//           child: Row(
//             children: [
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   type.toUpperCase(),
//                   style: TextStyle(
//                     color: color,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               SizedBox(width: 8),
//               Text(
//                 _onlyConsidered
//                     ? '$consideredCount/$totalCount Tasks'
//                     : '$totalCount Tasks',
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: textSecondary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (isLab && consideredSummary != null) ...[
//           _buildTeacherJuniorBreakdown(type, consideredSummary, color),
//         ],
//         _isTableView
//             ? _buildTaskTable(typeTasks, color)
//             : Column(children: typeTasks.map((task) => _buildTaskCard(task, color)).toList()),
//       ],
//     );
//   }
//
//   Widget _buildTaskTable(List<dynamic> tasks, Color color) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: DataTable(
//           columnSpacing: 16,
//           horizontalMargin: 12,
//           headingRowHeight: 40,
//           dataRowHeight: 48,
//           columns: [
//       DataColumn(
//       label: Text('Title', style: TextStyle(fontWeight: FontWeight.bold)),),
//       DataColumn(
//         label: Text('Points', style: TextStyle(fontWeight: FontWeight.bold)),),
//         DataColumn(
//             label: Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold)),),
//             DataColumn(
//                 label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),),
//                 ],
//                 rows: tasks.map((task) {
//         final obtained = task['obtained_points'] ?? 0;
//         final total = task['points'] ?? 1;
//         final percentage = (obtained / total) * 100;
//
//         return DataRow(
//         cells: [
//         DataCell(
//         ConstrainedBox(
//         constraints: BoxConstraints(maxWidth: 200),
//         child: Text(
//         task['title'] ?? 'Untitled Task',
//         style: TextStyle(fontSize: 13),
//         overflow: TextOverflow.ellipsis,
//         ),
//         ),
//         ),
//         DataCell(
//         Text(
//         '$obtained/$total',
//         style: TextStyle(
//         fontWeight: FontWeight.bold,
//         color: percentage >= 50 ? successColor : dangerColor,
//         ),
//         ),
//         ),
//         DataCell(
//         Text(_formatDateTime(task['due_date']),
//         style: TextStyle(fontSize: 12)),),
//         DataCell(
//         Container(
//         padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//         decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         ),
//         child: Text(
//         '${percentage.toStringAsFixed(1)}%',
//         style: TextStyle(
//         color: color,
//         fontSize: 12,
//         fontWeight: FontWeight.w500,
//         ),
//         ),
//         ),
//         ),
//         ],
//         );
//         }).toList(),
//       ),
//     );
//   }
//
//   Widget _buildTeacherJuniorBreakdown(String type, Map<String, dynamic> summary, Color color) {
//     final teacherTasks = summary[type]?['Teacher'] ?? [];
//     final juniorTasks = summary[type]?['Junior Lecturer'] ?? [];
//     final totalTasks = (teacherTasks.length + juniorTasks.length);
//
//     if (totalTasks == 0) return SizedBox();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.only(top: 8, bottom: 4),
//           child: Text(
//             'Breakdown by Evaluator',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: textPrimary,
//             ),
//           ),
//         ),
//         Row(
//           children: [
//             Expanded(
//               child: _buildEvaluatorCard(
//                 title: 'Teacher',
//                 count: teacherTasks.length,
//                 color: color,
//               ),
//             ),
//             SizedBox(width: 8),
//             Expanded(
//               child: _buildEvaluatorCard(
//                 title: 'Junior Lecturer',
//                 count: juniorTasks.length,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   Widget _buildEvaluatorCard({
//     required String title,
//     required int count,
//     required Color color,
//   }) {
//     return Card(
//       margin: EdgeInsets.only(bottom: 8),
//       elevation: 0,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//         side: BorderSide(color: color.withOpacity(0.2)),
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(12),
//         child: Column(
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w500,
//                 color: textPrimary,
//               ),
//             ),
//             SizedBox(height: 4),
//             Text(
//               count.toString(),
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTaskCard(Map<String, dynamic> task, Color color) {
//     final obtained = task['obtained_points'] ?? 0;
//     final total = task['points'] ?? 1;
//     final percentage = (obtained / total) * 100;
//
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       elevation: 1,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: cardBackground,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(
//                     task['title'] ?? 'Untitled Task',
//                     style: TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w600,
//                       color: textPrimary,
//                     ),
//                   ),
//                 ),
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     task['created_by'] ?? 'Unknown',
//                     style: TextStyle(
//                       color: color,
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildTaskDetail('Start Date', _formatDateTime(task['start_date'])),
//                     _buildTaskDetail('Due Date', _formatDateTime(task['due_date'])),
//                   ],
//                 ),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       '$obtained/$total',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: percentage >= 50 ? successColor : dangerColor,
//                       ),
//                     ),
//                     Text(
//                       '${percentage.toStringAsFixed(1)}%',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             SizedBox(height: 8),
//             LinearProgressIndicator(
//               value: percentage / 100,
//               backgroundColor: color.withOpacity(0.1),
//               valueColor: AlwaysStoppedAnimation<Color>(
//                 percentage >= 50 ? successColor : dangerColor,
//               ),
//               minHeight: 6,
//               borderRadius: BorderRadius.circular(3),
//             ),
//           ],
//         ),
//       ),
//     ).animate().fadeIn(delay: 100.ms).slideY(
//       begin: 0.1,
//       end: 0,
//       duration: 250.ms,
//       curve: Curves.easeOutQuad,
//     );
//   }
//
//   Widget _buildTaskDetail(String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Text(
//             '$label: ',
//             style: TextStyle(
//               fontSize: 12,
//               color: textSecondary,
//             ),
//           ),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: textPrimary,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _formatDateTime(String? dateTimeStr) {
//     if (dateTimeStr == null) return 'N/A';
//     try {
//       final dateTime = DateTime.parse(dateTimeStr);
//       return DateFormat('d MMM y, h:mm a').format(dateTime);
//     } catch (e) {
//       return dateTimeStr;
//     }
//   }
//
//   Widget _buildSkeletonLoader() {
//     return Column(
//       children: [
//         Container(
//           height: 50,
//           margin: EdgeInsets.only(bottom: 12),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//         Container(
//           height: 40,
//           margin: EdgeInsets.only(bottom: 16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//         Container(
//           height: 180,
//           margin: EdgeInsets.only(bottom: 16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//         ...List.generate(
//           3,
//               (index) => Padding(
//             padding: const EdgeInsets.only(bottom: 12),
//             child: Container(
//               height: 120,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildNoTasksCard() {
//     return Center(
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         margin: EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: primaryColor.withOpacity(0.05),
//               blurRadius: 10,
//               spreadRadius: 2,
//               offset: const Offset(0, 4),
//             ),
//           ],
//           border: Border.all(
//             color: Colors.grey.shade100,
//             width: 1,
//           ),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Bootstrap.file_earmark_text,
//               size: 48,
//               color: primaryColor.withOpacity(0.3),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'No Tasks Available',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//                 color: textSecondary.withOpacity(0.8),
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               _onlyConsidered
//                   ? 'No considered tasks found for selected course'
//                   : 'No tasks found for selected course',
//               style: TextStyle(
//                 fontSize: 13,
//                 color: textSecondary.withOpacity(0.6),
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: lightBackground,
//       appBar: AppBar(
//         title: Text(
//           'Evaluated Tasks',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         backgroundColor: primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: Icon(
//               _isTableView ? Bootstrap.grid_3x3 : Bootstrap.list_ul,
//               color: Colors.white,
//             ),
//             onPressed: () {
//               setState(() {
//                 _isTableView = !_isTableView;
//               });
//             },
//             tooltip: _isTableView ? 'Switch to Card View' : 'Switch to Table View',
//           ),
//         ],
//       ),
//       body: RefreshIndicator(
//         onRefresh: _refreshData,
//         color: primaryColor,
//         child: FutureBuilder<Map<String, dynamic>>(
//           future: _evaluatedTasksData,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting || _isLoading) {
//               return SingleChildScrollView(
//                 padding: EdgeInsets.all(16),
//                 child: _buildSkeletonLoader(),
//               );
//             }
//
//             if (snapshot.hasError) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Bootstrap.exclamation_triangle,
//                       size: 40,
//                       color: dangerColor,
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       'Failed to load tasks',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: textPrimary,
//                       ),
//                     ),
//                     SizedBox(height: 8),
//                     ElevatedButton(
//                       onPressed: _refreshData,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: primaryColor,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                       child: Text(
//                         'Retry',
//                         style: TextStyle(
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             if (!snapshot.hasData || snapshot.data!['data'] == null) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Bootstrap.file_earmark_text,
//                       size: 40,
//                       color: textSecondary,
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       'No tasks data available',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: textPrimary,
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             final courses = snapshot.data!['data'] as List<dynamic>;
//             final selectedCourse = _selectedCourse != null
//                 ? courses.firstWhere(
//                   (course) => '${course['course_name']} - ${course['section']}' == _selectedCourse,
//               orElse: () => null,
//             )
//                 : null;
//
//             if (selectedCourse == null) {
//               return Center(
//                 child: Text(
//                   'No course selected',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: textPrimary,
//                   ),
//                 ),
//               );
//             }
//
//             final tasks = _onlyConsidered
//                 ? _getConsideredTasks(selectedCourse)
//                 : selectedCourse['Tasks'] ?? [];
//
//             final isLab = selectedCourse['IsLab'] ?? false;
//             final considerationSummary = selectedCourse['Consideration_Summary'];
//             final consideredSummary = selectedCourse['Considered'];
//
//             final quizTasks = tasks.where((t) => t['type'].toString().toLowerCase() == 'quiz').toList();
//             final assignmentTasks = tasks.where((t) => t['type'].toString().toLowerCase() == 'assignment').toList();
//             final labTasks = tasks.where((t) => t['type'].toString().toLowerCase() == 'labtask').toList();
//
//             final totalPoints = tasks.fold(0, (sum, task) => sum + (task['points'] ?? 0));
//             final obtainedPoints = tasks.fold(0, (sum, task) => sum + (task['obtained_points'] ?? 0));
//
//             return SingleChildScrollView(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildCourseDropdown(courses),
//                   SizedBox(height: 16),
//                   _buildFilterOptions(),
//                   SizedBox(height: 16),
//                   if (_onlyConsidered && considerationSummary != null) ...[
//                     _buildConsiderationSummaryCard(considerationSummary, isLab),
//                     SizedBox(height: 16),
//                   ],
//                   if (tasks.isNotEmpty) ...[
//                     _buildSummaryCard(
//                       title: _onlyConsidered ? 'Considered Summary' : 'Overall Summary',
//                       totalTasks: tasks.length,
//                       totalPoints: totalPoints,
//                       obtainedPoints: obtainedPoints,
//                       color: primaryColor,
//                     ),
//                     if (quizTasks.isNotEmpty || (consideredSummary?['Quiz'] != null && _onlyConsidered))
//                       _buildTaskTypeSection(
//                         type: 'Quiz',
//                         tasks: tasks,
//                         isLab: isLab,
//                         consideredSummary: _onlyConsidered ? (consideredSummary?['Quiz']) : considerationSummary?['Quiz'],
//                       ),
//                     if (assignmentTasks.isNotEmpty || (consideredSummary?['Assignment'] != null && _onlyConsidered))
//                       _buildTaskTypeSection(
//                         type: 'Assignment',
//                         tasks: tasks,
//                         isLab: isLab,
//                         consideredSummary: _onlyConsidered ? (consideredSummary?['Assignment']) : considerationSummary?['Assignment'],
//                       ),
//                     if (labTasks.isNotEmpty || (consideredSummary?['LabTask'] != null && _onlyConsidered))
//                       _buildTaskTypeSection(
//                         type: 'LabTask',
//                         tasks: tasks,
//                         isLab: isLab,
//                         consideredSummary: _onlyConsidered ? (consideredSummary?['LabTask']) : considerationSummary?['LabTask'],
//                       ),
//                   ] else ...[
//                     _buildNoTasksCard(),
//                   ],
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   List<dynamic> _getConsideredTasks(Map<String, dynamic> course) {
//     final considered = course['Considered'] ?? {};
//     List<dynamic> tasks = [];
//
//     considered.forEach((type, data) {
//       if (data is Map) {
//         data.forEach((key, value) {
//           if (value is List) {
//             tasks.addAll(value);
//           }
//         });
//       }
//     });
//
//     return tasks;
//   }
// }
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import '../../provider/student_provider.dart';
import '../../alerts/custom_alerts.dart';
import '../provider/parent_provider.dart';

class EvaluatedTasksScreenParent extends StatefulWidget {
  const EvaluatedTasksScreenParent({Key? key}) : super(key: key);

  @override
  State<EvaluatedTasksScreenParent> createState() => _EvaluatedTasksScreenParentState();
}

class _EvaluatedTasksScreenParentState extends State<EvaluatedTasksScreenParent> {
  late Future<Map<String, dynamic>> _evaluatedTasksData;
  String? _selectedCourse;
  bool _onlyConsidered = false;
  List<String> _courseOptions = [];
  bool _isLoading = false;
  bool _isTableView = false;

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
  static const Color quizColor = Color(0xFF6F42C1);
  static const Color assignmentColor = Color(0xFF20C997);
  static const Color labTaskColor = Color(0xFFFD7E14);

  @override
  void initState() {
    super.initState();
    _evaluatedTasksData = _fetchEvaluatedTasksData();
  }

  Future<Map<String, dynamic>> _fetchEvaluatedTasksData() async {
    try {
      final studentId = Provider.of<StudentProvider>(context, listen: false).student?.id;
      if (studentId == null) throw Exception('Student ID not available');

      final parentProvider =
          Provider.of<ParentProvider>(context, listen: false);
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Students/Parents/task/evaluated?student_id=$studentId&parent_id=${parentProvider.parent?.id}'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          _processCourseOptions(data['data']);
          return data;
        } else {
          throw Exception('Failed to load evaluated tasks');
        }
      } else {
        throw Exception('Failed to load evaluated tasks');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  void _processCourseOptions(List<dynamic> courses) {
    _courseOptions = courses.map((course) =>
    '${course['course_name']} - ${course['section']}'
    ).toList();

    if (_courseOptions.isNotEmpty && _selectedCourse == null) {
      _selectedCourse = _courseOptions.first;
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
      _evaluatedTasksData = _fetchEvaluatedTasksData().then((data) {
        setState(() => _isLoading = false);
        return data;
      }).catchError((e) {
        setState(() => _isLoading = false);
        throw e;
      });
    });
  }

  Color _getTaskTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'quiz': return quizColor;
      case 'assignment': return assignmentColor;
      case 'labtask': return labTaskColor;
      default: return primaryColor;
    }
  }

  Widget _buildCourseDropdown(List<dynamic> courses) {
    return Container(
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
              child: Text(value, style: TextStyle(fontSize: 13)),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedCourse = newValue;
            });
          },
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(
      begin: 0.1,
      end: 0,
      duration: 250.ms,
      curve: Curves.easeOutQuad,
    );
  }

  Widget _buildFilterOptions() {
    return Row(
      children: [
        _buildFilterChip(
          label: 'Only Considered',
          selected: _onlyConsidered,
          onSelected: (value) {
            setState(() {
              _onlyConsidered = value;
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

  Widget _buildConsiderationSummaryCard(Map<String, dynamic> considerationSummary, bool isLab) {
    final quizSummary = considerationSummary['Quiz'] ?? {};
    final assignmentSummary = considerationSummary['Assignment'] ?? {};
    final labTaskSummary = considerationSummary['LabTask'] ?? {};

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
            Text(
              'Consideration Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 12),
            if (quizSummary.isNotEmpty)
              _buildConsiderationSummaryItem('Quiz', quizSummary, quizColor, isLab),
            if (assignmentSummary.isNotEmpty)
              _buildConsiderationSummaryItem('Assignment', assignmentSummary, assignmentColor, isLab),
            if (labTaskSummary.isNotEmpty)
              _buildConsiderationSummaryItem('LabTask', labTaskSummary, labTaskColor, isLab),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(
      begin: 0.1,
      end: 0,
      duration: 250.ms,
      curve: Curves.easeOutQuad,
    );
  }

  Widget _buildConsiderationSummaryItem(String type, Map<String, dynamic> summary, Color color, bool isLab) {
    final total = summary['Total'] ?? 0;
    final teacher = summary['Teacher'] ?? 0;
    final junior = summary['Junior Lecturer'] ?? 0;
    final hasJuniorData = summary.containsKey('Junior Lecturer') && summary['Junior Lecturer'] != null;

    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  type.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Total: $total',
                style: TextStyle(
                  fontSize: 13,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          if (isLab && hasJuniorData)
            Row(
              children: [
                _buildSummaryBadge('Teacher: $teacher', color),
                SizedBox(width: 8),
                _buildSummaryBadge('Junior: $junior', color),
              ],
            )
          else if (isLab)
            _buildSummaryBadge('Best $total will be considered', color)
          else
            _buildSummaryBadge('Tasks: $total', color),
        ],
      ),
    );
  }

  Widget _buildSummaryBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: textPrimary,
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int totalTasks,
    required int totalPoints,
    required int obtainedPoints,
    required Color color,
  }) {
    final percentage = totalPoints > 0 ? (obtainedPoints / totalPoints) * 100 : 0;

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
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCircularProgress(percentage as double, color),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryRow('Total Tasks', totalTasks.toString()),
                    _buildSummaryRow('Total Points', totalPoints.toString()),
                    _buildSummaryRow('Obtained Points', obtainedPoints.toString()),
                    _buildSummaryRow('Percentage', '${percentage.toStringAsFixed(1)}%'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(
      begin: 0.1,
      end: 0,
      duration: 250.ms,
      curve: Curves.easeOutQuad,
    );
  }

  Widget _buildCircularProgress(double percentage, Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            value: percentage / 100,
            strokeWidth: 8,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTypeSection({
    required String type,
    required List<dynamic> tasks,
    required bool isLab,
    required Map<String, dynamic>? consideredSummary,
  }) {
    final color = _getTaskTypeColor(type);
    final typeTasks = tasks.where((task) => task['type'].toString().toLowerCase() == type.toLowerCase()).toList();
    final totalCount = typeTasks.length;
    final consideredCount = _onlyConsidered ? (consideredSummary?[type]?['Teacher']?.length ?? 0) +
        (consideredSummary?[type]?['Junior Lecturer']?.length ?? 0) : 0;

    if (typeTasks.isEmpty && (consideredSummary == null || consideredSummary.isEmpty)) {
      return SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  type.toUpperCase(),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                _onlyConsidered
                    ? '$consideredCount/$totalCount Tasks'
                    : '$totalCount Tasks',
                style: TextStyle(
                  fontSize: 13,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (isLab && consideredSummary != null) ...[
          _buildTeacherJuniorBreakdown(type, consideredSummary, color),
        ],
        _isTableView
            ? _buildTaskTable(typeTasks, color)
            : Column(children: typeTasks.map((task) => _buildTaskCard(task, color)).toList()),
      ],
    );
  }

  Widget _buildTaskTable(List<dynamic> tasks, Color color) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        horizontalMargin: 12,
        headingRowHeight: 40,
        dataRowHeight: 48,
        columns: [
          DataColumn(label: Text('Title', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Points', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: tasks.map((task) {
          final obtained = task['obtained_points'] ?? 0;
          final total = task['points'] ?? 1;
          final percentage = (obtained / total) * 100;

          return DataRow(
            cells: [
              DataCell(
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 200),
                  child: Text(
                    task['title'] ?? 'Untitled Task',
                    style: TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              DataCell(
                Text(
                  '$obtained/$total',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: percentage >= 50 ? successColor : dangerColor,
                  ),
                ),
              ),
              DataCell(
                Text(_formatDateTime(task['due_date']),
                    style: TextStyle(fontSize: 12)),
              ),
              DataCell(
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTeacherJuniorBreakdown(String type, Map<String, dynamic> summary, Color color) {
    final teacherTasks = summary[type]?['Teacher']?.length ?? 0;
    final juniorTasks = summary[type]?['Junior Lecturer']?.length ?? 0;
    final totalTasks = (teacherTasks + juniorTasks);

    if (totalTasks == 0) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            'Breakdown by Evaluator',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _buildEvaluatorCard(
                title: 'Teacher',
                count: teacherTasks,
                color: color,
              ),
            ),
            SizedBox(width: 8),
            if (summary[type]?.containsKey('Junior Lecturer') ?? false)
              Expanded(
                child: _buildEvaluatorCard(
                  title: 'Junior Lecturer',
                  count: juniorTasks,
                  color: color,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildEvaluatorCard({
    required String title,
    required int count,
    required Color color,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: color.withOpacity(0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task, Color color) {
    final obtained = task['obtained_points'] ?? 0;
    final total = task['points'] ?? 1;
    final percentage = (obtained / total) * 100;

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
                    task['title'] ?? 'Untitled Task',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    task['created_by'] ?? 'Unknown',
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTaskDetail('Start Date', _formatDateTime(task['start_date'])),
                    _buildTaskDetail('Due Date', _formatDateTime(task['due_date'])),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$obtained/$total',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: percentage >= 50 ? successColor : dangerColor,
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage >= 50 ? successColor : dangerColor,
              ),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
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

  Widget _buildTaskDetail(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              color: textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return DateFormat('d MMM y, h:mm a').format(dateTime);
    } catch (e) {
      return dateTimeStr;
    }
  }

  Widget _buildSkeletonLoader() {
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
          height: 40,
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
        ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
        Container(
          height: 180,
          margin: EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ).animate(onPlay: (controller) => controller.repeat()).shimmer(),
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

  Widget _buildNoTasksCard() {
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
              Bootstrap.file_earmark_text,
              size: 48,
              color: primaryColor.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No Tasks Available',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textSecondary.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _onlyConsidered
                  ? 'No considered tasks found for selected course'
                  : 'No tasks found for selected course',
              style: TextStyle(
                fontSize: 13,
                color: textSecondary.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<dynamic> _getConsideredTasks(Map<String, dynamic> course) {
    final considered = course['Considered'] ?? {};
    List<dynamic> tasks = [];

    if (considered is Map) {
      considered.forEach((type, evaluators) {
        if (evaluators is Map) {
          evaluators.forEach((evaluatorType, taskList) {
            if (taskList is List) {
              tasks.addAll(taskList);
            }
          });
        }
      });
    }

    return tasks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          'Evaluated Tasks',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isTableView ? Bootstrap.grid_3x3 : Bootstrap.list_ul,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _isTableView = !_isTableView;
              });
            },
            tooltip: _isTableView ? 'Switch to Card View' : 'Switch to Table View',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: primaryColor,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _evaluatedTasksData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting || _isLoading) {
              return SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: _buildSkeletonLoader(),
              );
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
                    SizedBox(height: 16),
                    Text(
                      'Failed to load tasks',
                      style: TextStyle(
                        fontSize: 16,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _refreshData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!['data'] == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Bootstrap.file_earmark_text,
                      size: 40,
                      color: textSecondary,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No tasks data available',
                      style: TextStyle(
                        fontSize: 16,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }

            final courses = snapshot.data!['data'] as List<dynamic>;
            final selectedCourse = _selectedCourse != null
                ? courses.firstWhere(
                  (course) => '${course['course_name']} - ${course['section']}' == _selectedCourse,
              orElse: () => null,
            )
                : null;

            if (selectedCourse == null) {
              return Center(
                child: Text(
                  'No course selected',
                  style: TextStyle(
                    fontSize: 16,
                    color: textPrimary,
                  ),
                ),
              );
            }

            final tasks = _onlyConsidered
                ? _getConsideredTasks(selectedCourse)
                : selectedCourse['Tasks'] ?? [];

            final isLab = selectedCourse['IsLab'] ?? false;
            final considerationSummary = selectedCourse['Consideration_Summary'] is Map
                ? selectedCourse['Consideration_Summary']
                : null;
            final consideredSummary = selectedCourse['Considered'] is Map
                ? selectedCourse['Considered']
                : null;

            final quizTasks = tasks.where((t) => t['type'].toString().toLowerCase() == 'quiz').toList();
            final assignmentTasks = tasks.where((t) => t['type'].toString().toLowerCase() == 'assignment').toList();
            final labTasks = tasks.where((t) => t['type'].toString().toLowerCase() == 'labtask').toList();

            final totalPoints = tasks.fold(0, (sum, task) => sum + (task['points'] ?? 0));
            final obtainedPoints = tasks.fold(0, (sum, task) => sum + (task['obtained_points'] ?? 0));

            return SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCourseDropdown(courses),
                  SizedBox(height: 16),
                  _buildFilterOptions(),
                  SizedBox(height: 16),
                  if (_onlyConsidered && considerationSummary != null && considerationSummary.isNotEmpty) ...[
                    _buildConsiderationSummaryCard(considerationSummary, isLab),
                    SizedBox(height: 16),
                  ],
                  if (tasks.isNotEmpty) ...[
                    _buildSummaryCard(
                      title: _onlyConsidered ? 'Considered Summary' : 'Overall Summary',
                      totalTasks: tasks.length,
                      totalPoints: totalPoints,
                      obtainedPoints: obtainedPoints,
                      color: primaryColor,
                    ),
                    if (quizTasks.isNotEmpty || (consideredSummary?['Quiz'] != null && _onlyConsidered))
                      _buildTaskTypeSection(
                        type: 'Quiz',
                        tasks: tasks,
                        isLab: isLab,
                        consideredSummary: _onlyConsidered ? (consideredSummary?['Quiz']) : (considerationSummary?['Quiz']),
                      ),
                    if (assignmentTasks.isNotEmpty || (consideredSummary?['Assignment'] != null && _onlyConsidered))
                      _buildTaskTypeSection(
                        type: 'Assignment',
                        tasks: tasks,
                        isLab: isLab,
                        consideredSummary: _onlyConsidered ? (consideredSummary?['Assignment']) : (considerationSummary?['Assignment']),
                      ),
                    if (labTasks.isNotEmpty || (consideredSummary?['LabTask'] != null && _onlyConsidered))
                      _buildTaskTypeSection(
                        type: 'LabTask',
                        tasks: tasks,
                        isLab: isLab,
                        consideredSummary: _onlyConsidered ? (consideredSummary?['LabTask']) : (considerationSummary?['LabTask']),
                      ),
                  ] else ...[
                    _buildNoTasksCard(),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}