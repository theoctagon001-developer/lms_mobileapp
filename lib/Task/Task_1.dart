// import 'dart:convert';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import '../api/ApiConfig.dart';
//
// const Color filledSeatColor = Color(0xFFE57373);
// const Color emptySeatColor = Color(0xFFE0E0E0);
// const Color selectedSeatColor = Color(0xFF64B5F6);
// const Color seatBorderColor = Color(0xFFB0BEC5);
// const Color seatTextColor = Color(0xFF455A64);
// const Color teacherPrimary = Color(0xFF5C6BC0);
// const Color primaryColor = Color(0xFF4361EE);
// const Color textPrimary = Color(0xFF212529);
// const Color textSecondary = Color(0xFF6C757D);
// const Color cardBackground = Colors.white;
// const Color successColor = Color(0xFF28A745);
// const Color warningColor = Color(0xFFFFC107);
// const Color dangerColor = Color(0xFFDC3545);
//
// class Task1 extends StatefulWidget {
//   const Task1({super.key});
//
//   @override
//   State<Task1> createState() => _Task1State();
// }
//
// class _Task1State extends State<Task1> {
//   late Future<List<dynamic>> sameer;
//
//   @override
//   void initState() {
//     super.initState();
//     sameer = _fetchSeatingData();
//   }
//
//   Future<List<dynamic>> _fetchSeatingData() async {
//     final response = await http.get(
//       Uri.parse('${ApiConfig.apiBaseUrl}Dropdown/AllStudent'),
//     );
//     return json.decode(response.body) as List;
//   }
//
//   Widget _buildSubjectsTable(Future<List<dynamic>> subjectsFuture) {
//     return FutureBuilder<List<dynamic>>(
//       future: subjectsFuture,
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         } else if (snapshot.hasError) {
//           return Text('Error: ${snapshot.error}');
//         } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//           return const Text('No subjects found');
//         }
//         List<dynamic> subjects = snapshot.data!;
//
//         return DataTable(
//           columnSpacing: 12,
//           horizontalMargin: 5,
//           headingRowHeight: 40,
//           dataRowHeight: 40,
//           columns: const [
//             DataColumn(
//                 label: Text('Name',
//                     style: TextStyle(fontWeight: FontWeight.bold))),
//             DataColumn(
//                 label: Text('Name',
//                     style: TextStyle(fontWeight: FontWeight.bold))),
//             DataColumn(
//                 label:
//                     Text('Name', style: TextStyle(fontWeight: FontWeight.bold)),
//                 numeric: true),
//             DataColumn(
//                 label: Text('Name',
//                     style: TextStyle(fontWeight: FontWeight.bold))),
//           ],
//           rows: subjects.map<DataRow>((subject) {
//             return DataRow(
//               cells: [
//                 DataCell(
//                     Text(subject.toString(), style: const TextStyle(fontSize: 12))),
//                 DataCell(
//                     Text(subject.toString(), style: const TextStyle(fontSize: 12))),
//                 DataCell(
//                     Text(subject.toString(), style: const TextStyle(fontSize: 12))),
//                 DataCell(Text(subject.toString())),
//               ],
//             );
//           }).toList(),
//         );
//       },
//     );
//   }
//
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Seating Plan'),
//           ],
//         ),
//         backgroundColor: primaryColor,
//         foregroundColor: Colors.white,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             SingleChildScrollView(
//               child: _buildSubjectsTable(sameer),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:icons_plus/icons_plus.dart';
// class Task1 extends StatefulWidget {
//   const Task1({Key? key}) : super(key: key);
//
//   @override
//   State<Task1> createState() => _Task1State();
// }
//
// class _Task1State extends State<Task1> {
//   // API Configuration
//   final String _baseUrl = 'http://192.168.0.111:8000/api/';
//   final int _studentId = 1; // Hardcoded for this task
//
//   // Data variables
//   late Future<List<dynamic>> _coursesData;
//   List<dynamic> _filteredCourses = [];
//   String _searchQuery = '';
//   String? _selectedTeacher;
//
//   // Color Scheme
//   static const Color primaryColor = Color(0xFF4361EE);
//   static const Color activeColor = Color(0xFF4CC9F0);
//   static const Color textPrimary = Color(0xFF212529);
//   static const Color textSecondary = Color(0xFF6C757D);
//   static const Color cardBackground = Colors.white;
//
//   @override
//   void initState() {
//     super.initState();
//     _coursesData = _fetchCoursesData();
//   }
//
//   // Fetch courses data from API
//   Future<List<dynamic>> _fetchCoursesData() async {
//     try {
//       final response = await http.get(
//         Uri.parse('${_baseUrl}get?student_id=$_studentId'),
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body) as List<dynamic>;
//         _filteredCourses = data; // Initialize filtered list with all data
//         return data;
//       } else {
//         throw Exception('Failed to load courses data');
//       }
//     } catch (e) {
//       throw Exception('Error: $e');
//     }
//   }
//
//   // Refresh data
//   Future<void> _refreshData() async {
//     setState(() {
//       _coursesData = _fetchCoursesData();
//       _searchQuery = '';
//       _selectedTeacher = null;
//     });
//   }
//
//   // Get color based on course type
//   Color _getCourseTypeColor(String? type) {
//     switch (type?.toLowerCase()) {
//       case 'core':
//         return Color(0xFF6F42C1);
//       case 'elective':
//         return Color(0xFF20C997);
//       case 'lab':
//         return Color(0xFFFD7E14);
//       default:
//         return primaryColor;
//     }
//   }
//
//   // Filter courses based on search query and selected teacher
//   void _filterCourses() {
//     setState(() {
//       _coursesData.then((courses) {
//         _filteredCourses = courses.where((course) {
//           final courseMap = course as Map<String, dynamic>;
//           final matchesSearch = _searchQuery.isEmpty ||
//               courseMap['course_name']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
//               courseMap['course_code']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
//               courseMap['Type']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
//               courseMap['section']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
//               courseMap['program']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
//               courseMap['teacher_name']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true;
//
//           final matchesTeacher = _selectedTeacher == null ||
//               courseMap['teacher_name']?.toString() == _selectedTeacher;
//
//           return matchesSearch && matchesTeacher;
//         }).toList();
//       });
//     });
//   }
//
//   // Build course card widget
//   Widget _buildCourseCard(Map<String, dynamic> course) {
//     final isLab = (course['Is']?.toString() ?? '').toLowerCase() == 'lab';
//     final teacherImage = course['teacher_image']?.toString() ?? '';
//     final juniorImage = course['junior_image']?.toString() ?? '';
//
//     return Card(
//       margin: EdgeInsets.only(bottom: 12),
//       elevation: 1,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       color: cardBackground,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Course name and short form
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Text(
//                     course['course_name']?.toString() ?? 'Unnamed Course',
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: textPrimary,
//                     ),
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: _getCourseTypeColor(course['Type']?.toString()).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     course['Short Form']?.toString() ?? 'N/A',
//                     style: TextStyle(
//                       color: _getCourseTypeColor(course['Type']?.toString()),
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//
//             // Course details
//             SizedBox(height: 8),
//             Text(
//               '${course['course_code']?.toString() ?? 'N/A'} • '
//                   '${course['credit_hours']?.toString() ?? 'N/A'} Credit Hours • '
//                   '${course['section']?.toString() ?? 'N/A'}',
//               style: const TextStyle(
//                 color: textSecondary,
//                 fontSize: 13,
//               ),
//             ),
//
//             // Teacher information
//             SizedBox(height: 12),
//             Row(
//               children: [
//                 CircleAvatar(
//                   radius: 16,
//                   backgroundImage: teacherImage.isNotEmpty
//                       ? NetworkImage(teacherImage)
//                       : null,
//                   child: teacherImage.isEmpty
//                       ? Icon(Icons.person, size: 16)
//                       : null,
//                 ),
//                 SizedBox(width: 8),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       course['teacher_name']?.toString() ?? 'Unknown Teacher',
//                       style: const TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w500,
//                         color: textPrimary,
//                       ),
//                     ),
//                     Text(
//                       '${course['Type']?.toString() ?? 'N/A'} • '
//                           '${course['Is']?.toString() ?? 'N/A'}',
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//
//             // Lab instructor (if applicable)
//             if (isLab && course['junior_lecturer_name'] != null) ...[
//               SizedBox(height: 8),
//               Row(
//                 children: [
//                   CircleAvatar(
//                     radius: 16,
//                     backgroundImage: juniorImage.isNotEmpty
//                         ? NetworkImage(juniorImage)
//                         : null,
//                     child: juniorImage.isEmpty
//                         ? Icon(Icons.person, size: 16)
//                         : null,
//                   ),
//                   SizedBox(width: 8),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         course['junior_lecturer_name']?.toString() ?? 'Lab Instructor',
//                         style: TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                           color: textPrimary,
//                         ),
//                       ),
//                       Text(
//                         'Lab Instructor',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: textSecondary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//
//             // Program and remarks
//             SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: primaryColor.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     course['program']?.toString() ?? 'General Program',
//                     style: TextStyle(
//                       color: primaryColor,
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//
//             // Remarks section
//             SizedBox(height: 12),
//             Text(
//               'Remarks:',
//               style: TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//                 color: textPrimary,
//               ),
//             ),
//             SizedBox(height: 4),
//             Text(
//               course['remarks']?.toString()?.trim() ?? 'Not Added Yet',
//               style: TextStyle(
//                 fontSize: 12,
//                 color: textSecondary,
//               ),
//               softWrap: true,
//               overflow: TextOverflow.visible,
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
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text('Task'),
//         backgroundColor: primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: RefreshIndicator(
//         onRefresh: _refreshData,
//         color: primaryColor,
//         child: FutureBuilder<List<dynamic>>(
//           future: _coursesData,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return _buildSkeletonLoader();
//             }
//
//             if (snapshot.hasError) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Bootstrap.exclamation_triangle, size: 40, color: Colors.red),
//                     SizedBox(height: 16),
//                     Text('Failed to load courses', style: TextStyle(fontSize: 16, color: textPrimary)),
//                     SizedBox(height: 8),
//                     ElevatedButton(
//                       onPressed: _refreshData,
//                       style: ElevatedButton.styleFrom(
//                           backgroundColor: primaryColor,
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8)
//                           )
//                       ),
//                       child: const Text('Retry', style: TextStyle(color: Colors.white)),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             // Get unique teacher names for dropdown
//             final teachers = <String>{};
//             for (var course in snapshot.data!) {
//               final teacher = course['teacher_name']?.toString();
//               if (teacher != null) {
//                 teachers.add(teacher);
//               }
//             }
//             final teacherList = teachers.toList();
//             teacherList.sort();
//
//             return Column(
//                 children: [
//             // Search and filter section
//             Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//             children: [
//             // Search field
//             TextField(
//             decoration: InputDecoration(
//             hintText: 'Search courses...',
//             prefixIcon: Icon(Icons.search),
//             border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             ),),
//             onChanged: (value) {
//             setState(() {
//             _searchQuery = value;
//             _filterCourses();
//             });
//             },
//             ),
//
//             SizedBox(height: 12),
//
//             // Teacher filter dropdown
//             Container(
//             padding: EdgeInsets.symmetric(horizontal: 12),
//             decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(
//             color: Colors.grey.withOpacity(0.3),
//             ),
//             ),
//             child: DropdownButton<String>(
//             isExpanded: true,
//             value: _selectedTeacher,
//             hint: Text('Filter by teacher'),
//             icon: Icon(Bootstrap.chevron_down, size: 14),
//             items: [
//             DropdownMenuItem(
//             value: null,
//             child: Text('All Teachers'),
//             ),
//             ...teacherList.map((teacher) {
//             return DropdownMenuItem(
//             value: teacher,
//             child: Text(teacher),
//             );
//             }).toList(),
//             ],
//             onChanged: (value) {
//             setState(() {
//             _selectedTeacher = value;
//             _filterCourses();
//             });
//             },
//             ),
//             ),
//             ],
//             ),
//             ),
//
//             // Course list
//             Expanded(
//             child: _filteredCourses.isEmpty
//             ? Center(
//             child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//             Icon(Bootstrap.book, size: 40, color: textSecondary),
//             SizedBox(height: 8),
//             Text(
//             _searchQuery.isEmpty && _selectedTeacher == null
//             ? 'No courses available'
//                 : 'No matching courses found',
//             style: TextStyle(color: textSecondary),
//             ),
//             ],
//             ),
//             )
//                 : ListView.builder(
//             padding: EdgeInsets.symmetric(horizontal: 16),
//             itemCount: _filteredCourses.length,
//             itemBuilder: (context, index) {
//             final course = _filteredCourses[index] as Map<String, dynamic>;
//             return _buildCourseCard(course);
//             },
//             ),
//             ),
//             ],
//             );
//             },
//         ),
//       ),
//     );
//   }
//
//   // Skeleton loader for loading state
//   Widget _buildSkeletonLoader() {
//     return ListView.builder(
//       padding: EdgeInsets.all(16),
//       itemCount: 3,
//       itemBuilder: (context, index) {
//         return Padding(
//           padding: const EdgeInsets.only(bottom: 12),
//           child: Container(
//             height: 200,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';

import '../api/ApiConfig.dart';
class Task1 extends StatefulWidget {
  const Task1({Key? key}) : super(key: key);

  @override
  State<Task1> createState() => _Task1State();
}
class _Task1State extends State<Task1> {
  // API Configuration
  final String _baseUrl = 'http://192.168.0.111:8000/api/';
  final int _studentId = 1; // Hardcoded for this task

  // Data variables
  late Future<List<dynamic>> _coursesData;
  List<dynamic> _filteredCourses = [];
  String _searchQuery = '';
  String? _selectedTeacher;
  String _courseTypeFilter = 'All';
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color cardBackground = Colors.white;

  @override
  void initState() {
    super.initState();
    _coursesData = _fetchCoursesData();
  }

  // Fetch courses data from API
  Future<List<dynamic>> _fetchCoursesData() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.apiBaseUrl}get?student_id=$_studentId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List<dynamic>;
        _filteredCourses = data; // Initialize filtered list with all data
        return data;
      } else {
        throw Exception('Failed to load courses data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Refresh data
  Future<void> _refreshData() async {
    setState(() {
      _coursesData = _fetchCoursesData();
      _searchQuery = '';
      _selectedTeacher = null;
      _courseTypeFilter = 'All';
    });
  }

  // Get color based on course type
  Color _getCourseTypeColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'core':
        return Color(0xFF6F42C1);
      case 'elective':
        return Color(0xFF20C997);
      case 'lab':
        return Color(0xFFFD7E14);
      default:
        return primaryColor;
    }
  }

  // Filter courses based on search query, selected teacher and course type
  void _filterCourses() {
    setState(() {
      _coursesData.then((courses) {
        _filteredCourses = courses.where((course) {
          final courseMap = course as Map<String, dynamic>;

          // Search filter
          final matchesSearch = _searchQuery.isEmpty ||
              courseMap['course_name']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
              courseMap['course_code']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
              courseMap['Type']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
              courseMap['section']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
              courseMap['program']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
              courseMap['teacher_name']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) == true;

          // Teacher filter
          final matchesTeacher = _selectedTeacher == null ||
              courseMap['teacher_name']?.toString() == _selectedTeacher;

          // Course type filter
          final matchesType = _courseTypeFilter == 'All' ||
              courseMap['Is']?.toString().toLowerCase() == _courseTypeFilter.toLowerCase();

          return matchesSearch && matchesTeacher && matchesType;
        }).toList();
      });
    });
  }

  // Build course card widget
  Widget _buildCourseCard(Map<String, dynamic> course) {
    final isLab = (course['Is']?.toString() ?? '').toLowerCase() == 'lab';
    final teacherImage = course['teacher_image']?.toString() ?? '';
    final juniorImage = course['junior_image']?.toString() ?? '';

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Course name and short form
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    course['course_name']?.toString() ?? 'Unnamed Course',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCourseTypeColor(course['Type']?.toString()).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    course['Short Form']?.toString() ?? 'N/A',
                    style: TextStyle(
                      color: _getCourseTypeColor(course['Type']?.toString()),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            // Course details
            SizedBox(height: 8),
            Text(
              '${course['course_code']?.toString() ?? 'N/A'} • '
                  '${course['credit_hours']?.toString() ?? 'N/A'} Credit Hours • '
                  '${course['section']?.toString() ?? 'N/A'}',
              style: const TextStyle(
                color: textSecondary,
                fontSize: 13,
              ),
            ),

            // Teacher information
            SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: teacherImage.isNotEmpty
                      ? NetworkImage(teacherImage)
                      : null,
                  child: teacherImage.isEmpty
                      ? Icon(Icons.person, size: 16)
                      : null,
                ),
                SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course['teacher_name']?.toString() ?? 'Unknown Teacher',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      '${course['Type']?.toString() ?? 'N/A'} • '
                          '${course['Is']?.toString() ?? 'N/A'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Lab instructor (if applicable)
            if (isLab && course['junior_lecturer_name'] != null) ...[
              SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: juniorImage.isNotEmpty
                        ? NetworkImage(juniorImage)
                        : null,
                    child: juniorImage.isEmpty
                        ? Icon(Icons.person, size: 16)
                        : null,
                  ),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course['junior_lecturer_name']?.toString() ?? 'Lab Instructor',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textPrimary,
                        ),
                      ),
                      Text(
                        'Lab Instructor',
                        style: TextStyle(
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],

            // Program and remarks
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    course['program']?.toString() ?? 'General Program',
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            // Remarks section
            const SizedBox(height: 12),
            const Text(
              'Remarks:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              course['remarks']?.toString()?.trim() ?? 'Not Added Yet',
              style: const TextStyle(
                fontSize: 12,
                color: textSecondary,
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Task'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: primaryColor,
        child: FutureBuilder<List<dynamic>>(
          future: _coursesData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildSkeletonLoader();
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Bootstrap.exclamation_triangle, size: 40, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text('Failed to load courses', style: TextStyle(fontSize: 16, color: textPrimary)),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _refreshData,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)
                          )
                      ),
                      child: const Text('Retry', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            }

            // Get unique teacher names for dropdown
            final teachers = <String>{};
            for (var course in snapshot.data!) {
              final teacher = course['teacher_name']?.toString();
              if (teacher != null) {
                teachers.add(teacher);
              }
            }
            final teacherList = teachers.toList();
            teacherList.sort();

            return Column(
              children: [
                // Search and filter section
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search field
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Search courses...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                            _filterCourses();
                          });
                        },
                      ),

                      SizedBox(height: 12),

                      // Course type radio buttons
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Course Type',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Radio<String>(
                                      value: 'All',
                                      groupValue: _courseTypeFilter,
                                      onChanged: (value) {
                                        setState(() {
                                          _courseTypeFilter = value!;
                                          _filterCourses();
                                        });
                                      },
                                      activeColor: primaryColor,
                                    ),
                                    Text('All'),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Radio<String>(
                                      value: 'Theory',
                                      groupValue: _courseTypeFilter,
                                      onChanged: (value) {
                                        setState(() {
                                          _courseTypeFilter = value!;
                                          _filterCourses();
                                        });
                                      },
                                      activeColor: primaryColor,
                                    ),
                                    const Text('Theory'),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Radio<String>(
                                      value: 'Lab',
                                      groupValue: _courseTypeFilter,
                                      onChanged: (value) {
                                        setState(() {
                                          _courseTypeFilter = value!;
                                          _filterCourses();
                                        });
                                      },
                                      activeColor: primaryColor,
                                    ),
                                    const Text('Lab'),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Teacher filter dropdown
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Filter by Teacher',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                            DropdownButton<String>(
                              isExpanded: true,
                              value: _selectedTeacher,
                              underline: const SizedBox(),
                              icon: const Icon(Bootstrap.chevron_down, size: 14),
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('All Teachers'),
                                ),
                                ...teacherList.map((teacher) {
                                  return DropdownMenuItem(
                                    value: teacher,
                                    child: Text(
                                      teacher,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedTeacher = value;
                                  _filterCourses();
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredCourses.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Bootstrap.book, size: 40, color: textSecondary),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isEmpty && _selectedTeacher == null && _courseTypeFilter == 'All'
                              ? 'No courses available'
                              : 'No matching courses found',
                          style: const TextStyle(color: textSecondary),
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredCourses.length,
                    itemBuilder: (context, index) {
                      final course = _filteredCourses[index] as Map<String, dynamic>;
                      return _buildCourseCard(course);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Skeleton loader for loading state
  Widget _buildSkeletonLoader() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
    );
  }
}