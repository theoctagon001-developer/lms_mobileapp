// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:icons_plus/icons_plus.dart';
// import 'package:lmsv2/api/ApiConfig.dart';
// import 'package:lmsv2/teacher_side/course/section_details_views/section_details_attendance.dart';
// import 'package:lmsv2/teacher_side/course/section_details_views/section_details_student_info.dart';
//
// class SectionInfoScreen extends StatefulWidget {
//   final int teacherOfferedCourseId;
//
//   const SectionInfoScreen({Key? key, required this.teacherOfferedCourseId})
//       : super(key: key);
//
//   @override
//   State<SectionInfoScreen> createState() => _SectionInfoScreenState();
// }
//
// class _SectionInfoScreenState extends State<SectionInfoScreen> {
//   late Future<Map<String, dynamic>> _sectionData;
//   String _selectedView = 'Basic Info';
//   String _selectedExamType = 'Mid';
//   String _searchQuery = '';
//   bool _sortAscending = true;
//   final ScrollController _scrollController = ScrollController();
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
//   static const Color infoColor = Color(0xFF17A2B8);
//
//   // Table column widths
//   final double studentInfoWidth = 120.0;
//   final double dataColumnWidth = 100.0;
//   final double actionColumnWidth = 80.0;
//
//   @override
//   void initState() {
//     super.initState();
//     _sectionData = _fetchSectionData();
//   }
//
//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }
//
//   Future<Map<String, dynamic>> _fetchSectionData() async {
//     try {
//       final response = await http.get(
//         Uri.parse(
//             '${ApiConfig.apiBaseUrl}Teachers/section/details/${widget.teacherOfferedCourseId}'),
//       );
//
//       if (response.statusCode == 200) {
//         return json.decode(response.body);
//       } else {
//         throw Exception('Failed to load section data');
//       }
//     } catch (e) {
//       throw Exception('Error: $e');
//     }
//   }
//
//   Future<void> _refreshData() async {
//     setState(() {
//       _sectionData = _fetchSectionData();
//     });
//   }
//
//   List<dynamic> _filterStudents(List<dynamic> students) {
//     if (_searchQuery.isEmpty) return students;
//     return students.where((student) {
//       final name = student['name']?.toString().toLowerCase() ?? '';
//       final regNo = student['RegNo']?.toString().toLowerCase() ?? '';
//       final query = _searchQuery.toLowerCase();
//       return name.contains(query) || regNo.contains(query);
//     }).toList();
//   }
//
//   List<dynamic> _sortStudents(List<dynamic> students) {
//     if (_selectedView == 'Attendance') {
//       students.sort((a, b) {
//         final aPercentage = a['attendance']?['percentage']?.toDouble() ?? 0;
//         final bPercentage = b['attendance']?['percentage']?.toDouble() ?? 0;
//         return _sortAscending
//             ? aPercentage.compareTo(bPercentage)
//             : bPercentage.compareTo(aPercentage);
//       });
//     } else if (_selectedView == 'Task') {
//       students.sort((a, b) {
//         final aPercentage = a['task']?['percentage']?.toDouble() ?? 0;
//         final bPercentage = b['task']?['percentage']?.toDouble() ?? 0;
//         return _sortAscending
//             ? aPercentage.compareTo(bPercentage)
//             : bPercentage.compareTo(aPercentage);
//       });
//     } else if (_selectedView == 'Exam') {
//       students.sort((a, b) {
//         final aExam = a['${_selectedExamType}_Exam'];
//         final bExam = b['${_selectedExamType}_Exam'];
//         final aPercentage = aExam?['percentage']?.toDouble() ?? 0;
//         final bPercentage = bExam?['percentage']?.toDouble() ?? 0;
//         return _sortAscending
//             ? aPercentage.compareTo(bPercentage)
//             : bPercentage.compareTo(aPercentage);
//       });
//     }
//     return students;
//   }
//
//   Color _getAttendanceColor(double? percentage) {
//     if (percentage == null) return cardBackground;
//     return percentage < 75 ? dangerColor.withOpacity(0.1) : cardBackground;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: lightBackground,
//       appBar: AppBar(
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             FutureBuilder<Map<String, dynamic>>(
//               future: _sectionData,
//               builder: (context, snapshot) {
//                 if (snapshot.hasData) {
//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         snapshot.data!['Section Name'] ?? 'Section Info',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       Text(
//                         snapshot.data!['Course Name'] ?? '',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w400,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   );
//                 }
//                 return Text(
//                   'Section Info',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//         backgroundColor: primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: RefreshIndicator(
//         onRefresh: _refreshData,
//         color: primaryColor,
//         child: FutureBuilder<Map<String, dynamic>>(
//           future: _sectionData,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return _buildSkeletonLoader();
//             } else if (snapshot.hasError) {
//               return _buildErrorState(snapshot.error.toString());
//             } else if (!snapshot.hasData ||
//                 snapshot.data!['students'] == null) {
//               return _buildEmptyState();
//             }
//
//             final sectionData = snapshot.data!;
//             List<dynamic> students = _filterStudents(sectionData['students']);
//             students = _sortStudents(students);
//
//             return SingleChildScrollView(
//               controller: _scrollController,
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   // View Type Selector
//                   _buildViewTypeSelector(),
//                   SizedBox(height: 16),
//
//                   // Search Field
//                   _buildSearchField(),
//                   SizedBox(height: 16),
//
//                   // Exam Type Selector (only for Exam view)
//                   if (_selectedView == 'Exam') ...[
//                     _buildExamTypeSelector(),
//                     SizedBox(height: 16),
//                   ],
//
//                   // Sort Button (for Attendance, Task, Exam views)
//                   if (_selectedView != 'Basic Info') ...[
//                     _buildSortButton(),
//                     SizedBox(height: 8),
//                   ],
//
//                   // Data Table
//                   if (students.isEmpty)
//                     _buildNoStudentsFound()
//                   else
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: _buildDataTable(sectionData, students),
//                     ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildViewTypeSelector() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: primaryColor.withOpacity(0.2)),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: _selectedView,
//           isExpanded: true,
//           icon: Icon(Icons.arrow_drop_down, color: primaryColor),
//           iconSize: 24,
//           elevation: 4,
//           dropdownColor: cardBackground,
//           style: TextStyle(
//             fontSize: 14,
//             color: textPrimary,
//             fontWeight: FontWeight.w500,
//           ),
//           items:
//               ['Basic Info', 'Attendance', 'Task', 'Exam'].map((String value) {
//             return DropdownMenuItem<String>(
//               value: value,
//               child: Padding(
//                 padding: EdgeInsets.symmetric(vertical: 8),
//                 child: Text(value),
//               ),
//             );
//           }).toList(),
//           onChanged: (String? newValue) {
//             setState(() {
//               _selectedView = newValue!;
//               _sortAscending = true; // Reset sort on view change
//             });
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildExamTypeSelector() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: primaryColor.withOpacity(0.2)),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: _selectedExamType,
//           isExpanded: true,
//           icon: Icon(Icons.arrow_drop_down, color: primaryColor),
//           iconSize: 24,
//           elevation: 4,
//           dropdownColor: cardBackground,
//           style: TextStyle(
//             fontSize: 14,
//             color: textPrimary,
//             fontWeight: FontWeight.w500,
//           ),
//           items: ['Mid', 'Final'].map((String value) {
//             return DropdownMenuItem<String>(
//               value: value,
//               child: Padding(
//                 padding: EdgeInsets.symmetric(vertical: 8),
//                 child: Text(value),
//               ),
//             );
//           }).toList(),
//           onChanged: (String? newValue) {
//             setState(() {
//               _selectedExamType = newValue!;
//             });
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSortButton() {
//     return Align(
//       alignment: Alignment.centerRight,
//       child: InkWell(
//         onTap: () {
//           setState(() {
//             _sortAscending = !_sortAscending;
//           });
//         },
//         child: Container(
//           padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//           decoration: BoxDecoration(
//             color: primaryColor.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: primaryColor.withOpacity(0.3)),
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(
//                 _sortAscending ? Bootstrap.sort_up : Bootstrap.sort_down,
//                 size: 16,
//                 color: primaryColor,
//               ),
//               SizedBox(width: 6),
//               Text(
//                 _sortAscending ? 'Low to High' : 'High to Low',
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: primaryColor,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSearchField() {
//     return TextField(
//       decoration: InputDecoration(
//         filled: true,
//         fillColor: cardBackground,
//         prefixIcon: Icon(Icons.search, color: textSecondary),
//         hintText: 'Search by name or registration number',
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: Colors.grey.shade200),
//         ),
//         contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//       ),
//       onChanged: (value) {
//         setState(() {
//           _searchQuery = value;
//         });
//       },
//     );
//   }
//
//   Widget _buildDataTable(
//       Map<String, dynamic> sectionData, List<dynamic> students) {
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey.shade200),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Table(
//         columnWidths: _getColumnWidths(),
//         border: TableBorder(
//           horizontalInside: BorderSide(color: Colors.grey.shade200),
//           verticalInside: BorderSide(color: Colors.grey.shade200),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         defaultVerticalAlignment: TableCellVerticalAlignment.middle,
//         children: [
//           // Header Row
//           TableRow(
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
//             ),
//             children: _buildTableHeader(),
//           ),
//           // Data Rows
//           ...students.map((student) {
//             return TableRow(
//               decoration: BoxDecoration(
//                 color: _selectedView == 'Attendance'
//                     ? _getAttendanceColor(
//                         student['attendance']?['percentage']?.toDouble())
//                     : cardBackground,
//               ),
//               children: _buildTableRow(student),
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }
//
//   Map<int, TableColumnWidth> _getColumnWidths() {
//     switch (_selectedView) {
//       case 'Basic Info':
//         return {
//           0: FixedColumnWidth(studentInfoWidth),
//           1: FixedColumnWidth(dataColumnWidth * 2),
//           2: FixedColumnWidth(actionColumnWidth),
//         };
//       case 'Attendance':
//         return {
//           0: FixedColumnWidth(studentInfoWidth),
//           1: FixedColumnWidth(dataColumnWidth),
//           2: FixedColumnWidth(dataColumnWidth),
//           3: FixedColumnWidth(dataColumnWidth),
//           4: FixedColumnWidth(dataColumnWidth),
//           5: FixedColumnWidth(actionColumnWidth),
//         };
//       case 'Task':
//         return {
//           0: FixedColumnWidth(studentInfoWidth),
//           1: FixedColumnWidth(dataColumnWidth),
//           2: FixedColumnWidth(dataColumnWidth),
//           3: FixedColumnWidth(dataColumnWidth),
//           4: FixedColumnWidth(dataColumnWidth),
//           5: FixedColumnWidth(actionColumnWidth),
//         };
//       case 'Exam':
//         return {
//           0: FixedColumnWidth(studentInfoWidth),
//           1: FixedColumnWidth(dataColumnWidth),
//           2: FixedColumnWidth(dataColumnWidth),
//           3: FixedColumnWidth(dataColumnWidth),
//         };
//       default:
//         return {};
//     }
//   }
//
//   List<Widget> _buildTableHeader() {
//     switch (_selectedView) {
//       case 'Basic Info':
//         return [
//           _buildHeaderCell('Student Info'),
//           _buildHeaderCell('Academic Info'),
//           _buildHeaderCell('Details'),
//         ];
//       case 'Attendance':
//         return [
//           _buildHeaderCell('Student'),
//           _buildHeaderCell('Total'),
//           _buildHeaderCell('Present'),
//           _buildHeaderCell('Absent'),
//           _buildHeaderCell('Percentage'),
//           _buildHeaderCell('Details'),
//         ];
//       case 'Task':
//         return [
//           _buildHeaderCell('Student'),
//           _buildHeaderCell('Tasks'),
//           _buildHeaderCell('Points'),
//           _buildHeaderCell('Obtained'),
//           _buildHeaderCell('Percentage'),
//           _buildHeaderCell('Details'),
//         ];
//       case 'Exam':
//         return [
//           _buildHeaderCell('Student'),
//           _buildHeaderCell('Total Marks'),
//           _buildHeaderCell('Obtained'),
//           _buildHeaderCell('Percentage'),
//         ];
//       default:
//         return [];
//     }
//   }
//
//   Widget _buildHeaderCell(String text) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//       child: Center(
//         child: Text(
//           text,
//           style: TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 12,
//             color: textPrimary,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
//
//   List<Widget> _buildTableRow(Map<String, dynamic> student) {
//     switch (_selectedView) {
//       case 'Basic Info':
//         return [
//           _buildStudentInfoCell(student, showImage: true),
//           _buildAcademicInfoCell(student),
//           _buildActionCell('Info', student),
//         ];
//       case 'Attendance':
//         final attendance = student['attendance'] ?? {};
//         final percentage = attendance['percentage']?.toDouble();
//         return [
//           _buildStudentInfoCell(student),
//           _buildDataCell(
//               attendance['total_classes_conducted']?.toString() ?? '0'),
//           _buildDataCell(attendance['total_present']?.toString() ?? '0'),
//           _buildDataCell(attendance['total_absent']?.toString() ?? '0'),
//           _buildPercentageCell(percentage),
//           _buildActionCell('Attendance', student),
//         ];
//       case 'Task':
//         final task = student['task'] ?? {};
//         final percentage = task['percentage']?.toDouble();
//         return [
//           _buildStudentInfoCell(student),
//           _buildDataCell(task['total_tasks_conducted']?.toString() ?? '0'),
//           _buildDataCell(task['total_points']?.toString() ?? '0'),
//           _buildDataCell(task['total_marks_obtained']?.toString() ?? '0'),
//           _buildPercentageCell(percentage),
//           _buildActionCell('Task', student),
//         ];
//       case 'Exam':
//         final examData = student['${_selectedExamType}_Exam'];
//         if (examData == null) {
//           return [
//             _buildStudentInfoCell(student),
//             _buildDataCell('No Exam'),
//             _buildDataCell('-'),
//             _buildDataCell('-'),
//           ];
//         }
//         final percentage = examData['percentage']?.toDouble();
//         return [
//           _buildStudentInfoCell(student),
//           _buildDataCell(examData['solid_marks']?.toString() ?? '0'),
//           _buildDataCell(examData['solid_equivalent']?.toString() ?? '0'),
//           _buildPercentageCell(percentage),
//         ];
//       default:
//         return [];
//     }
//   }
//
//   Widget _buildStudentInfoCell(Map<String, dynamic> student,
//       {bool showImage = false}) {
//     return Padding(
//       padding: EdgeInsets.all(4),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           if (showImage) ...[
//             Container(
//               width: 40,
//               height: 40,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.grey.shade200,
//                 image: student['Image'] != null
//                     ? DecorationImage(
//                         image: NetworkImage(student['Image']),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: student['Image'] == null
//                   ? Icon(Icons.person, size: 20, color: Colors.grey.shade400)
//                   : null,
//             ),
//             SizedBox(height: 4),
//           ],
//           Text(
//             student['RegNo'] ?? 'N/A',
//             style: TextStyle(
//               fontWeight: FontWeight.w500,
//               fontSize: 11,
//             ),
//             textAlign: TextAlign.center,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           Text(
//             student['name'] ?? 'N/A',
//             style: TextStyle(
//               fontSize: 11,
//             ),
//             textAlign: TextAlign.center,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAcademicInfoCell(Map<String, dynamic> student) {
//     return Padding(
//       padding: EdgeInsets.all(4),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Text(
//             student['Section'] ?? 'N/A',
//             style: TextStyle(
//               fontSize: 11,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           SizedBox(height: 2),
//           Text(
//             student['Program'] ?? 'N/A',
//             style: TextStyle(
//               fontSize: 11,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           SizedBox(height: 2),
//           Text(
//             'CGPA: ${student['CGPA'] ?? 'N/A'}',
//             style: TextStyle(
//               fontSize: 11,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDataCell(String text) {
//     return Padding(
//       padding: EdgeInsets.all(4),
//       child: Center(
//         child: Text(
//           text,
//           style: TextStyle(
//             fontSize: 11,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPercentageCell(double? percentage) {
//     return Padding(
//       padding: EdgeInsets.all(4),
//       child: Center(
//         child: Text(
//           percentage != null ? '${percentage.toStringAsFixed(1)}%' : '0%',
//           style: TextStyle(
//             fontSize: 11,
//             color: _selectedView == 'Attendance' && (percentage ?? 0) < 75
//                 ? dangerColor
//                 : textPrimary,
//             fontWeight: FontWeight.bold,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildActionCell(String? type, Map<String, dynamic> student) {
//     int studentId = int.parse(student['student_id'].toString());
//
//     final String name = student['name'] ?? '';
//     final String regNo = student['RegNo'] ?? '';
//     final String section = student['Section'] ?? '';
//     final String guardian = student['Guardian'] ?? '';
//     final String cgpa = student['CGPA'] ?? '';
//     return Padding(
//       padding: EdgeInsets.all(4),
//       child: Center(
//         child: ElevatedButton(
//           onPressed: () {
//             if (type == 'Attendance') {
//               final Map<String, dynamic> courseData = {
//                 'teacher_offered_course_id':
//                     widget.teacherOfferedCourseId.toString(),
//                 'course_name': 'Course',
//               };
//               Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (context) => TeacherAttendanceDetailScreen(
//                             courseData: courseData,
//                             student_id: studentId,
//                           )));
//             } else if (type == 'Task') {
//               // Navigator.push(context, MaterialPageRoute(builder: (context)=>ParentAttendanceOverviewScreen(
//               //
//               // )));
//             } else if (type == 'Info') {
//               Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (context) => Section_InfoStudentTranscriptScreen(
//                             studentId: studentId,
//                             name: name,
//                             regNo: regNo,
//                             section: section,
//                             guardian: guardian,
//                             cgpa: cgpa,
//                           )));
//             }
//           },
//           style: ElevatedButton.styleFrom(
//             backgroundColor: primaryColor,
//             foregroundColor: Colors.white,
//             padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(6),
//             ),
//             minimumSize: Size(0, 0),
//           ),
//           child: Text(
//             'View',
//             style: TextStyle(fontSize: 11),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildNoStudentsFound() {
//     return Container(
//       padding: EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Column(
//         children: [
//           Icon(
//             Bootstrap.people,
//             size: 48,
//             color: textSecondary.withOpacity(0.5),
//           ),
//           SizedBox(height: 16),
//           Text(
//             'No students found',
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w500,
//               color: textPrimary,
//             ),
//           ),
//           SizedBox(height: 8),
//           Text(
//             'No students match your search criteria',
//             style: TextStyle(
//               fontSize: 14,
//               color: textSecondary,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildErrorState(String error) {
//     return Center(
//       child: Padding(
//         padding: EdgeInsets.all(24),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Bootstrap.exclamation_triangle_fill,
//               size: 48,
//               color: dangerColor,
//             ),
//             SizedBox(height: 16),
//             Text(
//               'Failed to load section data',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: textPrimary,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 8),
//             Text(
//               error,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: textSecondary,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 16),
//             ElevatedButton.icon(
//               onPressed: _refreshData,
//               icon: Icon(Bootstrap.arrow_clockwise, size: 16),
//               label: Text('Reload Data'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: primaryColor,
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Padding(
//         padding: EdgeInsets.all(24),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Bootstrap.file_earmark_text,
//               size: 48,
//               color: textSecondary,
//             ),
//             SizedBox(height: 16),
//             Text(
//               'No section data available',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: textPrimary,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 8),
//             Text(
//               'There is no data to display for this section',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: textSecondary,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSkeletonLoader() {
//     return Padding(
//       padding: EdgeInsets.all(16),
//       child: Column(
//         children: [
//           // View type selector skeleton
//           Container(
//             height: 50,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade200,
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//           SizedBox(height: 16),
//
//           // Search field skeleton
//           Container(
//             height: 50,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade200,
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//           SizedBox(height: 16),
//
//           // Table skeleton
//           Container(
//             height: 300,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade200,
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:lmsv2/teacher_side/course/section_details_views/section_details_attendance.dart';
import 'package:lmsv2/teacher_side/course/section_details_views/section_details_student_info.dart';

import '../../alerts/custom_alerts.dart';

class SectionInfoScreen extends StatefulWidget {
  final int teacherOfferedCourseId;

  const SectionInfoScreen({Key? key, required this.teacherOfferedCourseId})
      : super(key: key);

  @override
  State<SectionInfoScreen> createState() => _SectionInfoScreenState();
}

class _SectionInfoScreenState extends State<SectionInfoScreen> {
  late Future<Map<String, dynamic>> _sectionData;
  String _selectedView = 'Basic Info';
  String _selectedExamType = 'Mid';
  String _searchQuery = '';
  bool _sortAscending = true;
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

  // Table column widths
  final double studentInfoWidth = 120.0;
  final double dataColumnWidth = 100.0;
  final double actionColumnWidth = 80.0;

  @override
  void initState() {
    super.initState();
    _sectionData = _fetchSectionData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetchSectionData() async {
    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Teachers/section/details/${widget.teacherOfferedCourseId}'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load section data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _sectionData = _fetchSectionData();
    });
  }

  Future<void> _deleteRemarks(int studentId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.apiBaseUrl}Teachers/remarks/delete'),
        body: {
          'teacher_offered_course_id': widget.teacherOfferedCourseId.toString(),
          'student_id': studentId.toString(),
        },
      );

      if (response.statusCode == 200) {
        CustomAlert.success(context, 'Remarks deleted successfully');
        _refreshData();
      } else {
        CustomAlert.error(context, 'Failed !', 'Failed to delete remarks');
      }
    } catch (e) {
      CustomAlert.error(context, 'Failed !', 'Error: $e');
    }
  }

  Future<void> _showAddEditRemarksDialog(
      int studentId, String? existingRemarks) async {
    final TextEditingController remarksController =
        TextEditingController(text: existingRemarks ?? '');

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existingRemarks != null ? 'Edit Remarks' : 'Add Remarks'),
        content: TextField(
          controller: remarksController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Enter your remarks...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (remarksController.text.trim().isEmpty) {
                CustomAlert.error(
                    context, 'Failed !', 'Remarks cannot be empty');
                return;
              }

              try {
                final response = await http.post(
                  Uri.parse(
                      '${ApiConfig.apiBaseUrl}Teachers/remarks/add_or_update'),
                  body: {
                    'teacher_offered_course_id':
                        widget.teacherOfferedCourseId.toString(),
                    'student_id': studentId.toString(),
                    'remarks': remarksController.text.trim(),
                  },
                );

                if (response.statusCode == 200) {
                  Navigator.pop(context);
                  CustomAlert.success(
                      context,
                      existingRemarks != null
                          ? 'Remarks updated successfully'
                          : 'Remarks added successfully');
                  _refreshData();
                } else {
                  CustomAlert.error(
                      context, 'Failed !', 'Failed to save remarks');
                }
              } catch (e) {
                CustomAlert.error(context, 'Failed !', 'Error: $e');
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  List<dynamic> _filterStudents(List<dynamic> students) {
    if (_searchQuery.isEmpty) return students;
    return students.where((student) {
      final name = student['name']?.toString().toLowerCase() ?? '';
      final regNo = student['RegNo']?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || regNo.contains(query);
    }).toList();
  }

  List<dynamic> _sortStudents(List<dynamic> students) {
    if (_selectedView == 'Attendance') {
      students.sort((a, b) {
        final aPercentage = a['attendance']?['percentage']?.toDouble() ?? 0;
        final bPercentage = b['attendance']?['percentage']?.toDouble() ?? 0;
        return _sortAscending
            ? aPercentage.compareTo(bPercentage)
            : bPercentage.compareTo(aPercentage);
      });
    } else if (_selectedView == 'Task') {
      students.sort((a, b) {
        final aPercentage = a['task']?['percentage']?.toDouble() ?? 0;
        final bPercentage = b['task']?['percentage']?.toDouble() ?? 0;
        return _sortAscending
            ? aPercentage.compareTo(bPercentage)
            : bPercentage.compareTo(aPercentage);
      });
    } else if (_selectedView == 'Exam') {
      students.sort((a, b) {
        final aExam = a['${_selectedExamType}_Exam'];
        final bExam = b['${_selectedExamType}_Exam'];
        final aPercentage = aExam?['percentage']?.toDouble() ?? 0;
        final bPercentage = bExam?['percentage']?.toDouble() ?? 0;
        return _sortAscending
            ? aPercentage.compareTo(bPercentage)
            : bPercentage.compareTo(aPercentage);
      });
    }
    return students;
  }

  Color _getAttendanceColor(double? percentage) {
    if (percentage == null) return cardBackground;
    return percentage < 75 ? dangerColor.withOpacity(0.1) : cardBackground;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FutureBuilder<Map<String, dynamic>>(
              future: _sectionData,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        snapshot.data!['Section Name'] ?? 'Section Info',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        snapshot.data!['Course Name'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  );
                }
                return Text(
                  'Section Info',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ],
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: primaryColor,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _sectionData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildSkeletonLoader();
            } else if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            } else if (!snapshot.hasData ||
                snapshot.data!['students'] == null) {
              return _buildEmptyState();
            }

            final sectionData = snapshot.data!;
            List<dynamic> students = _filterStudents(sectionData['students']);
            students = _sortStudents(students);

            return SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // View Type Selector
                  _buildViewTypeSelector(),
                  SizedBox(height: 16),

                  // Search Field
                  _buildSearchField(),
                  SizedBox(height: 16),

                  // Exam Type Selector (only for Exam view)
                  if (_selectedView == 'Exam') ...[
                    _buildExamTypeSelector(),
                    SizedBox(height: 16),
                  ],

                  // Sort Button (for Attendance, Task, Exam views)
                  if (_selectedView != 'Basic Info' &&
                      _selectedView != 'Remarks') ...[
                    _buildSortButton(),
                    SizedBox(height: 8),
                  ],

                  // Data Table
                  if (students.isEmpty)
                    _buildNoStudentsFound()
                  else
                    SingleChildScrollView(
                      scrollDirection: _selectedView == 'Remarks'
                          ? Axis.vertical
                          : Axis.horizontal,
                      child: _buildDataTable(sectionData, students),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildViewTypeSelector() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedView,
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
          items: ['Basic Info', 'Attendance', 'Task', 'Exam', 'Remarks']
              .map((String value) {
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
              _selectedView = newValue!;
              _sortAscending = true; // Reset sort on view change
            });
          },
        ),
      ),
    );
  }

  Widget _buildExamTypeSelector() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedExamType,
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
          items: ['Mid', 'Final'].map((String value) {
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
              _selectedExamType = newValue!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildSortButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: InkWell(
        onTap: () {
          setState(() {
            _sortAscending = !_sortAscending;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: primaryColor.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _sortAscending ? Bootstrap.sort_up : Bootstrap.sort_down,
                size: 16,
                color: primaryColor,
              ),
              SizedBox(width: 6),
              Text(
                _sortAscending ? 'Low to High' : 'High to Low',
                style: TextStyle(
                  fontSize: 12,
                  color: primaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      decoration: InputDecoration(
        filled: true,
        fillColor: cardBackground,
        prefixIcon: Icon(Icons.search, color: textSecondary),
        hintText: 'Search by name or registration number',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
    );
  }

  Widget _buildDataTable(
      Map<String, dynamic> sectionData, List<dynamic> students) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Table(
        columnWidths: _getColumnWidths(),
        border: TableBorder(
          horizontalInside: BorderSide(color: Colors.grey.shade200),
          verticalInside: _selectedView == 'Remarks'
              ? BorderSide.none
              : BorderSide(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          // Header Row
          TableRow(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            children: _buildTableHeader(),
          ),
          // Data Rows
          ...students.map((student) {
            return TableRow(
              decoration: BoxDecoration(
                color: _selectedView == 'Attendance'
                    ? _getAttendanceColor(
                        student['attendance']?['percentage']?.toDouble())
                    : cardBackground,
              ),
              children: _buildTableRow(student),
            );
          }).toList(),
        ],
      ),
    );
  }

  Map<int, TableColumnWidth> _getColumnWidths() {
    switch (_selectedView) {
      case 'Basic Info':
        return {
          0: FixedColumnWidth(studentInfoWidth),
          1: FixedColumnWidth(dataColumnWidth * 2),
          2: FixedColumnWidth(actionColumnWidth),
        };
      case 'Attendance':
        return {
          0: FixedColumnWidth(studentInfoWidth),
          1: FixedColumnWidth(dataColumnWidth),
          2: FixedColumnWidth(dataColumnWidth),
          3: FixedColumnWidth(dataColumnWidth),
          4: FixedColumnWidth(dataColumnWidth),
          5: FixedColumnWidth(actionColumnWidth),
        };
      case 'Task':
        return {
          0: FixedColumnWidth(studentInfoWidth),
          1: FixedColumnWidth(dataColumnWidth),
          2: FixedColumnWidth(dataColumnWidth),
          3: FixedColumnWidth(dataColumnWidth),
          4: FixedColumnWidth(dataColumnWidth),
          5: FixedColumnWidth(actionColumnWidth),
        };
      case 'Exam':
        return {
          0: FixedColumnWidth(studentInfoWidth),
          1: FixedColumnWidth(dataColumnWidth),
          2: FixedColumnWidth(dataColumnWidth),
          3: FixedColumnWidth(dataColumnWidth),
        };
      case 'Remarks':
        return {
          0: FixedColumnWidth(studentInfoWidth),
          1: FlexColumnWidth(),
          2: FixedColumnWidth(120),
        };
      default:
        return {};
    }
  }

  List<Widget> _buildTableHeader() {
    switch (_selectedView) {
      case 'Basic Info':
        return [
          _buildHeaderCell('Student Info'),
          _buildHeaderCell('Academic Info'),
          _buildHeaderCell('Details'),
        ];
      case 'Attendance':
        return [
          _buildHeaderCell('Student'),
          _buildHeaderCell('Total'),
          _buildHeaderCell('Present'),
          _buildHeaderCell('Absent'),
          _buildHeaderCell('Percentage'),
          _buildHeaderCell('Details'),
        ];
      case 'Task':
        return [
          _buildHeaderCell('Student'),
          _buildHeaderCell('Tasks'),
          _buildHeaderCell('Points'),
          _buildHeaderCell('Obtained'),
          _buildHeaderCell('Percentage'),
          _buildHeaderCell('Details'),
        ];
      case 'Exam':
        return [
          _buildHeaderCell('Student'),
          _buildHeaderCell('Total Marks'),
          _buildHeaderCell('Obtained'),
          _buildHeaderCell('Percentage'),
        ];
      case 'Remarks':
        return [
          _buildHeaderCell('Student'),
          _buildHeaderCell('Remarks'),
          _buildHeaderCell('Actions'),
        ];
      default:
        return [];
    }
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  List<Widget> _buildTableRow(Map<String, dynamic> student) {
    switch (_selectedView) {
      case 'Basic Info':
        return [
          _buildStudentInfoCell(student, showImage: true),
          _buildAcademicInfoCell(student),
          _buildActionCell('Info', student),
        ];
      case 'Attendance':
        final attendance = student['attendance'] ?? {};
        final percentage = attendance['percentage']?.toDouble();
        return [
          _buildStudentInfoCell(student),
          _buildDataCell(
              attendance['total_classes_conducted']?.toString() ?? '0'),
          _buildDataCell(attendance['total_present']?.toString() ?? '0'),
          _buildDataCell(attendance['total_absent']?.toString() ?? '0'),
          _buildPercentageCell(percentage),
          _buildActionCell('Attendance', student),
        ];
      case 'Task':
        final task = student['task'] ?? {};
        final percentage = task['percentage']?.toDouble();
        return [
          _buildStudentInfoCell(student),
          _buildDataCell(task['total_tasks_conducted']?.toString() ?? '0'),
          _buildDataCell(task['total_points']?.toString() ?? '0'),
          _buildDataCell(task['total_marks_obtained']?.toString() ?? '0'),
          _buildPercentageCell(percentage),
          _buildActionCell('Task', student),
        ];
      case 'Exam':
        final examData = student['${_selectedExamType}_Exam'];
        if (examData == null) {
          return [
            _buildStudentInfoCell(student),
            _buildDataCell('No Exam'),
            _buildDataCell('-'),
            _buildDataCell('-'),
          ];
        }
        final percentage = examData['percentage']?.toDouble();
        return [
          _buildStudentInfoCell(student),
          _buildDataCell(examData['solid_marks']?.toString() ?? '0'),
          _buildDataCell(examData['solid_equivalent']?.toString() ?? '0'),
          _buildPercentageCell(percentage),
        ];
      case 'Remarks':
        final remarks = student['remarks']?.toString();
        return [
          _buildStudentInfoCell(student),
          _buildRemarksCell(remarks),
          _buildRemarksActionCell(student['student_id'], remarks),
        ];
      default:
        return [];
    }
  }

  Widget _buildStudentInfoCell(Map<String, dynamic> student,
      {bool showImage = false}) {
    return Padding(
      padding: EdgeInsets.all(4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showImage) ...[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade200,
                image: student['Image'] != null
                    ? DecorationImage(
                        image: NetworkImage(student['Image']),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: student['Image'] == null
                  ? Icon(Icons.person, size: 20, color: Colors.grey.shade400)
                  : null,
            ),
            SizedBox(height: 4),
          ],
          Text(
            student['RegNo'] ?? 'N/A',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            student['name'] ?? 'N/A',
            style: TextStyle(
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAcademicInfoCell(Map<String, dynamic> student) {
    return Padding(
      padding: EdgeInsets.all(4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            student['Section'] ?? 'N/A',
            style: TextStyle(
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2),
          Text(
            student['Program'] ?? 'N/A',
            style: TextStyle(
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2),
          Text(
            'CGPA: ${student['CGPA'] ?? 'N/A'}',
            style: TextStyle(
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Padding(
      padding: EdgeInsets.all(4),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildPercentageCell(double? percentage) {
    return Padding(
      padding: EdgeInsets.all(4),
      child: Center(
        child: Text(
          percentage != null ? '${percentage.toStringAsFixed(1)}%' : '0%',
          style: TextStyle(
            fontSize: 11,
            color: _selectedView == 'Attendance' && (percentage ?? 0) < 75
                ? dangerColor
                : textPrimary,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildRemarksCell(String? remarks) {
    return Padding(
      padding: EdgeInsets.all(8),
      child: Text(
        remarks ?? 'No remarks added',
        style: TextStyle(
          fontSize: 11,
          color: remarks == null ? textSecondary : textPrimary,
        ),
      ),
    );
  }

  Widget _buildRemarksActionCell(int studentId, String? remarks) {
    return Padding(
      padding: EdgeInsets.all(4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () => _showAddEditRemarksDialog(studentId, remarks),
            style: ElevatedButton.styleFrom(
              backgroundColor: remarks == null ? successColor : primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              minimumSize: Size(0, 0),
            ),
            child: Text(
              remarks == null ? 'Add' : 'Edit',
              style: TextStyle(fontSize: 11),
            ),
          ),
          if (remarks != null) ...[
            SizedBox(width: 4),
            ElevatedButton(
              onPressed: () => _deleteRemarks(studentId),
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                minimumSize: Size(0, 0),
              ),
              child: Text(
                'Delete',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionCell(String? type, Map<String, dynamic> student) {
    int studentId = int.parse(student['student_id'].toString());

    final String name = student['name'] ?? '';
    final String regNo = student['RegNo'] ?? '';
    final String section = student['Section'] ?? '';
    final String guardian = student['Guardian'] ?? '';
    final String cgpa = student['CGPA'] ?? '';
    return Padding(
      padding: EdgeInsets.all(4),
      child: Center(
        child: ElevatedButton(
          onPressed: () {
            if (type == 'Attendance') {
              final Map<String, dynamic> courseData = {
                'teacher_offered_course_id':
                    widget.teacherOfferedCourseId.toString(),
                'course_name': 'Course',
              };
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => TeacherAttendanceDetailScreen(
                            courseData: courseData,
                            student_id: studentId,
                          )));
            } else if (type == 'Task') {
              // Navigator.push(context, MaterialPageRoute(builder: (context)=>ParentAttendanceOverviewScreen(
              //
              // ));
            } else if (type == 'Info') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => Section_InfoStudentTranscriptScreen(
                            studentId: studentId,
                            name: name,
                            regNo: regNo,
                            section: section,
                            guardian: guardian,
                            cgpa: cgpa,
                          )));
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            minimumSize: Size(0, 0),
          ),
          child: Text(
            'View',
            style: TextStyle(fontSize: 11),
          ),
        ),
      ),
    );
  }

  Widget _buildNoStudentsFound() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(
            Bootstrap.people,
            size: 48,
            color: textSecondary.withOpacity(0.5),
          ),
          SizedBox(height: 16),
          Text(
            'No students found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'No students match your search criteria',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
            textAlign: TextAlign.center,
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
              'Failed to load section data',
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
              'No section data available',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'There is no data to display for this section',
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
          // View type selector skeleton
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          SizedBox(height: 16),

          // Search field skeleton
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          SizedBox(height: 16),

          // Table skeleton
          Container(
            height: 300,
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