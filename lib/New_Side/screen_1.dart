import 'package:flutter/material.dart';
import 'package:lmsv2/New_Side/screen_2.dart';
import 'package:lmsv2/New_Side/screen_3.dart';
import 'package:lmsv2/New_Side/screen_four.dart';
import 'package:provider/provider.dart';

import '../alerts/custom_alerts.dart';
import '../auth/login_screen.dart';
import '../provider/student_provider.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:icons_plus/icons_plus.dart';



import 'package:provider/provider.dart';



class HODProfileScreen extends StatefulWidget {
  const HODProfileScreen({Key? key}) : super(key: key);

  @override
  State<HODProfileScreen> createState() => _HODProfileScreenState();
}

class _HODProfileScreenState extends State<HODProfileScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color backgroundColor = Color(0xFFF8F9FA);

  static const Color activeColor = Color(0xFF4CC9F0);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundColor,
      extendBody: true,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 8),
         Text(
                'HOD',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: 'Poppins',
                ),
              ),
        ],
      ),
      iconTheme: IconThemeData(color: Colors.white),
      centerTitle: true,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor, activeColor],
            // [Color(0xFF4361EE), Color(0xFF3A0CA3)]
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await CustomAlert.confirm(
      context,
      'Are you sure you want to logout?',
    );

    if (shouldLogout == true) {
      // Perform logout logic
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => Login()),
            (Route<dynamic> route) => false,
      );
    }
  }

  String _getAppBarTitle() {
    return 'Junior Lecturer';
  }

  Widget _buildBody() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Stack(
        children: [
          // Background design elements with updated colors
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.withOpacity(0.07),
              ),
            ),
          ),
          // Main content
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: const ParentHomeTab(),
          ),
        ],
      ),
    );
  }
}




class ParentHomeTab extends StatefulWidget {
  const ParentHomeTab({Key? key}) : super(key: key);

  @override
  State<ParentHomeTab> createState() => _ParentHomeTabState();
}

class _ParentHomeTabState extends State<ParentHomeTab> {
  Timer? _timer;
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color previousColor = Color(0xFF6C757D);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color successColor = Color(0xFF28A745);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color dangerColor = Color(0xFFDC3545);
  static const Color cardBackground = Colors.white;
  static const Color lightBackground = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    // Refresh the UI every minute to update current class highlighting
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                _buildQuickAccessSections(),
              ],
            ),
          ),
        );

  }


