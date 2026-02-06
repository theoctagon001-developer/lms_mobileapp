import 'package:app_settings/app_settings.dart';
import 'package:awesome_bottom_bar/awesome_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:icons_plus/icons_plus.dart';

import '../alerts/custom_alerts.dart';
import '../auth/login_screen.dart';
import '../junior_side/Notification_Details.dart';
import 'Dashboard/Teacher_New_Home.dart';
import 'Teacher_Notification.dart';

class TeacherNewHome extends StatefulWidget {
  const TeacherNewHome({Key? key}) : super(key: key);

  @override
  State<TeacherNewHome> createState() => _TeacherNewHomeState();
}

class _TeacherNewHomeState extends State<TeacherNewHome>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _animationController;

  // Updated color scheme
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color secondaryColor = Color(0xFF3A0CA3);
  static const Color accentColor = Color(0xFF4CC9F0);
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);

  final List<Widget> _tabs = [
    TeacherNewHomeTab(),
    TeacherNewHomeTab(),
    TeacherNewHomeTab(),
    TeacherNewHomeTab(),
    // const HomeTab(),
    // CourseContentTab(
    //   studentId: 36,
    // ),
    // const TimetableTab(),
    // const AcademicReportTab(),
  ];

  final List<TabItem> _bottomBarItems = [
    const TabItem(
      icon: BoxIcons.bxs_dashboard, // Home Dashboard Icon
      title: 'Home',
    ),
    const TabItem(
      icon: BoxIcons.bxs_graduation, // Education/Graduation Cap
      title: 'Course',
    ),
    const TabItem(
      icon: BoxIcons.bx_calendar_event, // More specific calendar
      title: 'Course Content',
    ),
    const TabItem(
      icon: BoxIcons.bxs_trophy, // Trophy icon fits "Contests"
      title: "Contest's",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _selectedIndex = 0;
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
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: primaryColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      title: Text(
        _getAppBarTitle(),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ).animate().fadeIn(duration: 200.ms).slideX(
        begin: 0.2,
        end: 0,
        duration: 300.ms,
        curve: Curves.easeOutQuad,
      ),

      // actions: [
      //   IconButton(
      //     icon: Stack(
      //       children: [
      //         const Icon(BoxIcons.bx_bell, color: Colors.white, size: 26),
      //         Positioned(
      //           right: 0,
      //           top: 0,
      //           child: Container(
      //             padding: const EdgeInsets.all(4),
      //             decoration: const BoxDecoration(
      //               color: Colors.red,
      //               shape: BoxShape.circle,
      //             ),
      //             constraints: const BoxConstraints(
      //               minWidth: 12,
      //               minHeight: 12,
      //             ),
      //             child: const Text(
      //               '3',
      //               style: TextStyle(
      //                 color: Colors.white,
      //                 fontSize: 8,
      //                 fontWeight: FontWeight.bold,
      //               ),
      //               textAlign: TextAlign.center,
      //             ),
      //           ),
      //         )
      //       ],
      //     ),
      //     onPressed: () {
      //       Navigator.push(
      //         context,
      //         MaterialPageRoute(
      //           builder: (context) => TeacherNotification2Screen(),
      //         ),
      //       );
      //     },
      //   ),
      //   const SizedBox(width: 8),
      // ],
      actions: [
        IconButton(
          icon: Stack(
            children: [
              const Icon(BoxIcons.bx_bell, color: Colors.white, size: 26),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 12,
                    minHeight: 12,
                  ),
                  child: const Text(
                    '3',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            ],
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TeacherNotification2Screen(),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              BoxIcons.bx_log_out,
              color: Colors.white,
              size: 22,
            ),
          ),
          onPressed: () => _confirmLogout(),
        ),
        const SizedBox(width: 12),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(8),
        child: Container(),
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
    return 'LMS';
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
            child: _tabs[_selectedIndex],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: BottomBarFloating(
        items: _bottomBarItems,
        backgroundColor: Colors.transparent,
        color: textSecondary,
        colorSelected: primaryColor,
        indexSelected: _selectedIndex,
        paddingVertical: 12,
        onTap: (index) {
          if (index != _selectedIndex) {
            setState(() {
              _selectedIndex = index;
            });
            HapticFeedback.lightImpact();
            _animationController.reset();
            _animationController.forward();
          }
        },
      ),
    );
  }
}