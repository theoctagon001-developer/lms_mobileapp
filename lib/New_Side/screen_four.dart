import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';

import '../api/ApiConfig.dart';

class EndSession extends StatefulWidget {
  const  EndSession({Key? key}) : super(key: key);

  @override
  State<EndSession> createState() => _EndSessionState();
}

class _EndSessionState extends State<EndSession> {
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

  }



  // Upload timetable
  Future<void> _uploadTimetable() async {


    setState(() {
      _isLoading = true;
      _showResults = false;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.apiBaseUrl}end/session/new'),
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
        title: const Text('End Session'),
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
                      'END SESSION',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),


                    // File selection and upload buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Select file button
                        const SizedBox(width: 20),

                        // Submit button
                        ElevatedButton(
                          onPressed: _uploadTimetable,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'END SESSION',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),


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