import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';

import '../api/ApiConfig.dart';

class Task3 extends StatefulWidget {
  const Task3({Key? key}) : super(key: key);

  @override
  State<Task3> createState() => _Task3State();
}

class _Task3State extends State<Task3> {
  // API Configuration
  final String _baseUrl = 'http://192.168.0.111:8000/api/';

  // Form controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _regNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _guardianController = TextEditingController();
  final _cgpaController = TextEditingController();

  // State variables
  String? _selectedGender;
  String? _selectedProgram;
  String? _selectedSession;
  String? _selectedSection;
  String? _selectedStatus;
  DateTime? _selectedDate;
  File? _profileImage;
  bool _isLoading = false;
  List<Map<String, dynamic>> _programs = [];
  List<Map<String, dynamic>> _sessions = [];
  List<Map<String, dynamic>> _sections = [];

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
    _fetchDropdownData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regNoController.dispose();
    _emailController.dispose();
    _guardianController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  // Fetch dropdown data from API
  Future<void> _fetchDropdownData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final responses = await Future.wait([
        http.get(Uri.parse('${ApiConfig.apiBaseUrl}Dropdown/AllProgram')),
        http.get(Uri.parse('${ApiConfig.apiBaseUrl}Dropdown/AllSession')),
        http.get(Uri.parse('${ApiConfig.apiBaseUrl}Dropdown/AllSection')),
      ]);

