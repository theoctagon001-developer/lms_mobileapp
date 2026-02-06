// import 'dart:convert';
// import 'dart:io';
//
// import 'package:app_settings/app_settings.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:http/http.dart' as http;
// import 'package:icons_plus/icons_plus.dart';
// import 'package:lmsv2/alerts/custom_alerts.dart';
// import 'package:lmsv2/auth/login_screen.dart';
// import 'package:provider/provider.dart';
// import 'package:quickalert/models/quickalert_type.dart';
// import 'package:quickalert/widgets/quickalert_dialog.dart';
//
// import '../../api/ApiConfig.dart';
// import '../../provider/instructor_provider.dart';
// class JuniorProfileScreen extends StatefulWidget {
//   const JuniorProfileScreen({super.key});
//   @override
//   State<JuniorProfileScreen> createState() => _JuniorProfileScreenState();
// }
// class _JuniorProfileScreenState extends State<JuniorProfileScreen> {
//   late TextEditingController _emailController;
//   late TextEditingController _passwordController;
//   bool _isLoading = false;
//   static const Color primaryColor = Color(0xFF4361EE);
//   static const Color activeColor = Color(0xFF4CC9F0);
//   static const Color previousColor = Color(0xFF6C757D);
//   static const Color lightBackground = Color(0xFFF8F9FA);
//   static const Color textPrimary = Color(0xFF212529);
//   static const Color textSecondary = Color(0xFF6C757D);
//   static const Color successColor = Color(0xFF28A745);
//   static const Color warningColor = Color(0xFFFFC107);
//   static const Color dangerColor = Color(0xFFDC3545);
//   static const Color cardBackground = Colors.white;
//   @override
//   void initState() {
//     super.initState();
//     final instructor =
//         Provider.of<InstructorProvider>(context, listen: false).instructor;
//     _emailController = TextEditingController(text: instructor?.email ?? '');
//     _passwordController = TextEditingController(text: '********');
//   }
//
//   void _logout() async {
//     final result =
//         await CustomAlert.confirm(context, "Are you sure you want to log out?");
//
//     if (result == true) {
//       Provider.of<InstructorProvider>(context, listen: false).logout();
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const Login()),
//       );
//     }
//   }
//
//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _showEmailChangeDialog(
//       BuildContext context, String currentEmail) async {
//     final emailController = TextEditingController(text: currentEmail);
//
//     await QuickAlert.show(
//       context: context,
//       type: QuickAlertType.custom,
//       barrierDismissible: true,
//       confirmBtnText: 'Update',
//       showConfirmBtn: true,
//       showCancelBtn: true,
//       confirmBtnColor: primaryColor,
//       widget: Container(
//         width: MediaQuery.of(context).size.width * 0.8,
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Column(
//           children: [
//             const Text('Update Email',
//                 style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                     color: textPrimary)),
//             const SizedBox(height: 20),
//             TextFormField(
//               controller: emailController,
//               decoration: InputDecoration(
//                 labelText: 'New Email',
//                 labelStyle: const TextStyle(color: textSecondary),
//                 border: OutlineInputBorder(
//                   borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
//                 ),
//                 focusedBorder: const OutlineInputBorder(
//                   borderSide: BorderSide(color: primaryColor),
//                 ),
//               ),
//               keyboardType: TextInputType.emailAddress,
//             ),
//           ],
//         ),
//       ),
//       onConfirmBtnTap: () async {
//         if (emailController.text == currentEmail) {
//           Navigator.pop(context);
//           CustomAlert.warning(context, 'No changes detected');
//           return;
//         }
//
//         Navigator.pop(context);
//         await _updateEmails(emailController.text);
//       },
//     );
//   }
//
//   Future<void> _showPasswordChangeDialog(BuildContext context) async {
//     final passwordController = TextEditingController();
//     final confirmPasswordController = TextEditingController();
//
//     await QuickAlert.show(
//       context: context,
//       type: QuickAlertType.custom,
//       barrierDismissible: true,
//       confirmBtnText: 'Update',
//       showConfirmBtn: true,
//       showCancelBtn: true,
//       confirmBtnColor: primaryColor,
//       widget: Container(
//         width: MediaQuery.of(context).size.width * 0.8,
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: Column(
//           children: [
//             const Text('Change Password',
//                 style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                     color: textPrimary)),
//             const SizedBox(height: 20),
//             TextFormField(
//               controller: passwordController,
//               decoration: InputDecoration(
//                 labelText: 'New Password',
//                 labelStyle: const TextStyle(color: textSecondary),
//                 border: OutlineInputBorder(
//                   borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
//                 ),
//                 focusedBorder: const OutlineInputBorder(
//                     borderSide: BorderSide(color: primaryColor)),
//               ),
//               obscureText: true,
//             ),
//             const SizedBox(height: 16),
//             TextFormField(
//               controller: confirmPasswordController,
//               decoration: InputDecoration(
//                 labelText: 'Confirm Password',
//                 labelStyle: const TextStyle(color: textSecondary),
//                 border: OutlineInputBorder(
//                   borderSide: BorderSide(color: textSecondary.withOpacity(0.3)),
//                 ),
//                 focusedBorder: const OutlineInputBorder(
//                     borderSide: BorderSide(color: primaryColor)),
//               ),
//               obscureText: true,
//             ),
//           ],
//         ),
//       ),
//       onConfirmBtnTap: () async {
//         if (passwordController.text.isEmpty ||
//             passwordController.text != confirmPasswordController.text) {
//           Navigator.pop(context);
//           CustomAlert.error(context, 'Error', 'Passwords do not match');
//           return;
//         }
//         Navigator.pop(context);
//         await _updatePasswords(passwordController.text);
//       },
//     );
//   }
//
//   Future<void> _updateEmails(String newEmail) async {
//     setState(() => _isLoading = true);
//     final instructorProvider =
//         Provider.of<InstructorProvider>(context, listen: false);
//     final teacherId = instructorProvider.instructor?.id;
//
//     try {
//       final response = await http.post(
//         Uri.parse('${ApiConfig.apiBaseUrl}JuniorLec/update-teacher-email'),
//         headers: {'Content-Type': 'application/json'},
//         body: json.encode({
//           'teacher_id': teacherId,
//           'email': newEmail,
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         instructorProvider.updateEmail(newEmail);
//         CustomAlert.success(context, 'Email updated successfully');
//       } else {
//         throw Exception('Server responded with ${response.statusCode}');
//       }
//     } catch (e) {
//       CustomAlert.error(context, 'Error', e.toString());
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _updatePasswords(String newPassword) async {
//     setState(() => _isLoading = true);
//     final instructorProvider =
//         Provider.of<InstructorProvider>(context, listen: false);
//     final teacherId = instructorProvider.instructor?.id;
//
//     try {
//       final response = await http.post(
//         Uri.parse('${ApiConfig.apiBaseUrl}JuniorLec/update-teacher-password'),
//         headers: {'Content-Type': 'application/json'},
//         body: json.encode({
//           'teacher_id': teacherId,
//           'password': newPassword,
//         }),
//       );
//
//       if (response.statusCode == 200) {
//         instructorProvider.updatePassword(newPassword);
//         CustomAlert.success(context, 'Password updated successfully');
//       } else {
//         throw Exception('Server responded with ${response.statusCode}');
//       }
//     } catch (e) {
//       CustomAlert.error(context, 'Error', e.toString());
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _updateProfileImage() async {
//     setState(() => _isLoading = true);
//     try {
//       await Provider.of<InstructorProvider>(context, listen: false)
//           .pickAndUploadImage();
//       CustomAlert.success(context, 'Profile image updated');
//     } catch (e) {
//       CustomAlert.error(context, 'Failed to update image', e.toString());
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final instructorProvider = Provider.of<InstructorProvider>(context);
//     final instructor = instructorProvider.instructor;
//     final name = instructor?.name ?? 'User';
//     final email = instructor?.email ?? 'No email';
//     final gender = instructor?.gender ?? 'Not specified';
//     final dob = instructor?.dateOfBirth ?? 'Not specified';
//     final username = instructor?.username ?? 'N/A';
//     final imageUrl = instructor?.image ??
//         'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=4FC3F7&color=ffffff';
//
//     return Scaffold(
//       backgroundColor: lightBackground,
//       appBar: AppBar(
//         title: const Text('Profile',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
//         backgroundColor: primaryColor,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               child: Column(
//                 children: [
//                   // Profile Header
//                   Container(
//                     padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [primaryColor, activeColor],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       borderRadius: const BorderRadius.only(
//                         bottomLeft: Radius.circular(24),
//                         bottomRight: Radius.circular(24),
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: primaryColor.withOpacity(0.3),
//                           blurRadius: 15,
//                           offset: const Offset(0, 6),
//                           spreadRadius: 1,
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       children: [
//                         GestureDetector(
//                           onTap: _updateProfileImage,
//                           child: Stack(
//                             alignment: Alignment.bottomRight,
//                             children: [
//                               CircleAvatar(
//                                 radius: 50,
//                                 backgroundColor: Colors.white,
//                                 child: CircleAvatar(
//                                   radius: 48,
//                                   backgroundColor: Colors.grey[200],
//                                   backgroundImage: imageUrl.startsWith('http')
//                                       ? CachedNetworkImageProvider(imageUrl)
//                                       : FileImage(File(imageUrl))
//                                           as ImageProvider,
//                                   child: imageUrl.startsWith('http')
//                                       ? null
//                                       : const Icon(Icons.person, size: 48),
//                                 ),
//                               ),
//                               Container(
//                                 padding: const EdgeInsets.all(6),
//                                 decoration: BoxDecoration(
//                                   color: primaryColor,
//                                   shape: BoxShape.circle,
//                                   border: Border.all(
//                                     color: Colors.white,
//                                     width: 2,
//                                   ),
//                                 ),
//                                 child: const Icon(
//                                   Icons.camera_alt,
//                                   size: 18,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           name,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           instructorProvider.type ?? 'Instructor',
//                           style: TextStyle(
//                             color: Colors.white.withOpacity(0.9),
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ).animate().fadeIn(delay: 100.ms).slideY(
//                         begin: 0.1,
//                         end: 0,
//                         duration: 250.ms,
//                         curve: Curves.easeOutQuad,
//                       ),
//
//                   // Personal Info Card
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Card(
//                 elevation: 1,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 color: cardBackground,
//                 child: Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Row(
//                         children: [
//                           Icon(Bootstrap.person, color: primaryColor),
//                           SizedBox(width: 8),
//                           Text(
//                             'Personal Information',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w600,
//                               color: textPrimary,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//                       _buildInfoItem(
//                         Bootstrap.person,
//                         'Username',
//                         username,
//                       ),
//                       _buildInfoItem(
//                         Bootstrap.gender_male,
//                         'Gender',
//                         gender,
//                       ),
//                       _buildInfoItem(
//                         Bootstrap.calendar,
//                         'Date of Birth',
//                         dob,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ).animate().fadeIn(delay: 200.ms).slideY(
//               begin: 0.1,
//               end: 0,
//               duration: 250.ms,
//               curve: Curves.easeOutQuad,
//             ),
//
//             // Credentials Card
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//               child: Card(
//                 elevation: 1,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       color: cardBackground,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Row(
//                               children: [
//                                 Icon(Bootstrap.lock, color: primaryColor),
//                                 SizedBox(width: 8),
//                                 Text(
//                                   'Account Credentials',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: textPrimary,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 16),
//                             _buildEditableInfoItem(
//                               icon: Bootstrap.envelope,
//                               label: 'Email',
//                               value: email,
//                               isEditing: false,
//                               controller: _emailController,
//                               onEdit: () =>
//                                   _showEmailChangeDialog(context, email),
//                               onSave: () {},
//                               onCancel: () {},
//                             ),
//                             _buildEditableInfoItem(
//                               icon: Bootstrap.key,
//                               label: 'Password',
//                               value: '********',
//                               isEditing: false,
//                               controller: _passwordController,
//                               onEdit: () => _showPasswordChangeDialog(context),
//                               onSave: () {},
//                               onCancel: () {},
//                               obscureText: true,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ).animate().fadeIn(delay: 300.ms).slideY(
//                         begin: 0.1,
//                         end: 0,
//                         duration: 250.ms,
//                         curve: Curves.easeOutQuad,
//                       ),
//
//                   // System Actions Card
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
//                     child: Card(
//                       elevation: 1,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       color: cardBackground,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Row(
//                               children: [
//                                 Icon(Bootstrap.gear, color: primaryColor),
//                                 SizedBox(width: 8),
//                                 Text(
//                                   'System Actions',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: textPrimary,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 16),
//                             ListTile(
//                               leading:
//                                   Icon(Bootstrap.gear, color: warningColor),
//                               title: const Text('Device Settings'),
//                               subtitle: const Text('Open application settings'),
//                               trailing: const Icon(Icons.arrow_forward_ios,
//                                   size: 16, color: textSecondary),
//                               onTap: () => AppSettings.openAppSettings(),
//                               contentPadding: EdgeInsets.zero,
//                             ),
//                             const Divider(height: 16),
//                             ListTile(
//                               leading: const Icon(Bootstrap.box_arrow_right,
//                                   color: dangerColor),
//                               title: const Text('Logout'),
//                               subtitle: const Text('Exit your account'),
//                               trailing: const Icon(Icons.arrow_forward_ios,
//                                   size: 16, color: textSecondary),
//                               onTap: _logout,
//                               contentPadding: EdgeInsets.zero,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ).animate().fadeIn(delay: 400.ms).slideY(
//                         begin: 0.1,
//                         end: 0,
//                         duration: 250.ms,
//                         curve: Curves.easeOutQuad,
//                       ),
//
//                   // Footer
//             const Padding(
//               padding: EdgeInsets.only(bottom: 24),
//               child: Text(
//                 'LMS Console v1.0',
//                 style: TextStyle(
//                   color: textSecondary,
//                   fontSize: 12,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoItem(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: primaryColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, size: 18, color: primaryColor),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     color: textSecondary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w500,
//                     color: textPrimary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEditableInfoItem({
//     required IconData icon,
//     required String label,
//     required String value,
//     required bool isEditing,
//     required TextEditingController controller,
//     required VoidCallback onEdit,
//     required VoidCallback onSave,
//     required VoidCallback onCancel,
//     bool obscureText = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: primaryColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, size: 18, color: primaryColor),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     color: textSecondary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 if (!isEditing)
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           obscureText ? '********' : value,
//                           style: const TextStyle(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w500,
//                             color: textPrimary,
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         icon: Icon(Icons.edit_outlined,
//                             size: 18, color: primaryColor),
//                         onPressed: onEdit,
//                       ),
//                     ],
//                   )
//                 else
//                   Column(
//                     children: [
//                       TextField(
//                         controller: controller,
//                         obscureText: obscureText,
//                         decoration: InputDecoration(
//                           contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 12, vertical: 8),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(8),
//                             borderSide: BorderSide(
//                                 color: textSecondary.withOpacity(0.3)),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(8),
//                               borderSide: const BorderSide(color: primaryColor)),
//                         ),
//                       ),
//                     ],
//                   ),
//                 const SizedBox(height: 8),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     TextButton(
//                       onPressed: onCancel,
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(color: textSecondary),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     ElevatedButton(
//                       onPressed: onSave,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: primaryColor,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 16, vertical: 8),
//                       ),
//                       child: const Text('Save'),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:icons_plus/icons_plus.dart';
import 'package:lmsv2/alerts/custom_alerts.dart';
import 'package:lmsv2/auth/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';

import '../../api/ApiConfig.dart';
import '../../provider/instructor_provider.dart';

class JuniorProfileScreen extends StatefulWidget {
  const JuniorProfileScreen({Key? key}) : super(key: key);

  @override
  State<JuniorProfileScreen> createState() => _JuniorProfileScreenState();
}

class _JuniorProfileScreenState extends State<JuniorProfileScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _isLoading = false;

  // Using your theme colors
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
    final instructor =
        Provider.of<InstructorProvider>(context, listen: false).instructor;
    _emailController = TextEditingController(text: instructor?.email ?? '');
    _passwordController = TextEditingController(text: '********');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _logout() async {
    final result =
        await CustomAlert.confirm(context, "Are you sure you want to log out?");

    if (result == true) {
      Provider.of<InstructorProvider>(context, listen: false).logout();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
      );
    }
  }

  Future<void> _showEmailChangeDialog(
      BuildContext context, String currentEmail) async {
    final emailController = TextEditingController(text: currentEmail);

    await QuickAlert.show(
      context: context,
      type: QuickAlertType.custom,
      barrierDismissible: true,
      confirmBtnText: 'Update',
      showConfirmBtn: true,
      showCancelBtn: true,
      confirmBtnColor: primaryColor,
      widget: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text('Update Email',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textPrimary)),
            SizedBox(height: 20),
            TextFormField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'New Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
      ),
      onConfirmBtnTap: () async {
        if (emailController.text == currentEmail) {
          Navigator.pop(context);
          CustomAlert.warning(context, 'No changes made');
          return;
        }

        Navigator.pop(context);
        await _updateEmails(emailController.text);
      },
    );
  }

  Future<void> _showPasswordChangeDialog(BuildContext context) async {
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    await QuickAlert.show(
      context: context,
      type: QuickAlertType.custom,
      barrierDismissible: true,
      confirmBtnText: 'Update',
      showConfirmBtn: true,
      showCancelBtn: true,
      confirmBtnColor: primaryColor,
      widget: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Text('Change Password',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textPrimary)),
            SizedBox(height: 20),
            TextFormField(
              controller: passwordController,
              decoration: InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              obscureText: true,
            ),
            SizedBox(height: 12),
            TextFormField(
              controller: confirmPasswordController,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              obscureText: true,
            ),
          ],
        ),
      ),
      onConfirmBtnTap: () async {
        if (passwordController.text.isEmpty) {
          Navigator.pop(context);
          CustomAlert.warning(context, 'Please enter a password');
          return;
        }

        if (passwordController.text != confirmPasswordController.text) {
          Navigator.pop(context);
          CustomAlert.warning(context, 'Passwords do not match');
          return;
        }

        Navigator.pop(context);
        await _updatePasswords(passwordController.text);
      },
    );
  }

  Future<void> _updateEmails(String newEmail) async {
    setState(() => _isLoading = true);
    final instructorProvider =
        Provider.of<InstructorProvider>(context, listen: false);
    final teacherId = instructorProvider.instructor?.id;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}JuniorLec/update-teacher-email'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'teacher_id': teacherId,
          'email': newEmail,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        instructorProvider.updateEmail(newEmail);
        CustomAlert.success(context, 'Email updated successfully');
      } else {
        throw Exception('Server responded with ${response.statusCode}');
      }
    } catch (e) {
      CustomAlert.error(context, 'Error', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePasswords(String newPassword) async {
    setState(() => _isLoading = true);
    final instructorProvider =
        Provider.of<InstructorProvider>(context, listen: false);
    final teacherId = instructorProvider.instructor?.id;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.apiBaseUrl}JuniorLec/update-teacher-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'teacher_id': teacherId,
          'password': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        instructorProvider.updatePassword(newPassword);
        CustomAlert.success(context, 'Password updated successfully');
      } else {
        throw Exception('Server responded with ${response.statusCode}');
      }
    } catch (e) {
      CustomAlert.error(context, 'Error', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateProfileImage() async {
    setState(() => _isLoading = true);
    try {
      await Provider.of<InstructorProvider>(context, listen: false)
          .pickAndUploadImage();
      CustomAlert.success(context, 'Profile image updated');
    } catch (e) {
      CustomAlert.error(context, 'Failed to update image', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildAvatar(String imageUrl, String name) {
    if (imageUrl.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        imageBuilder: (context, imageProvider) => CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white,
          child: CircleAvatar(
            radius: 48,
            backgroundImage: imageProvider,
          ),
        ),
        placeholder: (context, url) => CircleAvatar(
          radius: 50,
          backgroundColor: lightBackground,
          child: CircularProgressIndicator(color: primaryColor),
        ),
        errorWidget: (context, url, error) => _buildInitialsAvatar(name),
      );
    } else {
      return CircleAvatar(
        radius: 50,
        backgroundColor: Colors.white,
        child: CircleAvatar(
          radius: 48,
          backgroundImage: FileImage(File(imageUrl)),
        ),
      );
    }
  }

  Widget _buildInitialsAvatar(String name) {
    final initials = name.isNotEmpty
        ? name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join()
        : 'US';

    return CircleAvatar(
      radius: 50,
      backgroundColor: primaryColor,
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final instructorProvider = Provider.of<InstructorProvider>(context);
    final instructor = instructorProvider.instructor;
    final name = instructor?.name ?? 'User';
    final email = instructor?.email ?? 'No email';
    final gender = instructor?.gender ?? 'Not specified';
    final dob = instructor?.dateOfBirth ?? 'Not specified';
    final username = instructor?.username ?? 'N/A';
    final imageUrl = instructor?.image ??
        'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=4FC3F7&color=ffffff';
    final password = instructor?.password ?? '';
    final maskedPassword = password.isNotEmpty
        ? '${password[0]}${'*' * (password.length - 2)}${password[password.length - 1]}'
        : '';

    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text('Profile',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // Profile Header Card
                  Card(
                    margin: EdgeInsets.only(bottom: 16),
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: cardBackground,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _updateProfileImage,
                            child: Stack(
                              children: [
                                _buildAvatar(imageUrl, name),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: primaryColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: cardBackground,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            instructorProvider.type ?? 'Junior Instructor',
                            style: TextStyle(
                              fontSize: 14,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideY(
                        begin: 0.1,
                        end: 0,
                        duration: 250.ms,
                        curve: Curves.easeOutQuad,
                      ),

                  // Personal Information Card
            _buildSectionCard(
              title: 'Personal Information',
              icon: Bootstrap.person,
              children: [
                _buildInfoTile(
                  icon: Bootstrap.person,
                  title: 'Username',
                  value: username,
                  color: primaryColor,
                ),
                _buildInfoTile(
                  icon: Bootstrap.gender_male,
                  title: 'Gender',
                  value: gender,
                  color: activeColor,
                ),
                _buildInfoTile(
                  icon: Bootstrap.calendar,
                  title: 'Date of Birth',
                  value: dob,
                  color: warningColor,
                ),
              ],
            ),

            // Account Settings Card
            _buildSectionCard(
              title: 'Account Settings',
              icon: Bootstrap.gear,
              children: [
                _buildActionTile(
                  icon: Bootstrap.envelope,
                  title: 'Email',
                  value: email,
                  color: dangerColor,
                  onTap: () => _showEmailChangeDialog(context, email),
                ),
                _buildActionTile(
                  icon: Bootstrap.lock,
                  title: 'Password',
                  value: maskedPassword,
                  color: successColor,
                  onTap: () => _showPasswordChangeDialog(context),
                ),
              ],
            ),

                  // System Actions Card
                  _buildSectionCard(
                    title: 'System Actions',
                    icon: Bootstrap.gear_wide_connected,
                    children: [
                      _buildActionTile(
                        icon: Bootstrap.sliders,
                        title: 'Device Settings',
                        value: 'Access application settings',
                        color: previousColor,
                        onTap: () => AppSettings.openAppSettings(),
                      ),
                      _buildActionTile(
                        icon: Bootstrap.box_arrow_right,
                        title: 'Logout',
                        value: 'Exit your account',
                        color: dangerColor,
                        onTap: _logout,
                      ),
                    ],
                  ),

                  SizedBox(height: 20),
                  Text(
                    "LMS Console v1.0",
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: cardBackground,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: primaryColor,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Column(
              children: children
                  .map((child) => Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: child,
                      ))
                  .toList(),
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

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: lightBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 18,
              color: color,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: textSecondary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: lightBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 18,
                color: color,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      color: textSecondary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Bootstrap.chevron_right,
              size: 16,
              color: textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}