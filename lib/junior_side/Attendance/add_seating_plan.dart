import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_animate/flutter_animate.dart';
// New Color Scheme
const Color filledSeatColor = Color(0xFFE57373); // Soft red for filled seats
const Color emptySeatColor = Color(0xFFE0E0E0); // Light grey for empty seats
const Color selectedSeatColor = Color(0xFF64B5F6); // Soft blue for selected seats
const Color seatBorderColor = Color(0xFFB0BEC5); // Subtle border color
const Color seatTextColor = Color(0xFF455A64); // Dark grey-blue for text

// For the teacher desk/avatar
const Color teacherPrimary = Color(0xFF5C6BC0); // Soft indigo
// Color Constants
const Color primaryColor = Color(0xFF4361EE);
// const Color filledSeatColor = Color(0xFFDC3545); // Red for filled seats
// const Color emptySeatColor = Color(0xFF6C757D); // Grey for empty seats
// const Color selectedSeatColor = Color(0xFF4361EE); // Blue for selected seats
const Color textPrimary = Color(0xFF212529);
const Color textSecondary = Color(0xFF6C757D);
const Color cardBackground = Colors.white;
const Color successColor = Color(0xFF28A745);
const Color warningColor = Color(0xFFFFC107);
const Color dangerColor = Color(0xFFDC3545);

class SeatingPlanScreen extends StatefulWidget {
  final int teacherOfferedCourseId;

  const SeatingPlanScreen({super.key, required this.teacherOfferedCourseId});

  @override
  State<SeatingPlanScreen> createState() => _SeatingPlanScreenState();
}

class _SeatingPlanScreenState extends State<SeatingPlanScreen> {
  late Future<Map<String, dynamic>> _seatingData;
  List<Map<String, dynamic>> _students = [];
  List<Map<String, dynamic>> _unassignedStudents = [];
  Map<int, Map<String, dynamic>> _seatAssignments = {};
  bool _isSaving = false;
  int? _selectedSeat;

  @override
  void initState() {
    super.initState();
    _seatingData = _fetchSeatingData();
  }