      setState(() {
        _programs = _parseDropdownData(responses[0]);
        _sessions = _parseDropdownData(responses[1]);
        _sections = _parseDropdownData(responses[2]);
      });
    } catch (e) {
      _showAlert('Failed to load dropdown data: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Parse dropdown API response
  List<Map<String, dynamic>> _parseDropdownData(http.Response response) {
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => {
        'id': item['id'].toString(),
        'data': item['data'].toString(),
      }).toList();
    }
    throw Exception('Failed to load dropdown data');
  }

  // Pick profile image
  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _profileImage = File(result.files.single.path!);
        });
      }
    } catch (e) {
      _showAlert('Error selecting image: ${e.toString()}');
    }
  }

  // Remove profile image
  void _removeImage() {
    setState(() {
      _profileImage = null;
    });
  }

  // Submit form
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.apiBaseUrl}Insertion/add-single-student'),
      );

      // Add text fields
      request.fields['name'] = _nameController.text;
      request.fields['RegNo'] = _regNoController.text;
      request.fields['email'] = _emailController.text;
      request.fields['gender'] = _selectedGender ?? '';
      request.fields['date_of_birth'] = _selectedDate?.toIso8601String() ?? '';
      request.fields['guardian'] = _guardianController.text;
      request.fields['program_id'] = _selectedProgram ?? '';
      request.fields['cgpa'] = _cgpaController.text;
      request.fields['session_id'] = _selectedSession ?? '';
      request.fields['section_id'] = _selectedSection ?? '';
      request.fields['status'] = _selectedStatus ?? '';

      // Add image if selected
      if (_profileImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            _profileImage!.path,
          ),
        );
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseData);

      if (response.statusCode == 200) {
        if (jsonResponse['username'] != null && jsonResponse['password'] != null) {
          _showSuccessAlert(
              '✅ ${jsonResponse['message']}\n'
                  '👤 Username: ${jsonResponse['username']}\n'
                  '🔑 Password: ${jsonResponse['password']}'
          );
        } else {
          _showSuccessAlert('✅ ${jsonResponse['message']}');
        }
        _formKey.currentState!.reset();
        setState(() {
          _profileImage = null;
          _selectedDate = null;
        });
      } else {
        String errorMessage = jsonResponse['message'] ?? 'Registration failed';
        if (jsonResponse['errors'] != null) {
          errorMessage += '\n${_parseErrors(jsonResponse['errors'])}';
        }
        _showAlert(errorMessage);
      }
    } catch (e) {
      _showAlert('An error occurred: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Parse error messages
  String _parseErrors(dynamic errors) {
    if (errors is Map) {
      return errors.values
          .map((errorList) => errorList.join('\n'))
          .join('\n');
    } else if (errors is String) {
      return errors;
    }
    return 'Unknown error occurred';
  }

  // Show error alert
  void _showAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: errorColor,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  // Show success alert
  void _showSuccessAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: successColor,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  // Select date
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Student Registration'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading && _programs.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile Image
              _buildProfileImageSection(),
              const SizedBox(height: 20),

              // Personal Information Card
              _buildPersonalInfoCard(),
              const SizedBox(height: 20),

              // Academic Information Card
              _buildAcademicInfoCard(),
              const SizedBox(height: 30),

              // Submit Button
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImageSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withOpacity(0.5),
                    width: 3,
                  ),
                ),
                child: ClipOval(
                  child: _profileImage != null
                      ? Image.file(_profileImage!, fit: BoxFit.cover)
                      : Image.asset(
                    'assets/default-profile.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _removeImage,
          style: TextButton.styleFrom(
            foregroundColor: textSecondary,
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete, size: 16),
              SizedBox(width: 4),
              Text('Remove Image'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoCard() {
    return Card(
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
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 16),

            // Full Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter full name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Registration Number
            TextFormField(
              controller: _regNoController,
              decoration: const InputDecoration(
                labelText: 'Registration Number *',
                border: OutlineInputBorder(),
                hintText: 'e.g., 2023-CS-101',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter registration number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email Address *',
                border: OutlineInputBorder(),
                hintText: 'student@example.com',
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter email address';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Gender
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: const InputDecoration(
                labelText: 'Gender *',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Male', child: Text('Male')),
                DropdownMenuItem(value: 'Female', child: Text('Female')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedGender = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select gender';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Date of Birth
            TextFormField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Date of Birth *',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
                hintText: _selectedDate == null
                    ? 'Select date'
                    : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
              ),
              validator: (value) {
                if (_selectedDate == null) {
                  return 'Please select date of birth';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Guardian Name
            TextFormField(
              controller: _guardianController,
              decoration: const InputDecoration(
                labelText: 'Guardian Name',
                border: OutlineInputBorder(),
                hintText: 'Parent/Guardian name',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAcademicInfoCard() {
    return Card(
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
            const Text(
              'Academic Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 16),

            // Program
            DropdownButtonFormField<String>(
              value: _selectedProgram,
              decoration: const InputDecoration(
                labelText: 'Program *',
                border: OutlineInputBorder(),
              ),
              items:  _programs.map<DropdownMenuItem<String>>((program) {
      return DropdownMenuItem<String>(
      value: program['id'] as String,
      child: Text(program['data']),
      );
      }).toList(),

      onChanged: (value) {
                setState(() {
                  _selectedProgram = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select program';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // CGPA
            TextFormField(
              controller: _cgpaController,
              decoration: const InputDecoration(
                labelText: 'CGPA',
                border: OutlineInputBorder(),
                hintText: 'e.g., 3.50',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Session
            DropdownButtonFormField<String>(
              value: _selectedSession,
              decoration: const InputDecoration(
                labelText: 'Session *',
                border: OutlineInputBorder(),
              ),

              items: _sessions.map<DropdownMenuItem<String>>((session) {
                return DropdownMenuItem<String>(
                  value: session['id'] as String,
                  child: Text(session['data']),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  _selectedSession = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select session';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Section
            DropdownButtonFormField<String>(
              value: _selectedSection,
              decoration: const InputDecoration(
                labelText: 'Section *',
                border: OutlineInputBorder(),
              ),
              items: _sections.map<DropdownMenuItem<String>>((section) {
                return DropdownMenuItem<String>(
                  value: section['id'] as String,
                  child: Text(section['data']),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  _selectedSection = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select section';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Status
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status *',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Graduate', child: Text('Graduate')),
                DropdownMenuItem(value: 'UnderGraduate', child: Text('Undergraduate')),
                DropdownMenuItem(value: 'Freeze', child: Text('Freeze')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select status';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submitForm,
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: _isLoading
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
        ),
      )
          : const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_add, size: 20),
          SizedBox(width: 8),
          Text(
            'Register Student',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}