/////////////////////////////////fault////////////////////////////////////
//   {
//   'title': 'Manage Course Allocation For Honor',
//   'icon': BoxIcons.bx_user_check,
//   'color': const Color(0xFF9C27B0),
//   },
  Widget _buildQuickAccessSections() {
    final List<Map<String, dynamic>> quickAccess = [
      {
        'title': 'Create New Honor Section',
        'icon': BoxIcons.bx_book_alt,
        'color': const Color(0xFF2196F3),
      },

      {
        'title': 'End Session',
        'icon': BoxIcons.bxs_detail,
        'color': const Color(0xFF2196F3),
      },

    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Quick Access',
                    style: TextStyle(
                      fontSize: 17, // Slightly smaller for better hierarchy
                      fontWeight: FontWeight.w600, // Semi-bold instead of bold
                      color:
                      textPrimary, // Using your theme's primary text color
                      letterSpacing: -0.3, // Tighter letter spacing
                    ),
                  ),
                  const SizedBox(width: 8), // Spacing between text and icon
                  Icon(
                    Bootstrap
                        .thunderbolt, // Lightning bolt icon for "quick" concept
                    size: 16,
                    color: activeColor, // Using your activeColor for accent
                  ),
                ],
              ).animate().fadeIn(delay: 50.ms).slideY(
                begin: -4,
                end: 0,
                duration: 200.ms,
              ),
              TextButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    builder: (context) => _buildQuickActionsSheet(),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: quickAccess.length,
          itemBuilder: (context, index) {
            final item = quickAccess[index];
            return _buildQuickAccessCards(item);
          },
        ),
      ],
    );
  }

  static const Color cardColor = Colors.white;

  Widget _buildQuickAccessCards(Map<String, dynamic> item) {
    return SizedBox(
      width: 110, // Fixed width
      height: 100, // Increased height to prevent overflow
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {

            if (item['title'] == 'Create New Honor Section') {
              Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => Honor()));
            }
            else if (item['title'] == 'End Session') {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => EndSession()));
            }
            // else if (item['title'] == 'Transcript') {
            //   Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //           builder: (context) => StudentTranscriptScreen(
            //             studentId: studentProvider.student!.id,
            //           )));
            // } else if (item['title'] == 'Courses') {
            //   Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //           builder: (context) => ParentCoursesScreen(
            //             studentId: studentProvider.student!.id,
            //           )));
            // } else if (item['title'] == 'Degree Courses') {
            //   Navigator.push(
            //     context,
            //     MaterialPageRoute(
            //         builder: (context) => const DegreeCoursesScreen()),
            //   );
            // } else if (item['title'] == 'Attendance') {
            //   Navigator.push(
            //     context,
            //     MaterialPageRoute(
            //         builder: (context) => ParentAttendanceOverviewScreen()),
            //   );
            // }
          },
          child: Padding(
            padding: const EdgeInsets.all(8), // Reduced padding
            child: Column(
              mainAxisSize: MainAxisSize.min, // Added to prevent overflow
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10), // Reduced padding
                  decoration: BoxDecoration(
                    color: item['color'].withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: item['color'].withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    item['icon'],
                    color: item['color'],
                    size: 20, // Reduced icon size
                  ),
                ),
                const SizedBox(height: 6), // Reduced spacing
                Text(
                  item['title'],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11, // Reduced font size
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionsSheet() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: textSecondary,
                borderRadius: BorderRadius.all(
                  Radius.circular(10),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              children: [
                _buildQuickActionItem(
                    BoxIcons.bx_book_alt, 'Courses', const Color(0xFF2196F3)),
                _buildQuickActionItem(BoxIcons.bx_user_check, 'Attendance',
                    const Color(0xFF9C27B0)),
                _buildQuickActionItem(BoxIcons.bxs_detail, 'Task\nSummary',
                    const Color(0xFF2196F3)),
                _buildQuickActionItem(
                    BoxIcons.bx_file, 'Transcript', primaryColor),
                _buildQuickActionItem(
                    BoxIcons.bx_edit_alt, 'Exams', const Color(0xFFF44336)),
              ],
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
  }

  Widget _buildQuickActionItem(IconData icon, String label, Color color) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        final studentProvider =
        Provider.of<StudentProvider>(context, listen: false);

        // if (label == 'Exams') {
        //   Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //           builder: (context) => ExamResultsScreenParent(
        //             studentId: studentProvider.student!.id,
        //           )));
        // } else if (label == 'Task\nSummary' || label == 'Task Summary') {
        //   Navigator.push(context,
        //       MaterialPageRoute(
        //           builder: (context) => EvaluatedTasksScreenParent()));
        // } else if (label == 'Transcript') {
        //   Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //           builder: (context) => StudentTranscriptScreen(
        //             studentId: studentProvider.student!.id,
        //           )));
        // } else if (label == 'Courses') {
        //   Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //           builder: (context) => ParentCoursesScreen(
        //             studentId: studentProvider.student!.id,
        //           )));
        // } else if (label == 'Attendance') {
        //   Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //         builder: (context) => const AttendanceOverviewScreen()),
        //   );
        // }
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
        ],
      ).animate().fadeIn(delay: 100.ms).slideY(
        begin: 0.2,
        end: 0,
        delay: 100.ms,
        duration: 300.ms,
        curve: Curves.easeOutQuad,
      ),
    );
  }
}


