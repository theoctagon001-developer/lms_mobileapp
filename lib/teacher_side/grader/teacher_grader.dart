// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:lmsv2/api/ApiConfig.dart';
// import 'dart:convert';
// import 'package:provider/provider.dart';
// import '../../Theme/theme.dart';
// import '../../alerts/custom_alerts.dart';
// import '../../provider/instructor_provider.dart';
// class GraderInfoScreen extends StatefulWidget {
//   const GraderInfoScreen({super.key});
//   @override
//   _GraderInfoScreenState createState() => _GraderInfoScreenState();
// }
//
// class _GraderInfoScreenState extends State<GraderInfoScreen> {
//   final String _apiUrl = "${ApiConfig.apiBaseUrl}Teachers/teacher-graders";
//   final String _feedbackApiUrl = "${ApiConfig.apiBaseUrl}Teachers/add-or-update-feedbacks";
//   List<dynamic> _activeGraders = [];
//   Map<String, dynamic> _previousGraders = {};
//   bool _isLoading = true;
//   String _currentSession = 'Spring-2f025';
//   String _searchQuery = '';
//   String? _selectedSession = 'All';
//   final TextEditingController _feedbackController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchGraderData();
//   }
//
//   Future<void> _fetchGraderData() async {
//     final instructorProvider = Provider.of<InstructorProvider>(context, listen: false);
//     final teacherId = instructorProvider.instructor?.id;
//
//     setState(() => _isLoading = true);
//     try {
//       final response = await http.get(
//         Uri.parse('$_apiUrl?teacher_id=$teacherId'),
//       );
//
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         setState(() {
//           _activeGraders = data['active_graders'] ?? [];
//           _previousGraders = data['previous_graders'] ?? {};
//           _isLoading = false;
//         });
//       } else {
//         _showError('Failed to load grader data');
//       }
//     } catch (e) {
//       _showError('Error: $e');
//     }
//     setState(() => _isLoading = false);
//   }
//
//   Future<void> _handleFeedbackAction(Map<String, dynamic> grader, String? feedback) async {
//     await CustomAlert.performWithLoading(
//       context: context,
//       loadingText: feedback == null ? 'Removing feedback...' : 'Saving feedback...',
//       task: () async {
//         try {
//           final response = await http.post(
//             Uri.parse(_feedbackApiUrl),
//             headers: {'Content-Type': 'application/json'},
//             body: json.encode({
//               'teacher_grader_id': grader['teacher_grader_id'],
//               'feedback': feedback,
//             }),
//           );
//
//           if (response.statusCode == 200) {
//             await _fetchGraderData();
//             return true;
//           }
//           throw Exception('Server responded with status ${response.statusCode}');
//         } catch (e) {
//           throw Exception('Failed to process request: $e');
//         }
//       },
//       successMessage: feedback == null
//           ? 'Feedback removed successfully'
//           : 'Feedback saved successfully',
//       errorMessage: feedback == null
//           ? 'Failed to remove feedback'
//           : 'Failed to save feedback',
//     );
//   }
//
//   void _showError(String message) {
//     CustomAlert.error(context, 'Error', message);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 2,
//       child: Scaffold(
//         appBar: AppBar(
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back, color: Colors.white),
//             onPressed: () => Navigator.pop(context),
//           ),
//           title: const Text(
//             'Your Graders',
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//           backgroundColor: AppTheme.primaryColor,
//           bottom: TabBar(
//             indicatorColor: Colors.white,
//             labelColor: Colors.white,
//             unselectedLabelColor: Colors.white.withOpacity(0.7),
//             tabs: const [
//               Tab(text: 'Current'),
//               Tab(text: 'Previous'),
//             ],
//           ),
//         ),
//         body: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//           children: [
//             const SizedBox(height: 8),
//             Expanded(
//               child: TabBarView(
//                 children: [
//                   _buildCurrentGraders(),
//                   _buildPreviousGraders(),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCurrentGraders() {
//     final filtered = _activeGraders.where((grader) =>
//     grader['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
//         grader['RegNo'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
//         (grader['type']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
//     ).toList();
//
//     return RefreshIndicator(
//       onRefresh: _fetchGraderData,
//       child: Column(
//         children: [
//           _buildCurrentSessionCard(),
//           const SizedBox(height: 8),
//           _buildSearchField('Search current graders...'),
//           const SizedBox(height: 8),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 ...filtered.map((grader) => _buildGraderCard(grader, true)).toList(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPreviousGraders() {
//     final sessions = _previousGraders.keys.toList();
//     final allGraders = _selectedSession == 'All'
//         ? _previousGraders
//         : {_selectedSession!: _previousGraders[_selectedSession] ?? []};
//
//     return RefreshIndicator(
//       onRefresh: _fetchGraderData,
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             child: _buildSessionDropdown(),
//           ),
//           _buildSearchField('Search previous graders...'),
//           const SizedBox(height: 8),
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 for (final session in allGraders.keys)
//                   ..._buildSessionGroup(session, allGraders[session]!),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   List<Widget> _buildSessionGroup(String session, List<dynamic> graders) {
//     final filtered = graders.where((grader) =>
//     grader['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
//         grader['RegNo'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
//         (grader['type']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
//     ).toList();
//
//     if (filtered.isEmpty) return [];
//
//     return [
//       Padding(
//         padding: const EdgeInsets.only(top: 16, bottom: 8),
//         child: Text(
//           session,
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: AppTheme.primaryColor,
//           ),
//         ),
//       ),
//       ...filtered.map((grader) => _buildGraderCard(grader, false)),
//     ];
//   }
//
//   Widget _buildCurrentSessionCard() {
//     return Card(
//       color: AppTheme.cardColor,
//       margin: const EdgeInsets.all(16),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//         side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.1)),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.calendar_today, size: 18, color: AppTheme.primaryColor),
//                 const SizedBox(width: 8),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Current Session:',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: AppTheme.secondaryTextColor,
//                       ),
//                     ),
//                     Text(
//                       _currentSession,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: AppTheme.textColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             Chip(
//               backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
//               label: Text(
//                 '${_activeGraders.length} Graders',
//                 style: TextStyle(
//                   color: AppTheme.primaryColor,
//                   fontSize: 12,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSessionDropdown() {
//     final sessions = ['All', ..._previousGraders.keys.toList()];
//     return DropdownButtonFormField<String>(
//       value: _selectedSession,
//       decoration: InputDecoration(
//         filled: true,
//         fillColor: AppTheme.backgroundColor,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide.none,
//         ),
//         suffixIcon: const Icon(Icons.arrow_drop_down, color: AppTheme.iconColor),
//       ),
//       items: sessions.map((session) => DropdownMenuItem(
//         value: session,
//         child: Text(
//           session,
//           style: const TextStyle(fontSize: 14),
//         ),
//       )).toList(),
//       onChanged: (value) => setState(() => _selectedSession = value),
//     );
//   }
//
//   Widget _buildSearchField(String hint) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: TextField(
//         decoration: InputDecoration(
//           filled: true,
//           fillColor: AppTheme.backgroundColor,
//           hintText: hint,
//           prefixIcon: const Icon(Icons.search, size: 20, color: AppTheme.iconColor),
//           contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: BorderSide.none,
//           ),
//         ),
//         onChanged: (value) => setState(() => _searchQuery = value),
//       ),
//     );
//   }
//
//   Widget _buildGraderCard(Map<String, dynamic> grader, bool isCurrent) {
//     return Card(
//       color: AppTheme.cardColor,
//       margin: const EdgeInsets.only(bottom: 12),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           children: [
//             ListTile(
//               leading: CircleAvatar(
//                 radius: 20,
//                 backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
//                 backgroundImage: grader['image'] != null
//                     ? NetworkImage(grader['image'])
//                     : null,
//                 child: grader['image'] == null
//                     ? const Icon(Icons.person, size: 18, color: AppTheme.iconColor)
//                     : null,
//               ),
//               title: Text(
//                 grader['name'],
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: AppTheme.textColor,
//                 ),
//               ),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     grader['RegNo'],
//                     style: const TextStyle(
//                       fontSize: 12,
//                       color: AppTheme.secondaryTextColor,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     'Type: ${grader['type'] ?? 'N/A'}',
//                     style: const TextStyle(
//                       fontSize: 12,
//                       color: AppTheme.secondaryTextColor,
//                     ),
//                   ),
//                   if (isCurrent) ...[
//                     const SizedBox(height: 4),
//                     Text(
//                       'Section: ${grader['section']}',
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: AppTheme.secondaryTextColor,
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             if (grader['feedback'] != null) ...[
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Feedback:',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: AppTheme.secondaryTextColor,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: AppTheme.backgroundColor,
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Text(
//                         grader['feedback'],
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: AppTheme.textColor,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       style: OutlinedButton.styleFrom(
//                         backgroundColor: grader['feedback'] == null
//                             ? Colors.green.withOpacity(0.1)
//                             : Colors.blue.withOpacity(0.1),
//                         side: BorderSide(
//                             color: grader['feedback'] == null ? Colors.green : Colors.blue),
//                         padding: const EdgeInsets.symmetric(vertical: 8),
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8)),
//                       ),
//                       onPressed: () => _showFeedbackBottomSheet(grader),
//                       child: Text(
//                         grader['feedback'] == null ? 'Add Feedback' : 'Update Feedback',
//                         style: TextStyle(
//                           color: grader['feedback'] == null ? Colors.green : Colors.blue,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//                   ),
//                   if (grader['feedback'] != null) ...[
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: OutlinedButton(
//                         style: OutlinedButton.styleFrom(
//                           backgroundColor: Colors.red.withOpacity(0.1),
//                           side: const BorderSide(color: Colors.red),
//                           padding: const EdgeInsets.symmetric(vertical: 8),
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8)),
//                         ),
//                         onPressed: () => _handleFeedbackAction(grader, null),
//                         child: const Text(
//                           'Remove Feedback',
//                           style: TextStyle(color: Colors.red, fontSize: 12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   void _showFeedbackBottomSheet(Map<String, dynamic> grader) {
//     _feedbackController.text = grader['feedback'] ?? '';
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) => Padding(
//         padding: EdgeInsets.only(
//           bottom: MediaQuery.of(context).viewInsets.bottom,
//         ),
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: AppTheme.cardColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         grader['name'],
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: AppTheme.textColor,
//                         ),
//                       ),
//                       Text(
//                         'Session: ${grader['session'] ?? _currentSession}',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: AppTheme.secondaryTextColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.close),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _feedbackController,
//                 maxLines: 3,
//                 decoration: InputDecoration(
//                   labelText: 'Feedback',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       style: OutlinedButton.styleFrom(
//                         backgroundColor: AppTheme.cardColor,
//                         side: BorderSide(color: AppTheme.primaryColor),
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       onPressed: () => Navigator.pop(context),
//                       child: Text(
//                         'Cancel',
//                         style: TextStyle(color: AppTheme.primaryColor),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppTheme.primaryColor,
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       onPressed: () async {
//                         final feedback = _feedbackController.text.trim();
//                         Navigator.pop(context);
//                         await _handleFeedbackAction(grader, feedback);
//                       },
//                       child: const Text(
//                         'Save',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _feedbackController.dispose();
//     super.dispose();
//   }
// }
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lmsv2/api/ApiConfig.dart';
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../alerts/custom_alerts.dart';
import '../../provider/instructor_provider.dart';

class GraderInfoScreen extends StatefulWidget {
  const GraderInfoScreen({super.key});

  @override
  _GraderInfoScreenState createState() => _GraderInfoScreenState();
}

class _GraderInfoScreenState extends State<GraderInfoScreen> {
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

  final String _apiUrl = "${ApiConfig.apiBaseUrl}Teachers/teacher-graders";
  final String _feedbackApiUrl = "${ApiConfig.apiBaseUrl}Teachers/add-or-update-feedbacks";
  final String _requestGraderUrl =
      "${ApiConfig.apiBaseUrl}Admin/grader_req/add";

  List<dynamic> _activeGraders = [];
  Map<String, dynamic> _previousGraders = {};
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _searchQuery = '';
  String? _selectedSession = 'All';
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchGraderData();
  }

  Future<void> _fetchGraderData() async {
    try {
      final instructorProvider =
          Provider.of<InstructorProvider>(context, listen: false);
      final teacherId = instructorProvider.instructor?.id;

      if (!_isRefreshing) {
        setState(() => _isLoading = true);
      }

      final response = await http.get(
        Uri.parse('$_apiUrl?teacher_id=$teacherId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _activeGraders = data['active_graders'] ?? [];
          _previousGraders = data['previous_graders'] ?? {};
          _isLoading = false;
          _isRefreshing = false;
        });
      } else {
        final errorData = json.decode(response.body);
        CustomAlert.error(context, 'Failed!',
            errorData['message'] ?? 'Failed to load grader data');
        setState(() {
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (e) {
      CustomAlert.error(
          context, 'Error!', 'An error occurred while fetching data: $e');
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _handleFeedbackAction(Map<String, dynamic> grader, String? feedback) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse(_feedbackApiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'teacher_grader_id': grader['teacher_grader_id'],
          'feedback': feedback,
        }),
      );

      if (response.statusCode == 200) {
        await _fetchGraderData();
        CustomAlert.success(
            context,
            feedback == null
                ? 'Feedback removed successfully'
                : 'Feedback saved successfully');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to save feedback');
      }
    } catch (e) {
      CustomAlert.error(context, 'Error!', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _requestGrader(Map<String, dynamic> grader) async {
    setState(() => _isLoading = true);
    try {
      final instructorProvider =
          Provider.of<InstructorProvider>(context, listen: false);
      final teacherId = instructorProvider.instructor?.id;

      final response = await http.post(
        Uri.parse(_requestGraderUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'grader_id': grader['grader_id'],
          'teacher_id': teacherId,
        }),
      );

      if (response.statusCode == 200) {
        // Update the local state to show the request was successful
        setState(() {
          _previousGraders = _previousGraders.map((key, value) {
            final updatedGraders = value.map((g) {
              if (g['grader_id'] == grader['grader_id']) {
                return {...g, 'CanBeRequested': 'Requested'};
              }
              return g;
            }).toList();
            return MapEntry(key, updatedGraders);
          });
        });
        CustomAlert.success(context, 'Request sent successfully!');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to send request');
      }
    } catch (e) {
      CustomAlert.error(context, 'Error!', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: lightBackground,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Your Graders',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: primaryColor,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withOpacity(0.7),
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Current'),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Text(
                        _activeGraders.length.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Previous'),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Text(
                        _previousGraders.values
                            .fold(0, (sum, list) => sum + (list as List).length)
                            .toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: _isLoading
            ? _buildSkeletonLoader()
            : RefreshIndicator(
                onRefresh: () async {
                  setState(() => _isRefreshing = true);
                  await _fetchGraderData();
                },
                color: primaryColor,
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildCurrentGraders(),
                          _buildPreviousGraders(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCurrentGraders() {
    final filtered = _activeGraders.where((grader) =>
    grader['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
        grader['RegNo'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (grader['type']?.toString().toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
    ).toList();

    return Column(
      children: [
        _buildSearchField('Search current graders...'),
        const SizedBox(height: 8),
        Expanded(
          child: _activeGraders.isEmpty
              ? _buildEmptyState('No graders assigned for current session')
              : filtered.isEmpty
                  ? _buildEmptyState('No matching graders found')
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) =>
                          _buildGraderCard(filtered[index], true),
                    ),
        ),
      ],
    );
  }

  Widget _buildPreviousGraders() {
    final sessions = _previousGraders.keys.toList();
    final allGraders = _selectedSession == 'All'
        ? _previousGraders
        : {_selectedSession!: _previousGraders[_selectedSession] ?? []};

    final totalPreviousGraders = _previousGraders.values
        .fold(0, (sum, list) => sum + (list as List).length);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _buildSessionDropdown(sessions),
        ),
        _buildSearchField('Search previous graders...'),
        const SizedBox(height: 8),
        Expanded(
          child: totalPreviousGraders == 0
              ? _buildEmptyState('No previous graders found')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: allGraders.keys.length,
                  itemBuilder: (context, index) {
                    final session = allGraders.keys.elementAt(index);
                    final graders = allGraders[session]!;
                    final filteredGraders = graders
                        .where((grader) =>
                            grader['name']
                                .toString()
                                .toLowerCase()
                                .contains(_searchQuery.toLowerCase()) ||
                            grader['RegNo']
                                .toString()
                                .toLowerCase()
                                .contains(_searchQuery.toLowerCase()) ||
                            (grader['type']
                                    ?.toString()
                                    .toLowerCase()
                                    .contains(_searchQuery.toLowerCase()) ??
                                false))
                        .toList();

                    if (filteredGraders.isEmpty) return const SizedBox();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Row(
                            children: [
                              Text(
                                session,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: primaryColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: primaryColor.withOpacity(0.1),
                                ),
                                child: Text(
                                  filteredGraders.length.toString(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...filteredGraders
                            .map((grader) => _buildGraderCard(grader, false)),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSessionDropdown(List<String> sessions) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: textSecondary.withOpacity(0.2),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSession,
          icon: Icon(
            Bootstrap.chevron_down,
            size: 14,
            color: textSecondary,
          ),
          items: ['All', ...sessions].map((String value) {
            int count = value == 'All'
                ? _previousGraders.values.expand((x) => x).length
                : (_previousGraders[value]?.length ?? 0);
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                '$value ($count)',
                style: const TextStyle(
                  fontSize: 13,
                  color: textPrimary,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() {
              _selectedSession = newValue!;
            });
          },
        ),
      ),
    );
  }

  Widget _buildSearchField(String hint) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        decoration: InputDecoration(
          filled: true,
          fillColor: cardBackground,
          hintText: hint,
          prefixIcon: Icon(Icons.search, size: 20, color: textSecondary),
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) => setState(() => _searchQuery = value),
      ),
    );
  }

  Widget _buildGraderCard(Map<String, dynamic> grader, bool isCurrent) {
    final canBeRequested = grader['CanBeRequested']?.toString();
    final requestText = grader['Text']?.toString() ?? '';
    final hasFeedback = grader['feedback'] != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: primaryColor.withOpacity(0.1),
                  ),
                  child: grader['image'] != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: Image.network(
                            grader['image'],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.person,
                              size: 24,
                              color: primaryColor,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.person,
                          size: 24,
                          color: primaryColor,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        grader['name'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        grader['RegNo'],
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Type: ${grader['type'] ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Section: ${grader['section']}',
                          style: TextStyle(
                            fontSize: 13,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (hasFeedback) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lightBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feedback',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      grader['feedback'],
                      style: const TextStyle(
                        fontSize: 13,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            // Request button section (only for previous graders)
            if (!isCurrent && canBeRequested != null) ...[
              if (canBeRequested == 'No')
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    requestText,
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              if (canBeRequested == 'Yes' || canBeRequested == 'Requested')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: canBeRequested == 'Requested'
                        ? null
                        : () => _requestGrader(grader),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canBeRequested == 'Requested'
                          ? previousColor
                          : successColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: Text(
                      canBeRequested == 'Requested'
                          ? 'Request Sent'
                          : 'Request Grader',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
            // Feedback buttons section
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _showFeedbackBottomSheet(grader),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: hasFeedback
                          ? primaryColor.withOpacity(0.1)
                          : successColor.withOpacity(0.1),
                      side: BorderSide(
                        color: hasFeedback ? primaryColor : successColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: Text(
                      hasFeedback ? 'Update Feedback' : 'Add Feedback',
                      style: TextStyle(
                        color: hasFeedback ? primaryColor : successColor,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                if (hasFeedback) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _handleFeedbackAction(grader, null),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: dangerColor.withOpacity(0.1),
                        side: BorderSide(color: dangerColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        'Remove Feedback',
                        style: TextStyle(
                          color: dangerColor,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(
          begin: 0.1,
          duration: 250.ms,
          curve: Curves.easeOutQuad,
        );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Bootstrap.people,
            size: 48,
            color: textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showFeedbackBottomSheet(Map<String, dynamic> grader) {
    _feedbackController.text = grader['feedback'] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Feedback for ${grader['name']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Enter your feedback...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      side: BorderSide(color: primaryColor),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final feedback = _feedbackController.text.trim();
                      Navigator.pop(context);
                      await _handleFeedbackAction(grader, feedback);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Save Feedback',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return TabBarView(
      children: [
        // Current graders skeleton
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: cardBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 3,
                itemBuilder: (_, __) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        // Previous graders skeleton
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: cardBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: cardBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 4,
                itemBuilder: (_, __) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }
}