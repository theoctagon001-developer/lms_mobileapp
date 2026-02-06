import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/Parent/parent_notification.dart';
import 'package:lmsv2/Parent/parent_profile.dart';
import 'package:lmsv2/auth/login_screen.dart';
import 'package:provider/provider.dart';

import '../alerts/calendar.dart';
import '../alerts/custom_alerts.dart';
import '../api/ApiConfig.dart';
import '../provider/SelectedChildProvider.dart';
import '../provider/parent_provider.dart';
import '../provider/student_provider.dart';
import 'First_View.dart';

class ParentChildSelectionScreen extends StatefulWidget {
  const ParentChildSelectionScreen({Key? key}) : super(key: key);

  @override
  State<ParentChildSelectionScreen> createState() =>
      _ParentChildSelectionScreenState();
}

class _ParentChildSelectionScreenState
    extends State<ParentChildSelectionScreen> {
  // Color Scheme - Same as StudentHome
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

  Child? _selectedChild;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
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

  Widget _buildNoticeSection() {
    return Consumer<ParentProvider>(
      builder: (context, provider, _) {
        final notice = provider.parent?.notice ?? '';
        if (notice.isEmpty || notice.trim().toLowerCase() == 'no activity')
          return SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Bootstrap.info_circle,
                      size: 20,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Important Notice',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          notice,
                          style: TextStyle(
                            fontSize: 13,
                            color: textSecondary.withOpacity(0.8),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 150.ms).slideY(
                  begin: 0.1,
                  end: 0,
                  duration: 250.ms,
                  curve: Curves.easeOutQuad,
                ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _confirmLogout();
        }
      },
      child: Scaffold(
        backgroundColor: lightBackground,
        appBar: AppBar(
          elevation: 0,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 8),
              Text(
                'Parent Dashbaord',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          iconTheme: IconThemeData(color: Colors.white),
          actions: [
            // Notification icon with badge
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
                      constraints:
                          const BoxConstraints(minWidth: 12, minHeight: 12),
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
                    builder: (context) => const ParentNotificationScreen(),
                  ),
                );
              },
            ),

            // Three-dot menu button
            PopupMenuButton<int>(
              icon: const Icon(BoxIcons.bx_dots_vertical_rounded,
                  color: Colors.white),
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              onSelected: (value) {
                if (value == 1) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ParentProfileScreen(),
                    ),
                  );
                } else if (value == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AcademicCalendarScreen(),
                    ),
                  );
                  // Add calendar screen navigation here
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 1,
                  child: Row(
                    children: const [
                      Icon(BoxIcons.bx_user, size: 20, color: Colors.black),
                      SizedBox(width: 10),
                      Text("Profile"),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 2,
                  child: Row(
                    children: const [
                      Icon(BoxIcons.bx_calendar, size: 20, color: Colors.black),
                      SizedBox(width: 10),
                      Text("Calendar"),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
          ],

          // Make back button white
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
        ),
        extendBody: true, // To handle bottom padding properly
        body: Consumer<ParentProvider>(
          builder: (context, parentProvider, _) {
            final parent = parentProvider.parent;
            final children = parentProvider.children;

            if (parent == null) {
              return _buildSkeletonLoader();
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildParentGreeting(parent),
                  const SizedBox(height: 5),
                  _buildNoticeSection(),
                  const SizedBox(height: 24),
                  const Text(
                    "Select Your Child",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ).animate().fadeIn(delay: 50.ms).slideY(
                        begin: -4,
                        end: 0,
                        duration: 200.ms,
                      ),
                  const SizedBox(height: 12),
                  _buildChildrenGrid(children),
                  const SizedBox(height: 24),
                  _buildActionButtons(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildParentGreeting(Parent parent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Row(
        children: [
          // Greeting icon
          Icon(
            _getGreetingIcon(),
            size: 28,
            color: primaryColor,
          ),
          const SizedBox(width: 12),
          // Greeting text
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: const TextStyle(
                  fontSize: 16,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                parent.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ],
      ).animate().fadeIn(delay: 100.ms).slideY(
            begin: 0.1,
            end: 0,
            duration: 250.ms,
            curve: Curves.easeOutQuad,
          ),
    );
  }

  IconData _getGreetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 12) return BoxIcons.bx_sun;
    if (hour < 17) return BoxIcons.bx_sun;
    return BoxIcons.bx_moon;
  }
  Widget _buildChildrenGrid(List<Child> children) {
    if (children.isEmpty) {
      return _buildNoChildrenCard();
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9, // Adjusted to prevent overflow
      ),
      itemCount: children.length,
      itemBuilder: (context, index) {
        return _buildChildCard(children[index]);
      },
    );
  }

  Widget _buildChildCard(Child child) {
    final isSelected = _selectedChild?.id == child.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedChild = isSelected ? null : child;
        });
      },
      child: AnimatedContainer(
        duration: 300.ms,
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          // Added padding to prevent overflow
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Child image with proper spacing
              Container(
                width: 70,
                height: 70,
                margin: const EdgeInsets.only(bottom: 8),
                // Added margin
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: ClipOval(
                  child: child.image.isNotEmpty
                      ? Image.network(
                          child.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.person,
                            size: 30,
                            color: textSecondary.withOpacity(0.5),
                          ),
                        )
                      : Icon(
                          Icons.person,
                          size: 30,
                          color: textSecondary.withOpacity(0.5),
                        ),
                ),
              ),
              // Child name
              Text(
                child.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Registration number
              Text(
                child.regno,
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
              // Section if available
              if (child.section != null && child.section!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    child.section!,
                    style: TextStyle(
                      fontSize: 11,
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              // Selection indicator
              // if (isSelected)
              //   const Padding(
              //     padding: EdgeInsets.only(top: 6),
              //     child: Icon(
              //       Icons.check_circle,
              //       size: 20,
              //       color: successColor,
              //     ),
              //   ),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 100.ms).slideY(
            begin: 0.1,
            end: 0,
            duration: 250.ms,
            curve: Curves.easeOutQuad,
          ),
    );
  }

  Widget _buildNoChildrenCard() {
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
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              BoxIcons.bx_user_voice,
              size: 48,
              color: primaryColor.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No children registered',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textSecondary.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Please contact administration',
              style: TextStyle(
                fontSize: 13,
                color: textSecondary.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton(
          onPressed: _selectedChild != null
              ? () => _onChildSelected(context, _selectedChild!)
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Continue',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {
            if (_selectedChild != null) {
              setState(() => _selectedChild = null);
            } else {
              _confirmLogout();
            }
          },
          child: Text(
            _selectedChild != null ? 'Back' : 'Cancel',
            style: TextStyle(
              color: textSecondary,
              fontSize: 14,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 150.ms);
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        children: [
          // Skeleton parent card
          Container(
            height: 130,
            decoration: BoxDecoration(
              color: textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 24),
          // Skeleton title
          Container(
            width: 150,
            height: 20,
            color: textSecondary.withOpacity(0.1),
          ),
          const SizedBox(height: 12),
          // Skeleton grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: cardBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          // Skeleton button
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }

  void _onChildSelected(BuildContext context, Child child) async {
    try {
      final parentProvider =
          Provider.of<ParentProvider>(context, listen: false);
      CustomAlert.loading(
          context, 'Loading', 'Preparing ${child.name}\'s profile...');
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}parents/getStudent/data?student_id=${child.id}&parent_id=${parentProvider.parent?.id}'),
        headers: {'Content-Type': 'application/json'},
      );
      Navigator.pop(context);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final selectedChildProvider =
            Provider.of<SelectedChildProvider>(context, listen: false);
        final studentProvider =
            Provider.of<StudentProvider>(context, listen: false);
        selectedChildProvider.setSelectedChild(child);
        studentProvider.setStudent('student', data);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChildProfileScreen()),
        );
      } else {
        CustomAlert.error(
          context,
          'Failed to load profile',
          'Server responded with status code ${response.statusCode}.',
        );
      }
    } catch (e) {
      Navigator.pop(context);
      CustomAlert.error(
        context,
        'Error',
        'An unexpected error occurred while loading ${child.name}\'s profile.\n\nDetails: $e',
      );
    }
  }
}
