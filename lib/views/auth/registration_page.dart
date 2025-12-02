//withpur respinsive working

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:vertical_kiving/bloc/registration_bloc.dart';
// import 'package:vertical_kiving/utiils/toast_helper.dart';
// import 'package:vertical_kiving/views/login_page.dart';

// class RegistrationPage extends StatelessWidget {
//   const RegistrationPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => RegistrationBloc(),
//       child: const RegistrationView(),
//     );
//   }
// }

// class RegistrationView extends StatefulWidget {
//   const RegistrationView({Key? key}) : super(key: key);

//   @override
//   State<RegistrationView> createState() => _RegistrationViewState();
// }

// class _RegistrationViewState extends State<RegistrationView>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _fullNameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();

//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//     );

//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _fullNameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFE8EEF5),
//       body: BlocListener<RegistrationBloc, RegistrationState>(
//         listener: (context, state) {
//           if (state is RegistrationSuccess) {
//             ToastHelper.showSuccess(state.message);
//             // Navigate to login page
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const LoginPage()),
//             );
//           } else if (state is RegistrationFailure) {
//             ToastHelper.showError(state.error);
//             context.read<RegistrationBloc>().add(RegistrationReset());
//           }
//         },
//         child: OrientationBuilder(
//           builder: (context, orientation) {
//             return Center(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: orientation == Orientation.portrait ? 24 : 80,
//                   vertical: 40,
//                 ),
//                 child: FadeTransition(
//                   opacity: _fadeAnimation,
//                   child: SlideTransition(
//                     position: _slideAnimation,
//                     child: _buildRegistrationCard(context, orientation),
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildRegistrationCard(BuildContext context, Orientation orientation) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final cardWidth = orientation == Orientation.portrait
//         ? screenWidth * 0.9
//         : screenWidth * 0.5;

