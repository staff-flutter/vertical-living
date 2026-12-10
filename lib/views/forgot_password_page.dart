// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';

// class ForgotPasswordPage extends StatefulWidget {
//   final String role;
  
//   const ForgotPasswordPage({Key? key, required this.role}) : super(key: key);

//   @override
//   State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
// }

// class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
//   final _emailController = TextEditingController();
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _emailController.dispose();
//     super.dispose();
//   }

//   Future<void> _sendResetEmail() async {
//     if (_emailController.text.trim().isEmpty) {
//       ToastHelper.showError('Please enter your email address');
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       late ApiResponse<Map<String, dynamic>> response;
      
//       switch (widget.role.toLowerCase()) {
//         case 'owner':
//           response = await ApiService.forgotPasswordOwner(email: _emailController.text.trim());
//           break;
//         case 'cto':
//           response = await ApiService.forgotPasswordCTO(email: _emailController.text.trim());
//           break;
//         case 'staff':
//           response = await ApiService.forgotPasswordStaff(email: _emailController.text.trim());
//           break;
//         case 'worker':
//           response = await ApiService.forgotPasswordWorker(email: _emailController.text.trim());
//           break;
//         case 'client':
//           response = await ApiService.forgotPasswordClient(email: _emailController.text.trim());
//           break;
//         default:
//           response = await ApiService.forgotPasswordOwner(email: _emailController.text.trim());
//       }

//       if (response.success) {
//         ToastHelper.showSuccess('Password reset email sent successfully');
//         Navigator.pop(context);
//       } else {
//         final userFriendlyError = ErrorHelper.getUserFriendlyError(response.message, response.statusCode);
//         ToastHelper.showError(userFriendlyError);
//       }
//     } catch (e) {
//       final userFriendlyError = ErrorHelper.getUserFriendlyError(e.toString(), null);
//       ToastHelper.showError(userFriendlyError);
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
    
//     return Scaffold(
//       backgroundColor: const Color(0xFFE8EEF5),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Color(0xFF2C5AA0)),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: EdgeInsets.symmetric(
//               horizontal: responsive.getHorizontalPadding().horizontal / 2,
//               vertical: responsive.getVerticalPadding().vertical / 2,
//             ),
//             child: Container(
//               constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(responsive.getSpacing(20)),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 20,
//                     offset: const Offset(0, 10),
//                   ),
//                 ],
//               ),
//               padding: responsive.getCardPadding(),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     Icons.lock_reset,
//                     size: responsive.getIconSize(60),
//                     color: const Color(0xFF1E6FFF),
//                   ),
//                   SizedBox(height: responsive.getSpacing(20)),
//                   Text(
//                     'Forgot Password',
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(24),
//                       fontWeight: FontWeight.bold,
//                       color: const Color(0xFF2C5AA0),
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(8)),
//                   Text(
//                     'Enter your email address and we\'ll send you a link to reset your password.',
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(14),
//                       color: Colors.grey,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   SizedBox(height: responsive.getSpacing(30)),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Email Address',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: const Color(0xFF333333),
//                         ),
//                       ),
//                       SizedBox(height: responsive.getSpacing(8)),
//                       TextFormField(
//                         controller: _emailController,
//                         keyboardType: TextInputType.emailAddress,
//                         style: TextStyle(fontSize: responsive.getFontSize(14)),
//                         decoration: InputDecoration(
//                           hintText: 'Enter your email address',
//                           hintStyle: TextStyle(
//                             color: const Color(0xFF9CA3AF),
//                             fontSize: responsive.getFontSize(14),
//                           ),
//                           filled: true,
//                           fillColor: const Color(0xFFE8EEF5),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: BorderSide.none,
//                           ),
//                           enabledBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//                           ),
//                           focusedBorder: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                             borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//                           ),
//                           contentPadding: EdgeInsets.symmetric(
//                             horizontal: responsive.getSpacing(20),
//                             vertical: responsive.getSpacing(16),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: responsive.getSpacing(30)),
//                   SizedBox(
//                     width: double.infinity,
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton(
//                       onPressed: _isLoading ? null : _sendResetEmail,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF1E6FFF),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: _isLoading
//                           ? SizedBox(
//                               height: responsive.getIconSize(24),
//                               width: responsive.getIconSize(24),
//                               child: const CircularProgressIndicator(
//                                 color: Colors.white,
//                                 strokeWidth: 2.5,
//                               ),
//                             )
//                           : Text(
//                               'Send Reset Email',
//                               style: TextStyle(
//                                 fontSize: responsive.getFontSize(16),
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.white,
//                               ),
//                             ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }