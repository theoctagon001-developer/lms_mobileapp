// import 'dart:convert';
// import 'dart:io';
//
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:http/http.dart' as http;
// import 'package:icons_plus/icons_plus.dart';
// import 'package:lmsv2/alerts/custom_alerts.dart';
// import 'package:lmsv2/api/ApiConfig.dart';
// import 'package:open_filex/open_filex.dart';
// import 'package:path/path.dart' as path;
// import 'package:path_provider/path_provider.dart';
// import 'package:provider/provider.dart';
//
// import '../../file_view/offilne_view.dart';
// import '../../file_view/pdf_word_file_viewer.dart';
// import '../../provider/instructor_provider.dart';
//
// class JuniorCourseContent extends StatefulWidget {
//   const JuniorCourseContent({Key? key}) : super(key: key);
//
//   @override
//   _JuniorCourseContentState createState() => _JuniorCourseContentState();
// }
//
// class _JuniorCourseContentState extends State<JuniorCourseContent> {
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
//
//   Map<String, dynamic>? courseData;
//   bool isLoading = true;
//   String? selectedCourse;
//   int? selectedWeek;
//   int? providerWeek;
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
//       GlobalKey<RefreshIndicatorState>();
//   late final String teacherId;
//   final Map<String, bool> _expandedNotes = {};
//
//   @override
//   void initState() {
//     final instructor =
//         Provider.of<InstructorProvider>(context, listen: false).instructor;
//     teacherId = instructor!.id.toString();
//     providerWeek = instructor.week;
//     super.initState();
//     fetchCourseContent();
//   }
//
//   Future<void> fetchCourseContent() async {
//     setState(() {
//       isLoading = true;
//       courseData = null;
//       selectedCourse = null;
//       _expandedNotes.clear();
//     });
//
//     try {
//       final response = await http.get(
//         Uri.parse(
//             '${ApiConfig
//                 .apiBaseUrl}JuniorLec/get_course_content?teacher_id=$teacherId'),
//         headers: {'Content-Type': 'application/json'},
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data is Map &&
//             data['status'] == true &&
//             data['course_contents'] is Map) {
//           setState(() {
//             courseData = Map<String, dynamic>.from(data['course_contents']);
//             if (courseData != null && courseData!.isNotEmpty) {
//               selectedCourse = courseData!.keys.first;
//               if (providerWeek != null && providerWeek != 0) {
//                 selectedWeek = providerWeek;
//               }
//             }
//           });
//         } else {
//           throw Exception('No valid course content available');
//         }
//       } else {
//         throw Exception(
//             'Failed to load course content: ${response.statusCode}');
//       }
//     } catch (e) {
//       CustomAlert.error(
//           context, 'Error', 'Failed to load content: ${e.toString()}');
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   List<DropdownMenuItem<String>> getCourseDropdownItems() {
//     if (courseData == null || courseData!.isEmpty) return [];
//     return courseData!.keys.map((courseId) {
//       final courseList = courseData![courseId];
//       if (courseList is! List || courseList.isEmpty || courseList[0] is! Map) {
//         return DropdownMenuItem<String>(
//           value: courseId,
//           child: Text(
//             'Unknown Course',
//             style: TextStyle(color: textPrimary, fontSize: 14),
//           ),
//         );
//       }
//       final course = courseList[0];
//       return DropdownMenuItem<String>(
//         value: courseId,
//         child: Text(
//           course['course_name']?.toString() ?? 'Unknown Course',
//           style: TextStyle(color: textPrimary, fontSize: 14),
//         ),
//       );
//     }).toList();
//   }
//
//   List<int> getAvailableWeeks() {
//     List<int> contentWeeks = [];
//     if (selectedCourse != null &&
//         courseData != null &&
//         courseData![selectedCourse] is List &&
//         courseData![selectedCourse].isNotEmpty &&
//         courseData![selectedCourse][0] is Map) {
//       final courseContent = courseData![selectedCourse][0]['course_content'];
//       if (courseContent is Map && courseContent.isNotEmpty) {
//         contentWeeks = courseContent.keys
//             .where(
//                 (weekStr) => weekStr is String && int.tryParse(weekStr) != null)
//             .map<int>((weekStr) => int.parse(weekStr))
//             .toList();
//       }
//     }
//
//     if (providerWeek != null &&
//         providerWeek != 0 &&
//         !contentWeeks.contains(providerWeek)) {
//       contentWeeks.add(providerWeek!);
//     }
//
//     contentWeeks.sort();
//     return contentWeeks;
//   }
//
//   List<dynamic> getCurrentWeekContent() {
//     if (selectedCourse == null || selectedWeek == null || courseData == null) {
//       return [];
//     }
//     final courseContent =
//         courseData![selectedCourse][0]['course_content'] ?? {};
//     return courseContent[selectedWeek.toString()] ?? [];
//   }
//
//   Widget _buildSectionButtons() {
//     if (selectedCourse == null ||
//         courseData == null ||
//         courseData![selectedCourse] is! List ||
//         courseData![selectedCourse].isEmpty ||
//         courseData![selectedCourse][0] is! Map) {
//       return SizedBox();
//     }
//
//     final sections = courseData![selectedCourse][0]['sections'];
//     if (sections is! List || sections.isEmpty) return SizedBox();
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Wrap(
//         spacing: 8,
//         runSpacing: 8,
//         children: sections.whereType<Map>().map((section) {
//           return ActionChip(
//             label: Text(
//               section['section_name']?.toString() ?? 'Section',
//               style: TextStyle(color: Colors.white, fontSize: 12),
//             ),
//             backgroundColor: primaryColor,
//             onPressed: () => _handleSectionClick(section),
//             elevation: 2,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(20),
//             ),
//           ).animate().fadeIn(delay: 100.ms).slideX(
//                 begin: -10,
//                 end: 0,
//                 duration: 300.ms,
//                 curve: Curves.easeOutQuad,
//               );
//         }).toList(),
//       ),
//     );
//   }
//
//   void _handleSectionClick(Map<dynamic, dynamic> section) {
//     // Navigation logic here
//   }
//
//   Widget _buildContentItem(dynamic item, BuildContext context) {
//     if (item is! Map) {
//       return Card(
//         elevation: 2,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: ListTile(
//           title: Text('Invalid content format',
//               style: TextStyle(color: textPrimary)),
//           leading: Icon(Icons.error_outline, color: dangerColor),
//         ),
//       );
//     }
//
//     final type = item['type']?.toString()?.toLowerCase() ?? 'unknown';
//     final title = item['title']?.toString() ?? 'Untitled';
//     final fileUrl = item['File']?.toString();
//     final isMCQs = type == 'quiz' && item['File'] is List;
//     final hasFile = fileUrl != null && fileUrl.isNotEmpty && !isMCQs;
//     final itemKey = '${title}_${selectedWeek}';
//
//     bool isDownloading = false;
//     double downloadProgress = 0;
//
//     final Map<String, Color> typeColors = {
//       'notes': Color(0xFF4285F4),
//       'assignment': successColor,
//       'quiz': isMCQs ? Color(0xFF673AB7) : warningColor,
//       'unknown': previousColor,
//     };
//
//     final displayType = isMCQs ? 'quiz (mcqs)' : type;
//     final Color typeColor = typeColors[displayType] ?? Colors.grey;
//     final Color borderColor = typeColor.withOpacity(0.2);
//     final Color badgeColor = typeColor.withOpacity(0.15);
//     final Color textColor = typeColor;
//
//     Future<String?> handleDownload() async {
//       try {
//         setState(() => isDownloading = true);
//         String? url = fileUrl;
//         String fileName = title;
//         Directory lmsDir = Directory('/storage/emulated/0/LMS');
//
//         if (!await lmsDir.exists()) {
//           await lmsDir.create(recursive: true);
//         }
//
//         String fileExtension = path.extension(fileUrl!);
//         if (!fileName.endsWith(fileExtension)) {
//           fileName += fileExtension;
//         }
//
//         String filePath = '${lmsDir.path}/$fileName';
//
//         Dio dio = Dio();
//         await dio.download(fileUrl!, filePath,
//             onReceiveProgress: (received, total) {
//           if (total != -1) {
//             setState(() => downloadProgress = received / total);
//           }
//         });
//         CustomAlert.success(
//             context, 'Download Complete \n File saved to $filePath');
//         return filePath;
//       } catch (e) {
//         CustomAlert.error(context, 'Download Failed', "Error: $e");
//         return null;
//       } finally {
//         setState(() => isDownloading = false);
//       }
//     }
//
//     Future<void> handleView() async {
//       if (isMCQs) {
//         _showQuizDialog(item['File']);
//         return;
//       }
//
//       if (!hasFile) return;
//
//       final extension = fileUrl.split('.').last;
//       if (extension == 'pdf') {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => PdfViewerScreen(fileUrl: fileUrl),
//           ),
//         );
//       } else {
//         await OpenFilex.open(fileUrl);
//       }
//     }
//
//     IconData _getIconForType(String type) {
//       switch (type) {
//         case 'notes':
//           return Icons.article_outlined;
//         case 'assignment':
//           return Icons.assignment_outlined;
//         case 'quiz':
//           return isMCQs
//               ? Icons.quiz_outlined
//               : Icons.assignment_turned_in_outlined;
//         default:
//           return Icons.insert_drive_file_outlined;
//       }
//     }
//
//     return StatefulBuilder(
//       builder: (context, setState) {
//         return Card(
//           elevation: 2,
//           margin: EdgeInsets.symmetric(vertical: 8),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Container(
//             decoration: BoxDecoration(
//               color: cardBackground,
//               borderRadius: BorderRadius.circular(12),
//               boxShadow: [
//                 BoxShadow(
//                   color: primaryColor.withOpacity(0.05),
//                   blurRadius: 10,
//                   spreadRadius: 2,
//                   offset: Offset(0, 4),
//                 ),
//               ],
//               border: Border.all(
//                 color: Colors.grey.shade100,
//                 width: 1,
//               ),
//             ),
//             child: Column(
//               children: [
//                 Padding(
//                   padding: EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             padding: EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               color: badgeColor,
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Icon(
//                               _getIconForType(type),
//                               size: 20,
//                               color: typeColor,
//                             ),
//                           ),
//                           SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               title,
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                                 color: textPrimary,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 12),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           if (hasFile || isMCQs)
//                             _buildActionButton(
//                               icon: Bootstrap.eye_fill,
//                               label: 'View',
//                               color: primaryColor,
//                               onPressed: handleView,
//                             ),
//                           if (hasFile && !isMCQs && !isDownloading)
//                             Padding(
//                               padding: EdgeInsets.only(left: 8),
//                               child: _buildActionButton(
//                                 icon: Bootstrap.download,
//                                 label: 'Download',
//                                 color: primaryColor,
//                                 onPressed: handleDownload,
//                               ),
//                             ),
//                           if (type == 'notes' &&
//                               item['topics'] is List &&
//                               (item['topics'] as List).isNotEmpty)
//                             Padding(
//                               padding: EdgeInsets.only(left: 8),
//                               child: _buildActionButton(
//                                 icon: _expandedNotes[itemKey] ?? false
//                                     ? Bootstrap.chevron_up
//                                     : Bootstrap.chevron_down,
//                                 label: _expandedNotes[itemKey] ?? false
//                                     ? 'Hide'
//                                     : 'View',
//                                 color: primaryColor,
//                                 onPressed: () {
//                                   setState(() {
//                                     _expandedNotes[itemKey] =
//                                         !(_expandedNotes[itemKey] ?? false);
//                                   });
//                                 },
//                               ),
//                             ),
//                         ],
//                       ),
//                       if (isDownloading)
//                         Padding(
//                           padding: EdgeInsets.only(top: 12),
//                           child: LinearProgressIndicator(
//                             value: downloadProgress,
//                             backgroundColor: Colors.grey[200],
//                             valueColor:
//                                 AlwaysStoppedAnimation<Color>(primaryColor),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//                 if (_expandedNotes[itemKey] ??
//                     false && type == 'notes' && item['topics'] is List)
//                   Padding(
//                     padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Divider(height: 1, color: Colors.grey.shade200),
//                         SizedBox(height: 12),
//                         ...(item['topics'] as List)
//                             .whereType<Map>()
//                             .map((topic) {
//                           return Padding(
//                             padding: EdgeInsets.symmetric(vertical: 4),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   Icons.circle,
//                                   size: 8,
//                                   color: typeColor,
//                                 ),
//                                 SizedBox(width: 8),
//                                 Expanded(
//                                   child: Text(
//                                     topic['topic_name']?.toString() ??
//                                         'Untitled topic',
//                                     style: TextStyle(
//                                       fontSize: 14,
//                                       color: textPrimary,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         }),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ).animate().fadeIn(delay: 100.ms).slideY(
//               begin: 0.1,
//               end: 0,
//               duration: 300.ms,
//               curve: Curves.easeOutQuad,
//             );
//       },
//     );
//   }
//
//   Widget _buildActionButton({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required VoidCallback onPressed,
//   }) {
//     return TextButton(
//       onPressed: onPressed,
//       style: TextButton.styleFrom(
//         padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//         backgroundColor: color.withOpacity(0.1),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(8),
//           side: BorderSide(
//             color: color.withOpacity(0.3),
//           ),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 16, color: color),
//           SizedBox(width: 6),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 12,
//               color: color,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showQuizDialog(List<dynamic>? questions) {
//     if (questions == null || questions.isEmpty) {
//       CustomAlert.warning(
//           context, 'No Questions \n No quiz questions available');
//       return;
//     }
//
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('Quiz Questions',
//                   style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: primaryColor)),
//               SizedBox(height: 16),
//               SizedBox(
//                 height: MediaQuery.of(context).size.height * 0.6,
//                 width: MediaQuery.of(context).size.width * 0.8,
//                 child: ListView.separated(
//                   itemCount: questions.length,
//                   separatorBuilder: (context, index) =>
//                       Divider(color: textSecondary.withOpacity(0.2)),
//                   itemBuilder: (context, index) {
//                     final question = questions[index];
//                     if (question is! Map) {
//                       return ListTile(
//                         title: Text('Invalid question format',
//                             style: TextStyle(color: textPrimary)),
//                       );
//                     }
//                     return Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                               'Q${question['Question NO']?.toString() ?? '?'}: ${question['Question']?.toString() ?? 'No question text'}',
//                               style: TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   color: textPrimary)),
//                           SizedBox(height: 8),
//                           _buildOption(1, question['Option 1']),
//                           _buildOption(2, question['Option 2']),
//                           _buildOption(3, question['Option 3']),
//                           _buildOption(4, question['Option 4']),
//                           SizedBox(height: 8),
//                           Text(
//                               'Answer: ${question['Answer']?.toString() ?? 'Unknown'}',
//                               style: TextStyle(
//                                   color: successColor,
//                                   fontWeight: FontWeight.bold)),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ),
//               SizedBox(height: 16),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton(
//                   style: TextButton.styleFrom(foregroundColor: primaryColor),
//                   onPressed: () => Navigator.pop(context),
//                   child: Text('Close'),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOption(int number, dynamic option) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 2.0),
//       child: Row(
//         children: [
//           Text('$number. ', style: TextStyle(color: textPrimary)),
//           Expanded(
//               child: Text(option?.toString() ?? 'N/A',
//                   style: TextStyle(color: textPrimary))),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSkeletonLoader() {
//     return ListView(
//       padding: EdgeInsets.all(16),
//       children: List.generate(
//           3,
//           (index) => Padding(
//                 padding: EdgeInsets.only(bottom: 16),
//                 child: Container(
//                   height: 150,
//                   decoration: BoxDecoration(
//                     color: cardBackground,
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 6,
//                         offset: Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                 ),
//               )),
//     );
//   }
//
//   Widget _buildErrorState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.error_outline, size: 48, color: dangerColor),
//           SizedBox(height: 16),
//           Text('Failed to load content',
//               style: TextStyle(fontSize: 16, color: textPrimary)),
//           SizedBox(height: 16),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: primaryColor,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8)),
//             ),
//             onPressed: fetchCourseContent,
//             child: Text('Retry', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.folder_open, size: 48, color: textSecondary),
//           SizedBox(height: 16),
//           Text('No course content available',
//               style: TextStyle(fontSize: 16, color: textSecondary)),
//           SizedBox(height: 8),
//           Text('Pull down to refresh', style: TextStyle(color: textSecondary)),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: lightBackground,
//       appBar: AppBar(
//         title: Text('Course Content',
//             style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white)),
//         backgroundColor: primaryColor,
//         elevation: 0,
//         centerTitle: true,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: RefreshIndicator(
//         key: _refreshIndicatorKey,
//         onRefresh: fetchCourseContent,
//         color: primaryColor,
//         child: isLoading
//             ? _buildSkeletonLoader()
//             : courseData == null || courseData!.isEmpty
//                 ? _buildEmptyState()
//                 : SingleChildScrollView(
//                     physics: AlwaysScrollableScrollPhysics(),
//                     padding: EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Course Dropdown
//                         Container(
//                           padding: EdgeInsets.symmetric(horizontal: 12),
//                           decoration: BoxDecoration(
//                             color: cardBackground,
//                             borderRadius: BorderRadius.circular(12),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.05),
//                                 blurRadius: 6,
//                                 offset: Offset(0, 2),
//                               ),
//                             ],
//                           ),
//                           child: DropdownButton<String>(
//                             value: selectedCourse,
//                             items: getCourseDropdownItems(),
//                             onChanged: (value) {
//                               setState(() {
//                                 selectedCourse = value;
//                                 selectedWeek = providerWeek;
//                               });
//                             },
//                             isExpanded: true,
//                             underline: SizedBox(),
//                             icon: Icon(Icons.arrow_drop_down),
//                             style: TextStyle(color: textPrimary),
//                             dropdownColor: cardBackground,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         SizedBox(height: 16),
//
//                         // Sections
//                         _buildSectionButtons(),
//                         SizedBox(height: 16),
//
//                         // Week Dropdown
//                         if (selectedCourse != null)
//                           Container(
//                             padding: EdgeInsets.symmetric(horizontal: 12),
//                             decoration: BoxDecoration(
//                               color: cardBackground,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.05),
//                                   blurRadius: 6,
//                                   offset: Offset(0, 2),
//                                 ),
//                               ],
//                             ),
//                             child: DropdownButton<int>(
//                               value: selectedWeek,
//                               items: getAvailableWeeks().map((week) {
//                                 return DropdownMenuItem<int>(
//                                   value: week,
//                                   child: Text('Week $week',
//                                       style: TextStyle(color: textPrimary)),
//                                 );
//                               }).toList(),
//                               onChanged: (value) {
//                                 setState(() => selectedWeek = value);
//                               },
//                               isExpanded: true,
//                               underline: SizedBox(),
//                               icon: Icon(Icons.arrow_drop_down),
//                               style: TextStyle(color: textPrimary),
//                               dropdownColor: cardBackground,
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                         SizedBox(height: 20),
//
//                         // Content List
//                         if (selectedWeek != null)
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('Week $selectedWeek Content',
//                                   style: TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                       color: textPrimary)),
//                               SizedBox(height: 12),
//                               if (getCurrentWeekContent().isEmpty)
//                                 Padding(
//                                   padding: const EdgeInsets.all(8.0),
//                                   child: Text(
//                                       'No content available for this week',
//                                       style: TextStyle(color: textSecondary)),
//                                 ),
//                               ...getCurrentWeekContent().map((content) =>
//                                   _buildContentItem(content, context)),
//                             ],
//                           ),
//                       ],
//                     ),
//                   ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/alerts/custom_alerts.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../file_view/offilne_view.dart';
import '../../file_view/pdf_word_file_viewer.dart';
import '../../provider/instructor_provider.dart';

class JuniorCourseContent extends StatefulWidget {
  const JuniorCourseContent({Key? key}) : super(key: key);

  @override
  _JuniorCourseContentState createState() => _JuniorCourseContentState();
}

class _JuniorCourseContentState extends State<JuniorCourseContent> {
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

  Map<String, dynamic>? courseData;
  bool isLoading = true;
  String? selectedCourse;
  int? selectedWeek;
  int? providerWeek;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
  GlobalKey<RefreshIndicatorState>();
  late final String teacherId;
  final Map<String, bool> _expandedNotes = {};

  @override
  void initState() {
    final instructor =
        Provider.of<InstructorProvider>(context, listen: false).instructor;
    teacherId = instructor?.id?.toString() ?? '';
    providerWeek = instructor?.week;
    super.initState();
    fetchCourseContent();
  }

  Future<void> fetchCourseContent() async {
    setState(() {
      isLoading = true;
      courseData = null;
      selectedCourse = null;
      selectedWeek = null;
      _expandedNotes.clear();
    });

    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}JuniorLec/get_course_content?teacher_id=$teacherId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map && data['status'] == true && data['course_contents'] is Map) {
          setState(() {
            courseData = Map<String, dynamic>.from(data['course_contents']);
            if (courseData != null && courseData!.isNotEmpty) {
              selectedCourse = courseData!.keys.first;
              // Set initial week to provider week if available, otherwise 1
              selectedWeek = providerWeek != null && providerWeek! > 0
                  ? providerWeek
                  : 1;
            }
          });
        } else {
          throw Exception('No valid course content available');
        }
      } else {
        throw Exception('Failed to load course content: ${response.statusCode}');
      }
    } catch (e) {
      CustomAlert.error(context, 'Error', 'Failed to load content: ${e.toString()}');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<DropdownMenuItem<String>> getCourseDropdownItems() {
    if (courseData == null || courseData!.isEmpty) return [];

    return courseData!.entries.map((entry) {
      final courseId = entry.key;
      final courseList = entry.value;

      // Handle cases where course data might be malformed
      if (courseList is! List || courseList.isEmpty || courseList[0] is! Map) {
        return DropdownMenuItem<String>(
          value: courseId,
          child: Text(
            'Course $courseId',
            style: TextStyle(color: textPrimary, fontSize: 14),
          ),
        );
      }

      final course = courseList[0];
      return DropdownMenuItem<String>(
        value: courseId,
        child: Text(
          course['course_name']?.toString() ?? 'Course $courseId',
          style: TextStyle(color: textPrimary, fontSize: 14),
        ),
      );
    }).toList();
  }

  List<DropdownMenuItem<int>> getWeekDropdownItems() {
    return List.generate(16, (index) {
      final week = index + 1;
      return DropdownMenuItem<int>(
        value: week,
        child: Text('Week $week', style: TextStyle(color: textPrimary)),
      );
    });
  }

  List<dynamic> getCurrentWeekContent() {
    if (selectedCourse == null || selectedWeek == null || courseData == null) {
      return [];
    }

    try {
      final courseList = courseData![selectedCourse];
      if (courseList is! List || courseList.isEmpty || courseList[0] is! Map) {
        return [];
      }

      final course = courseList[0];
      final courseContent = course['course_content'];
      if (courseContent is! Map) return [];

      final weekContent = courseContent[selectedWeek.toString()];
      if (weekContent is! List) return [];

      return weekContent;
    } catch (e) {
      return [];
    }
  }

  Widget _buildContentItem(dynamic item, BuildContext context) {
    if (item is! Map) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          title: Text('Invalid content format',
              style: TextStyle(color: textPrimary)),
          leading: Icon(Icons.error_outline, color: dangerColor),
        ),
      );
    }

    final type = item['type']?.toString()?.toLowerCase() ?? 'unknown';
    final title = item['title']?.toString() ?? 'Untitled';
    final fileUrl = item['File']?.toString();
    final isMCQs = type == 'quiz' && item['File'] is List;
    final hasFile = fileUrl != null && fileUrl.isNotEmpty && !isMCQs;
    final itemKey = '${title}_${selectedWeek}';

    bool isDownloading = false;
    double downloadProgress = 0;

    final Map<String, Color> typeColors = {
      'notes': Color(0xFF4285F4),
      'assignment': successColor,
      'quiz': isMCQs ? Color(0xFF673AB7) : warningColor,
      'unknown': previousColor,
    };

    final displayType = isMCQs ? 'quiz (mcqs)' : type;
    final Color typeColor = typeColors[displayType] ?? Colors.grey;
    final Color borderColor = typeColor.withOpacity(0.2);
    final Color badgeColor = typeColor.withOpacity(0.15);
    final Color textColor = typeColor;

    Future<String?> handleDownload() async {
      try {
        setState(() => isDownloading = true);
        String? url = fileUrl;
        String fileName = title;
        Directory lmsDir = Directory('/storage/emulated/0/LMS');

        if (!await lmsDir.exists()) {
          await lmsDir.create(recursive: true);
        }

        String fileExtension = path.extension(fileUrl!);
        if (!fileName.endsWith(fileExtension)) {
          fileName += fileExtension;
        }

        String filePath = '${lmsDir.path}/$fileName';

        Dio dio = Dio();
        await dio.download(fileUrl!, filePath,
            onReceiveProgress: (received, total) {
              if (total != -1) {
                setState(() => downloadProgress = received / total);
              }
            });
        CustomAlert.success(
            context, 'Download Complete \n File saved to $filePath');
        return filePath;
      } catch (e) {
        CustomAlert.error(context, 'Download Failed', "Error: $e");
        return null;
      } finally {
        setState(() => isDownloading = false);
      }
    }

    Future<void> handleView() async {
      if (isMCQs) {
        _showQuizDialog(item['File']);
        return;
      }

      if (!hasFile) return;

      final extension = fileUrl!.split('.').last.toLowerCase();
      if (extension == 'pdf') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PdfViewerScreen(fileUrl: fileUrl),
          ),
        );
      } else {
        await OpenFilex.open(fileUrl);
      }
    }

    IconData _getIconForType(String type) {
      switch (type) {
        case 'notes':
          return Icons.article_outlined;
        case 'assignment':
          return Icons.assignment_outlined;
        case 'quiz':
          return isMCQs
              ? Icons.quiz_outlined
              : Icons.assignment_turned_in_outlined;
        default:
          return Icons.insert_drive_file_outlined;
      }
    }

    return StatefulBuilder(
      builder: (context, setState) {
        return Card(
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: cardBackground,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.05),
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: Colors.grey.shade100,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getIconForType(type),
                              size: 20,
                              color: typeColor,
                            ),
                          ),
                          SizedBox(width: 12),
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
                        ],
                      ),
                      SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (hasFile || isMCQs)
                            _buildActionButton(
                              icon: Bootstrap.eye_fill,
                              label: 'View',
                              color: primaryColor,
                              onPressed: handleView,
                            ),
                          if (hasFile && !isMCQs && !isDownloading)
                            Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: _buildActionButton(
                                icon: Bootstrap.download,
                                label: 'Download',
                                color: primaryColor,
                                onPressed: handleDownload,
                              ),
                            ),
                          if (type == 'notes' &&
                              item['topics'] is List &&
                              (item['topics'] as List).isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: _buildActionButton(
                                icon: _expandedNotes[itemKey] ?? false
                                    ? Bootstrap.chevron_up
                                    : Bootstrap.chevron_down,
                                label: _expandedNotes[itemKey] ?? false
                                    ? 'Hide'
                                    : 'View',
                                color: primaryColor,
                                onPressed: () {
                                  setState(() {
                                    _expandedNotes[itemKey] =
                                    !(_expandedNotes[itemKey] ?? false);
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                      if (isDownloading)
                        Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: LinearProgressIndicator(
                            value: downloadProgress,
                            backgroundColor: Colors.grey[200],
                            valueColor:
                            AlwaysStoppedAnimation<Color>(primaryColor),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_expandedNotes[itemKey] ??
                    false && type == 'notes' && item['topics'] is List)
                  Padding(
                    padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(height: 1, color: Colors.grey.shade200),
                        SizedBox(height: 12),
                        ...(item['topics'] as List)
                            .whereType<Map>()
                            .map((topic) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: typeColor,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    topic['topic_name']?.toString() ??
                                        'Untitled topic',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 100.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 300.ms,
          curve: Curves.easeOutQuad,
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        backgroundColor: color.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: color.withOpacity(0.3),
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showQuizDialog(List<dynamic>? questions) {
    if (questions == null || questions.isEmpty) {
      CustomAlert.warning(
          context, 'No Questions \n No quiz questions available');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quiz Questions',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor)),
              SizedBox(height: 16),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                width: MediaQuery.of(context).size.width * 0.8,
                child: ListView.separated(
                  itemCount: questions.length,
                  separatorBuilder: (context, index) =>
                      Divider(color: textSecondary.withOpacity(0.2)),
                  itemBuilder: (context, index) {
                    final question = questions[index];
                    if (question is! Map) {
                      return ListTile(
                        title: Text('Invalid question format',
                            style: TextStyle(color: textPrimary)),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'Q${question['Question NO']?.toString() ?? '?'}: ${question['Question']?.toString() ?? 'No question text'}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary)),
                          SizedBox(height: 8),
                          _buildOption(1, question['Option 1']),
                          _buildOption(2, question['Option 2']),
                          _buildOption(3, question['Option 3']),
                          _buildOption(4, question['Option 4']),
                          SizedBox(height: 8),
                          Text(
                              'Answer: ${question['Answer']?.toString() ?? 'Unknown'}',
                              style: TextStyle(
                                  color: successColor,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: primaryColor),
                  onPressed: () => Navigator.pop(context),
                  child: Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(int number, dynamic option) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text('$number. ', style: TextStyle(color: textPrimary)),
          Expanded(
              child: Text(option?.toString() ?? 'N/A',
                  style: TextStyle(color: textPrimary))),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: List.generate(
          3,
              (index) => Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                color: cardBackground,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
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
          SizedBox(height: 16),
          Text('Failed to load content',
              style: TextStyle(fontSize: 16, color: textPrimary)),
          SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: fetchCourseContent,
            child: Text('Retry', style: TextStyle(color: Colors.white)),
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
          Icon(Icons.folder_open, size: 48, color: textSecondary),
          SizedBox(height: 16),
          Text('No course content available',
              style: TextStyle(fontSize: 16, color: textSecondary)),
          SizedBox(height: 8),
          Text('Pull down to refresh', style: TextStyle(color: textSecondary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text('Course Content',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: fetchCourseContent,
        color: primaryColor,
        child: isLoading
            ? _buildSkeletonLoader()
            : courseData == null || courseData!.isEmpty
            ? _buildEmptyState()
            : SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Dropdown with label
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Course:',
                      style: TextStyle(
                          fontSize: 14,
                          color: textSecondary,
                          fontWeight: FontWeight.w500
                      )),
                  SizedBox(height: 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: DropdownButton<String>(
                      value: selectedCourse,
                      items: getCourseDropdownItems(),
                      onChanged: (value) {
                        setState(() {
                          selectedCourse = value;
                          // Reset week to 1 when course changes
                          selectedWeek = 1;
                        });
                      },
                      isExpanded: true,
                      underline: SizedBox(),
                      icon: Icon(Icons.arrow_drop_down),
                      style: TextStyle(color: textPrimary),
                      dropdownColor: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Week Dropdown with label
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Week:',
                      style: TextStyle(
                          fontSize: 14,
                          color: textSecondary,
                          fontWeight: FontWeight.w500
                      )),
                  SizedBox(height: 4),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: DropdownButton<int>(
                      value: selectedWeek,
                      items: getWeekDropdownItems(),
                      onChanged: (value) {
                        setState(() => selectedWeek = value);
                      },
                      isExpanded: true,
                      underline: SizedBox(),
                      icon: Icon(Icons.arrow_drop_down),
                      style: TextStyle(color: textPrimary),
                      dropdownColor: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Content List
              if (selectedWeek != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Week $selectedWeek Content',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textPrimary)),
                    SizedBox(height: 12),
                    if (getCurrentWeekContent().isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                            'No content available for this week',
                            style: TextStyle(color: textSecondary)),
                      ),
                    ...getCurrentWeekContent().map((content) =>
                        _buildContentItem(content, context)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}