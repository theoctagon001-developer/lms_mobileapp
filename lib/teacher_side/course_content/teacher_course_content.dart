// // import 'dart:convert';
// // import 'dart:io';
// // import 'package:dio/dio.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_animate/flutter_animate.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:icons_plus/icons_plus.dart';
// // import 'package:lmsv2/alerts/custom_alerts.dart';
// // import 'package:lmsv2/api/ApiConfig.dart';
// // import 'package:lmsv2/teacher_side/course_content/add_course_content.dart';
// // import 'package:lmsv2/teacher_side/course_content/update_coursecontent_status.dart';
// // import 'package:open_filex/open_filex.dart';
// // import 'package:path/path.dart' as path;
// // import 'package:provider/provider.dart';
// //
// // import '../../file_view/offilne_view.dart';
// // import '../../file_view/pdf_word_file_viewer.dart';
// // import '../../provider/instructor_provider.dart';
// //
// // class CourseContent extends StatefulWidget {
// //   const CourseContent({Key? key}) : super(key: key);
// //
// //   @override
// //   _CourseContentState createState() => _CourseContentState();
// // }
// //
// // class _CourseContentState extends State<CourseContent> {
// //   // Custom Color Scheme
// //   static const Color primaryColor = Color(0xFF4361EE);
// //   static const Color secondaryColor = Color(0xFF3F37C9);
// //   static const Color accentColor = Color(0xFF4CC9F0);
// //   static const Color lightBackground = Color(0xFFF8F9FA);
// //   static const Color cardBackground = Color(0xFFFDFDFD); // Soft white
// //   static const Color textPrimary = Color(0xFF212529);
// //   static const Color textSecondary = Color(0xFF6C757D);
// //   static const Color successColor = Color(0xFF28A745);
// //   static const Color warningColor = Color(0xFFFFC107);
// //   static const Color dangerColor = Color(0xFFDC3545);
// //
// //   // Content Type Colors
// //   static const Color notesColor = Color(0xFF6F42C1);
// //   static const Color assignmentColor = Color(0xFF20C997);
// //   static const Color quizColor = Color(0xFFFD7E14);
// //   static const Color labColor = Color(0xFF17A2B8);
// //
// //   Map<String, dynamic>? courseData;
// //   bool isLoading = true;
// //   bool isRefreshing = false;
// //   String? selectedCourse;
// //   int? selectedWeek;
// //   int? providerWeek;
// //   bool showSections = false;
// //   bool showOnlyNotes = false;
// //   Map<String, bool> expandedNotes = {};
// //
// //   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
// //       GlobalKey<RefreshIndicatorState>();
// //   late final String teacherId;
// //
// //   @override
// //   void initState() {
// //     final instructor =
// //         Provider.of<InstructorProvider>(context, listen: false).instructor;
// //     teacherId = instructor!.id.toString();
// //     providerWeek = instructor.week;
// //     super.initState();
// //     fetchCourseContent();
// //   }
// //
// //   Future<void> fetchCourseContent() async {
// //     try {
// //       setState(() {
// //         if (!isRefreshing) isLoading = true;
// //         courseData = null;
// //         selectedCourse = null;
// //         expandedNotes = {};
// //       });
// //
// //       final response = await http.get(
// //         Uri.parse(
// //             '${ApiConfig.apiBaseUrl}Teachers/get_course_content?teacher_id=${teacherId}'),
// //         headers: {'Content-Type': 'application/json'},
// //       );
// //
// //       if (response.statusCode == 200) {
// //         final data = json.decode(response.body);
// //         if (data is Map &&
// //             data['status'] == true &&
// //             data['course_contents'] is Map) {
// //           setState(() {
// //             courseData = Map<String, dynamic>.from(data['course_contents']);
// //             if (courseData != null && courseData!.isNotEmpty) {
// //               selectedCourse = courseData!.keys.first;
// //               if (providerWeek != null && providerWeek != 0) {
// //                 selectedWeek = providerWeek;
// //               }
// //             }
// //           });
// //         } else {
// //           throw Exception('No valid course content available');
// //         }
// //       } else {
// //         throw Exception(
// //             'Failed to load course content: ${response.statusCode}');
// //       }
// //     } catch (e) {
// //       CustomAlert.error(context, 'Error', 'Failed to load course content');
// //       debugPrint('Error fetching course content: $e');
// //     } finally {
// //       setState(() {
// //         isLoading = false;
// //         isRefreshing = false;
// //       });
// //     }
// //   }
// //
// //   Future<void> _refreshData() async {
// //     setState(() => isRefreshing = true);
// //     await fetchCourseContent();
// //   }
// //
// //   List<DropdownMenuItem<String>> getCourseDropdownItems() {
// //     if (courseData == null || courseData!.isEmpty) return [];
// //     return courseData!.keys.map((courseId) {
// //       final courseList = courseData![courseId];
// //       if (courseList is! List || courseList.isEmpty || courseList[0] is! Map) {
// //         return DropdownMenuItem<String>(
// //           value: courseId,
// //           child: Text('Unknown Course',
// //               style: TextStyle(color: textPrimary, fontSize: 14)),
// //         );
// //       }
// //       final course = courseList[0];
// //       return DropdownMenuItem<String>(
// //         value: courseId,
// //         child: Text(
// //           course['course_name']?.toString() ?? 'Unknown Course',
// //           style: TextStyle(color: textPrimary, fontSize: 14),
// //         ),
// //       );
// //     }).toList();
// //   }
// //
// //   List<int> getAvailableWeeks() {
// //     List<int> contentWeeks = [];
// //     if (selectedCourse != null &&
// //         courseData != null &&
// //         courseData![selectedCourse] is List &&
// //         courseData![selectedCourse].isNotEmpty &&
// //         courseData![selectedCourse][0] is Map) {
// //       final courseContent = courseData![selectedCourse][0]['course_content'];
// //       if (courseContent is Map && courseContent.isNotEmpty) {
// //         contentWeeks = courseContent.keys
// //             .where(
// //                 (weekStr) => weekStr is String && int.tryParse(weekStr) != null)
// //             .map<int>((weekStr) => int.parse(weekStr))
// //             .toList();
// //       }
// //     }
// //
// //     if (providerWeek != null &&
// //         providerWeek != 0 &&
// //         !contentWeeks.contains(providerWeek)) {
// //       contentWeeks.add(providerWeek!);
// //     }
// //
// //     contentWeeks.sort();
// //     return contentWeeks;
// //   }
// //
// //   List<dynamic> getCurrentWeekContent() {
// //     if (selectedCourse == null || selectedWeek == null || courseData == null) {
// //       return [];
// //     }
// //     final courseContent =
// //         courseData![selectedCourse][0]['course_content'] ?? {};
// //     final weekContent = courseContent[selectedWeek.toString()] ?? [];
// //
// //     if (showOnlyNotes) {
// //       return weekContent
// //           .where((item) =>
// //               item is Map && item['type']?.toString()?.toLowerCase() == 'notes')
// //           .toList();
// //     }
// //     return weekContent;
// //   }
// //
// //   Widget _buildSectionButtons() {
// //     if (selectedCourse == null ||
// //         courseData == null ||
// //         courseData![selectedCourse] is! List ||
// //         courseData![selectedCourse].isEmpty ||
// //         courseData![selectedCourse][0] is! Map) {
// //       return SizedBox();
// //     }
// //
// //     final sections = courseData![selectedCourse][0]['sections'];
// //     if (sections is! List || sections.isEmpty) return SizedBox();
// //
// //     return AnimatedContainer(
// //       duration: 300.ms,
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           InkWell(
// //             onTap: () => setState(() => showSections = !showSections),
// //             borderRadius: BorderRadius.circular(8),
// //             child: Container(
// //               padding: EdgeInsets.all(12),
// //               decoration: BoxDecoration(
// //                 color: primaryColor.withOpacity(0.05),
// //                 borderRadius: BorderRadius.circular(8),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Icon(
// //                     showSections
// //                         ? Icons.keyboard_arrow_up
// //                         : Icons.keyboard_arrow_down,
// //                     color: primaryColor,
// //                     size: 20,
// //                   ),
// //                   SizedBox(width: 8),
// //                   Text(
// //                     'Enrolled Sections (${sections.length})',
// //                     style: TextStyle(
// //                       fontSize: 14,
// //                       fontWeight: FontWeight.w500,
// //                       color: textPrimary,
// //                     ),
// //                   ),
// //                   Spacer(),
// //                   Text(
// //                     showSections ? 'Hide' : 'Show',
// //                     style: TextStyle(
// //                       fontSize: 13,
// //                       color: primaryColor,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           if (showSections) ...[
// //             SizedBox(height: 8),
// //             Wrap(
// //               spacing: 8,
// //               runSpacing: 8,
// //               children: sections.whereType<Map>().map((section) {
// //                 return ActionChip(
// //                   label: Text(
// //                     section['section_name']?.toString() ?? 'Section',
// //                     style: TextStyle(color: Colors.white, fontSize: 12),
// //                   ),
// //                   backgroundColor: primaryColor,
// //                   onPressed: () => _handleSectionClick(section),
// //                   elevation: 0,
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(20),
// //                   ),
// //                 );
// //               }).toList(),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }
// //
// //   void _handleSectionClick(Map<dynamic, dynamic> section) {
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (context) => SectionDetailsScreen(
// //           section: Map<String, dynamic>.from(section),
// //           teacherId: teacherId,
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildContentItem(dynamic item, BuildContext context) {
// //     if (item is! Map) {
// //       return _buildErrorCard('Invalid content format');
// //     }
// //
// //     final type = item['type']?.toString()?.toLowerCase() ?? 'unknown';
// //     final title = item['title']?.toString() ?? 'Untitled';
// //     final fileUrl = item['File']?.toString();
// //     final isMCQs = type == 'quiz' && item['File'] is List;
// //     final hasFile = fileUrl != null && fileUrl.isNotEmpty && !isMCQs;
// //     final itemKey = '${title}_${selectedWeek}';
// //
// //     bool isDownloading = false;
// //     double downloadProgress = 0;
// //
// //     final Map<String, Map<String, dynamic>> typeStyles = {
// //       'notes': {
// //         'color': notesColor,
// //         'icon': Icons.article_outlined,
// //         'bgColor': notesColor.withOpacity(0.05),
// //         'label': 'Notes',
// //       },
// //       'assignment': {
// //         'color': assignmentColor,
// //         'icon': Icons.assignment_outlined,
// //         'bgColor': assignmentColor.withOpacity(0.05),
// //         'label': 'Assignment',
// //       },
// //       'quiz': {
// //         'color': quizColor,
// //         'icon': Icons.quiz_outlined,
// //         'bgColor': quizColor.withOpacity(0.05),
// //         'label': 'Quiz',
// //       },
// //       'labtask': {
// //         'color': labColor,
// //         'icon': Icons.science_outlined,
// //         'bgColor': labColor.withOpacity(0.05),
// //         'label': 'Lab Task',
// //       },
// //       'unknown': {
// //         'color': textSecondary,
// //         'icon': Icons.insert_drive_file_outlined,
// //         'bgColor': lightBackground,
// //         'label': 'Material',
// //       },
// //     };
// //
// //     final style = typeStyles[type] ?? typeStyles['unknown']!;
// //     final Color typeColor = style['color'] as Color;
// //     final IconData typeIcon = style['icon'] as IconData;
// //     final Color bgColor = style['bgColor'] as Color;
// //     final String typeLabel = style['label'] as String;
// //
// //     Future<String?> handleDownload() async {
// //       try {
// //         setState(() => isDownloading = true);
// //         String fileName = title;
// //         Directory lmsDir = Directory('/storage/emulated/0/LMS');
// //
// //         if (!await lmsDir.exists()) {
// //           await lmsDir.create(recursive: true);
// //         }
// //
// //         String fileExtension = path.extension(fileUrl!);
// //         if (!fileName.endsWith(fileExtension)) {
// //           fileName += fileExtension;
// //         }
// //
// //         String filePath = '${lmsDir.path}/$fileName';
// //
// //         Dio dio = Dio();
// //         await dio.download(fileUrl!, filePath,
// //             onReceiveProgress: (received, total) {
// //           if (total != -1) {
// //             setState(() => downloadProgress = received / total);
// //           }
// //         });
// //         CustomAlert.success(context, 'Download complete');
// //         return filePath;
// //       } catch (e) {
// //         CustomAlert.error(context, 'Error', "Download failed: $e");
// //         return null;
// //       } finally {
// //         setState(() => isDownloading = false);
// //       }
// //     }
// //
// //     Future<void> handleView() async {
// //       if (isMCQs) {
// //         _showQuizDialog(item['File']);
// //         return;
// //       }
// //
// //       if (!hasFile) return;
// //
// //       final extension = fileUrl!.split('.').last;
// //       if (extension == 'pdf') {
// //         Navigator.push(
// //           context,
// //           MaterialPageRoute(
// //             builder: (context) => PdfViewerScreen(fileUrl: fileUrl),
// //           ),
// //         );
// //       } else {
// //         await OpenFilex.open(fileUrl);
// //       }
// //     }
// //
// //     void toggleNotesExpansion() {
// //       setState(() {
// //         expandedNotes[itemKey] = !(expandedNotes[itemKey] ?? false);
// //       });
// //     }
// //
// //     return Card(
// //       elevation: 0,
// //       margin: EdgeInsets.only(bottom: 12),
// //       shape: RoundedRectangleBorder(
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       color: cardBackground,
// //       child: InkWell(
// //         borderRadius: BorderRadius.circular(12),
// //         onTap: isMCQs ? handleView : null,
// //         child: Padding(
// //           padding: EdgeInsets.all(16),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               // Header Row
// //               Row(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Container(
// //                     padding: EdgeInsets.all(8),
// //                     decoration: BoxDecoration(
// //                       color: bgColor,
// //                       shape: BoxShape.circle,
// //                     ),
// //                     child: Icon(typeIcon, size: 20, color: typeColor),
// //                   ),
// //                   SizedBox(width: 12),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           title,
// //                           style: TextStyle(
// //                             fontSize: 15,
// //                             fontWeight: FontWeight.w600,
// //                             color: textPrimary,
// //                           ),
// //                         ),
// //                         SizedBox(height: 4),
// //                         Text(
// //                           typeLabel,
// //                           style: TextStyle(
// //                             fontSize: 12,
// //                             color: typeColor,
// //                             fontWeight: FontWeight.w500,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   if (!isMCQs) ...[
// //                     if (hasFile)
// //                       IconButton(
// //                         icon: Icon(
// //                           Bootstrap.download,
// //                           size: 18,
// //                           color: primaryColor,
// //                         ),
// //                         onPressed: handleDownload,
// //                         padding: EdgeInsets.zero,
// //                         constraints: BoxConstraints(),
// //                       ),
// //                     SizedBox(width: 4),
// //                     IconButton(
// //                       icon: Icon(
// //                         isMCQs ? Bootstrap.eye : Bootstrap.file_earmark_text,
// //                         size: 18,
// //                         color: primaryColor,
// //                       ),
// //                       onPressed: handleView,
// //                       padding: EdgeInsets.zero,
// //                       constraints: BoxConstraints(),
// //                     ),
// //                   ],
// //                 ],
// //               ),
// //
// //               // File status indicator
// //               if (!isMCQs && !hasFile)
// //                 Padding(
// //                   padding: EdgeInsets.only(top: 8),
// //                   child: Text(
// //                     'No file attached',
// //                     style: TextStyle(
// //                       fontSize: 12,
// //                       color: dangerColor,
// //                       fontStyle: FontStyle.italic,
// //                     ),
// //                   ),
// //                 ),
// //
// //               // Download progress
// //               if (isDownloading) ...[
// //                 SizedBox(height: 8),
// //                 LinearProgressIndicator(
// //                   value: downloadProgress,
// //                   backgroundColor: Colors.grey[200],
// //                   valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
// //                 ),
// //               ],
// //
// //               // Notes topics (collapsible)
// //               if (type == 'notes' &&
// //                   item['topics'] is List &&
// //                   (item['topics'] as List).isNotEmpty) ...[
// //                 SizedBox(height: 12),
// //                 InkWell(
// //                   onTap: toggleNotesExpansion,
// //                   child: Row(
// //                     children: [
// //                       Text(
// //                         'Topics (${(item['topics'] as List).length})',
// //                         style: TextStyle(
// //                           fontSize: 13,
// //                           fontWeight: FontWeight.w500,
// //                           color: textSecondary,
// //                         ),
// //                       ),
// //                       Spacer(),
// //                       Text(
// //                         expandedNotes[itemKey] ?? false ? 'Hide' : 'View All',
// //                         style: TextStyle(
// //                           fontSize: 12,
// //                           color: primaryColor,
// //                         ),
// //                       ),
// //                       SizedBox(width: 4),
// //                       Icon(
// //                         expandedNotes[itemKey] ?? false
// //                             ? Icons.keyboard_arrow_up
// //                             : Icons.keyboard_arrow_down,
// //                         size: 18,
// //                         color: primaryColor,
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 if (expandedNotes[itemKey] ?? false) ...[
// //                   SizedBox(height: 8),
// //                   ...(item['topics'] as List).whereType<Map>().map((topic) {
// //                     return Padding(
// //                       padding: EdgeInsets.symmetric(vertical: 4),
// //                       child: Row(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Padding(
// //                             padding: EdgeInsets.only(top: 4),
// //                             child:
// //                                 Icon(Icons.circle, size: 8, color: typeColor),
// //                           ),
// //                           SizedBox(width: 8),
// //                           Expanded(
// //                             child: Text(
// //                               topic['topic_name']?.toString() ??
// //                                   'Untitled topic',
// //                               style: TextStyle(
// //                                 fontSize: 13,
// //                                 color: textPrimary,
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     );
// //                   }),
// //                 ],
// //               ],
// //
// //               // MCQ count indicator
// //               if (isMCQs) ...[
// //                 SizedBox(height: 12),
// //                 Row(
// //                   children: [
// //                     Icon(Icons.quiz_outlined, size: 16, color: quizColor),
// //                     SizedBox(width: 8),
// //                     Text(
// //                       '${item['File']?.length ?? 0} Questions',
// //                       style: TextStyle(
// //                         fontSize: 13,
// //                         color: textSecondary,
// //                       ),
// //                     ),
// //                     Spacer(),
// //                     TextButton(
// //                       onPressed: handleView,
// //                       style: TextButton.styleFrom(
// //                         padding: EdgeInsets.zero,
// //                         minimumSize: Size(0, 0),
// //                       ),
// //                       child: Text(
// //                         'View Questions',
// //                         style: TextStyle(
// //                           fontSize: 13,
// //                           color: primaryColor,
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ],
// //           ),
// //         ),
// //       ),
// //     ).animate().fadeIn(delay: 100.ms).slideY(
// //           begin: 0.1,
// //           end: 0,
// //           duration: 300.ms,
// //           curve: Curves.easeOutQuad,
// //         );
// //   }
// //
// //   Widget _buildErrorCard(String message) {
// //     return Card(
// //       elevation: 0,
// //       margin: EdgeInsets.only(bottom: 12),
// //       shape: RoundedRectangleBorder(
// //         borderRadius: BorderRadius.circular(12),
// //       ),
// //       color: cardBackground,
// //       child: Padding(
// //         padding: EdgeInsets.all(16),
// //         child: Row(
// //           children: [
// //             Icon(Icons.error_outline, color: dangerColor),
// //             SizedBox(width: 12),
// //             Expanded(
// //               child: Text(
// //                 message,
// //                 style: TextStyle(color: textPrimary),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   void _showQuizDialog(List<dynamic>? questions) {
// //     if (questions == null || questions.isEmpty) {
// //       CustomAlert.warning(context, 'No quiz questions available');
// //       return;
// //     }
// //
// //     showDialog(
// //       context: context,
// //       builder: (context) => Dialog(
// //         shape: RoundedRectangleBorder(
// //           borderRadius: BorderRadius.circular(16),
// //         ),
// //         insetPadding: EdgeInsets.all(16),
// //         child: ConstrainedBox(
// //           constraints: BoxConstraints(
// //               maxHeight: MediaQuery.of(context).size.height * 0.8),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               Padding(
// //                 padding: EdgeInsets.all(16),
// //                 child: Row(
// //                   children: [
// //                     Text(
// //                       'Quiz Questions',
// //                       style: TextStyle(
// //                         fontSize: 18,
// //                         fontWeight: FontWeight.bold,
// //                         color: primaryColor,
// //                       ),
// //                     ),
// //                     Spacer(),
// //                     Text(
// //                       '${questions.length} Questions',
// //                       style: TextStyle(
// //                         fontSize: 14,
// //                         color: textSecondary,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               Divider(height: 1),
// //               Expanded(
// //                 child: ListView.separated(
// //                   padding: EdgeInsets.all(16),
// //                   itemCount: questions.length,
// //                   separatorBuilder: (_, __) => Divider(height: 24),
// //                   itemBuilder: (context, index) {
// //                     final question = questions[index];
// //                     if (question is! Map) {
// //                       return Text('Invalid question format',
// //                           style: TextStyle(color: dangerColor));
// //                     }
// //                     return Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           'Q${index + 1}: ${question['Question']?.toString() ?? 'No question text'}',
// //                           style: TextStyle(
// //                             fontWeight: FontWeight.w500,
// //                             fontSize: 15,
// //                           ),
// //                         ),
// //                         SizedBox(height: 12),
// //                         _buildQuizOption('A', question['Option 1']),
// //                         _buildQuizOption('B', question['Option 2']),
// //                         _buildQuizOption('C', question['Option 3']),
// //                         _buildQuizOption('D', question['Option 4']),
// //                         SizedBox(height: 8),
// //                         Text(
// //                           'Answer: ${question['Answer']?.toString()?.toUpperCase() ?? 'Unknown'}',
// //                           style: TextStyle(
// //                             color: successColor,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   },
// //                 ),
// //               ),
// //               Padding(
// //                 padding: EdgeInsets.all(16),
// //                 child: SizedBox(
// //                   width: double.infinity,
// //                   child: ElevatedButton(
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: primaryColor,
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                     ),
// //                     onPressed: () => Navigator.pop(context),
// //                     child: Text('Close', style: TextStyle(color: Colors.white)),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildQuizOption(String letter, dynamic option) {
// //     return Padding(
// //       padding: EdgeInsets.symmetric(vertical: 4),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text('$letter. ', style: TextStyle(fontWeight: FontWeight.bold)),
// //           Expanded(
// //             child: Text(
// //               option?.toString() ?? 'N/A',
// //               style: TextStyle(fontSize: 14),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildSkeletonLoader() {
// //     return ListView.builder(
// //       padding: EdgeInsets.all(16),
// //       itemCount: 5,
// //       itemBuilder: (context, index) {
// //         return Card(
// //           elevation: 0,
// //           margin: EdgeInsets.only(bottom: 12),
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //           ),
// //           color: cardBackground,
// //           child: Padding(
// //             padding: EdgeInsets.all(16),
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Row(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Container(
// //                       width: 36,
// //                       height: 36,
// //                       decoration: BoxDecoration(
// //                         color: Colors.grey[200],
// //                         shape: BoxShape.circle,
// //                       ),
// //                     ),
// //                     SizedBox(width: 12),
// //                     Expanded(
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Container(
// //                             width: 200,
// //                             height: 16,
// //                             decoration: BoxDecoration(
// //                               color: Colors.grey[200],
// //                               borderRadius: BorderRadius.circular(4),
// //                             ),
// //                           ),
// //                           SizedBox(height: 6),
// //                           Container(
// //                             width: 100,
// //                             height: 12,
// //                             decoration: BoxDecoration(
// //                               color: Colors.grey[200],
// //                               borderRadius: BorderRadius.circular(4),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 SizedBox(height: 12),
// //                 Container(
// //                   width: double.infinity,
// //                   height: 12,
// //                   decoration: BoxDecoration(
// //                     color: Colors.grey[200],
// //                     borderRadius: BorderRadius.circular(4),
// //                   ),
// //                 ),
// //                 SizedBox(height: 6),
// //                 Container(
// //                   width: 150,
// //                   height: 12,
// //                   decoration: BoxDecoration(
// //                     color: Colors.grey[200],
// //                     borderRadius: BorderRadius.circular(4),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ).animate().shimmer(delay: (100 * index).ms);
// //       },
// //     );
// //   }
// //
// //   Widget _buildNotesFilterToggle() {
// //     return Container(
// //       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
// //       decoration: BoxDecoration(
// //         color: cardBackground,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: textSecondary.withOpacity(0.2)),
// //       ),
// //       child: Row(
// //         children: [
// //           Icon(Icons.filter_alt_outlined, size: 18, color: textSecondary),
// //           SizedBox(width: 8),
// //           Text(
// //             'Filter:',
// //             style: TextStyle(
// //               fontSize: 14,
// //               color: textSecondary,
// //             ),
// //           ),
// //           SizedBox(width: 8),
// //           GestureDetector(
// //             onTap: () => setState(() => showOnlyNotes = !showOnlyNotes),
// //             child: Container(
// //               padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// //               decoration: BoxDecoration(
// //                 color: showOnlyNotes
// //                     ? notesColor.withOpacity(0.1)
// //                     : Colors.transparent,
// //                 borderRadius: BorderRadius.circular(20),
// //                 border: Border.all(
// //                   color: showOnlyNotes ? notesColor : Colors.grey[300]!,
// //                 ),
// //               ),
// //               child: Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Icon(
// //                     showOnlyNotes
// //                         ? Icons.check_circle
// //                         : Icons.radio_button_unchecked,
// //                     size: 16,
// //                     color: showOnlyNotes ? notesColor : textSecondary,
// //                   ),
// //                   SizedBox(width: 8),
// //                   Text(
// //                     'Only Notes',
// //                     style: TextStyle(
// //                       fontSize: 13,
// //                       color: showOnlyNotes ? notesColor : textSecondary,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: lightBackground,
// //       appBar: AppBar(
// //         title: Text('Course Content', style: TextStyle(color: Colors.white)),
// //         backgroundColor: primaryColor,
// //         leading: IconButton(
// //           icon: Icon(Icons.arrow_back, color: Colors.white),
// //           onPressed: () => Navigator.pop(context),
// //         ),
// //         actions: [
// //           PopupMenuButton<String>(
// //             icon: Icon(Icons.more_vert, color: Colors.white),
// //             onSelected: (value) {
// //               if (value == 'downloads') {
// //                 Navigator.push(
// //                   context,
// //                   MaterialPageRoute(
// //                       builder: (context) => DownloadsViewerScreen()),
// //                 );
// //               } else if (value == 'create') {
// //                 Navigator.push(
// //                   context,
// //                   MaterialPageRoute(
// //                     builder: (context) =>
// //                         CreateCourseContentScreen(teacherId: teacherId),
// //                   ),
// //                 );
// //               }
// //             },
// //             itemBuilder: (BuildContext context) => [
// //               PopupMenuItem<String>(
// //                 value: 'downloads',
// //                 child: Row(
// //                   children: [
// //                     Icon(Icons.download, color: primaryColor),
// //                     SizedBox(width: 8),
// //                     Text('Downloads'),
// //                   ],
// //                 ),
// //               ),
// //               PopupMenuItem<String>(
// //                 value: 'create',
// //                 child: Row(
// //                   children: [
// //                     Icon(Icons.add, color: primaryColor),
// //                     SizedBox(width: 8),
// //                     Text('Create Content'),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //       body: RefreshIndicator(
// //         key: _refreshIndicatorKey,
// //         onRefresh: _refreshData,
// //         color: primaryColor,
// //         child: isLoading && !isRefreshing
// //             ? _buildSkeletonLoader()
// //             : courseData == null || courseData!.isEmpty
// //                 ? Center(
// //                     child: Column(
// //                       mainAxisAlignment: MainAxisAlignment.center,
// //                       children: [
// //                         Icon(Icons.error_outline,
// //                             size: 48, color: textSecondary),
// //                         SizedBox(height: 16),
// //                         Text(
// //                           'No course content available',
// //                           style: TextStyle(fontSize: 16, color: textPrimary),
// //                         ),
// //                         SizedBox(height: 16),
// //                         ElevatedButton(
// //                           onPressed: fetchCourseContent,
// //                           style: ElevatedButton.styleFrom(
// //                             backgroundColor: primaryColor,
// //                             shape: RoundedRectangleBorder(
// //                               borderRadius: BorderRadius.circular(8),
// //                             ),
// //                           ),
// //                           child: Text('Retry',
// //                               style: TextStyle(color: Colors.white)),
// //                         ),
// //                       ],
// //                     ),
// //                   )
// //                 : SingleChildScrollView(
// //                     padding: EdgeInsets.all(16),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // Course dropdown
// //                         DropdownButtonFormField<String>(
// //                           value: selectedCourse,
// //                           items: getCourseDropdownItems(),
// //                           onChanged: (value) {
// //                             setState(() {
// //                               selectedCourse = value;
// //                               selectedWeek = providerWeek;
// //                               expandedNotes = {};
// //                             });
// //                           },
// //                           decoration: InputDecoration(
// //                             labelText: 'Select Course',
// //                             border: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(12),
// //                               borderSide: BorderSide(
// //                                   color: textSecondary.withOpacity(0.2)),
// //                             ),
// //                             filled: true,
// //                             fillColor: cardBackground,
// //                             contentPadding: EdgeInsets.symmetric(
// //                                 horizontal: 16, vertical: 14),
// //                           ),
// //                           style: TextStyle(color: textPrimary, fontSize: 14),
// //                           borderRadius: BorderRadius.circular(12),
// //                           isExpanded: true,
// //                           dropdownColor: cardBackground,
// //                         ),
// //                         SizedBox(height: 16),
// //
// //                         // Sections toggle
// //                         _buildSectionButtons(),
// //                         SizedBox(height: 16),
// //
// //                         // Week dropdown
// //                         DropdownButtonFormField<int>(
// //                           value: selectedWeek,
// //                           items: getAvailableWeeks().map((week) {
// //                             return DropdownMenuItem<int>(
// //                               value: week,
// //                               child: Text('Week $week'),
// //                             );
// //                           }).toList(),
// //                           onChanged: (value) {
// //                             setState(() => selectedWeek = value);
// //                           },
// //                           decoration: InputDecoration(
// //                             labelText: 'Select Week',
// //                             border: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(12),
// //                               borderSide: BorderSide(
// //                                   color: textSecondary.withOpacity(0.2)),
// //                             ),
// //                             filled: true,
// //                             fillColor: cardBackground,
// //                             contentPadding: EdgeInsets.symmetric(
// //                                 horizontal: 16, vertical: 14),
// //                           ),
// //                           style: TextStyle(color: textPrimary, fontSize: 14),
// //                           borderRadius: BorderRadius.circular(12),
// //                           isExpanded: true,
// //                           dropdownColor: cardBackground,
// //                         ),
// //                         SizedBox(height: 16),
// //
// //                         // Notes filter toggle
// //                         _buildNotesFilterToggle(),
// //                         SizedBox(height: 16),
// //
// //                         // Content list header
// //                         Text(
// //                           'Course Materials',
// //                           style: TextStyle(
// //                             fontSize: 16,
// //                             fontWeight: FontWeight.w600,
// //                             color: textPrimary,
// //                           ),
// //                         ),
// //                         SizedBox(height: 12),
// //
// //                         // Content items
// //                         if (selectedWeek != null) ...[
// //                           if (getCurrentWeekContent().isEmpty)
// //                             Padding(
// //                               padding: EdgeInsets.all(16),
// //                               child: Center(
// //                                 child: Column(
// //                                   children: [
// //                                     Icon(
// //                                       Icons.folder_open,
// //                                       size: 48,
// //                                       color: textSecondary.withOpacity(0.3),
// //                                     ),
// //                                     SizedBox(height: 16),
// //                                     Text(
// //                                       showOnlyNotes
// //                                           ? 'No notes available for this week'
// //                                           : 'No content available for this week',
// //                                       style: TextStyle(
// //                                         fontSize: 14,
// //                                         color: textSecondary,
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ),
// //                             ),
// //                           ...getCurrentWeekContent()
// //                               .map((content) =>
// //                                   _buildContentItem(content, context))
// //                               .toList(),
// //                         ],
// //                       ],
// //                     ),
// //                   ),
// //       ),
// //     );
// //   }
// // }
// import 'dart:convert';
// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:http/http.dart' as http;
// import 'package:icons_plus/icons_plus.dart';
// import 'package:lmsv2/alerts/custom_alerts.dart';
// import 'package:lmsv2/api/ApiConfig.dart';
// import 'package:lmsv2/teacher_side/course_content/add_course_content.dart';
// import 'package:lmsv2/teacher_side/course_content/update_coursecontent_status.dart';
// import 'package:open_filex/open_filex.dart';
// import 'package:path/path.dart' as path;
// import 'package:provider/provider.dart';
//
// import '../../file_view/offilne_view.dart';
// import '../../file_view/pdf_word_file_viewer.dart';
// import '../../provider/instructor_provider.dart';
//
// class CourseContent extends StatefulWidget {
//   const CourseContent({Key? key}) : super(key: key);
//
//   @override
//   _CourseContentState createState() => _CourseContentState();
// }
//
// class _CourseContentState extends State<CourseContent> {
//   // Custom Color Scheme
//   static const Color primaryColor = Color(0xFF4361EE);
//   static const Color secondaryColor = Color(0xFF3F37C9);
//   static const Color accentColor = Color(0xFF4CC9F0);
//   static const Color lightBackground = Color(0xFFF8F9FA);
//   static const Color cardBackground = Color(0xFFFDFDFD); // Soft white
//   static const Color textPrimary = Color(0xFF212529);
//   static const Color textSecondary = Color(0xFF6C757D);
//   static const Color successColor = Color(0xFF28A745);
//   static const Color warningColor = Color(0xFFFFC107);
//   static const Color dangerColor = Color(0xFFDC3545);
//
//   // Content Type Colors
//   static const Color notesColor = Color(0xFF6F42C1);
//   static const Color assignmentColor = Color(0xFF20C997);
//   static const Color quizColor = Color(0xFFFD7E14);
//   static const Color labColor = Color(0xFF17A2B8);
//
//   Map<String, dynamic>? courseData;
//   bool isLoading = true;
//   bool isRefreshing = false;
//   String? selectedCourse;
//   int? selectedWeek;
//   int? providerWeek;
//   bool showSections = false;
//   bool showOnlyNotes = false;
//   Map<String, bool> expandedNotes = {};
//
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
//       GlobalKey<RefreshIndicatorState>();
//   late final String teacherId;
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
//     try {
//       setState(() {
//         if (!isRefreshing) isLoading = true;
//         courseData = null;
//         selectedCourse = null;
//         expandedNotes = {};
//       });
//
//       final response = await http.get(
//         Uri.parse(
//             '${ApiConfig.apiBaseUrl}Teachers/get_course_content?teacher_id=${teacherId}'),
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
//       CustomAlert.error(context, 'Error', 'Failed to load course content');
//       debugPrint('Error fetching course content: $e');
//     } finally {
//       setState(() {
//         isLoading = false;
//         isRefreshing = false;
//       });
//     }
//   }
//
//   Future<void> _refreshData() async {
//     setState(() => isRefreshing = true);
//     await fetchCourseContent();
//   }
//
//   List<DropdownMenuItem<String>> getCourseDropdownItems() {
//     if (courseData == null || courseData!.isEmpty) return [];
//
//     final items = courseData!.keys.map((courseId) {
//       final courseList = courseData![courseId];
//       if (courseList is! List || courseList.isEmpty || courseList[0] is! Map) {
//         return DropdownMenuItem<String>(
//           value: courseId,
//           child: Text('Unknown Course',
//               style: TextStyle(color: textPrimary, fontSize: 14)),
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
//
//     // Ensure all values are unique
//     final uniqueValues = items.map((item) => item.value).toSet();
//     if (uniqueValues.length != items.length) {
//       // If there are duplicates, return only unique items
//       return items.where((item) {
//         final count = items.where((i) => i.value == item.value).length;
//         return count == 1;
//       }).toList();
//     }
//
//     return items;
//   }
//
//   List<DropdownMenuItem<int>> getWeekDropdownItems() {
//     final weeks = getAvailableWeeks();
//     if (weeks.isEmpty) return [];
//
//     return weeks.map((week) {
//       return DropdownMenuItem<int>(
//         value: week,
//         child: Text('Week $week'),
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
//     final weekContent = courseContent[selectedWeek.toString()] ?? [];
//
//     if (showOnlyNotes) {
//       return weekContent
//           .where((item) =>
//               item is Map && item['type']?.toString()?.toLowerCase() == 'notes')
//           .toList();
//     }
//     return weekContent;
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
//     if (sections is! Map || sections.isEmpty) return SizedBox();
//
//     // Convert the Map to a List of section entries
//     final sectionList = sections.entries.toList();
//
//     return AnimatedContainer(
//       duration: 300.ms,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           InkWell(
//             onTap: () => setState(() => showSections = !showSections),
//             borderRadius: BorderRadius.circular(8),
//             child: Container(
//               padding: EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: primaryColor.withOpacity(0.05),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     showSections
//                         ? Icons.keyboard_arrow_up
//                         : Icons.keyboard_arrow_down,
//                     color: primaryColor,
//                     size: 20,
//                   ),
//                   SizedBox(width: 8),
//                   Text(
//                     'Enrolled Sections (${sectionList.length})',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                       color: textPrimary,
//                     ),
//                   ),
//                   Spacer(),
//                   Text(
//                     showSections ? 'Hide' : 'Show',
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: primaryColor,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (showSections) ...[
//             SizedBox(height: 8),
//             Wrap(
//               spacing: 8,
//               runSpacing: 8,
//               children: sectionList.map((entry) {
//                 final section = entry.value;
//                 if (section is! Map) return SizedBox();
//                 return ActionChip(
//                   label: Text(
//                     section['section_name']?.toString() ?? 'Section',
//                     style: TextStyle(color: Colors.white, fontSize: 12),
//                   ),
//                   backgroundColor: primaryColor,
//                   onPressed: () => _handleSectionClick(section),
//                   elevation: 0,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 );
//               }).toList(),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   void _handleSectionClick(Map<dynamic, dynamic> section) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => SectionDetailsScreen(
//           section: Map<String, dynamic>.from(section),
//           teacherId: teacherId,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildContentItem(dynamic item, BuildContext context) {
//     if (item is! Map) {
//       return _buildErrorCard('Invalid content format');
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
//     final Map<String, Map<String, dynamic>> typeStyles = {
//       'notes': {
//         'color': notesColor,
//         'icon': Icons.article_outlined,
//         'bgColor': notesColor.withOpacity(0.05),
//         'label': 'Notes',
//       },
//       'assignment': {
//         'color': assignmentColor,
//         'icon': Icons.assignment_outlined,
//         'bgColor': assignmentColor.withOpacity(0.05),
//         'label': 'Assignment',
//       },
//       'quiz': {
//         'color': quizColor,
//         'icon': Icons.quiz_outlined,
//         'bgColor': quizColor.withOpacity(0.05),
//         'label': 'Quiz',
//       },
//       'labtask': {
//         'color': labColor,
//         'icon': Icons.science_outlined,
//         'bgColor': labColor.withOpacity(0.05),
//         'label': 'Lab Task',
//       },
//       'unknown': {
//         'color': textSecondary,
//         'icon': Icons.insert_drive_file_outlined,
//         'bgColor': lightBackground,
//         'label': 'Material',
//       },
//     };
//
//     final style = typeStyles[type] ?? typeStyles['unknown']!;
//     final Color typeColor = style['color'] as Color;
//     final IconData typeIcon = style['icon'] as IconData;
//     final Color bgColor = style['bgColor'] as Color;
//     final String typeLabel = style['label'] as String;
//
//     Future<String?> handleDownload() async {
//       try {
//         setState(() => isDownloading = true);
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
//         CustomAlert.success(context, 'Download complete');
//         return filePath;
//       } catch (e) {
//         CustomAlert.error(context, 'Error', "Download failed: $e");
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
//       final extension = fileUrl!.split('.').last;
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
//     void toggleNotesExpansion() {
//       setState(() {
//         expandedNotes[itemKey] = !(expandedNotes[itemKey] ?? false);
//       });
//     }
//
//     return Card(
//       elevation: 0,
//       margin: EdgeInsets.only(bottom: 12),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       color: cardBackground,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: isMCQs ? handleView : null,
//         child: Padding(
//           padding: EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header Row
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Container(
//                     padding: EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: bgColor,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(typeIcon, size: 20, color: typeColor),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           title,
//                           style: TextStyle(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w600,
//                             color: textPrimary,
//                           ),
//                         ),
//                         SizedBox(height: 4),
//                         Text(
//                           typeLabel,
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: typeColor,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   if (!isMCQs) ...[
//                     if (hasFile)
//                       IconButton(
//                         icon: Icon(
//                           Bootstrap.download,
//                           size: 18,
//                           color: primaryColor,
//                         ),
//                         onPressed: handleDownload,
//                         padding: EdgeInsets.zero,
//                         constraints: BoxConstraints(),
//                       ),
//                     SizedBox(width: 4),
//                     IconButton(
//                       icon: Icon(
//                         isMCQs ? Bootstrap.eye : Bootstrap.file_earmark_text,
//                         size: 18,
//                         color: primaryColor,
//                       ),
//                       onPressed: handleView,
//                       padding: EdgeInsets.zero,
//                       constraints: BoxConstraints(),
//                     ),
//                   ],
//                 ],
//               ),
//
//               // File status indicator
//               if (!isMCQs && !hasFile)
//                 Padding(
//                   padding: EdgeInsets.only(top: 8),
//                   child: Text(
//                     'No file attached',
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: dangerColor,
//                       fontStyle: FontStyle.italic,
//                     ),
//                   ),
//                 ),
//
//               // Download progress
//               if (isDownloading) ...[
//                 SizedBox(height: 8),
//                 LinearProgressIndicator(
//                   value: downloadProgress,
//                   backgroundColor: Colors.grey[200],
//                   valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
//                 ),
//               ],
//
//               // Notes topics (collapsible)
//               if (type == 'notes' &&
//                   item['topics'] is List &&
//                   (item['topics'] as List).isNotEmpty) ...[
//                 SizedBox(height: 12),
//                 InkWell(
//                   onTap: toggleNotesExpansion,
//                   child: Row(
//                     children: [
//                       Text(
//                         'Topics (${(item['topics'] as List).length})',
//                         style: TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                           color: textSecondary,
//                         ),
//                       ),
//                       Spacer(),
//                       Text(
//                         expandedNotes[itemKey] ?? false ? 'Hide' : 'View All',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: primaryColor,
//                         ),
//                       ),
//                       SizedBox(width: 4),
//                       Icon(
//                         expandedNotes[itemKey] ?? false
//                             ? Icons.keyboard_arrow_up
//                             : Icons.keyboard_arrow_down,
//                         size: 18,
//                         color: primaryColor,
//                       ),
//                     ],
//                   ),
//                 ),
//                 if (expandedNotes[itemKey] ?? false) ...[
//                   SizedBox(height: 8),
//                   ...(item['topics'] as List).whereType<Map>().map((topic) {
//                     return Padding(
//                       padding: EdgeInsets.symmetric(vertical: 4),
//                       child: Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: EdgeInsets.only(top: 4),
//                             child:
//                                 Icon(Icons.circle, size: 8, color: typeColor),
//                           ),
//                           SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               topic['topic_name']?.toString() ??
//                                   'Untitled topic',
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: textPrimary,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   }),
//                 ],
//               ],
//
//               // MCQ count indicator
//               if (isMCQs) ...[
//                 SizedBox(height: 12),
//                 Row(
//                   children: [
//                     Icon(Icons.quiz_outlined, size: 16, color: quizColor),
//                     SizedBox(width: 8),
//                     Text(
//                       '${item['File']?.length ?? 0} Questions',
//                       style: TextStyle(
//                         fontSize: 13,
//                         color: textSecondary,
//                       ),
//                     ),
//                     Spacer(),
//                     TextButton(
//                       onPressed: handleView,
//                       style: TextButton.styleFrom(
//                         padding: EdgeInsets.zero,
//                         minimumSize: Size(0, 0),
//                       ),
//                       child: Text(
//                         'View Questions',
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: primaryColor,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     ).animate().fadeIn(delay: 100.ms).slideY(
//           begin: 0.1,
//           end: 0,
//           duration: 300.ms,
//           curve: Curves.easeOutQuad,
//         );
//   }
//
//   Widget _buildErrorCard(String message) {
//     return Card(
//       elevation: 0,
//       margin: EdgeInsets.only(bottom: 12),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       color: cardBackground,
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Row(
//           children: [
//             Icon(Icons.error_outline, color: dangerColor),
//             SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 message,
//                 style: TextStyle(color: textPrimary),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showQuizDialog(List<dynamic>? questions) {
//     if (questions == null || questions.isEmpty) {
//       CustomAlert.warning(context, 'No quiz questions available');
//       return;
//     }
//
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(16),
//         ),
//         insetPadding: EdgeInsets.all(16),
//         child: ConstrainedBox(
//           constraints: BoxConstraints(
//               maxHeight: MediaQuery.of(context).size.height * 0.8),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Row(
//                   children: [
//                     Text(
//                       'Quiz Questions',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: primaryColor,
//                       ),
//                     ),
//                     Spacer(),
//                     Text(
//                       '${questions.length} Questions',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Divider(height: 1),
//               Expanded(
//                 child: ListView.separated(
//                   padding: EdgeInsets.all(16),
//                   itemCount: questions.length,
//                   separatorBuilder: (_, __) => Divider(height: 24),
//                   itemBuilder: (context, index) {
//                     final question = questions[index];
//                     if (question is! Map) {
//                       return Text('Invalid question format',
//                           style: TextStyle(color: dangerColor));
//                     }
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Q${index + 1}: ${question['Question']?.toString() ?? 'No question text'}',
//                           style: TextStyle(
//                             fontWeight: FontWeight.w500,
//                             fontSize: 15,
//                           ),
//                         ),
//                         SizedBox(height: 12),
//                         _buildQuizOption('A', question['Option 1']),
//                         _buildQuizOption('B', question['Option 2']),
//                         _buildQuizOption('C', question['Option 3']),
//                         _buildQuizOption('D', question['Option 4']),
//                         SizedBox(height: 8),
//                         Text(
//                           'Answer: ${question['Answer']?.toString()?.toUpperCase() ?? 'Unknown'}',
//                           style: TextStyle(
//                             color: successColor,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.all(16),
//                 child: SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: primaryColor,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     onPressed: () => Navigator.pop(context),
//                     child: Text('Close', style: TextStyle(color: Colors.white)),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildQuizOption(String letter, dynamic option) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('$letter. ', style: TextStyle(fontWeight: FontWeight.bold)),
//           Expanded(
//             child: Text(
//               option?.toString() ?? 'N/A',
//               style: TextStyle(fontSize: 14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSkeletonLoader() {
//     return ListView.builder(
//       padding: EdgeInsets.all(16),
//       itemCount: 5,
//       itemBuilder: (context, index) {
//         return Card(
//           elevation: 0,
//           margin: EdgeInsets.only(bottom: 12),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           color: cardBackground,
//           child: Padding(
//             padding: EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       width: 36,
//                       height: 36,
//                       decoration: BoxDecoration(
//                         color: Colors.grey[200],
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Container(
//                             width: 200,
//                             height: 16,
//                             decoration: BoxDecoration(
//                               color: Colors.grey[200],
//                               borderRadius: BorderRadius.circular(4),
//                             ),
//                           ),
//                           SizedBox(height: 6),
//                           Container(
//                             width: 100,
//                             height: 12,
//                             decoration: BoxDecoration(
//                               color: Colors.grey[200],
//                               borderRadius: BorderRadius.circular(4),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 12),
//                 Container(
//                   width: double.infinity,
//                   height: 12,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[200],
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//                 SizedBox(height: 6),
//                 Container(
//                   width: 150,
//                   height: 12,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[200],
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ).animate().shimmer(delay: (100 * index).ms);
//       },
//     );
//   }
//
//   Widget _buildNotesFilterToggle() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: textSecondary.withOpacity(0.2)),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.filter_alt_outlined, size: 18, color: textSecondary),
//           SizedBox(width: 8),
//           Text(
//             'Filter:',
//             style: TextStyle(
//               fontSize: 14,
//               color: textSecondary,
//             ),
//           ),
//           SizedBox(width: 8),
//           GestureDetector(
//             onTap: () => setState(() => showOnlyNotes = !showOnlyNotes),
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: showOnlyNotes
//                     ? notesColor.withOpacity(0.1)
//                     : Colors.transparent,
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: showOnlyNotes ? notesColor : Colors.grey[300]!,
//                 ),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     showOnlyNotes
//                         ? Icons.check_circle
//                         : Icons.radio_button_unchecked,
//                     size: 16,
//                     color: showOnlyNotes ? notesColor : textSecondary,
//                   ),
//                   SizedBox(width: 8),
//                   Text(
//                     'Only Notes',
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: showOnlyNotes ? notesColor : textSecondary,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final weekItems = getWeekDropdownItems();
//     final courseItems = getCourseDropdownItems();
//
//     // Ensure selected values match available items
//     if (selectedCourse != null && courseItems.isNotEmpty &&
//         !courseItems.any((item) => item.value == selectedCourse)) {
//       selectedCourse = courseItems.first.value;
//     }
//
//     if (selectedWeek != null && weekItems.isNotEmpty &&
//         !weekItems.any((item) => item.value == selectedWeek)) {
//       selectedWeek = weekItems.first.value;
//     }
//
//     return Scaffold(
//       backgroundColor: lightBackground,
//       appBar: AppBar(
//         title: Text('Course Content', style: TextStyle(color: Colors.white)),
//         backgroundColor: primaryColor,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           PopupMenuButton<String>(
//             icon: Icon(Icons.more_vert, color: Colors.white),
//             onSelected: (value) {
//               if (value == 'downloads') {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (context) => DownloadsViewerScreen()),
//                 );
//               } else if (value == 'create') {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) =>
//                         CreateCourseContentScreen(teacherId: teacherId),
//                   ),
//                 );
//               }
//             },
//             itemBuilder: (BuildContext context) => [
//               PopupMenuItem<String>(
//                 value: 'downloads',
//                 child: Row(
//                   children: [
//                     Icon(Icons.download, color: primaryColor),
//                     SizedBox(width: 8),
//                     Text('Downloads'),
//                   ],
//                 ),
//               ),
//               PopupMenuItem<String>(
//                 value: 'create',
//                 child: Row(
//                   children: [
//                     Icon(Icons.add, color: primaryColor),
//                     SizedBox(width: 8),
//                     Text('Create Content'),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//       body: RefreshIndicator(
//         key: _refreshIndicatorKey,
//         onRefresh: _refreshData,
//         color: primaryColor,
//         child: isLoading && !isRefreshing
//             ? _buildSkeletonLoader()
//             : courseData == null || courseData!.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.error_outline,
//                             size: 48, color: textSecondary),
//                         SizedBox(height: 16),
//                         Text(
//                           'No course content available',
//                           style: TextStyle(fontSize: 16, color: textPrimary),
//                         ),
//                         SizedBox(height: 16),
//                         ElevatedButton(
//                           onPressed: fetchCourseContent,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: primaryColor,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           child: Text('Retry',
//                               style: TextStyle(color: Colors.white)),
//                         ),
//                       ],
//                     ),
//                   )
//                 : SingleChildScrollView(
//                     padding: EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Course dropdown
//                         if (courseItems.isNotEmpty)
//                           DropdownButtonFormField<String>(
//                             value: selectedCourse,
//                             items: courseItems,
//                             onChanged: (value) {
//                               setState(() {
//                                 selectedCourse = value;
//                                 selectedWeek = providerWeek;
//                                 expandedNotes = {};
//                               });
//                             },
//                             decoration: InputDecoration(
//                               labelText: 'Select Course',
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(
//                                     color: textSecondary.withOpacity(0.2)),
//                               ),
//                               filled: true,
//                               fillColor: cardBackground,
//                               contentPadding: EdgeInsets.symmetric(
//                                   horizontal: 16, vertical: 14),
//                             ),
//                             style: TextStyle(color: textPrimary, fontSize: 14),
//                             borderRadius: BorderRadius.circular(12),
//                             isExpanded: true,
//                             dropdownColor: cardBackground,
//                           )
//                         else
//                           Container(
//                             padding: EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: cardBackground,
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(
//                                   color: textSecondary.withOpacity(0.2)),
//                             ),
//                             child: Text('No courses available',
//                                 style: TextStyle(color: textSecondary)),
//                           ),
//                         SizedBox(height: 16),
//
//                         // Sections toggle
//               _buildSectionButtons(),
//               SizedBox(height: 16),
//
//               // Week dropdown
//               if (weekItems.isNotEmpty)
//                 DropdownButtonFormField<int>(
//                   value: selectedWeek,
//                   items: weekItems,
//                   onChanged: (value) {
//                     setState(() => selectedWeek = value);
//                   },
//                   decoration: InputDecoration(
//                     labelText: 'Select Week',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide(
//                           color: textSecondary.withOpacity(0.2)),
//                     ),
//                     filled: true,
//                     fillColor: cardBackground,
//                     contentPadding: EdgeInsets.symmetric(
//                         horizontal: 16, vertical: 14),
//                   ),
//                   style: TextStyle(color: textPrimary, fontSize: 14),
//                   borderRadius: BorderRadius.circular(12),
//                   isExpanded: true,
//                   dropdownColor: cardBackground,
//                 )
//               else
//                 Container(
//                   padding: EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: cardBackground,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                         color: textSecondary.withOpacity(0.2)),
//                   ),
//                   child: Text('No weeks available',
//                       style: TextStyle(color: textSecondary)),
//                 ),
//               SizedBox(height: 16),
//
//               // Notes filter toggle
//               _buildNotesFilterToggle(),
//               SizedBox(height: 16),
//
//                         // Content list header
//                         Text(
//                           'Course Materials',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: textPrimary,
//                           ),
//                         ),
//                         SizedBox(height: 12),
//
//                         // Content items
//               if (selectedWeek != null) ...[
//                 if (getCurrentWeekContent().isEmpty)
//                   Padding(
//                     padding: EdgeInsets.all(16),
//                     child: Center(
//                       child: Column(
//                         children: [
//                           Icon(
//                             Icons.folder_open,
//                             size: 48,
//                             color: textSecondary.withOpacity(0.3),
//                           ),
//                           SizedBox(height: 16),
//                           Text(
//                             showOnlyNotes
//                                 ? 'No notes available for this week'
//                                 : 'No content available for this week',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: textSecondary,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ...getCurrentWeekContent()
//                     .map((content) =>
//                     _buildContentItem(content, context))
//                     .toList(),
//               ],
//             ],
//           ),
//         ),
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
import 'package:lmsv2/teacher_side/course_content/add_course_content.dart';
import 'package:lmsv2/teacher_side/course_content/update_coursecontent_status.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

import '../../file_view/offilne_view.dart';
import '../../file_view/pdf_word_file_viewer.dart';
import '../../provider/instructor_provider.dart';

class CourseContent extends StatefulWidget {
  const CourseContent({Key? key}) : super(key: key);

  @override
  _CourseContentState createState() => _CourseContentState();
}

class _CourseContentState extends State<CourseContent> {
  // Custom Color Scheme
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color secondaryColor = Color(0xFF3F37C9);
  static const Color accentColor = Color(0xFF4CC9F0);
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color cardBackground = Color(0xFFFDFDFD);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color successColor = Color(0xFF28A745);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color dangerColor = Color(0xFFDC3545);

  // Content Type Colors
  static const Color notesColor = Color(0xFF6F42C1);
  static const Color assignmentColor = Color(0xFF20C997);
  static const Color quizColor = Color(0xFFFD7E14);
  static const Color labColor = Color(0xFF17A2B8);

  Map<String, dynamic>? courseData;
  bool isLoading = true;
  bool isRefreshing = false;
  String? selectedCourse;
  int? selectedWeek;
  int? providerWeek;
  bool showSections = false;
  bool showOnlyNotes = false;
  Map<String, bool> expandedNotes = {};

  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  late final String teacherId;

  @override
  void initState() {
    final instructor =
        Provider.of<InstructorProvider>(context, listen: false).instructor;
    teacherId = instructor!.id.toString();
    providerWeek = instructor.week;
    super.initState();
    fetchCourseContent();
  }

  Future<void> fetchCourseContent() async {
    try {
      setState(() {
        if (!isRefreshing) isLoading = true;
        courseData = null;
        selectedCourse = null;
        expandedNotes = {};
      });

      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Teachers/get_course_content?teacher_id=${teacherId}'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map &&
            data['status'] == true &&
            data['course_contents'] is Map) {
          setState(() {
            courseData = Map<String, dynamic>.from(data['course_contents']);
            if (courseData != null && courseData!.isNotEmpty) {
              selectedCourse = courseData!.keys.first;
              if (providerWeek != null && providerWeek != 0) {
                selectedWeek = providerWeek;
              }
            }
          });
        } else {
          throw Exception('No valid course content available');
        }
      } else {
        throw Exception(
            'Failed to load course content: ${response.statusCode}');
      }
    } catch (e) {
      CustomAlert.error(context, 'Error', 'Failed to load course content');
      debugPrint('Error fetching course content: $e');
    } finally {
      setState(() {
        isLoading = false;
        isRefreshing = false;
      });
    }
  }

  Future<void> _refreshData() async {
    setState(() => isRefreshing = true);
    await fetchCourseContent();
  }

  List<DropdownMenuItem<String>> getCourseDropdownItems() {
    if (courseData == null || courseData!.isEmpty) return [];

    return courseData!.keys.map((courseId) {
      final courseList = courseData![courseId];
      if (courseList is! List || courseList.isEmpty || courseList[0] is! Map) {
        return DropdownMenuItem<String>(
          value: courseId,
          child: Text('Unknown Course',
              style: TextStyle(color: textPrimary, fontSize: 14)),
        );
      }
      final course = courseList[0];
      return DropdownMenuItem<String>(
        value: courseId,
        child: Text(
          course['course_name']?.toString() ?? 'Unknown Course',
          style: TextStyle(color: textPrimary, fontSize: 14),
        ),
      );
    }).toList();
  }

  List<int> getAvailableWeeks() {
    List<int> contentWeeks = [];
    if (selectedCourse != null &&
        courseData != null &&
        courseData![selectedCourse] is List &&
        courseData![selectedCourse].isNotEmpty &&
        courseData![selectedCourse][0] is Map) {
      final courseContent = courseData![selectedCourse][0]['course_content'];
      if (courseContent is Map && courseContent.isNotEmpty) {
        contentWeeks = courseContent.keys
            .where(
                (weekStr) => weekStr is String && int.tryParse(weekStr) != null)
            .map<int>((weekStr) => int.parse(weekStr))
            .toList();
      }
    }

    if (providerWeek != null &&
        providerWeek != 0 &&
        !contentWeeks.contains(providerWeek)) {
      contentWeeks.add(providerWeek!);
    }

    contentWeeks.sort();
    return contentWeeks;
  }

  List<dynamic> getCurrentWeekContent() {
    if (selectedCourse == null || selectedWeek == null || courseData == null) {
      return [];
    }
    final courseContent =
        courseData![selectedCourse][0]['course_content'] ?? {};
    final weekContent = courseContent[selectedWeek.toString()] ?? [];

    if (showOnlyNotes) {
      return weekContent
          .where((item) =>
              item is Map && item['type']?.toString()?.toLowerCase() == 'notes')
          .toList();
    }
    return weekContent;
  }

  Widget _buildSectionButtons() {
    if (selectedCourse == null ||
        courseData == null ||
        courseData![selectedCourse] is! List ||
        courseData![selectedCourse].isEmpty ||
        courseData![selectedCourse][0] is! Map) {
      return SizedBox();
    }

    final sections = courseData![selectedCourse][0]['sections'];

    // Handle different possible section formats
    List<dynamic> sectionList = [];
    if (sections is List) {
      sectionList = sections;
    } else if (sections is Map) {
      sectionList = sections.values.toList();
    } else {
      return SizedBox();
    }

    // Filter out any invalid sections
    final validSections = sectionList
        .where((section) => section is Map && section['section_name'] != null)
        .toList();

    if (validSections.isEmpty) return SizedBox();

    return AnimatedContainer(
      duration: 300.ms,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => showSections = !showSections),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    showSections
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: primaryColor,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Enrolled Sections (${validSections.length})',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                  Spacer(),
                  Text(
                    showSections ? 'Hide' : 'Show',
                    style: TextStyle(
                      fontSize: 13,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showSections) ...[
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: validSections.map((section) {
                final sectionData = section as Map;
                return ActionChip(
                  label: Text(
                    sectionData['section_name']?.toString() ?? 'Section',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: primaryColor,
                  onPressed: () => _handleSectionClick(sectionData),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  void _handleSectionClick(Map<dynamic, dynamic> section) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SectionDetailsScreen(
          section: Map<String, dynamic>.from(section),
          teacherId: teacherId,
        ),
      ),
    );
  }

  Widget _buildContentItem(dynamic item, BuildContext context) {
    if (item is! Map) {
      return _buildErrorCard('Invalid content format');
    }

    final type = item['type']?.toString()?.toLowerCase() ?? 'unknown';
    final title = item['title']?.toString() ?? 'Untitled';
    final fileUrl = item['File']?.toString();
    final isMCQs = type == 'quiz' && item['File'] is List;
    final hasFile = fileUrl != null && fileUrl.isNotEmpty && !isMCQs;
    final itemKey = '${title}_${selectedWeek}';

    bool isDownloading = false;
    double downloadProgress = 0;

    final Map<String, Map<String, dynamic>> typeStyles = {
      'notes': {
        'color': notesColor,
        'icon': Icons.article_outlined,
        'bgColor': notesColor.withOpacity(0.05),
        'label': 'Notes',
      },
      'assignment': {
        'color': assignmentColor,
        'icon': Icons.assignment_outlined,
        'bgColor': assignmentColor.withOpacity(0.05),
        'label': 'Assignment',
      },
      'quiz': {
        'color': quizColor,
        'icon': Icons.quiz_outlined,
        'bgColor': quizColor.withOpacity(0.05),
        'label': 'Quiz',
      },
      'labtask': {
        'color': labColor,
        'icon': Icons.science_outlined,
        'bgColor': labColor.withOpacity(0.05),
        'label': 'Lab Task',
      },
      'unknown': {
        'color': textSecondary,
        'icon': Icons.insert_drive_file_outlined,
        'bgColor': lightBackground,
        'label': 'Material',
      },
    };

    final style = typeStyles[type] ?? typeStyles['unknown']!;
    final Color typeColor = style['color'] as Color;
    final IconData typeIcon = style['icon'] as IconData;
    final Color bgColor = style['bgColor'] as Color;
    final String typeLabel = style['label'] as String;

    Future<String?> handleDownload() async {
      try {
        setState(() => isDownloading = true);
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
        CustomAlert.success(context, 'Download complete');
        return filePath;
      } catch (e) {
        CustomAlert.error(context, 'Error', "Download failed: $e");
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

      final extension = fileUrl!.split('.').last;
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

    void toggleNotesExpansion() {
      setState(() {
        expandedNotes[itemKey] = !(expandedNotes[itemKey] ?? false);
      });
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardBackground,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isMCQs ? handleView : null,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: bgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(typeIcon, size: 20, color: typeColor),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          typeLabel,
                          style: TextStyle(
                            fontSize: 12,
                            color: typeColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isMCQs) ...[
                    if (hasFile)
                      IconButton(
                        icon: Icon(
                          Bootstrap.download,
                          size: 18,
                          color: primaryColor,
                        ),
                        onPressed: handleDownload,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    SizedBox(width: 4),
                    IconButton(
                      icon: Icon(
                        isMCQs ? Bootstrap.eye : Bootstrap.file_earmark_text,
                        size: 18,
                        color: primaryColor,
                      ),
                      onPressed: handleView,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ],
              ),

              // File status indicator
              if (!isMCQs && !hasFile)
                Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'No file attached',
                    style: TextStyle(
                      fontSize: 12,
                      color: dangerColor,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),

              // Download progress
              if (isDownloading) ...[
                SizedBox(height: 8),
                LinearProgressIndicator(
                  value: downloadProgress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              ],

              // Notes topics (collapsible)
              if (type == 'notes' &&
                  item['topics'] is List &&
                  (item['topics'] as List).isNotEmpty) ...[
                SizedBox(height: 12),
                InkWell(
                  onTap: toggleNotesExpansion,
                  child: Row(
                    children: [
                      Text(
                        'Topics (${(item['topics'] as List).length})',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: textSecondary,
                        ),
                      ),
                      Spacer(),
                      Text(
                        expandedNotes[itemKey] ?? false ? 'Hide' : 'View All',
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryColor,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        expandedNotes[itemKey] ?? false
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 18,
                        color: primaryColor,
                      ),
                    ],
                  ),
                ),
                if (expandedNotes[itemKey] ?? false) ...[
                  SizedBox(height: 8),
                  ...(item['topics'] as List).whereType<Map>().map((topic) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: 4),
                            child:
                                Icon(Icons.circle, size: 8, color: typeColor),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              topic['topic_name']?.toString() ??
                                  'Untitled topic',
                              style: TextStyle(
                                fontSize: 13,
                                color: textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],

              // MCQ count indicator
              if (isMCQs) ...[
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.quiz_outlined, size: 16, color: quizColor),
                    SizedBox(width: 8),
                    Text(
                      '${item['File']?.length ?? 0} Questions',
                      style: TextStyle(
                        fontSize: 13,
                        color: textSecondary,
                      ),
                    ),
                    Spacer(),
                    TextButton(
                      onPressed: handleView,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size(0, 0),
                      ),
                      child: Text(
                        'View Questions',
                        style: TextStyle(
                          fontSize: 13,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 300.ms,
          curve: Curves.easeOutQuad,
        );
  }

  Widget _buildErrorCard(String message) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardBackground,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: dangerColor),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuizDialog(List<dynamic>? questions) {
    if (questions == null || questions.isEmpty) {
      CustomAlert.warning(context, 'No quiz questions available');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      'Quiz Questions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    Spacer(),
                    Text(
                      '${questions.length} Questions',
                      style: TextStyle(
                        fontSize: 14,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.all(16),
                  itemCount: questions.length,
                  separatorBuilder: (_, __) => Divider(height: 24),
                  itemBuilder: (context, index) {
                    final question = questions[index];
                    if (question is! Map) {
                      return Text('Invalid question format',
                          style: TextStyle(color: dangerColor));
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q${index + 1}: ${question['Question']?.toString() ?? 'No question text'}',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(height: 12),
                        _buildQuizOption('A', question['Option 1']),
                        _buildQuizOption('B', question['Option 2']),
                        _buildQuizOption('C', question['Option 3']),
                        _buildQuizOption('D', question['Option 4']),
                        SizedBox(height: 8),
                        Text(
                          'Answer: ${question['Answer']?.toString()?.toUpperCase() ?? 'Unknown'}',
                          style: TextStyle(
                            color: successColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text('Close', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuizOption(String letter, dynamic option) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$letter. ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              option?.toString() ?? 'N/A',
              style: TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Card(
          elevation: 0,
          margin: EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: cardBackground,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 200,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          SizedBox(height: 6),
                          Container(
                            width: 100,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                SizedBox(height: 6),
                Container(
                  width: 150,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ).animate().shimmer(delay: (100 * index).ms);
      },
    );
  }

  Widget _buildNotesFilterToggle() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textSecondary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.filter_alt_outlined, size: 18, color: textSecondary),
          SizedBox(width: 8),
          Text(
            'Filter:',
            style: TextStyle(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => showOnlyNotes = !showOnlyNotes),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: showOnlyNotes
                    ? notesColor.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: showOnlyNotes ? notesColor : Colors.grey[300]!,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    showOnlyNotes
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: showOnlyNotes ? notesColor : textSecondary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Only Notes',
                    style: TextStyle(
                      fontSize: 13,
                      color: showOnlyNotes ? notesColor : textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final weekItems = getAvailableWeeks().map((week) {
      return DropdownMenuItem<int>(
        value: week,
        child: Text('Week $week'),
      );
    }).toList();

    final courseItems = getCourseDropdownItems();

    // Ensure selected values match available items
    if (selectedCourse != null && courseItems.isNotEmpty &&
        !courseItems.any((item) => item.value == selectedCourse)) {
      selectedCourse = courseItems.first.value;
    }

    if (selectedWeek != null && weekItems.isNotEmpty &&
        !weekItems.any((item) => item.value == selectedWeek)) {
      selectedWeek = weekItems.first.value;
    }

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text('Course Content', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'downloads') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DownloadsViewerScreen()),
                );
              } else if (value == 'create') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CreateCourseContentScreen(teacherId: teacherId),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'downloads',
                child: Row(
                  children: [
                    Icon(Icons.download, color: primaryColor),
                    SizedBox(width: 8),
                    Text('Downloads'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'create',
                child: Row(
                  children: [
                    Icon(Icons.add, color: primaryColor),
                    SizedBox(width: 8),
                    Text('Create Content'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: _refreshData,
        color: primaryColor,
        child: isLoading && !isRefreshing
            ? _buildSkeletonLoader()
            : courseData == null || courseData!.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: textSecondary),
                        SizedBox(height: 16),
                        Text(
                          'No course content available',
                          style: TextStyle(fontSize: 16, color: textPrimary),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: fetchCourseContent,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text('Retry',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Course dropdown
                        DropdownButtonFormField<String>(
                          value: selectedCourse,
                          items: courseItems,
                          onChanged: (value) {
                            setState(() {
                              selectedCourse = value;
                              selectedWeek = providerWeek;
                              expandedNotes = {};
                            });
                          },
                          decoration: InputDecoration(
                            labelText: 'Select Course',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                  color: textSecondary.withOpacity(0.2)),
                            ),
                            filled: true,
                            fillColor: cardBackground,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          style: TextStyle(color: textPrimary, fontSize: 14),
                          borderRadius: BorderRadius.circular(12),
                          isExpanded: true,
                          dropdownColor: cardBackground,
                        ),
                        SizedBox(height: 16),

                        // Sections toggle
              _buildSectionButtons(),
              SizedBox(height: 16),

              // Week dropdown
                        DropdownButtonFormField<int>(
                          value: selectedWeek,
                          items: weekItems,
                          onChanged: (value) {
                            setState(() => selectedWeek = value);
                          },
                          decoration: InputDecoration(
                            labelText: 'Select Week',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                  color: textSecondary.withOpacity(0.2)),
                            ),
                            filled: true,
                            fillColor: cardBackground,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          style: TextStyle(color: textPrimary, fontSize: 14),
                          borderRadius: BorderRadius.circular(12),
                          isExpanded: true,
                          dropdownColor: cardBackground,
                        ),
                        SizedBox(height: 16),

              // Notes filter toggle
              _buildNotesFilterToggle(),
              SizedBox(height: 16),

                        // Content list header
                        Text(
                          'Course Materials',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        SizedBox(height: 12),

                        // Content items
              if (selectedWeek != null) ...[
                if (getCurrentWeekContent().isEmpty)
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 48,
                            color: textSecondary.withOpacity(0.3),
                          ),
                          SizedBox(height: 16),
                          Text(
                            showOnlyNotes
                                ? 'No notes available for this week'
                                : 'No content available for this week',
                            style: TextStyle(
                              fontSize: 14,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ...getCurrentWeekContent()
                    .map((content) =>
                    _buildContentItem(content, context))
                    .toList(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}