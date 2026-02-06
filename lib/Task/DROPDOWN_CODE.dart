import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AllStudentsDropdown extends StatefulWidget {
  final Function(String?) onStudentSelected;

  const AllStudentsDropdown({Key? key, required this.onStudentSelected}) : super(key: key);

  @override
  State<AllStudentsDropdown> createState() => _AllStudentsDropdownState();
}

class _AllStudentsDropdownState extends State<AllStudentsDropdown> {
  List<String> _students = [];
  String? _selectedStudent;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchStudents();
  }

  // Fetches all student names from /Dropdown/AllStudent API
  Future<void> _fetchStudents() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('http://192.168.0.111:8000/api/Dropdown/AllStudent'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List<dynamic>;
        setState(() {
          _students = data.map((name) => name.toString()).toList();
        });
      }
    } catch (e) {
      print('Error fetching students: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: _selectedStudent,
      decoration: InputDecoration(
        labelText: 'Select Student',
        border: OutlineInputBorder(),
      ),
      items: _students.map((student) {
        return DropdownMenuItem(
          value: student,
          child: Text(student),
        );
      }).toList(),
      onChanged: (value) {
        setState(() => _selectedStudent = value);
        widget.onStudentSelected(value);
      },
      disabledHint: _isLoading ? Text('Loading...') : null,
    );
  }
}

