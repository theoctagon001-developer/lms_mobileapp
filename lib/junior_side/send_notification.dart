import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:provider/provider.dart';

import '../../alerts/custom_alerts.dart';
import '../../provider/instructor_provider.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({Key? key}) : super(key: key);

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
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

  // Form controllers
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _mediaLinkController = TextEditingController();
  String _selectedMediaType = 'link';

  // Recipient selection variables
  bool _isBroadcast = false;
  String _recipientType = 'section';
  List<Map<String, dynamic>> _allStudents = [];
  List<Map<String, dynamic>> _allSections = [];
  List<Map<String, dynamic>> _selectedRecipients = [];
  final TextEditingController _recipientSearchController =
      TextEditingController();
  List<Map<String, dynamic>> _filteredRecipients = [];
  bool _isLoadingRecipients = false;

  // Image picker variables
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchAllStudents();
    _fetchAllSections();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _mediaLinkController.dispose();
    _recipientSearchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllStudents() async {
    setState(() => _isLoadingRecipients = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.apiBaseUrl}Dropdown/AllStudentData'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        setState(() {
          _allStudents = jsonData
              .map((item) => {
                    'id': item['id'],
                    'name': item['name'],
                    'regno': item['regno'],
                    'display': item['Format'],
                    'type': 'student'
                  })
              .toList();
          _isLoadingRecipients = false;
        });
      } else {
        setState(() => _isLoadingRecipients = false);
        _showErrorSnackBar('Failed to load students');
      }
    } catch (e) {
      setState(() => _isLoadingRecipients = false);
      _showErrorSnackBar('Failed to load students: ${e.toString()}');
    }
  }

  Future<void> _fetchAllSections() async {
    setState(() => _isLoadingRecipients = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.apiBaseUrl}Dropdown/AllSection'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        setState(() {
          _allSections = jsonData
              .map((item) => {
                    'id': item['id'],
                    'display': item['data'],
                    'type': 'section'
                  })
              .toList();
          _isLoadingRecipients = false;
        });
      } else {
        setState(() => _isLoadingRecipients = false);
        _showErrorSnackBar('Failed to load sections');
      }
    } catch (e) {
      setState(() => _isLoadingRecipients = false);
      _showErrorSnackBar('Failed to load sections: ${e.toString()}');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _imageFile = File(image.path);
          _mediaLinkController.text = image.path;
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: ${e.toString()}');
    }
  }

  Future<void> _takePhotoWithCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        setState(() {
          _imageFile = File(photo.path);
          _mediaLinkController.text = photo.path;
        });
      }
    } catch (e) {
      _showErrorSnackBar('Failed to take photo: ${e.toString()}');
    }
  }

  void _filterRecipients(String query) {
    final List<Map<String, dynamic>> sourceList =
        _recipientType == 'student' ? _allStudents : _allSections;

    setState(() {
      _filteredRecipients = sourceList.where((recipient) {
        final display = recipient['display'].toString().toLowerCase();
        return display.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _addRecipient(Map<String, dynamic> recipient) {
    if (!_selectedRecipients.any(
        (r) => r['id'] == recipient['id'] && r['type'] == recipient['type'])) {
      setState(() {
        _selectedRecipients.add(recipient);
        _recipientSearchController.clear();
        _filteredRecipients = [];
      });
    }
  }

  void _removeRecipient(Map<String, dynamic> recipient) {
    setState(() {
      _selectedRecipients.removeWhere(
          (r) => r['id'] == recipient['id'] && r['type'] == recipient['type']);
    });
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: dangerColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showConfirmationDialog() {
    final recipientsInfo = _isBroadcast
        ? "All students (Broadcast)"
        : _selectedRecipients.map((r) => r['display']).join(", ");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          "Confirm Notification",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildConfirmationRow(
                label: "Title",
                value: _titleController.text,
              ),
              const SizedBox(height: 12),
              _buildConfirmationRow(
                label: "Description",
                value: _descriptionController.text,
              ),
              if (_mediaLinkController.text.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildConfirmationRow(
                  label: "Media",
                  value: _mediaLinkController.text,
                ),
              ],
              const SizedBox(height: 12),
              _buildConfirmationRow(
                label: "Recipients",
                value: recipientsInfo,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: dangerColor,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(context);
              _sendNotification();
            },
            child: const Text("Send"),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationRow({
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: lightBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              "$label:",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textPrimary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: TextStyle(
                color: textPrimary,
                fontSize: 14,
              ),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendNotification() async {
    // Validation
    if (_titleController.text.isEmpty || _descriptionController.text.isEmpty) {
      CustomAlert.error(
          context, 'Validation Error', 'Title and description are required');
      return;
    }

    if (!_isBroadcast && _selectedRecipients.isEmpty) {
      CustomAlert.error(
          context, 'Validation Error', 'Please select at least one recipient');
      return;
    }

    final instructorProvider =
        Provider.of<InstructorProvider>(context, listen: false);
    final teacherId = instructorProvider.instructor?.userId;
    if (teacherId == null) {
      CustomAlert.error(context, 'Error', 'Teacher ID not found');
      return;
    }

    try {
      CustomAlert.loading(context, 'Sending Message', 'Please Wait...');

      // Prepare request data
      final Map<String, dynamic> requestData = {
        'sender': 'JuniorLecturer',
        'sender_id': teacherId.toString(),
        'title': _titleController.text,
        'description': _descriptionController.text
      };

      if (_isBroadcast) {
        requestData['broadcast'] = 'true';
      }

      // Media handling
      if (_selectedMediaType == 'image' && _imageFile != null) {
        requestData['image'] = _imageFile!;
      } else if (_selectedMediaType == 'link' &&
          _mediaLinkController.text.isNotEmpty) {
        requestData['image'] = _mediaLinkController.text;
      }

      if (_isBroadcast) {
        final response = await _sendNotificationRequest(requestData);
        Navigator.pop(context);
        if (response['success']) {
          CustomAlert.success(context, 'Notification sent successfully!');
          _clearForm();
        } else {
          CustomAlert.error(
            context,
            'Failed',
            response['message'] ?? 'Failed to send notification',
          );
        }
      } else {
        // Handle individual recipients
        bool allSuccess = true;
        String errorMessages = '';

        for (final recipient in _selectedRecipients) {
          final recipientData = Map<String, dynamic>.from(requestData);

          if (recipient['type'] == 'section') {
            recipientData['Student_Section'] = recipient['id'].toString();
          } else {
            recipientData['Student_id'] = recipient['id'].toString();
          }

          try {
            final response = await _sendNotificationRequest(recipientData);
            if (!response['success']) {
              allSuccess = false;
              errorMessages +=
                  '❌ ${recipient['display']}: ${response['message']}\n';
            }
          } catch (e) {
            allSuccess = false;
            errorMessages += '❌ ${recipient['display']}: ${e.toString()}\n';
          }
        }

        // Show results
        if (allSuccess) {
          Navigator.pop(context);
          CustomAlert.success(context, 'All notifications sent successfully!');
          _clearForm();
        } else {
          Navigator.pop(context);
          CustomAlert.error(
            context,
            'Partial Success',
            'Some notifications failed to send',
          );
        }
      }
    } catch (e) {
      Navigator.pop(context);
      CustomAlert.error(
        context,
        'Error',
        'Failed to send notification: ${e.toString()}',
      );
    }
  }

  void _clearForm() {
    setState(() {
      _titleController.clear();
      _descriptionController.clear();
      _mediaLinkController.clear();
      _selectedRecipients.clear();
      _isBroadcast = false;
      _imageFile = null;
    });
  }

  Future<Map<String, dynamic>> _sendNotificationRequest(
      Map<String, dynamic> data) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.apiBaseUrl}student/notification'),
      );
      request.headers['Accept'] = 'application/json';
      request.fields.addAll({
        'title': data['title'],
        'description': data['description'],
        'sender': data['sender'],
        'sender_id': data['sender_id']
      });

      if (data.containsKey('broadcast')) {
        request.fields['Broadcast'] = data['broadcast'];
      }
      if (data.containsKey('Student_id')) {
        request.fields['Student_id'] = data['Student_id'].toString();
      }
      if (data.containsKey('Student_Section')) {
        request.fields['Student_Section'] = data['Student_Section'].toString();
      }

      if (data['image'] is File) {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          (data['image'] as File).path,
          contentType: MediaType('image', 'jpeg'),
        ));
      } else if (data['image'] is String && data['image'].isNotEmpty) {
        request.fields['image'] = data['image'];
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final jsonResponse = jsonDecode(responseBody);

      return {
        'success': response.statusCode == 200,
        'statusCode': response.statusCode,
        'message': jsonResponse['message'] ?? 'No message',
        'response': jsonResponse,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Request failed: ${e.toString()}',
        'error': e.toString(),
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: const Text('Send Notification'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Card(
                color: cardBackground,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Field
                      _buildFancyTextField(
                        controller: _titleController,
                        label: "Notification Title",
                        icon: Icons.title,
                      ),
                      const SizedBox(height: 12),

                      // Description Field
                      _buildFancyTextField(
                        controller: _descriptionController,
                        label: "Description",
                        icon: Icons.description,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 12),

                      // Media Type Selection
                      _buildMediaTypeSelector(),
                      const SizedBox(height: 12),

                      // Media Input (Conditional)
                      _buildMediaInputSection(),
                      const SizedBox(height: 16),

                      // Broadcast Toggle
                      _buildBroadcastToggle(),
                      const SizedBox(height: 12),

                      // Recipient Selection (Conditional)
                      if (!_isBroadcast) ...[
                        _buildRecipientSelector(),
                        const SizedBox(height: 12),
                      ],

                      // Send Button
                      _buildSendButton(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFancyTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
      style: TextStyle(
        color: textPrimary,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: textSecondary,
          fontSize: 12,
        ),
        prefixIcon: Icon(icon, color: primaryColor, size: 20),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: primaryColor,
            width: 1.5,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: maxLines > 1 ? 12 : 0,
        ),
      ),
    );
  }

  Widget _buildMediaTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Media Type",
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        ToggleButtons(
          isSelected: [
            _selectedMediaType == 'link',
            _selectedMediaType == 'image',
          ],
          onPressed: (index) {
            setState(() {
              _selectedMediaType = index == 0 ? 'link' : 'image';
              _mediaLinkController.clear();
              _imageFile = null;
            });
          },
          borderRadius: BorderRadius.circular(10),
          selectedColor: Colors.white,
          fillColor: primaryColor.withOpacity(0.8),
          color: primaryColor,
          constraints: const BoxConstraints(
            minHeight: 40,
            minWidth: 90,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.link, size: 16),
                  const SizedBox(width: 4),
                  Text("Link", style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.image, size: 16),
                  const SizedBox(width: 4),
                  Text("Image", style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMediaInputSection() {
    if (_selectedMediaType == 'link') {
      return _buildFancyTextField(
        controller: _mediaLinkController,
        label: "Link URL",
        icon: Icons.link,
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Select Image",
            style: TextStyle(
              color: textPrimary,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMediaOptionButton(
                  onTap: _pickImageFromGallery,
                  icon: Icons.photo_library,
                  label: "Gallery",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMediaOptionButton(
                  onTap: _takePhotoWithCamera,
                  icon: Icons.camera_alt,
                  label: "Camera",
                ),
              ),
            ],
          ),
          if (_imageFile != null) ...[
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: FileImage(_imageFile!),
                  fit: BoxFit.cover,
                ),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _imageFile = null;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }
  }

  Widget _buildMediaOptionButton({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: primaryColor,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBroadcastToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.cast, color: primaryColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Broadcast to all students",
              style: TextStyle(
                color: textPrimary,
                fontSize: 14,
              ),
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: _isBroadcast,
              onChanged: (value) {
                setState(() {
                  _isBroadcast = value;
                  if (_isBroadcast) {
                    _selectedRecipients.clear();
                  }
                });
              },
              activeColor: primaryColor,
              activeTrackColor: primaryColor.withOpacity(0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipientSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Select Recipients",
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.grey.shade200,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.group, color: primaryColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _recipientType,
                    icon: const Icon(Icons.arrow_drop_down),
                    style: TextStyle(color: textPrimary, fontSize: 14),
                    onChanged: (String? newValue) {
                      setState(() {
                        _recipientType = newValue!;
                        _filteredRecipients = [];
                        _recipientSearchController.clear();
                      });
                    },
                    items: <String>['section', 'student']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value == 'section' ? 'By Sections' : 'By Students',
                          style: TextStyle(fontSize: 14),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildFancyTextField(
          controller: _recipientSearchController,
          label:
              "Search ${_recipientType == 'student' ? 'students' : 'sections'}",
          icon: Icons.search,
          onChanged: _filterRecipients,
        ),
        if (_isLoadingRecipients)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_filteredRecipients.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.grey.shade200,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _filteredRecipients.length,
              itemBuilder: (context, index) {
                final recipient = _filteredRecipients[index];
                return ListTile(
                  title: Text(
                    recipient['display'],
                    style: TextStyle(fontSize: 14),
                  ),
                  leading: Icon(
                    _recipientType == 'student' ? Icons.person : Icons.class_,
                    color: primaryColor,
                    size: 20,
                  ),
                  onTap: () => _addRecipient(recipient),
                );
              },
            ),
          ),
        ],
        if (_selectedRecipients.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _selectedRecipients.map((recipient) {
              return Chip(
                label: Text(
                  recipient['display'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                avatar: Icon(
                  recipient['type'] == 'student' ? Icons.person : Icons.class_,
                  size: 14,
                  color: Colors.white,
                ),
                backgroundColor: primaryColor,
                deleteIcon: const Icon(
                  Icons.close,
                  size: 14,
                  color: Colors.white,
                ),
                onDeleted: () => _removeRecipient(recipient),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSendButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (_titleController.text.isEmpty ||
              _descriptionController.text.isEmpty) {
            CustomAlert.warning(context, 'Title and description are required');
            return;
          }
          if (!_isBroadcast && _selectedRecipients.isEmpty) {
            CustomAlert.warning(
                context, 'Please select at least one recipient');
            return;
          }
          _showConfirmationDialog();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 2,
          shadowColor: primaryColor.withOpacity(0.3),
        ),
        child: Text(
          'Send Notification',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