//     return Container(
//       constraints: BoxConstraints(
//         maxWidth: cardWidth.clamp(300.0, 600.0),
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.all(40),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _buildHeader(),
//             const SizedBox(height: 40),
//             _buildFullNameField(),
//             const SizedBox(height: 20),
//             _buildEmailField(),
//             const SizedBox(height: 20),
//             _buildPhoneField(),
//             const SizedBox(height: 20),
//             _buildPasswordField(),
//             const SizedBox(height: 20),
//             _buildConfirmPasswordField(),
//             const SizedBox(height: 30),
//             _buildSubmitButton(context),
//             const SizedBox(height: 20),
//             _buildSignInLink(context),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Column(
//       children: [
//         Container(
//           width: 80,
//           height: 80,
//           decoration: BoxDecoration(
//             color: const Color(0xFF1E6FFF),
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: const Icon(
//             Icons.person,
//             color: Colors.white,
//             size: 40,
//           ),
//         ),
//         const SizedBox(height: 20),
//         const Text(
//           'Admin Registration',
//           style: TextStyle(
//             fontSize: 28,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF2C5AA0),
//           ),
//         ),
//         const SizedBox(height: 8),
//         const Text(
//           'Create your owner account to get started',
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.grey,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildFullNameField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: const TextSpan(
//             text: 'Full Name ',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF333333),
//             ),
//             children: [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: _fullNameController,
//           decoration: InputDecoration(
//             hintText: 'Enter your full name',
//             hintStyle: TextStyle(color: Colors.grey[400]),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 20,
//               vertical: 16,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildEmailField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: const TextSpan(
//             text: 'Email Address ',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF333333),
//             ),
//             children: [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: _emailController,
//           keyboardType: TextInputType.emailAddress,
//           decoration: InputDecoration(
//             hintText: 'Enter your email address',
//             hintStyle: TextStyle(color: Colors.grey[400]),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 20,
//               vertical: 16,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPhoneField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: const TextSpan(
//             text: 'Phone Number ',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF333333),
//             ),
//             children: [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: _phoneController,
//           keyboardType: TextInputType.phone,
//           decoration: InputDecoration(
//             hintText: 'Enter your phone number',
//             hintStyle: TextStyle(color: Colors.grey[400]),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 20,
//               vertical: 16,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPasswordField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: const TextSpan(
//             text: 'Password ',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF333333),
//             ),
//             children: [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: _passwordController,
//           obscureText: _obscurePassword,
//           decoration: InputDecoration(
//             hintText: 'Create a password',
//             hintStyle: TextStyle(color: Colors.grey[400]),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 20,
//               vertical: 16,
//             ),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                 color: const Color(0xFF1E6FFF),
//               ),
//               onPressed: () {
//                 setState(() {
//                   _obscurePassword = !_obscurePassword;
//                 });
//               },
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildConfirmPasswordField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: const TextSpan(
//             text: 'Confirm Password ',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF333333),
//             ),
//             children: [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: _confirmPasswordController,
//           obscureText: _obscureConfirmPassword,
//           decoration: InputDecoration(
//             hintText: 'Confirm your password',
//             hintStyle: TextStyle(color: Colors.grey[400]),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 20,
//               vertical: 16,
//             ),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
//                 color: const Color(0xFF1E6FFF),
//               ),
//               onPressed: () {
//                 setState(() {
//                   _obscureConfirmPassword = !_obscureConfirmPassword;
//                 });
//               },
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSubmitButton(BuildContext context) {
//     return BlocBuilder<RegistrationBloc, RegistrationState>(
//       builder: (context, state) {
//         final isLoading = state is RegistrationLoading;

//         return SizedBox(
//           width: double.infinity,
//           height: 56,
//           child: ElevatedButton(
//             onPressed: isLoading
//                 ? null
//                 : () {
//                     if (_formKey.currentState?.validate() ?? false) {
//                       context.read<RegistrationBloc>().add(
//                             RegistrationSubmitted(
//                               fullName: _fullNameController.text.trim(),
//                               email: _emailController.text.trim(),
//                               phoneNumber: _phoneController.text.trim(),
//                               password: _passwordController.text,
//                               confirmPassword: _confirmPasswordController.text,
//                             ),
//                           );
//                     }
//                   },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF1E6FFF),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               elevation: 0,
//             ),
//             child: isLoading
//                 ? const SizedBox(
//                     height: 24,
//                     width: 24,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2.5,
//                     ),
//                   )
//                 : Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: const [
//                       Icon(Icons.person_add, color: Colors.white),
//                       SizedBox(width: 8),
//                       Text(
//                         'Complete Registration',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSignInLink(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           'Already have an account? ',
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.grey,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const LoginPage()),
//             );
//           },
//           child: const Text(
//             'Sign In',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF1E6FFF),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }


// with responsive working

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:vertical_kiving/bloc/registration_bloc.dart';
// import 'package:vertical_kiving/utils/responsive_helper.dart';
// import 'package:vertical_kiving/utils/toast_helper.dart';
// import 'package:vertical_kiving/views/login_page.dart';

// class RegistrationPage extends StatelessWidget {
//   const RegistrationPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => RegistrationBloc(),
//       child: const RegistrationView(),
//     );
//   }
// }

// class RegistrationView extends StatefulWidget {
//   const RegistrationView({Key? key}) : super(key: key);

//   @override
//   State<RegistrationView> createState() => _RegistrationViewState();
// }

// class _RegistrationViewState extends State<RegistrationView>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _fullNameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();

//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//     );

//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _fullNameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFE8EEF5),
//       body: SafeArea(
//         child: BlocListener<RegistrationBloc, RegistrationState>(
//           listener: (context, state) {
//             if (state is RegistrationSuccess) {
//               ToastHelper.showSuccess(state.message);
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (context) => const LoginPage()),
//               );
//             } else if (state is RegistrationFailure) {
//               ToastHelper.showError(state.error);
//               context.read<RegistrationBloc>().add(RegistrationReset());
//             }
//           },
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               final responsive = ResponsiveHelper(context);
              
//               return Center(
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: responsive.getHorizontalPadding().horizontal / 2,
//                     vertical: responsive.getVerticalPadding().vertical / 2,
//                   ),
//                   child: FadeTransition(
//                     opacity: _fadeAnimation,
//                     child: SlideTransition(
//                       position: _slideAnimation,
//                       child: _buildRegistrationCard(context, responsive),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildRegistrationCard(BuildContext context, ResponsiveHelper responsive) {
//     return Container(
//       constraints: BoxConstraints(
//         maxWidth: responsive.getMaxCardWidth(),
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(responsive.getSpacing(20)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       padding: responsive.getCardPadding(),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _buildHeader(responsive),
//             SizedBox(height: responsive.getSpacing(40)),
//             _buildFullNameField(responsive),
//             SizedBox(height: responsive.getSpacing(20)),
//             _buildEmailField(responsive),
//             SizedBox(height: responsive.getSpacing(20)),
//             _buildPhoneField(responsive),
//             SizedBox(height: responsive.getSpacing(20)),
//             _buildPasswordField(responsive),
//             SizedBox(height: responsive.getSpacing(20)),
//             _buildConfirmPasswordField(responsive),
//             SizedBox(height: responsive.getSpacing(30)),
//             _buildSubmitButton(context, responsive),
//             SizedBox(height: responsive.getSpacing(20)),
//             _buildSignInLink(context, responsive),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(ResponsiveHelper responsive) {
//     return Column(
//       children: [
//         Container(
//           width: responsive.getIconContainerSize(80),
//           height: responsive.getIconContainerSize(80),
//           decoration: BoxDecoration(
//             color: const Color(0xFF1E6FFF),
//             borderRadius: BorderRadius.circular(responsive.getSpacing(20)),
//           ),
//           child: Icon(
//             Icons.person,
//             color: Colors.white,
//             size: responsive.getIconSize(40),
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(20)),
//         Text(
//           'Admin Registration',
//           style: TextStyle(
//             fontSize: responsive.getFontSize(28),
//             fontWeight: FontWeight.bold,
//             color: const Color(0xFF2C5AA0),
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         Text(
//           'Create your owner account to get started',
//           style: TextStyle(
//             fontSize: responsive.getFontSize(14),
//             color: Colors.grey,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   Widget _buildFullNameField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: 'Full Name ',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF333333),
//             ),
//             children: const [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         TextFormField(
//           controller: _fullNameController,
//           style: TextStyle(fontSize: responsive.getFontSize(14)),
//           decoration: InputDecoration(
//             hintText: 'Enter your full name',
//             hintStyle: TextStyle(
//               color: Colors.grey[400],
//               fontSize: responsive.getFontSize(14),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: responsive.getSpacing(20),
//               vertical: responsive.getSpacing(16),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildEmailField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: 'Email Address ',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF333333),
//             ),
//             children: const [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         TextFormField(
//           controller: _emailController,
//           keyboardType: TextInputType.emailAddress,
//           style: TextStyle(fontSize: responsive.getFontSize(14)),
//           decoration: InputDecoration(
//             hintText: 'Enter your email address',
//             hintStyle: TextStyle(
//               color: Colors.grey[400],
//               fontSize: responsive.getFontSize(14),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: responsive.getSpacing(20),
//               vertical: responsive.getSpacing(16),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPhoneField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: 'Phone Number ',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF333333),
//             ),
//             children: const [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         TextFormField(
//           controller: _phoneController,
//           keyboardType: TextInputType.phone,
//           style: TextStyle(fontSize: responsive.getFontSize(14)),
//           decoration: InputDecoration(
//             hintText: 'Enter your phone number',
//             hintStyle: TextStyle(
//               color: Colors.grey[400],
//               fontSize: responsive.getFontSize(14),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: responsive.getSpacing(20),
//               vertical: responsive.getSpacing(16),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildPasswordField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: 'Password ',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF333333),
//             ),
//             children: const [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         TextFormField(
//           controller: _passwordController,
//           obscureText: _obscurePassword,
//           style: TextStyle(fontSize: responsive.getFontSize(14)),
//           decoration: InputDecoration(
//             hintText: 'Create a password',
//             hintStyle: TextStyle(
//               color: Colors.grey[400],
//               fontSize: responsive.getFontSize(14),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: responsive.getSpacing(20),
//               vertical: responsive.getSpacing(16),
//             ),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                 color: const Color(0xFF1E6FFF),
//                 size: responsive.getIconSize(20),
//               ),
//               onPressed: () {
//                 setState(() {
//                   _obscurePassword = !_obscurePassword;
//                 });
//               },
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildConfirmPasswordField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: 'Confirm Password ',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF333333),
//             ),
//             children: const [
//               TextSpan(
//                 text: '*',
//                 style: TextStyle(color: Colors.red),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         TextFormField(
//           controller: _confirmPasswordController,
//           obscureText: _obscureConfirmPassword,
//           style: TextStyle(fontSize: responsive.getFontSize(14)),
//           decoration: InputDecoration(
//             hintText: 'Confirm your password',
//             hintStyle: TextStyle(
//               color: Colors.grey[400],
//               fontSize: responsive.getFontSize(14),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF5F8FB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
//             ),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: responsive.getSpacing(20),
//               vertical: responsive.getSpacing(16),
//             ),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
//                 color: const Color(0xFF1E6FFF),
//                 size: responsive.getIconSize(20),
//               ),
//               onPressed: () {
//                 setState(() {
//                   _obscureConfirmPassword = !_obscureConfirmPassword;
//                 });
//               },
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSubmitButton(BuildContext context, ResponsiveHelper responsive) {
//     return BlocBuilder<RegistrationBloc, RegistrationState>(
//       builder: (context, state) {
//         final isLoading = state is RegistrationLoading;

//         return SizedBox(
//           width: double.infinity,
//           height: responsive.getButtonHeight(),
//           child: ElevatedButton(
//             onPressed: isLoading
//                 ? null
//                 : () {
//                     if (_formKey.currentState?.validate() ?? false) {
//                       context.read<RegistrationBloc>().add(
//                             RegistrationSubmitted(
//                               fullName: _fullNameController.text.trim(),
//                               email: _emailController.text.trim(),
//                               phoneNumber: _phoneController.text.trim(),
//                               password: _passwordController.text,
//                               confirmPassword: _confirmPasswordController.text,
//                             ),
//                           );
//                     }
//                   },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF1E6FFF),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               elevation: 0,
//             ),
//             child: isLoading
//                 ? SizedBox(
//                     height: responsive.getIconSize(24),
//                     width: responsive.getIconSize(24),
//                     child: const CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2.5,
//                     ),
//                   )
//                 : Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.person_add,
//                         color: Colors.white,
//                         size: responsive.getIconSize(20),
//                       ),
//                       SizedBox(width: responsive.getSpacing(8)),
//                       Text(
//                         'Complete Registration',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(16),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSignInLink(BuildContext context, ResponsiveHelper responsive) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           'Already have an account? ',
//           style: TextStyle(
//             fontSize: responsive.getFontSize(14),
//             color: Colors.grey,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const LoginPage()),
//             );
//           },
//           child: Text(
//             'Sign In',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF1E6FFF),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vertical_living/bloc/registration_bloc.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'role_selection_page.dart'; // UPDATED: Navigate to role selection

class RegistrationPage extends StatelessWidget {
  const RegistrationPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegistrationBloc(),
      child: const RegistrationView(),
    );
  }
}

class RegistrationView extends StatefulWidget {
  const RegistrationView({Key? key}) : super(key: key);

  @override
  State<RegistrationView> createState() => _RegistrationViewState();
}

class _RegistrationViewState extends State<RegistrationView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EEF5),
      body: SafeArea(
        child: BlocListener<RegistrationBloc, RegistrationState>(
          listener: (context, state) {
            if (state is RegistrationSuccess) {
              ToastHelper.showSuccess(state.message);
              // UPDATED: Navigate to role selection page
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const RoleSelectionPage()),
              );
            } else if (state is RegistrationFailure) {
              ToastHelper.showError(state.error);
              context.read<RegistrationBloc>().add(RegistrationReset());
            }
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final responsive = ResponsiveHelper(context);
              
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.getHorizontalPadding().horizontal / 2,
                    vertical: responsive.getVerticalPadding().vertical / 2,
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: _buildRegistrationCard(context, responsive),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRegistrationCard(BuildContext context, ResponsiveHelper responsive) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: responsive.getMaxCardWidth(),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsive.getSpacing(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: responsive.getCardPadding(),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(responsive),
            SizedBox(height: responsive.getSpacing(40)),
            _buildFullNameField(responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildEmailField(responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildPhoneField(responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildPasswordField(responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildConfirmPasswordField(responsive),
            SizedBox(height: responsive.getSpacing(30)),
            _buildSubmitButton(context, responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildSignInLink(context, responsive),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ResponsiveHelper responsive) {
    return Column(
      children: [
        Container(
          width: responsive.getIconContainerSize(80),
          height: responsive.getIconContainerSize(80),
          decoration: BoxDecoration(
            color: const Color(0xFF1E6FFF),
            borderRadius: BorderRadius.circular(responsive.getSpacing(20)),
          ),
          child: Icon(
            Icons.person,
            color: Colors.white,
            size: responsive.getIconSize(40),
          ),
        ),
        SizedBox(height: responsive.getSpacing(20)),
        Text(
          'Admin Registration',
          style: TextStyle(
            fontSize: responsive.getFontSize(28),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C5AA0),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Text(
          'Create your owner account to get started',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFullNameField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Full Name ',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF333333),
            ),
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _fullNameController,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          decoration: InputDecoration(
            hintText: 'Enter your full name',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F8FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(20),
              vertical: responsive.getSpacing(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Email Address ',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF333333),
            ),
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          decoration: InputDecoration(
            hintText: 'Enter your email address',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F8FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(20),
              vertical: responsive.getSpacing(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Phone Number ',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF333333),
            ),
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          decoration: InputDecoration(
            hintText: 'Enter your phone number',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F8FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(20),
              vertical: responsive.getSpacing(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Password ',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF333333),
            ),
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          decoration: InputDecoration(
            hintText: 'Create a password',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F8FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(20),
              vertical: responsive.getSpacing(16),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF1E6FFF),
                size: responsive.getIconSize(20),
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmPasswordField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Confirm Password ',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF333333),
            ),
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          decoration: InputDecoration(
            hintText: 'Confirm your password',
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF5F8FB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E7EE)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E6FFF), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(20),
              vertical: responsive.getSpacing(16),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF1E6FFF),
                size: responsive.getIconSize(20),
              ),
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context, ResponsiveHelper responsive) {
    return BlocBuilder<RegistrationBloc, RegistrationState>(
      builder: (context, state) {
        final isLoading = state is RegistrationLoading;

        return SizedBox(
          width: double.infinity,
          height: responsive.getButtonHeight(),
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () {
                    if (_formKey.currentState?.validate() ?? false) {
                      context.read<RegistrationBloc>().add(
                            RegistrationSubmitted(
                              fullName: _fullNameController.text.trim(),
                              email: _emailController.text.trim(),
                              phoneNumber: _phoneController.text.trim(),
                              password: _passwordController.text,
                              confirmPassword: _confirmPasswordController.text,
                            ),
                          );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E6FFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: isLoading
                ? SizedBox(
                    height: responsive.getIconSize(24),
                    width: responsive.getIconSize(24),
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.person_add,
                        color: Colors.white,
                        size: responsive.getIconSize(20),
                      ),
                      SizedBox(width: responsive.getSpacing(8)),
                      Text(
                        'Complete Registration',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(16),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildSignInLink(BuildContext context, ResponsiveHelper responsive) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            color: Colors.grey,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const RoleSelectionPage()),
            );
          },
          child: Text(
            'Sign In',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E6FFF),
            ),
          ),
        ),
      ],
    );
  }
}
