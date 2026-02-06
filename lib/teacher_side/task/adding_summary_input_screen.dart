import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:quickalert/quickalert.dart';
import 'dart:convert';

class SetConsiderationSummaryScreen extends StatefulWidget {
  final int teacherOfferedCourseId;
  final bool isLab;

  const SetConsiderationSummaryScreen({
    Key? key,
    required this.teacherOfferedCourseId,
    required this.isLab,
  }) : super(key: key);

  @override
  State<SetConsiderationSummaryScreen> createState() =>
      _SetConsiderationSummaryScreenState();
}

class _SetConsiderationSummaryScreenState
    extends State<SetConsiderationSummaryScreen> {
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

  late Future<Map<String, dynamic>> _summaryData;
  Map<String, dynamic> _originalSummary = {};
  Map<String, Map<String, dynamic>> _editingForms = {};
  Map<String, bool> _includeJuniorFlags = {};
  Map<String, bool> _isEditing = {};
  Map<String, bool> _isSaving = {};

  @override
  void initState() {
    super.initState();
    _summaryData = _fetchSummaryData();
  }

  Future<Map<String, dynamic>> _fetchSummaryData() async {
    try {
      final response = await http.get(
        Uri.parse(
            '${ApiConfig.apiBaseUrl}Teachers/summary?teacher_offered_course_id=${widget.teacherOfferedCourseId}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _originalSummary = data['summary'] is Map ? data['summary'] : {};

        // Initialize editing states
        final types = widget.isLab
            ? ['Quiz', 'Assignment', 'LabTask']
            : ['Quiz', 'Assignment'];
        for (var type in types) {
          _isEditing[type] = false;
          _isSaving[type] = false;
          if (_originalSummary.containsKey(type)) {
            final typeData = _originalSummary[type];
            _includeJuniorFlags[type] = typeData['Junior Lecturer'] != null;
            _editingForms[type] = {
              'Total': typeData['Total'] ?? 0,
              'Teacher': typeData['Teacher'] ?? typeData['Total'] ?? 0,
              'Junior Lecturer': typeData['Junior Lecturer'] ?? 0
            };
          } else {
            _includeJuniorFlags[type] = false;
            _editingForms[type] = {
              'Total': 0,
              'Teacher': 0,
              'Junior Lecturer': 0
            };
          }
        }

        return data;
      } else {
        throw Exception('Failed to load summary data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _summaryData = _fetchSummaryData();
    });
  }

  Future<void> _saveConsideration(String type) async {
    setState(() {
      _isSaving[type] = true;
    });

    try {
      final formData = _editingForms[type]!;
      final includeJunior = _includeJuniorFlags[type] ?? false;

      // Prepare data for API
      final postData = {
        type: {
          'Total': includeJunior
              ? (formData['Teacher'] + formData['Junior Lecturer'])
              : formData['Total'],
          'Teacher': includeJunior ? formData['Teacher'] : formData['Total'],
          if (includeJunior) 'Junior Lecturer': formData['Junior Lecturer']
        }
      };

      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}Teachers/task-consideration'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'teacher_offered_course_id': widget.teacherOfferedCourseId,
          'data': postData,
        }),
      );

      if (response.statusCode == 200) {
        QuickAlert.show(
          context: context,
          type: QuickAlertType.success,
          text: '$type considerations saved successfully',
        ).then((_) => _refreshData());
      } else if (response.statusCode == 422) {
        final errorData = json.decode(response.body);
        String errorMessage =
            errorData['errors']?.join('\n\n') ?? 'Validation error occurred';
        QuickAlert.show(
          context: context,
          type: QuickAlertType.error,
          title: 'Validation Error',
          text: errorMessage,
        );
      } else {
        throw Exception('Failed to save considerations');
      }
    } catch (e) {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: 'Error',
        text: 'Failed to save $type considerations: $e',
      );
    } finally {
      setState(() {
        _isSaving[type] = false;
        _isEditing[type] = false;
      });
    }
  }

  Widget _buildSummaryCard(String type, Map<String, dynamic> data) {
    final hasData = _originalSummary.containsKey(type);
    final includeJunior = _includeJuniorFlags[type] ?? false;
    final total = includeJunior
        ? (data['Teacher'] + data['Junior Lecturer'])
        : data['Total'];

    return Card(
      margin: EdgeInsets.only(bottom: 16),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  type,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                if (!_isEditing[type]!)
                  IconButton(
                    icon: Icon(
                        hasData ? Bootstrap.pencil : Bootstrap.plus_circle,
                        size: 20),
                    onPressed: () => setState(() => _isEditing[type] = true),
                    color: primaryColor,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
              ],
            ),
            if (!_isEditing[type]!) ...[
              SizedBox(height: 12),
              if (hasData) ...[
                Text(
                  'Consideration Summary:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '• Best $total submissions will be considered',
                  style: TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                  ),
                ),
                if (includeJunior) ...[
                  Text(
                    '• ${data['Teacher']} from teacher',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                  Text(
                    '• ${data['Junior Lecturer']} from junior lecturer',
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ] else ...[
                Text(
                  'No consideration set yet',
                  style: TextStyle(
                    fontSize: 12,
                    color: textSecondary,
                  ),
                ),
              ],
            ] else
              _buildEditForm(type, data),
          ],
        ),
      ),
    );
  }

  Widget _buildEditForm(String type, Map<String, dynamic> data) {
    final includeJunior = _includeJuniorFlags[type] ?? false;
    final formData = _editingForms[type]!;

    return Column(
      children: [
        SizedBox(height: 12),
        if (widget.isLab) ...[
          _buildFilterChip(
            label: 'Custom Criteria for Teacher & Junior Task',
            selected: includeJunior,
            onSelected: (selected) {
              setState(() {
                _includeJuniorFlags[type] = selected;
                if (!selected) {
                  formData['Total'] = formData['Teacher'];
                }
              });
            },
          ),
        ],
        SizedBox(height: 12),
        if (!includeJunior)
          _buildInputField(
            label: 'Best Submissions',
            value: formData['Total'],
            onChanged: (value) {
              setState(() {
                formData['Total'] = value;
                formData['Teacher'] = value;
              });
            },
          ),
        if (includeJunior) ...[
          _buildInputField(
            label: 'From Teacher',
            value: formData['Teacher'],
            onChanged: (value) {
              setState(() {
                formData['Teacher'] = value;
              });
            },
          ),
          SizedBox(height: 12),
          _buildInputField(
            label: 'From Junior Lecturer',
            value: formData['Junior Lecturer'],
            onChanged: (value) {
              setState(() {
                formData['Junior Lecturer'] = value;
              });
            },
          ),
        ],
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _isEditing[type] = false;
                    // Reset to original values
                    if (_originalSummary.containsKey(type)) {
                      _editingForms[type] = Map.from(_originalSummary[type]);
                      _includeJuniorFlags[type] =
                          _originalSummary[type]['Junior Lecturer'] != null;
                    } else {
                      _editingForms[type] = {
                        'Total': 0,
                        'Teacher': 0,
                        'Junior Lecturer': 0
                      };
                      _includeJuniorFlags[type] = false;
                    }
                  });
                },
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Cancel', style: TextStyle(fontSize: 13)),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed:
                    _isSaving[type]! ? null : () => _saveConsideration(type),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isSaving[type]!
                    ? SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text('Save',
                        style: TextStyle(fontSize: 13, color: Colors.white)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required int value,
    required Function(int) onChanged,
  }) {
    return TextFormField(
      initialValue: value.toString(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
      ),
      style: TextStyle(fontSize: 13),
      keyboardType: TextInputType.number,
      onChanged: (value) => onChanged(int.tryParse(value) ?? 0),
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

  Widget _buildSkeletonLoader() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: List.generate(
        widget.isLab ? 3 : 2,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100,
                    height: 16,
                    color: lightBackground,
                  ),
                  SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    height: 12,
                    color: lightBackground,
                  ),
                  SizedBox(height: 6),
                  Container(
                    width: 200,
                    height: 12,
                    color: lightBackground,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          'Set Task Considerations',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: primaryColor,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _summaryData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildSkeletonLoader();
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Bootstrap.exclamation_triangle,
                      size: 32,
                      color: dangerColor,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Failed to load summary',
                      style: TextStyle(
                        fontSize: 14,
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
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            final types = widget.isLab
                ? ['Quiz', 'Assignment', 'LabTask']
                : ['Quiz', 'Assignment'];
            final hasData = _originalSummary.isNotEmpty;

            return SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!hasData)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'No consideration data available. You can set new considerations below:',
                        style: TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                    ),
                  ...types
                      .map((type) =>
                          _buildSummaryCard(type, _editingForms[type]!))
                      .toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