  Future<Map<String, dynamic>> _fetchSeatingData() async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}Teachers/attendance-list'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "teacher_offered_course_id": widget.teacherOfferedCourseId,
          "venue_name": "lab",
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Initialize seat assignments
        for (var student in data['students']) {
          if (student['SeatNumber'] != null) {
            _seatAssignments[student['SeatNumber']] = {
              'student_id': student['student_id'],
              'name': student['name'],
              'RegNo': student['RegNo'],
              'image': student['image'],
              'isExisting': true, // Mark existing assignments
            };
          } else {
            _unassignedStudents.add({
              'student_id': student['student_id'],
              'name': student['name'],
              'RegNo': student['RegNo'],
              'image': student['image'],
            });
          }
        }

        return data;
      } else {
        throw Exception('Failed to load seating data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  void _assignStudentToSeat(int seatNumber, Map<String, dynamic> student) {
    setState(() {
      _seatAssignments[seatNumber] = {
        ...student,
        'isExisting': false, // Mark new assignments
      };
      _unassignedStudents
          .removeWhere((s) => s['student_id'] == student['student_id']);
      _selectedSeat = null;
    });
  }

  void _removeStudentFromSeat(int seatNumber) {
    if (_seatAssignments.containsKey(seatNumber)) {
      setState(() {
        final student = _seatAssignments[seatNumber]!;
        // if (!student['isExisting']) {
          _unassignedStudents.add({
            'student_id': student['student_id'],
            'name': student['name'],
            'RegNo': student['RegNo'],
            'image': student['image'],
          });
        // }
        _seatAssignments.remove(seatNumber);
      });
    }
  }

  Future<void> _saveSeatingArrangement() async {
    if (_unassignedStudents.isNotEmpty) {
      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unassigned Students'),
          content: Text(
              '${_unassignedStudents.length} students are not assigned seats. Continue anyway?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: textPrimary)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Continue', style: TextStyle(color: primaryColor)),
            ),
          ],
        ),
      );

      if (shouldContinue != true) return;
    }

    setState(() => _isSaving = true);

    try {
      final studentsPayload = _seatAssignments.entries.map((entry) {
        return {
          'student_id': entry.value['student_id'],
          'seatNo': entry.key,
        };
      }).toList();

      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}JuniorLec/add-sequence-attendance'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'teacher_offered_course_id': widget.teacherOfferedCourseId,
          'students': studentsPayload,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Seating arrangement saved successfully!'),
            backgroundColor: successColor,
          ),
        );
      } else {
        throw Exception('Failed to save seating arrangement');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: dangerColor,
        ),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showStudentSelectionPanel(int seatNumber) {
    setState(() => _selectedSeat = seatNumber);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Assign Student to Seat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Seat $seatNumber',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _unassignedStudents.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Iconsax.people,
                            size: 48,
                            color: textSecondary.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'All students are assigned',
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _unassignedStudents.length,
                      itemBuilder: (context, index) {
                        final student = _unassignedStudents[index];
                        return Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: primaryColor.withOpacity(0.1),
                                image: student['image'] != null
                                    ? DecorationImage(
                                        image: NetworkImage(student['image']),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: student['image'] == null
                                  ? Center(
                                      child: Text(
                                        student['name'][0],
                                        style: TextStyle(
                                          color: primaryColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            title: Text(
                              student['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              student['RegNo'],
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Iconsax.add,
                                size: 18,
                                color: primaryColor,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              _assignStudentToSeat(seatNumber, student);
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ).then((_) {
      setState(() => _selectedSeat = null);
    });
  }

  Color _getSeatColor(int seatNumber) {
    if (_seatAssignments.containsKey(seatNumber)) {
      return _seatAssignments[seatNumber]!['isExisting']
          ? filledSeatColor
          : selectedSeatColor;
    }
    return emptySeatColor;
  }

  Widget _buildSeat(int seatNumber) {
    final hasStudent = _seatAssignments.containsKey(seatNumber);
    final isSelected = _selectedSeat == seatNumber;

    return Container(
      width: 60,
      margin: const EdgeInsets.all(6),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getSeatColor(seatNumber).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getSeatColor(seatNumber),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.chair,
                    size: 35,
                    color: _getSeatColor(seatNumber),
                  ),
                ),
              ),
              if (hasStudent)
                Positioned(
                  top: -2,
                  right: -2,
                  child: GestureDetector(
                    onTap: () => _removeStudentFromSeat(seatNumber),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                        border: Border.all(
                          color:Colors.black12,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.close_rounded, // Using the rounded variant
                        size: 14,
                        color: Colors.black,
                      ),
                    ),
                  ),
                )
            ],
          ),
          const SizedBox(height: 6),
          if (hasStudent) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: _getSeatColor(seatNumber).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                children: [
                  Text(
                    _seatAssignments[seatNumber]!['name'].split(' ')[0],
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _seatAssignments[seatNumber]!['RegNo'],
                    style: const TextStyle(
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ] else ...[
            Text(
              'Seat ${seatNumber}',
              style: TextStyle(
                fontSize: 10,
                color: textSecondary,
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildRow(String rowLabel, int startSeat, int seatsPerRow) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            alignment: Alignment.center,
            margin: const EdgeInsets.only(top: 16),
            child: Text(
              rowLabel,
              style: TextStyle(
                color: textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.start,
              spacing: 25,
              runSpacing: 4,
              children: List.generate(seatsPerRow, (index) {
                final seatNumber = startSeat + index;
                return GestureDetector(
                  onTap: () {
                    if (_seatAssignments.containsKey(seatNumber)) {
                      _removeStudentFromSeat(seatNumber);
                    } else {
                      _showStudentSelectionPanel(seatNumber);
                    }
                  },
                  child: _buildSeat(seatNumber),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherDesk() {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: primaryColor.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            'assets/teacher.jpg',
            width: 80,
            height: 80,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Seating Plan'),
            FutureBuilder<Map<String, dynamic>>(
              future: _seatingData,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    'Section: ${snapshot.data!['Section Name'] ?? ''} , Course : ${snapshot.data!['Course Name']}' ,
                    style: const TextStyle(fontSize: 12),
                  );
                }
                return const SizedBox();
              },
            ),
          ],
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _seatingData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildSkeletonLoader();
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: dangerColor),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load seating data',
                    style: TextStyle(color: textPrimary),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _seatingData = _fetchSeatingData();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No seating data available'));
          }

          final totalStudents = snapshot.data!['students']?.length ?? 0;
          final rows = (totalStudents / 6).ceil(); // 6 seats per row
          final rowLabels = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildTeacherDesk(),
                        const SizedBox(height: 16),
                        ...List.generate(rows, (rowIndex) {
                          return _buildRow(
                            rowLabels[rowIndex],
                            rowIndex * 6 + 1,
                            6,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20), // Less bottom padding
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveSeatingArrangement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    minimumSize: const Size(160, 48), // Slightly more compact
                    shape: StadiumBorder(), // Alternative perfect pill shape
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  )
                      : const Text(
                    'Save Seating',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 24),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 100,
                          height: 16,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 80,
                          height: 12,
                          color: Colors.grey[300],
                        ),
                      ],
                    ),
                  ),
                  ...List.generate(4, (rowIndex) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(top: 16),
                            color: Colors.grey[200],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: List.generate(6, (index) {
                                return Container(
                                  width: 60,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        width: 40,
                                        height: 10,
                                        color: Colors.grey[200],
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        width: 30,
                                        height: 8,
                                        color: Colors.grey[200],
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
