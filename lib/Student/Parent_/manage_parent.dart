import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:provider/provider.dart';

import '../../alerts/custom_alerts.dart';
import '../../api/ApiConfig.dart';
import '../../provider/student_provider.dart';

class ParentRestrictionsScreen extends StatefulWidget {
  const ParentRestrictionsScreen({Key? key}) : super(key: key);

  @override
  State<ParentRestrictionsScreen> createState() =>
      _ParentRestrictionsScreenState();
}

class _ParentRestrictionsScreenState extends State<ParentRestrictionsScreen> {
  late Future<Map<String, dynamic>> _restrictionsData;
  String? _selectedParentId;
  String _searchQuery = '';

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

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _restrictionsData = _fetchRestrictionsData();
    });
  }

  Future<Map<String, dynamic>> _fetchRestrictionsData() async {
    final studentId =
        Provider.of<StudentProvider>(context, listen: false).student?.id;
    if (studentId == null) {
      throw Exception('Student ID not available');
    }

    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Students/parents-restrictions?student_id=$studentId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is! Map<String, dynamic> || data['status'] != true) {
          throw Exception('Invalid API response structure');
        }

        final responseData = data['data'] as Map<String, dynamic>;

        // Initialize parents list if null
        final parents = (responseData['parents'] as List<dynamic>?) ?? [];

        // Set first parent as selected if available
        if (parents.isNotEmpty) {
          _selectedParentId = parents.first['parent_id']?.toString();
        }

        return responseData;
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> _updateRestriction({
    required String parentId,
    required String studentId,
    required String courseId,
    required String restrictionType,
    required bool isAllowed,
    String? restrictionId,
  }) async {
    try {
      if (!isAllowed) {
        // Delete restriction if it exists
        if (restrictionId != null) {
          final response = await http.delete(
            Uri.parse(
                '${ApiConfig.apiBaseUrl}Students/restricted-parent-courses/delete/$restrictionId'),
          );

          if (response.statusCode == 200) {
            CustomAlert.success(context, 'Permission updated successfully');
            _loadData(); // Refresh the whole screen
          } else {
            throw Exception('Failed to delete restriction');
          }
        }
      } else {
        final response = await http.post(
          Uri.parse(
              '${ApiConfig.apiBaseUrl}Students/restricted-parent-courses/add'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode({
            'parent_id': parentId,
            'student_id': studentId,
            'course_id': courseId,
            'restriction_type': restrictionType,
          }),
        );

        if (response.statusCode == 201) {
          CustomAlert.success(context, 'Permission updated successfully');
          _loadData(); // Refresh the whole screen
        } else {
          String error = response.body;

          throw Exception(
              'Failed to add restriction  $error["error"].toString()');
        }
      }
    } catch (e) {
      CustomAlert.error(context, 'Error', e.toString());
    }
  }

  Widget _buildParentSelector(List<dynamic> parents) {
    final filteredParents = parents.where((parent) {
      final name = parent['name']?.toString().toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();
      return name.contains(query);
    }).toList();

    if (filteredParents.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            'No parents found',
            style: TextStyle(color: textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search parents...',
              prefixIcon: Icon(Icons.search, color: textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButtonFormField<String>(
            value: _selectedParentId,
            decoration: InputDecoration(
              labelText: 'Select Parent',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: filteredParents.map((parent) {
              return DropdownMenuItem<String>(
                value: parent['parent_id']?.toString(),
                child: Text(
                  '${parent['name'] ?? 'Unknown'} (${parent['relation'] ?? 'Unknown'})',
                  style: TextStyle(color: textPrimary),
                ),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedParentId = value),
          ),
        ),
      ],
    );
  }

  Widget _buildParentInfo(Map<String, dynamic> parent) {
    return Card(
      margin: const EdgeInsets.all(16),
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
            Text(
              parent['name']?.toString() ?? 'Unknown',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
                'Relation', parent['relation']?.toString() ?? 'Unknown'),
            _buildInfoRow(
                'Contact', parent['contact']?.toString() ?? 'Unknown'),
            _buildInfoRow(
                'Address', parent['address']?.toString() ?? 'Unknown'),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text('$label:',
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: textSecondary,
                )),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionButton({
    required String label,
    required bool isAllowed,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 120, // Fixed width to accommodate "Not Allowed"
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isAllowed
              ? Colors.green.withOpacity(0.08)
              : Colors.red.withOpacity(0.08),
          foregroundColor: isAllowed ? Colors.green[700] : Colors.red[700],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: isAllowed
                  ? Colors.green.withOpacity(0.3)
                  : Colors.red.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isAllowed ? Icons.check_circle_outline : Icons.highlight_off,
              size: 16,
              color: isAllowed ? Colors.green[700] : Colors.red[700],
            ),
            const SizedBox(width: 6),
            Text(
              isAllowed ? 'Allowed' : 'Not Allowed',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestrictionCard({
    required String courseName,
    required Map<String, dynamic> restrictions,
    required String parentId,
    required String courseId,
  }) {
    final studentId =
        Provider.of<StudentProvider>(context, listen: false).student?.id;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            Text(
              courseName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Access Permissions:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Core',
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildPermissionButton(
                      label: 'Core',
                      isAllowed: restrictions['core']?['status'] == 'Allowed',
                      onTap: () {
                        if (studentId == null) return;
                        _updateRestriction(
                          parentId: parentId,
                          studentId: studentId.toString(),
                          courseId: courseId,
                          restrictionType: 'core',
                          isAllowed:
                              restrictions['core']?['status'] == 'Allowed',
                          restrictionId: restrictions['core']?['restriction_id']
                              ?.toString(),
                        );
                      },
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tasks',
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildPermissionButton(
                      label: 'Tasks',
                      isAllowed: restrictions['task']?['status'] == 'Allowed',
                      onTap: () {
                        if (studentId == null) return;
                        _updateRestriction(
                          parentId: parentId,
                          studentId: studentId.toString(),
                          courseId: courseId,
                          restrictionType: 'task',
                          isAllowed:
                              restrictions['task']?['status'] == 'Allowed',
                          restrictionId: restrictions['task']?['restriction_id']
                              ?.toString(),
                        );
                      },
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Attendance',
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildPermissionButton(
                      label: 'Attendance',
                      isAllowed:
                          restrictions['attendance']?['status'] == 'Allowed',
                      onTap: () {
                        if (studentId == null) return;
                        _updateRestriction(
                          parentId: parentId,
                          studentId: studentId.toString(),
                          courseId: courseId,
                          restrictionType: 'attendance',
                          isAllowed: restrictions['attendance']?['status'] ==
                              'Allowed',
                          restrictionId: restrictions['attendance']
                                  ?['restriction_id']
                              ?.toString(),
                        );
                      },
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Exams',
                      style: TextStyle(
                        fontSize: 12,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildPermissionButton(
                      label: 'Exams',
                      isAllowed: restrictions['exam']?['status'] == 'Allowed',
                      onTap: () {
                        if (studentId == null) return;
                        _updateRestriction(
                          parentId: parentId,
                          studentId: studentId.toString(),
                          courseId: courseId,
                          restrictionType: 'exam',
                          isAllowed:
                              restrictions['exam']?['status'] == 'Allowed',
                          restrictionId: restrictions['exam']?['restriction_id']
                              ?.toString(),
                        );
                      },
                    ),
                  ],
                ),
              ],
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

  Widget _buildCourseRestrictions(Map<String, dynamic> parent) {
    final courses = (parent['course_restrictions'] as List<dynamic>?) ?? [];
    if (courses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Text('No course restrictions found for this parent'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Course Permissions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
          ),
        ),
        ...courses.map((course) {
          final restrictions =
              (course['restrictions'] as Map<String, dynamic>?) ?? {};
          return _buildRestrictionCard(
            courseName: course['course_name']?.toString() ?? 'Unknown Course',
            restrictions: restrictions,
            parentId: parent['parent_id']?.toString() ?? '',
            courseId: course['course_id']?.toString() ?? '',
          );
        }).toList(),
      ],
    );
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Parent selector skeleton
          Container(
            height: 120,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 16),
          // Parent info skeleton
          Container(
            height: 180,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 16),
          // Permissions skeleton
          ...List.generate(
              3,
              (index) => Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text(
          'Parent Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: primaryColor,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _restrictionsData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildSkeletonLoader();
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
                    const SizedBox(height: 16),
                    const Text(
                      'Failed to load restrictions',
                      style: TextStyle(
                        fontSize: 16,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loadData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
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

            if (!snapshot.hasData ||
                    (snapshot.data!['parents'] as List?)!.isEmpty ??
                true) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Bootstrap.people,
                      size: 40,
                      color: textSecondary,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No parents found',
                      style: TextStyle(
                        fontSize: 16,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }

            final data = snapshot.data!;
            final parents = (data['parents'] as List<dynamic>?) ?? [];

            // Find selected parent
            Map<String, dynamic>? selectedParent;
            if (_selectedParentId != null) {
              selectedParent = parents.firstWhere(
                (parent) =>
                    parent['parent_id']?.toString() == _selectedParentId,
                orElse: () => parents.isNotEmpty ? parents.first : {},
              );
            } else if (parents.isNotEmpty) {
              selectedParent = parents.first;
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 16),
                  _buildParentSelector(parents),
                  if (selectedParent != null && selectedParent.isNotEmpty) ...[
                    _buildParentInfo(selectedParent),
                    _buildCourseRestrictions(selectedParent),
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
