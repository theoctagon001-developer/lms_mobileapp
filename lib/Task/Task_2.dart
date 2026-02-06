import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';

import '../api/ApiConfig.dart';

class Task2 extends StatefulWidget {
  const Task2({Key? key}) : super(key: key);

  @override
  State<Task2> createState() => _Task2State();
}

class _Task2State extends State<Task2> {
  // API Configuration
  final String _baseUrl = 'http://192.168.0.111:8000/api/';

  // State variables
  String? _selectedSession;
  File? _selectedFile;
  String? _fileName;
  bool _isLoading = false;
  bool _showResults = false;
  Map<String, dynamic>? _uploadResults;

  // Color Scheme
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color cardBackground = Colors.white;
  static const Color successColor = Color(0xFF28A745);
  static const Color errorColor = Color(0xFFDC3545);

  @override
  void initState() {
    super.initState();
    _initializeSessions();
  }

  // Initialize session dropdown options
  void _initializeSessions() {
    final currentYear = DateTime.now().year;
    final seasons = ["Spring", "Summer", "Fall"];

    List<String> sessions = [];
    for (int year = currentYear; year >= currentYear - 5; year--) {
      for (var season in seasons) {
        sessions.add("$season-$year");
      }
    }

    setState(() {
      _selectedSession = sessions.first;
    });
  }

  // Pick file from device
  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'xls', 'xlsx'],
      );

      if (result != null) {
        setState(() {
          _selectedFile = File(result.files.single.path!);
          _fileName = result.files.single.name;
        });
      }
    } catch (e) {
      _showAlert('Error selecting file: ${e.toString()}');
    }
  }

  // Upload timetable
  Future<void> _uploadTimetable() async {
    if (_selectedFile == null) {
      _showAlert('Please select a file first');
      return;
    }

    setState(() {
      _isLoading = true;
      _showResults = false;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.apiBaseUrl}Uploading/uplaod/timetable'),
      );

      request.fields['session'] = _selectedSession!;
      request.files.add(
        await http.MultipartFile.fromPath(
          'excel_file',
          _selectedFile!.path,
        ),
      );

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseData);

      if (response.statusCode == 200) {
        setState(() {
          _uploadResults = jsonResponse['data'];
          _showResults = true;
        });

        _showSuccessAlert(
            'Upload Successful!\n'
                'Successfully Added Records Count: ${_uploadResults!["Successfully Added Records Count :"]}\n'
                'Faulty Records Count: ${_uploadResults!["Faulty Records Count :"]}'
        );
      } else {
        _showAlert('Upload Failed: ${jsonResponse['message'] ?? "Unknown error"}');
      }
    } catch (e) {
      _showAlert('An error occurred while uploading: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Show error alert
  void _showAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: errorColor,
      ),
    );
  }

  // Show success alert
  void _showSuccessAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Upload Timetable'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Upload card
            Card(
              margin: EdgeInsets.zero,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: cardBackground,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Upload Timetable',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Session dropdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Select Session:',
                          style: TextStyle(
                            fontSize: 16,
                            color: textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.3),
                            ),
                          ),
                          child: DropdownButton<String>(
                            value: _selectedSession,
                            icon: const Icon(Bootstrap.chevron_down, size: 14),
                            underline: const SizedBox(),
                            items: _generateSessionItems(),
                            onChanged: (value) {
                              setState(() {
                                _selectedSession = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // File selection and upload buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Select file button
                        ElevatedButton(
                          onPressed: _pickFile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFD7E14),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Select File',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 20),

                        // Submit button
                        ElevatedButton(
                          onPressed: _selectedFile == null ? null : _uploadTimetable,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Submit',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    // Selected file name
                    if (_fileName != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Selected File: $_fileName',
                        style: const TextStyle(
                          color: textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Results tables
            if (_showResults && _uploadResults != null) ...[
              const SizedBox(height: 20),
              _buildResultsTable(),
            ],
          ],
        ),
      ),
    );
  }

  // Generate session dropdown items
  List<DropdownMenuItem<String>> _generateSessionItems() {
    final currentYear = DateTime.now().year;
    final seasons = ["Spring", "Summer", "Fall"];
    List<String> sessions = [];

    for (int year = currentYear; year >= currentYear - 5; year--) {
      for (var season in seasons) {
        sessions.add("$season-$year");
      }
    }

    return sessions.map((session) {
      return DropdownMenuItem<String>(
        value: session,
        child: Text(session),
      );
    }).toList();
  }

  // Build results tables
  Widget _buildResultsTable() {
    final successRecords = _uploadResults!['Sucess'] as List<dynamic>? ?? [];
    final errorRecords = _uploadResults!['Error'] as List<dynamic>? ?? [];

    return Column(
      children: [
        // Success table
        Card(
          margin: EdgeInsets.zero,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: cardBackground,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  '✅ Successfully Added Records',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: successColor,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Day')),
                      DataColumn(label: Text('Time')),
                      DataColumn(label: Text('Record')),
                    ],
                    rows: successRecords.map((record) {
                      return DataRow(cells: [
                        DataCell(Text(record['Day']?.toString() ?? 'N/A')),
                        DataCell(Text(record['Time']?.toString() ?? 'N/A')),
                        DataCell(Text(record['Record']?.toString() ?? 'N/A')),
                      ]);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Error table
        Card(
          margin: EdgeInsets.zero,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: cardBackground,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  '❌ Faulty Records',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: errorColor,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Issue')),
                    ],
                    rows: errorRecords.map((record) {
                      return DataRow(cells: [
                        DataCell(Text(record['status']?.toString() ?? 'N/A')),
                        DataCell(Text((record['issue'] ?? record['Record'])?.toString() ?? 'N/A')),
                      ]);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}