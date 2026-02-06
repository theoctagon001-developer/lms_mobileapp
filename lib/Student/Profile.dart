// import 'package:flutter/material.dart';
// import 'package:lmsv2/auth/login_screen.dart';
// import 'package:provider/provider.dart';
// import 'package:quickalert/quickalert.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:icons_plus/icons_plus.dart';
// import 'dart:ui';
//
// import '../provider/student_provider.dart';
//
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({Key? key}) : super(key: key);
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
//   final ImagePicker _picker = ImagePicker();
//   late TabController _tabController;
//   bool _obscurePassword = true;
//   bool _obscureCurrentPassword = true;
//   bool _obscureNewPassword = true;
//   bool _obscureConfirmPassword = true;
//
//   // Modern color palette (more vibrant and attractive)
//   final Color _primaryColor = const Color(0xFF3949AB); // Indigo blue
//   final Color _secondaryColor = const Color(0xFF00BCD4); // Cyan
//   final Color _tertiaryColor = const Color(0xFFFF5252); // Red accent
//   final Color _backgroundColor = const Color(0xFFF5F7FA); // Light background
//   final Color _cardColor = Colors.white;
//   final Color _textColor = const Color(0xFF2D3142); // Dark slate
//   final Color _subtitleColor = const Color(0xFF9E9E9E); // Gray
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _changeImage() async {
//     final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       _showSuccessAlert('Profile picture updated successfully!');
//     }
//   }
//
//   void _showSuccessAlert(String message) {
//     QuickAlert.show(
//       context: context,
//       type: QuickAlertType.success,
//       title: 'Success',
//       text: message,
//       confirmBtnColor: _primaryColor,
//       confirmBtnTextStyle: const TextStyle(
//         color: Colors.white,
//         fontWeight: FontWeight.bold,
//       ),
//     );
//   }
//
//   void _logout() {
//     QuickAlert.show(
//       context: context,
//       type: QuickAlertType.confirm,
//       title: 'Logout',
//       text: 'Are you sure you want to logout?',
//       confirmBtnText: 'Yes',
//       cancelBtnText: 'Cancel',
//       confirmBtnColor: _tertiaryColor,
//       onConfirmBtnTap: () {
//         Navigator.pop(context);
//         Navigator.push(context, MaterialPageRoute(builder: (context)=>Login()));
//       },
//     );
//   }
//
//   void _changeEmail() {
//     final TextEditingController emailController = TextEditingController(
//         text: Provider.of<StudentProvider>(context, listen: false).student?.email ?? ''
//     );
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//         child: Container(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           decoration: BoxDecoration(
//             color: _cardColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.2),
//                 blurRadius: 20,
//                 spreadRadius: 5,
//               )
//             ],
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Icon(BoxIcons.bx_envelope, color: _primaryColor),
//                     const SizedBox(width: 12),
//                     Text(
//                       'Update Email Address',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: _textColor,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 TextFormField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     labelText: 'New Email Address',
//                     hintText: 'Enter your new email address',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide(color: _primaryColor, width: 2),
//                     ),
//                     floatingLabelStyle: TextStyle(color: _primaryColor),
//                     prefixIcon: Icon(BoxIcons.bx_at, color: _primaryColor),
//                     filled: true,
//                     fillColor: Colors.grey.shade50,
//                   ),
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: () => Navigator.pop(context),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.grey.shade200,
//                           foregroundColor: _textColor,
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text('Cancel'),
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: () {
//                           Navigator.pop(context);
//                           _showSuccessAlert('Email updated successfully!');
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: _primaryColor,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           elevation: 2,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text(
//                           'Update',
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _changePassword() {
//     final TextEditingController currentPasswordController = TextEditingController();
//     final TextEditingController newPasswordController = TextEditingController();
//     final TextEditingController confirmPasswordController = TextEditingController();
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//         child: Container(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//           ),
//           decoration: BoxDecoration(
//             color: _cardColor,
//             borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.2),
//                 blurRadius: 20,
//                 spreadRadius: 5,
//               )
//             ],
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Icon(BoxIcons.bx_lock_alt, color: _primaryColor),
//                     const SizedBox(width: 12),
//                     Text(
//                       'Change Password',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: _textColor,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 _buildPasswordField(
//                   controller: currentPasswordController,
//                   label: 'Current Password',
//                   hint: 'Enter your current password',
//                   icon: BoxIcons.bx_lock,
//                   obscureText: _obscureCurrentPassword,
//                   onToggleVisibility: () {
//                     setState(() {
//                       _obscureCurrentPassword = !_obscureCurrentPassword;
//                     });
//                   },
//                 ),
//                 const SizedBox(height: 16),
//                 _buildPasswordField(
//                   controller: newPasswordController,
//                   label: 'New Password',
//                   hint: 'Enter your new password',
//                   icon: BoxIcons.bx_key,
//                   obscureText: _obscureNewPassword,
//                   onToggleVisibility: () {
//                     setState(() {
//                       _obscureNewPassword = !_obscureNewPassword;
//                     });
//                   },
//                 ),
//                 const SizedBox(height: 16),
//                 _buildPasswordField(
//                   controller: confirmPasswordController,
//                   label: 'Confirm New Password',
//                   hint: 'Confirm your new password',
//                   icon: BoxIcons.bx_check_shield,
//                   obscureText: _obscureConfirmPassword,
//                   onToggleVisibility: () {
//                     setState(() {
//                       _obscureConfirmPassword = !_obscureConfirmPassword;
//                     });
//                   },
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: () => Navigator.pop(context),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.grey.shade200,
//                           foregroundColor: _textColor,
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text('Cancel'),
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: () {
//                           if (currentPasswordController.text.isEmpty ||
//                               newPasswordController.text.isEmpty ||
//                               confirmPasswordController.text.isEmpty) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: Text('All fields are required'),
//                                 backgroundColor: _tertiaryColor,
//                               ),
//                             );
//                             return;
//                           }
//
//                           if (newPasswordController.text != confirmPasswordController.text) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: Text('Passwords do not match'),
//                                 backgroundColor: _tertiaryColor,
//                               ),
//                             );
//                             return;
//                           }
//
//                           Navigator.pop(context);
//                           _showSuccessAlert('Password updated successfully!');
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: _primaryColor,
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           elevation: 2,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text(
//                           'Update',
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPasswordField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     required bool obscureText,
//     required VoidCallback onToggleVisibility,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscureText,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: _primaryColor, width: 2),
//         ),
//         floatingLabelStyle: TextStyle(color: _primaryColor),
//         prefixIcon: Icon(icon, color: _primaryColor),
//         suffixIcon: IconButton(
//           icon: Icon(
//             obscureText ? BoxIcons.bx_hide : BoxIcons.bx_show,
//             color: _primaryColor,
//           ),
//           onPressed: onToggleVisibility,
//         ),
//         filled: true,
//         fillColor: Colors.grey.shade50,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final student = Provider.of<StudentProvider>(context).student;
//
//     return Scaffold(
//       backgroundColor: _backgroundColor,
//       body: CustomScrollView(
//         physics: const BouncingScrollPhysics(),
//         slivers: [
//           SliverAppBar(
//             expandedHeight: 260,
//             floating: false,
//             pinned: true,
//             backgroundColor: _primaryColor,
//             elevation: 0,
//             iconTheme: const IconThemeData(color: Colors.white),
//             actions: [
//               IconButton(
//                 onPressed: _logout,
//                 icon: Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     BoxIcons.bx_log_out,
//                     color: Colors.white,
//                     size: 20,
//                   ),
//                 ),
//                 tooltip: 'Logout',
//               ),
//               const SizedBox(width: 8),
//             ],
//             flexibleSpace: FlexibleSpaceBar(
//               background: Stack(
//                 fit: StackFit.expand,
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [
//                           _primaryColor,
//                           const Color(0xFF303F9F),
//                           const Color(0xFF512DA8),
//                         ],
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     top: -30,
//                     right: -20,
//                     child: Container(
//                       width: 150,
//                       height: 150,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: _secondaryColor.withOpacity(0.2),
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     top: 50,
//                     left: -50,
//                     child: Container(
//                       width: 120,
//                       height: 120,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white.withOpacity(0.05),
//                       ),
//                     ),
//                   ),
//                   Positioned(
//                     bottom: 60,
//                     right: -40,
//                     child: Container(
//                       width: 100,
//                       height: 100,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Colors.white.withOpacity(0.1),
//                       ),
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(24, 30, 24, 70),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Stack(
//                               children: [
//                                 Hero(
//                                   tag: 'profile-image',
//                                   child: Container(
//                                     width: 100,
//                                     height: 100,
//                                     decoration: BoxDecoration(
//                                       shape: BoxShape.circle,
//                                       border: Border.all(color: Colors.white, width: 4),
//                                       boxShadow: [
//                                         BoxShadow(
//                                           color: Colors.black.withOpacity(0.2),
//                                           blurRadius: 10,
//                                           offset: const Offset(0, 5),
//                                         ),
//                                       ],
//                                       image: DecorationImage(
//                                         image: NetworkImage(student?.image ?? ''),
//                                         fit: BoxFit.cover,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 Positioned(
//                                   bottom: 0,
//                                   right: 0,
//                                   child: GestureDetector(
//                                     onTap: _changeImage,
//                                     child: Container(
//                                       padding: const EdgeInsets.all(8),
//                                       decoration: BoxDecoration(
//                                         color: _tertiaryColor,
//                                         shape: BoxShape.circle,
//                                         border: Border.all(color: Colors.white, width: 3),
//                                         boxShadow: [
//                                           BoxShadow(
//                                             color: Colors.black.withOpacity(0.2),
//                                             blurRadius: 5,
//                                           ),
//                                         ],
//                                       ),
//                                       child: Icon(
//                                         BoxIcons.bx_camera,
//                                         size: 18,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(width: 20),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     student?.name ?? 'John Doe',
//                                     style: const TextStyle(
//                                       fontSize: 24,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.white,
//                                       letterSpacing: 0.5,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 12,
//                                       vertical: 4,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       color: Colors.white.withOpacity(0.2),
//                                       borderRadius: BorderRadius.circular(20),
//                                     ),
//                                     child: Text(
//                                       student?.regNo ?? 'REG12345',
//                                       style: const TextStyle(
//                                         fontSize: 14,
//                                         fontWeight: FontWeight.w500,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ),
//                                   const SizedBox(height: 12),
//                                   Row(
//                                     children: [
//                                       Container(
//                                         padding: const EdgeInsets.symmetric(
//                                           horizontal: 10,
//                                           vertical: 6,
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: _secondaryColor,
//                                           borderRadius: BorderRadius.circular(20),
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             Icon(
//                                               BoxIcons.bxs_star,
//                                               color: Colors.white,
//                                               size: 18,
//                                             ),
//                                             const SizedBox(width: 4),
//                                             Text(
//                                               'CGPA: ${student?.cgpa ?? '3.75'}',
//                                               style: const TextStyle(
//                                                 color: Colors.white,
//                                                 fontWeight: FontWeight.bold,
//                                                 fontSize: 14,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           SliverList(
//             delegate: SliverChildListDelegate([
//               Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     Card(
//                       margin: EdgeInsets.zero,
//                       elevation: 1,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       color: _cardColor,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Icon(
//                                   Bootstrap.person_fill,
//                                   color: _primaryColor,
//                                   size: 20,
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                   'Personal Information',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: _textColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             _buildInfoRow(
//                               icon: Bootstrap.envelope,
//                               label: 'Email',
//                               value: student?.email ?? 'N/A',
//                               onEdit: _changeEmail,
//                             ),
//                             _buildInfoRow(
//                               icon: Bootstrap.gender_ambiguous,
//                               label: 'Gender',
//                               value: student?.gender ?? 'N/A',
//                             ),
//                             _buildInfoRow(
//                               icon: Bootstrap.people_fill,
//                               label: 'Guardian',
//                               value: student?.guardian ?? 'N/A',
//                             ),
//                             _buildInfoRow(
//                               icon: Bootstrap.lock_fill,
//                               label: 'Password',
//                               value: '••••••••',
//                               isPassword: true,
//                               onEdit: _changePassword,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ).animate().fadeIn(delay: 100.ms),
//                     const SizedBox(height: 16),
//                     Card(
//                       margin: EdgeInsets.zero,
//                       elevation: 1,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       color: _cardColor,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Icon(
//                                   Bootstrap.mortarboard_fill,
//                                   color: _primaryColor,
//                                   size: 20,
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                   'Academic Information',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: _textColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             _buildInfoRow(
//                               icon: Bootstrap.laptop,
//                               label: 'Program',
//                               value: student?.program ?? 'N/A',
//                             ),
//                             _buildInfoRow(
//                               icon: Bootstrap.grid_3x3,
//                               label: 'Section',
//                               value: student?.section ?? 'N/A',
//                             ),
//                             _buildInfoRow(
//                               icon: Bootstrap.calendar3,
//                               label: 'Current Session',
//                               value: student?.currentSession ?? 'N/A',
//                             ),
//                           ],
//                         ),
//                       ),
//                     ).animate().fadeIn(delay: 200.ms),
//                     const SizedBox(height: 16),
//                   ],
//                 ),
//               ),
//             ]),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoRow({
//     required IconData icon,
//     required String label,
//     required String value,
//     bool isPassword = false,
//     VoidCallback? onEdit,
//     Color? valueColor,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: _primaryColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               icon,
//               size: 18,
//               color: _primaryColor,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: _subtitleColor,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Flexible(
//                   child: Text(
//                     value,
//                     overflow: TextOverflow.ellipsis,
//                     maxLines: 1,
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                       color: valueColor ?? _textColor,
//                     ),
//                   ),
//                 ),
//                 if (onEdit != null) ...[
//                   const SizedBox(width: 8),
//                   GestureDetector(
//                     onTap: onEdit,
//                     child: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: _primaryColor.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Icon(
//                         BoxIcons.bx_edit,
//                         size: 16,
//                         color: _primaryColor,
//                       ),
//                     ),
//                   ),
//                 ],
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
import 'package:flutter/material.dart';
import 'package:lmsv2/auth/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:quickalert/quickalert.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:icons_plus/icons_plus.dart';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;

import '../provider/student_provider.dart';
import '../api/ApiConfig.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  late TabController _tabController;
  bool _obscurePassword = true;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isUpdatingImage = false;
  bool _isUpdatingEmail = false;
  bool _isUpdatingPassword = false;

  // Modern color palette (more vibrant and attractive)
  final Color _primaryColor = const Color(0xFF3949AB); // Indigo blue
  final Color _secondaryColor = const Color(0xFF00BCD4); // Cyan
  final Color _tertiaryColor = const Color(0xFFFF5252); // Red accent
  final Color _backgroundColor = const Color(0xFFF5F7FA); // Light background
  final Color _cardColor = Colors.white;
  final Color _textColor = const Color(0xFF2D3142); // Dark slate
  final Color _subtitleColor = const Color(0xFF9E9E9E); // Gray

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _changeImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _isUpdatingImage = true;
        });

        final studentId =
            Provider.of<StudentProvider>(context, listen: false).student?.id;
        if (studentId == null) {
          throw Exception('Student ID not found');
        }

        final file = File(pickedFile.path);
        final fileName = path.basename(file.path);
        final formData = FormData.fromMap({
          'student_id': studentId,
          'image': await MultipartFile.fromFile(file.path, filename: fileName),
        });

        final dio = Dio();
        final response = await dio.post(
          '${ApiConfig.apiBaseUrl}Students/update-student-image',
          data: formData,
        );

        if (response.statusCode == 200 && response.data['success'] == true) {
          // Refresh student data
          // await Provider.of<StudentProvider>(context, listen: false).fetchStudentData();
          _showSuccessAlert('Profile picture updated successfully!');
        } else {
          throw Exception(response.data['message'] ?? 'Failed to update image');
        }
      }
    } catch (e) {
      _showErrorAlert('Failed to update image: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingImage = false;
        });
      }
    }
  }

  void _showSuccessAlert(String message) {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.success,
      title: 'Success',
      text: message,
      confirmBtnColor: _primaryColor,
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  void _showErrorAlert(String message) {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.error,
      title: 'Error',
      text: message,
      confirmBtnColor: _tertiaryColor,
    );
  }

  void _logout() {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.confirm,
      title: 'Logout',
      text: 'Are you sure you want to logout?',
      confirmBtnText: 'Yes',
      cancelBtnText: 'Cancel',
      confirmBtnColor: _tertiaryColor,
      onConfirmBtnTap: () {
        Navigator.pop(context);
        Navigator.push(context, MaterialPageRoute(builder: (context)=>Login()));
      },
    );
  }

  void _changeEmail() {
    final student =
        Provider.of<StudentProvider>(context, listen: false).student;
    final TextEditingController emailController = TextEditingController(text: student?.email ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              )
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(BoxIcons.bx_envelope, color: _primaryColor),
                    const SizedBox(width: 12),
                    Text(
                      'Update Email Address',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'New Email Address',
                    hintText: 'Enter your new email address',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _primaryColor, width: 2),
                    ),
                    floatingLabelStyle: TextStyle(color: _primaryColor),
                    prefixIcon: Icon(BoxIcons.bx_at, color: _primaryColor),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: _textColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (emailController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Email is required'),
                                backgroundColor: _tertiaryColor,
                              ),
                            );
                            return;
                          }

                          try {
                            setState(() {
                              _isUpdatingEmail = true;
                            });

                            final userId = student?.userId;
                            if (userId == null) {
                              throw Exception('User ID not found');
                            }

                            final response = await http.post(
                              Uri.parse('${ApiConfig
                                  .apiBaseUrl}Datacells/update-email'),
                              headers: {'Content-Type': 'application/json'},
                              body: jsonEncode({
                                'user_id': userId,
                                'email': emailController.text,
                              }),
                            );

                            final responseData = jsonDecode(response.body);
                            if (response.statusCode == 200 &&
                                responseData['status'] == true) {
                              // Refresh student data
                              // await Provider.of<StudentProvider>(context, listen: false).fetchStudentData();
                              Navigator.pop(context);
                              _showSuccessAlert('Email updated successfully!');
                            } else {
                              throw Exception(responseData['message'] ??
                                  'Failed to update email');
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${e.toString()}'),
                                backgroundColor: _tertiaryColor,
                              ),
                            );
                          } finally {
                            setState(() {
                              _isUpdatingEmail = false;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isUpdatingEmail
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Update',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _changePassword() {
    final TextEditingController newPasswordController = TextEditingController();
    final TextEditingController confirmPasswordController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              )
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(BoxIcons.bx_lock_alt, color: _primaryColor),
                    const SizedBox(width: 12),
                    Text(
                      'Change Password',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildPasswordField(
                  controller: newPasswordController,
                  label: 'New Password',
                  hint: 'Enter your new password',
                  icon: BoxIcons.bx_key,
                  obscureText: _obscureNewPassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscureNewPassword = !_obscureNewPassword;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildPasswordField(
                  controller: confirmPasswordController,
                  label: 'Confirm New Password',
                  hint: 'Confirm your new password',
                  icon: BoxIcons.bx_check_shield,
                  obscureText: _obscureConfirmPassword,
                  onToggleVisibility: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: _textColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (newPasswordController.text.isEmpty ||
                              confirmPasswordController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('All fields are required'),
                                backgroundColor: _tertiaryColor,
                              ),
                            );
                            return;
                          }

                          if (newPasswordController.text != confirmPasswordController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Passwords do not match'),
                                backgroundColor: _tertiaryColor,
                              ),
                            );
                            return;
                          }

                          try {
                            setState(() {
                              _isUpdatingPassword = true;
                            });

                            final studentId = Provider.of<StudentProvider>(
                                    context,
                                    listen: false)
                                .student
                                ?.id;
                            if (studentId == null) {
                              throw Exception('Student ID not found');
                            }

                            final response = await http.post(
                              Uri.parse(
                                  '${ApiConfig.apiBaseUrl}Students/update-password'),
                              headers: {'Content-Type': 'application/json'},
                              body: jsonEncode({
                                'student_id': studentId,
                                'newPassword': newPasswordController.text,
                              }),
                            );

                            final responseData = jsonDecode(response.body);
                            if (response.statusCode == 200 &&
                                responseData['success'] == true) {
                              Navigator.pop(context);
                              _showSuccessAlert(
                                  'Password updated successfully!');
                            } else {
                              throw Exception(responseData['message'] ??
                                  'Failed to update password');
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${e.toString()}'),
                                backgroundColor: _tertiaryColor,
                              ),
                            );
                          } finally {
                            setState(() {
                              _isUpdatingPassword = false;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isUpdatingPassword
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Update',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryColor.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryColor, width: 2),
        ),
        floatingLabelStyle: TextStyle(color: _primaryColor),
        prefixIcon: Icon(icon, color: _primaryColor),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? BoxIcons.bx_hide : BoxIcons.bx_show,
            color: _primaryColor,
          ),
          onPressed: onToggleVisibility,
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context).student;

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            floating: false,
            pinned: true,
            backgroundColor: _primaryColor,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                onPressed: _logout,
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    BoxIcons.bx_log_out,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                tooltip: 'Logout',
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _primaryColor,
                          const Color(0xFF303F9F),
                          const Color(0xFF512DA8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: -30,
                    right: -20,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _secondaryColor.withOpacity(0.2),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 50,
                    left: -50,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 60,
                    right: -40,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 70),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Stack(
                              children: [
                                Hero(
                                  tag: 'profile-image',
                                  child: Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                      image: DecorationImage(
                                        image: NetworkImage(student?.image ?? ''),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap:
                                        _isUpdatingImage ? null : _changeImage,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _isUpdatingImage
                                            ? Colors.grey
                                            : _tertiaryColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 3),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 5,
                                          ),
                                        ],
                                      ),
                                      child: _isUpdatingImage
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Icon(
                                              BoxIcons.bx_camera,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student?.name ?? 'John Doe',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      student?.regNo ?? 'REG12345',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _secondaryColor,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              BoxIcons.bxs_star,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'CGPA: ${student?.cgpa ?? '3.75'}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Card(
                      margin: EdgeInsets.zero,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: _cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Bootstrap.person_fill,
                                  color: _primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Personal Information',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _textColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              icon: Bootstrap.envelope,
                              label: 'Email',
                              value: student?.email ?? 'N/A',
                              onEdit: _changeEmail,
                            ),
                            _buildInfoRow(
                              icon: Bootstrap.gender_ambiguous,
                              label: 'Gender',
                              value: student?.gender ?? 'N/A',
                            ),
                            _buildInfoRow(
                              icon: Bootstrap.people_fill,
                              label: 'Guardian',
                              value: student?.guardian ?? 'N/A',
                            ),
                            _buildInfoRow(
                              icon: Bootstrap.lock_fill,
                              label: 'Password',
                              value: '••••••••',
                              isPassword: true,
                              onEdit: _changePassword,
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 16),
                    Card(
                      margin: EdgeInsets.zero,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: _cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Bootstrap.mortarboard_fill,
                                  color: _primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Academic Information',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _textColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              icon: Bootstrap.laptop,
                              label: 'Program',
                              value: student?.program ?? 'N/A',
                            ),
                            _buildInfoRow(
                              icon: Bootstrap.grid_3x3,
                              label: 'Section',
                              value: student?.section ?? 'N/A',
                            ),
                            _buildInfoRow(
                              icon: Bootstrap.calendar3,
                              label: 'Current Session',
                              value: student?.currentSession ?? 'N/A',
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isPassword = false,
    VoidCallback? onEdit,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 18,
              color: _primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: _subtitleColor,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: valueColor ?? _textColor,
                    ),
                  ),
                ),
                if (onEdit != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        BoxIcons.bx_edit,
                        size: 16,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}