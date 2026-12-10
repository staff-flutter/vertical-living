// // // // // // // import 'package:flutter/material.dart';
// // // // // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // // // // import 'package:vertical_living/models/user_role.dart';
// // // // // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // // // // import 'package:vertical_living/utils/validators.dart';
// // // // // // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // // // // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';

// // // // // // // class CommonLoginPage extends StatelessWidget {
// // // // // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     return BlocProvider(
// // // // // // //       create: (context) => LoginBloc(),
// // // // // // //       child: const CommonLoginView(),
// // // // // // //     );
// // // // // // //   }
// // // // // // // }

// // // // // // // class CommonLoginView extends StatefulWidget {
// // // // // // //   const CommonLoginView({Key? key}) : super(key: key);

// // // // // // //   @override
// // // // // // //   State<CommonLoginView> createState() => _CommonLoginViewState();
// // // // // // // }

// // // // // // // class _CommonLoginViewState extends State<CommonLoginView> {
// // // // // // //   final _formKey = GlobalKey<FormState>();
// // // // // // //   final _emailController = TextEditingController();
// // // // // // //   final _passwordController = TextEditingController();

// // // // // // //   UserRole _selectedRole = UserRole.owner;
// // // // // // //   bool _obscurePassword = true;

// // // // // // //   @override
// // // // // // //   void dispose() {
// // // // // // //     _emailController.dispose();
// // // // // // //     _passwordController.dispose();
// // // // // // //     super.dispose();
// // // // // // //   }

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     final responsive = ResponsiveHelper(context);

// // // // // // //     return Scaffold(
// // // // // // //       backgroundColor: const Color(0xFFE8F0FE),
// // // // // // //       appBar: AppBar(
// // // // // // //         backgroundColor: Colors.white,
// // // // // // //         elevation: 1,
// // // // // // //         title: Row(
// // // // // // //           children: [
// // // // // // //             Container(
// // // // // // //               width: responsive.getIconContainerSize(32),
// // // // // // //               height: responsive.getIconContainerSize(32),
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 color: const Color(0xFF2563EB),
// // // // // // //                 borderRadius: BorderRadius.circular(6),
// // // // // // //               ),
// // // // // // //               child: Icon(
// // // // // // //                 Icons.apartment,
// // // // // // //                 color: Colors.white,
// // // // // // //                 size: responsive.getIconSize(20),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //             SizedBox(width: responsive.getSpacing(12)),
// // // // // // //             Text(
// // // // // // //               'Vertical Living',
// // // // // // //               style: TextStyle(
// // // // // // //                 fontSize: responsive.getFontSize(18),
// // // // // // //                 fontWeight: FontWeight.w600,
// // // // // // //                 color: const Color(0xFF1F2937),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //       body: SafeArea(
// // // // // // //         child: BlocListener<LoginBloc, LoginState>(
// // // // // // //           listener: (context, state) {
// // // // // // //             if (state is LoginSuccess) {
// // // // // // //               ToastHelper.showSuccess(state.message);
// // // // // // //               Navigator.pushReplacement(
// // // // // // //                 context,
// // // // // // //                 MaterialPageRoute(
// // // // // // //                   builder: (context) => OrganizationDashboardPage(
// // // // // // //                     userRole: _selectedRole,
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               );
// // // // // // //             } else if (state is LoginFailure) {
// // // // // // //               ToastHelper.showError(state.error);
// // // // // // //               context.read<LoginBloc>().add(LoginReset());
// // // // // // //             }
// // // // // // //           },
// // // // // // //           child: Center(
// // // // // // //             child: SingleChildScrollView(
// // // // // // //               padding: EdgeInsets.all(responsive.getSpacing(24)),
// // // // // // //               child: Container(
// // // // // // //                 constraints: BoxConstraints(
// // // // // // //                   maxWidth: responsive.getMaxCardWidth(),
// // // // // // //                 ),
// // // // // // //                 decoration: BoxDecoration(
// // // // // // //                   color: Colors.white,
// // // // // // //                   borderRadius: BorderRadius.circular(20),
// // // // // // //                   boxShadow: [
// // // // // // //                     BoxShadow(
// // // // // // //                       color: Colors.black.withOpacity(0.1),
// // // // // // //                       blurRadius: 20,
// // // // // // //                       offset: const Offset(0, 10),
// // // // // // //                     ),
// // // // // // //                   ],
// // // // // // //                 ),
// // // // // // //                 padding: responsive.getCardPadding(),
// // // // // // //                 child: Form(
// // // // // // //                   key: _formKey,
// // // // // // //                   child: Column(
// // // // // // //                     mainAxisSize: MainAxisSize.min,
// // // // // // //                     children: [
// // // // // // //                       _buildHeader(responsive),
// // // // // // //                       SizedBox(height: responsive.getSpacing(30)),
// // // // // // //                       _buildRoleSelector(responsive),
// // // // // // //                       SizedBox(height: responsive.getSpacing(20)),
// // // // // // //                       _buildEmailField(responsive),
// // // // // // //                       SizedBox(height: responsive.getSpacing(20)),
// // // // // // //                       _buildPasswordField(responsive),
// // // // // // //                       SizedBox(height: responsive.getSpacing(16)),
// // // // // // //                       _buildForgotPasswordLink(responsive),
// // // // // // //                       SizedBox(height: responsive.getSpacing(30)),
// // // // // // //                       _buildSignInButton(context, responsive),
// // // // // // //                     ],
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildHeader(ResponsiveHelper responsive) {
// // // // // // //     return Column(
// // // // // // //       children: [
// // // // // // //         Container(
// // // // // // //           width: responsive.getIconContainerSize(80),
// // // // // // //           height: responsive.getIconContainerSize(80),
// // // // // // //           decoration: BoxDecoration(
// // // // // // //             color: const Color(0xFF2563EB),
// // // // // // //             borderRadius: BorderRadius.circular(20),
// // // // // // //           ),
// // // // // // //           child: Icon(
// // // // // // //             Icons.login,
// // // // // // //             color: Colors.white,
// // // // // // //             size: responsive.getIconSize(40),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         SizedBox(height: responsive.getSpacing(20)),
// // // // // // //         Text(
// // // // // // //           'Welcome Back',
// // // // // // //           style: TextStyle(
// // // // // // //             fontSize: responsive.getFontSize(28),
// // // // // // //             fontWeight: FontWeight.bold,
// // // // // // //             color: const Color(0xFF1E293B),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         SizedBox(height: responsive.getSpacing(8)),
// // // // // // //         Text(
// // // // // // //           'Sign in to access your dashboard',
// // // // // // //           style: TextStyle(
// // // // // // //             fontSize: responsive.getFontSize(14),
// // // // // // //             color: const Color(0xFF64748B),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ],
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildRoleSelector(ResponsiveHelper responsive) {
// // // // // // //     return Column(
// // // // // // //       crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //       children: [
// // // // // // //         Text(
// // // // // // //           'Select Role',
// // // // // // //           style: TextStyle(
// // // // // // //             fontSize: responsive.getFontSize(14),
// // // // // // //             fontWeight: FontWeight.w600,
// // // // // // //             color: const Color(0xFF374151),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         SizedBox(height: responsive.getSpacing(8)),
// // // // // // //         Container(
// // // // // // //           decoration: BoxDecoration(
// // // // // // //             color: const Color(0xFFF9FAFB),
// // // // // // //             borderRadius: BorderRadius.circular(12),
// // // // // // //             border: Border.all(color: const Color(0xFFD1D5DB)),
// // // // // // //           ),
// // // // // // //           child: DropdownButtonFormField<UserRole>(
// // // // // // //             value: _selectedRole,
// // // // // // //             decoration: InputDecoration(
// // // // // // //               border: InputBorder.none,
// // // // // // //               contentPadding: EdgeInsets.symmetric(
// // // // // // //                 horizontal: responsive.getSpacing(20),
// // // // // // //                 vertical: responsive.getSpacing(16),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //             items: UserRole.values.map((role) {
// // // // // // //               return DropdownMenuItem(
// // // // // // //                 value: role,
// // // // // // //                 child: Row(
// // // // // // //                   children: [
// // // // // // //                     Icon(role.icon, size: responsive.getIconSize(20)),
// // // // // // //                     SizedBox(width: responsive.getSpacing(12)),
// // // // // // //                     Text(role.displayName),
// // // // // // //                   ],
// // // // // // //                 ),
// // // // // // //               );
// // // // // // //             }).toList(),
// // // // // // //             onChanged: (UserRole? newRole) {
// // // // // // //               if (newRole != null) {
// // // // // // //                 setState(() {
// // // // // // //                   _selectedRole = newRole;
// // // // // // //                 });
// // // // // // //                 context.read<LoginBloc>().setRole(newRole);
// // // // // // //               }
// // // // // // //             },
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ],
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildEmailField(ResponsiveHelper responsive) {
// // // // // // //     return Column(
// // // // // // //       crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //       children: [
// // // // // // //         Text(
// // // // // // //           'Email Address',
// // // // // // //           style: TextStyle(
// // // // // // //             fontSize: responsive.getFontSize(14),
// // // // // // //             fontWeight: FontWeight.w600,
// // // // // // //             color: const Color(0xFF374151),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         SizedBox(height: responsive.getSpacing(8)),
// // // // // // //         TextFormField(
// // // // // // //           controller: _emailController,
// // // // // // //           keyboardType: TextInputType.emailAddress,
// // // // // // //           validator: Validators.validateEmail,
// // // // // // //           decoration: InputDecoration(
// // // // // // //             hintText: 'Enter your email',
// // // // // // //             filled: true,
// // // // // // //             fillColor: const Color(0xFFF9FAFB),
// // // // // // //             border: OutlineInputBorder(
// // // // // // //               borderRadius: BorderRadius.circular(12),
// // // // // // //               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
// // // // // // //             ),
// // // // // // //             enabledBorder: OutlineInputBorder(
// // // // // // //               borderRadius: BorderRadius.circular(12),
// // // // // // //               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
// // // // // // //             ),
// // // // // // //             focusedBorder: OutlineInputBorder(
// // // // // // //               borderRadius: BorderRadius.circular(12),
// // // // // // //               borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
// // // // // // //             ),
// // // // // // //             contentPadding: EdgeInsets.symmetric(
// // // // // // //               horizontal: responsive.getSpacing(20),
// // // // // // //               vertical: responsive.getSpacing(16),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ],
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildPasswordField(ResponsiveHelper responsive) {
// // // // // // //     return Column(
// // // // // // //       crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //       children: [
// // // // // // //         Text(
// // // // // // //           'Password',
// // // // // // //           style: TextStyle(
// // // // // // //             fontSize: responsive.getFontSize(14),
// // // // // // //             fontWeight: FontWeight.w600,
// // // // // // //             color: const Color(0xFF374151),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         SizedBox(height: responsive.getSpacing(8)),
// // // // // // //         TextFormField(
// // // // // // //           controller: _passwordController,
// // // // // // //           obscureText: _obscurePassword,
// // // // // // //           validator: (value) {
// // // // // // //             if (value == null || value.isEmpty) {
// // // // // // //               return 'Password is required';
// // // // // // //             }
// // // // // // //             return null;
// // // // // // //           },
// // // // // // //           decoration: InputDecoration(
// // // // // // //             hintText: 'Enter your password',
// // // // // // //             filled: true,
// // // // // // //             fillColor: const Color(0xFFF9FAFB),
// // // // // // //             border: OutlineInputBorder(
// // // // // // //               borderRadius: BorderRadius.circular(12),
// // // // // // //               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
// // // // // // //             ),
// // // // // // //             enabledBorder: OutlineInputBorder(
// // // // // // //               borderRadius: BorderRadius.circular(12),
// // // // // // //               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
// // // // // // //             ),
// // // // // // //             focusedBorder: OutlineInputBorder(
// // // // // // //               borderRadius: BorderRadius.circular(12),
// // // // // // //               borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
// // // // // // //             ),
// // // // // // //             contentPadding: EdgeInsets.symmetric(
// // // // // // //               horizontal: responsive.getSpacing(20),
// // // // // // //               vertical: responsive.getSpacing(16),
// // // // // // //             ),
// // // // // // //             suffixIcon: IconButton(
// // // // // // //               icon: Icon(
// // // // // // //                 _obscurePassword ? Icons.visibility_off : Icons.visibility,
// // // // // // //                 color: const Color(0xFF9CA3AF),
// // // // // // //               ),
// // // // // // //               onPressed: () {
// // // // // // //                 setState(() {
// // // // // // //                   _obscurePassword = !_obscurePassword;
// // // // // // //                 });
// // // // // // //               },
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ],
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildForgotPasswordLink(ResponsiveHelper responsive) {
// // // // // // //     return Align(
// // // // // // //       alignment: Alignment.centerRight,
// // // // // // //       child: GestureDetector(
// // // // // // //         onTap: () {
// // // // // // //           Navigator.push(
// // // // // // //             context,
// // // // // // //             MaterialPageRoute(
// // // // // // //               builder: (_) => ForgotPasswordPage(
// // // // // // //                 role: _selectedRole.toString().split('.').last,
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           );
// // // // // // //         },
// // // // // // //         child: Text(
// // // // // // //           'Forgot Password?',
// // // // // // //           style: TextStyle(
// // // // // // //             fontSize: responsive.getFontSize(14),
// // // // // // //             fontWeight: FontWeight.w600,
// // // // // // //             color: const Color(0xFF2563EB),
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildSignInButton(BuildContext context, ResponsiveHelper responsive) {
// // // // // // //     return BlocBuilder<LoginBloc, LoginState>(
// // // // // // //       builder: (context, state) {
// // // // // // //         final isLoading = state is LoginLoading;

// // // // // // //         return SizedBox(
// // // // // // //           width: double.infinity,
// // // // // // //           height: responsive.getButtonHeight(),
// // // // // // //           child: ElevatedButton(
// // // // // // //             onPressed: isLoading
// // // // // // //                 ? null
// // // // // // //                 : () {
// // // // // // //                     if (_formKey.currentState?.validate() ?? false) {
// // // // // // //                       context.read<LoginBloc>().add(
// // // // // // //                             LoginSubmitted(
// // // // // // //                               email: _emailController.text.trim(),
// // // // // // //                               password: _passwordController.text,
// // // // // // //                               role: _selectedRole.toString().split('.').last,
// // // // // // //                             ),
// // // // // // //                           );
// // // // // // //                     }
// // // // // // //                   },
// // // // // // //             style: ElevatedButton.styleFrom(
// // // // // // //               backgroundColor: const Color(0xFF2563EB),
// // // // // // //               shape: RoundedRectangleBorder(
// // // // // // //                 borderRadius: BorderRadius.circular(12),
// // // // // // //               ),
// // // // // // //               elevation: 0,
// // // // // // //             ),
// // // // // // //             child: isLoading
// // // // // // //                 ? const SizedBox(
// // // // // // //                     height: 24,
// // // // // // //                     width: 24,
// // // // // // //                     child: CircularProgressIndicator(
// // // // // // //                       color: Colors.white,
// // // // // // //                       strokeWidth: 2.5,
// // // // // // //                     ),
// // // // // // //                   )
// // // // // // //                 : Row(
// // // // // // //                     mainAxisAlignment: MainAxisAlignment.center,
// // // // // // //                     children: [
// // // // // // //                       const Icon(Icons.login, color: Colors.white),
// // // // // // //                       SizedBox(width: responsive.getSpacing(8)),
// // // // // // //                       Text(
// // // // // // //                         'Sign In',
// // // // // // //                         style: TextStyle(
// // // // // // //                           fontSize: responsive.getFontSize(16),
// // // // // // //                           fontWeight: FontWeight.w600,
// // // // // // //                           color: Colors.white,
// // // // // // //                         ),
// // // // // // //                       ),
// // // // // // //                     ],
// // // // // // //                   ),
// // // // // // //           ),
// // // // // // //         );
// // // // // // //       },
// // // // // // //     );
// // // // // // //   }
// // // // // // // }
// // // // // // // import 'package:flutter/material.dart';
// // // // // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // // // // import 'package:vertical_living/models/user_role.dart';
// // // // // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // // // // import 'package:vertical_living/utils/validators.dart';
// // // // // // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // // // // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';

// // // // // // // // ── Gradient constants matching app theme ──────────────────────────────────
// // // // // // // const _kGradStart = Color(0xFF5B89FF);
// // // // // // // const _kGradEnd = Color(0xFFA4B9FF);

// // // // // // // const _kGradient = LinearGradient(
// // // // // // //   colors: [_kGradStart, _kGradEnd],
// // // // // // //   begin: Alignment.topLeft,
// // // // // // //   end: Alignment.bottomRight,
// // // // // // // );

// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // class CommonLoginPage extends StatelessWidget {
// // // // // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
// // // // // // //   }
// // // // // // // }

// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // class _LoginView extends StatefulWidget {
// // // // // // //   const _LoginView({Key? key}) : super(key: key);

// // // // // // //   @override
// // // // // // //   State<_LoginView> createState() => _LoginViewState();
// // // // // // // }

// // // // // // // class _LoginViewState extends State<_LoginView> {
// // // // // // //   final _formKey = GlobalKey<FormState>();
// // // // // // //   final _emailCtrl = TextEditingController();
// // // // // // //   final _passwordCtrl = TextEditingController();
// // // // // // //   bool _obscure = true;
// // // // // // //   bool _rememberMe = false;

// // // // // // //   // Role is fixed to owner since we removed the selector
// // // // // // //   final UserRole _role = UserRole.owner;

// // // // // // //   @override
// // // // // // //   void dispose() {
// // // // // // //     _emailCtrl.dispose();
// // // // // // //     _passwordCtrl.dispose();
// // // // // // //     super.dispose();
// // // // // // //   }

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     final r = ResponsiveHelper(context);
// // // // // // //     final screenH = MediaQuery.of(context).size.height;

// // // // // // //     return Scaffold(
// // // // // // //       backgroundColor: const Color(0xFFEFF3FF),
// // // // // // //       body: BlocListener<LoginBloc, LoginState>(
// // // // // // //         listener: (ctx, state) {
// // // // // // //           if (state is LoginSuccess) {
// // // // // // //             ToastHelper.showSuccess(state.message);
// // // // // // //             Navigator.pushReplacement(
// // // // // // //               context,
// // // // // // //               MaterialPageRoute(
// // // // // // //                 builder: (_) => OrganizationDashboardPage(userRole: _role),
// // // // // // //               ),
// // // // // // //             );
// // // // // // //           } else if (state is LoginFailure) {
// // // // // // //             ToastHelper.showError(state.error);
// // // // // // //             context.read<LoginBloc>().add(LoginReset());
// // // // // // //           }
// // // // // // //         },
// // // // // // //         child: SingleChildScrollView(
// // // // // // //           physics: const ClampingScrollPhysics(),
// // // // // // //           child: Column(
// // // // // // //             children: [
// // // // // // //               // ── Gradient header with wave ──────────────────────────────
// // // // // // //               _WaveHeader(screenH: screenH, r: r),

// // // // // // //               // ── Login card ─────────────────────────────────────────────
// // // // // // //               Padding(
// // // // // // //                 padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
// // // // // // //                 child: Container(
// // // // // // //                   decoration: BoxDecoration(
// // // // // // //                     color: Colors.white,
// // // // // // //                     borderRadius: BorderRadius.circular(24),
// // // // // // //                     boxShadow: [
// // // // // // //                       BoxShadow(
// // // // // // //                         color: const Color(0xFF5B89FF).withOpacity(0.15),
// // // // // // //                         blurRadius: 30,
// // // // // // //                         offset: const Offset(0, 10),
// // // // // // //                       ),
// // // // // // //                     ],
// // // // // // //                   ),
// // // // // // //                   padding: const EdgeInsets.fromLTRB(28, 32, 28, 36),
// // // // // // //                   child: Form(
// // // // // // //                     key: _formKey,
// // // // // // //                     child: Column(
// // // // // // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //                       children: [
// // // // // // //                         // Welcome text
// // // // // // //                         Center(
// // // // // // //                           child: RichText(
// // // // // // //                             text: TextSpan(
// // // // // // //                               style: TextStyle(
// // // // // // //                                 fontSize: r.getFontSize(26),
// // // // // // //                                 fontWeight: FontWeight.w800,
// // // // // // //                                 color: const Color(0xFF1A1D2E),
// // // // // // //                               ),
// // // // // // //                               children: const [
// // // // // // //                                 TextSpan(text: 'Welcome '),
// // // // // // //                                 TextSpan(
// // // // // // //                                   text: 'back !',
// // // // // // //                                   style: TextStyle(color: _kGradStart),
// // // // // // //                                 ),
// // // // // // //                               ],
// // // // // // //                             ),
// // // // // // //                           ),
// // // // // // //                         ),
// // // // // // //                         const SizedBox(height: 6),
// // // // // // //                         Center(
// // // // // // //                           child: Text(
// // // // // // //                             'Sign in to your account',
// // // // // // //                             style: TextStyle(
// // // // // // //                               fontSize: r.getFontSize(13),
// // // // // // //                               color: const Color(0xFF9CA3AF),
// // // // // // //                             ),
// // // // // // //                           ),
// // // // // // //                         ),
// // // // // // //                         const SizedBox(height: 32),

// // // // // // //                         // Email
// // // // // // //                         _buildField(
// // // // // // //                           controller: _emailCtrl,
// // // // // // //                           hint: 'Email address',
// // // // // // //                           icon: Icons.email_outlined,
// // // // // // //                           keyboardType: TextInputType.emailAddress,
// // // // // // //                           validator: Validators.validateEmail,
// // // // // // //                           r: r,
// // // // // // //                         ),
// // // // // // //                         const SizedBox(height: 16),

// // // // // // //                         // Password
// // // // // // //                         _buildField(
// // // // // // //                           controller: _passwordCtrl,
// // // // // // //                           hint: 'Password',
// // // // // // //                           icon: Icons.lock_outline_rounded,
// // // // // // //                           obscure: _obscure,
// // // // // // //                           suffix: IconButton(
// // // // // // //                             icon: Icon(
// // // // // // //                               _obscure
// // // // // // //                                   ? Icons.visibility_off_outlined
// // // // // // //                                   : Icons.visibility_outlined,
// // // // // // //                               size: 20,
// // // // // // //                               color: const Color(0xFF9CA3AF),
// // // // // // //                             ),
// // // // // // //                             onPressed: () =>
// // // // // // //                                 setState(() => _obscure = !_obscure),
// // // // // // //                           ),
// // // // // // //                           validator: (v) {
// // // // // // //                             if (v == null || v.isEmpty)
// // // // // // //                               return 'Password is required';
// // // // // // //                             return null;
// // // // // // //                           },
// // // // // // //                           r: r,
// // // // // // //                         ),
// // // // // // //                         const SizedBox(height: 14),

// // // // // // //                         // Remember me + Forgot password
// // // // // // //                         Row(
// // // // // // //                           children: [
// // // // // // //                             GestureDetector(
// // // // // // //                               onTap: () =>
// // // // // // //                                   setState(() => _rememberMe = !_rememberMe),
// // // // // // //                               child: Row(
// // // // // // //                                 children: [
// // // // // // //                                   AnimatedContainer(
// // // // // // //                                     duration: const Duration(milliseconds: 200),
// // // // // // //                                     width: 20,
// // // // // // //                                     height: 20,
// // // // // // //                                     decoration: BoxDecoration(
// // // // // // //                                       shape: BoxShape.circle,
// // // // // // //                                       border: Border.all(
// // // // // // //                                         color: _rememberMe
// // // // // // //                                             ? _kGradStart
// // // // // // //                                             : const Color(0xFFD1D5DB),
// // // // // // //                                         width: 2,
// // // // // // //                                       ),
// // // // // // //                                       color: _rememberMe
// // // // // // //                                           ? _kGradStart.withOpacity(0.12)
// // // // // // //                                           : Colors.transparent,
// // // // // // //                                     ),
// // // // // // //                                     child: _rememberMe
// // // // // // //                                         ? const Center(
// // // // // // //                                             child: Icon(
// // // // // // //                                               Icons.check,
// // // // // // //                                               size: 12,
// // // // // // //                                               color: _kGradStart,
// // // // // // //                                             ),
// // // // // // //                                           )
// // // // // // //                                         : null,
// // // // // // //                                   ),
// // // // // // //                                   const SizedBox(width: 8),
// // // // // // //                                   Text(
// // // // // // //                                     'Remember me',
// // // // // // //                                     style: TextStyle(
// // // // // // //                                       fontSize: r.getFontSize(13),
// // // // // // //                                       color: const Color(0xFF6B7280),
// // // // // // //                                     ),
// // // // // // //                                   ),
// // // // // // //                                 ],
// // // // // // //                               ),
// // // // // // //                             ),
// // // // // // //                             const Spacer(),
// // // // // // //                             GestureDetector(
// // // // // // //                               onTap: () => Navigator.push(
// // // // // // //                                 context,
// // // // // // //                                 MaterialPageRoute(
// // // // // // //                                   builder: (_) => ForgotPasswordPage(
// // // // // // //                                     role: _role.toString().split('.').last,
// // // // // // //                                   ),
// // // // // // //                                 ),
// // // // // // //                               ),
// // // // // // //                               child: Text(
// // // // // // //                                 'Forget password?',
// // // // // // //                                 style: TextStyle(
// // // // // // //                                   fontSize: r.getFontSize(13),
// // // // // // //                                   fontWeight: FontWeight.w600,
// // // // // // //                                   color: _kGradStart,
// // // // // // //                                 ),
// // // // // // //                               ),
// // // // // // //                             ),
// // // // // // //                           ],
// // // // // // //                         ),
// // // // // // //                         const SizedBox(height: 28),

// // // // // // //                         // Login button
// // // // // // //                         BlocBuilder<LoginBloc, LoginState>(
// // // // // // //                           builder: (ctx, state) {
// // // // // // //                             final loading = state is LoginLoading;
// // // // // // //                             return GestureDetector(
// // // // // // //                               onTap: loading
// // // // // // //                                   ? null
// // // // // // //                                   : () {
// // // // // // //                                       if (_formKey.currentState?.validate() ==
// // // // // // //                                           true) {
// // // // // // //                                         context.read<LoginBloc>().add(
// // // // // // //                                           LoginSubmitted(
// // // // // // //                                             email: _emailCtrl.text.trim(),
// // // // // // //                                             password: _passwordCtrl.text,
// // // // // // //                                             role: _role
// // // // // // //                                                 .toString()
// // // // // // //                                                 .split('.')
// // // // // // //                                                 .last,
// // // // // // //                                           ),
// // // // // // //                                         );
// // // // // // //                                       }
// // // // // // //                                     },
// // // // // // //                               child: Container(
// // // // // // //                                 width: double.infinity,
// // // // // // //                                 height: 54,
// // // // // // //                                 decoration: BoxDecoration(
// // // // // // //                                   gradient: loading ? null : _kGradient,
// // // // // // //                                   color: loading
// // // // // // //                                       ? const Color(0xFFE5EBFF)
// // // // // // //                                       : null,
// // // // // // //                                   borderRadius: BorderRadius.circular(30),
// // // // // // //                                   boxShadow: loading
// // // // // // //                                       ? []
// // // // // // //                                       : [
// // // // // // //                                           BoxShadow(
// // // // // // //                                             color: _kGradStart.withOpacity(0.4),
// // // // // // //                                             blurRadius: 16,
// // // // // // //                                             offset: const Offset(0, 6),
// // // // // // //                                           ),
// // // // // // //                                         ],
// // // // // // //                                 ),
// // // // // // //                                 child: Center(
// // // // // // //                                   child: loading
// // // // // // //                                       ? const SizedBox(
// // // // // // //                                           width: 22,
// // // // // // //                                           height: 22,
// // // // // // //                                           child: CircularProgressIndicator(
// // // // // // //                                             color: _kGradStart,
// // // // // // //                                             strokeWidth: 2.5,
// // // // // // //                                           ),
// // // // // // //                                         )
// // // // // // //                                       : Text(
// // // // // // //                                           'Login',
// // // // // // //                                           style: TextStyle(
// // // // // // //                                             fontSize: r.getFontSize(16),
// // // // // // //                                             fontWeight: FontWeight.w700,
// // // // // // //                                             color: Colors.white,
// // // // // // //                                             letterSpacing: 0.5,
// // // // // // //                                           ),
// // // // // // //                                         ),
// // // // // // //                                 ),
// // // // // // //                               ),
// // // // // // //                             );
// // // // // // //                           },
// // // // // // //                         ),

// // // // // // //                         const SizedBox(height: 20),

// // // // // // //                         // OR divider
// // // // // // //                         Row(
// // // // // // //                           children: [
// // // // // // //                             const Expanded(
// // // // // // //                               child: Divider(color: Color(0xFFE5E7EB)),
// // // // // // //                             ),
// // // // // // //                             Padding(
// // // // // // //                               padding: const EdgeInsets.symmetric(
// // // // // // //                                 horizontal: 12,
// // // // // // //                               ),
// // // // // // //                               child: Text(
// // // // // // //                                 'OR',
// // // // // // //                                 style: TextStyle(
// // // // // // //                                   fontSize: r.getFontSize(11),
// // // // // // //                                   color: const Color(0xFF9CA3AF),
// // // // // // //                                   fontWeight: FontWeight.w600,
// // // // // // //                                   letterSpacing: 1,
// // // // // // //                                 ),
// // // // // // //                               ),
// // // // // // //                             ),
// // // // // // //                             const Expanded(
// // // // // // //                               child: Divider(color: Color(0xFFE5E7EB)),
// // // // // // //                             ),
// // // // // // //                           ],
// // // // // // //                         ),
// // // // // // //                         const SizedBox(height: 18),

// // // // // // //                         // Social icons row
// // // // // // //                         Row(
// // // // // // //                           mainAxisAlignment: MainAxisAlignment.center,
// // // // // // //                           children: [
// // // // // // //                             _socialCircle(
// // // // // // //                               Icons.chat_bubble_outline,
// // // // // // //                               const Color(0xFF1DA1F2),
// // // // // // //                             ),
// // // // // // //                             const SizedBox(width: 16),
// // // // // // //                             _socialCircle(
// // // // // // //                               Icons.work_outline,
// // // // // // //                               const Color(0xFF0A66C2),
// // // // // // //                             ),
// // // // // // //                             const SizedBox(width: 16),
// // // // // // //                             _socialCircle(
// // // // // // //                               Icons.facebook_outlined,
// // // // // // //                               const Color(0xFF1877F2),
// // // // // // //                             ),
// // // // // // //                             const SizedBox(width: 16),
// // // // // // //                             _socialCircle(
// // // // // // //                               Icons.g_mobiledata_rounded,
// // // // // // //                               const Color(0xFFEA4335),
// // // // // // //                             ),
// // // // // // //                           ],
// // // // // // //                         ),
// // // // // // //                         const SizedBox(height: 16),

// // // // // // //                         // Sign in with another account
// // // // // // //                         Center(
// // // // // // //                           child: Text(
// // // // // // //                             'Sign in with another account',
// // // // // // //                             style: TextStyle(
// // // // // // //                               fontSize: r.getFontSize(12),
// // // // // // //                               color: const Color(0xFF9CA3AF),
// // // // // // //                             ),
// // // // // // //                           ),
// // // // // // //                         ),
// // // // // // //                       ],
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //             ],
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _buildField({
// // // // // // //     required TextEditingController controller,
// // // // // // //     required String hint,
// // // // // // //     required IconData icon,
// // // // // // //     required ResponsiveHelper r,
// // // // // // //     bool obscure = false,
// // // // // // //     Widget? suffix,
// // // // // // //     TextInputType? keyboardType,
// // // // // // //     String? Function(String?)? validator,
// // // // // // //   }) {
// // // // // // //     return TextFormField(
// // // // // // //       controller: controller,
// // // // // // //       obscureText: obscure,
// // // // // // //       keyboardType: keyboardType,
// // // // // // //       validator: validator,
// // // // // // //       style: TextStyle(
// // // // // // //         fontSize: r.getFontSize(14),
// // // // // // //         color: const Color(0xFF1A1D2E),
// // // // // // //       ),
// // // // // // //       decoration: InputDecoration(
// // // // // // //         hintText: hint,
// // // // // // //         hintStyle: TextStyle(
// // // // // // //           fontSize: r.getFontSize(14),
// // // // // // //           color: const Color(0xFFB0B8CC),
// // // // // // //         ),
// // // // // // //         prefixIcon: Icon(icon, size: 20, color: const Color(0xFFB0B8CC)),
// // // // // // //         suffixIcon: suffix,
// // // // // // //         filled: true,
// // // // // // //         fillColor: const Color(0xFFF4F6FF),
// // // // // // //         contentPadding: const EdgeInsets.symmetric(
// // // // // // //           horizontal: 16,
// // // // // // //           vertical: 16,
// // // // // // //         ),
// // // // // // //         border: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(14),
// // // // // // //           borderSide: BorderSide.none,
// // // // // // //         ),
// // // // // // //         enabledBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(14),
// // // // // // //           borderSide: const BorderSide(color: Color(0xFFE8ECFF), width: 1),
// // // // // // //         ),
// // // // // // //         focusedBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(14),
// // // // // // //           borderSide: const BorderSide(color: _kGradStart, width: 1.5),
// // // // // // //         ),
// // // // // // //         errorBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(14),
// // // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // // // // // //         ),
// // // // // // //         focusedErrorBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(14),
// // // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // // // // // //         ),
// // // // // // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   Widget _socialCircle(IconData icon, Color color) => Container(
// // // // // // //     width: 44,
// // // // // // //     height: 44,
// // // // // // //     decoration: BoxDecoration(
// // // // // // //       shape: BoxShape.circle,
// // // // // // //       color: Colors.white,
// // // // // // //       border: Border.all(color: const Color(0xFFE5E7EB)),
// // // // // // //       boxShadow: [
// // // // // // //         BoxShadow(
// // // // // // //           color: Colors.black.withOpacity(0.05),
// // // // // // //           blurRadius: 6,
// // // // // // //           offset: const Offset(0, 2),
// // // // // // //         ),
// // // // // // //       ],
// // // // // // //     ),
// // // // // // //     child: Icon(icon, color: color, size: 22),
// // // // // // //   );
// // // // // // // }

// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // // WAVE HEADER
// // // // // // // // ═══════════════════════════════════════════════════════════════════════════

// // // // // // // class _WaveHeader extends StatelessWidget {
// // // // // // //   final double screenH;
// // // // // // //   final ResponsiveHelper r;
// // // // // // //   const _WaveHeader({required this.screenH, required this.r});

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     final headerH = screenH * 0.35;
// // // // // // //     return SizedBox(
// // // // // // //       height: headerH,
// // // // // // //       child: Stack(
// // // // // // //         children: [
// // // // // // //           // Gradient background
// // // // // // //           Container(
// // // // // // //             height: headerH,
// // // // // // //             decoration: const BoxDecoration(gradient: _kGradient),
// // // // // // //           ),

// // // // // // //           // Purple accent circle (top-right)
// // // // // // //           Positioned(
// // // // // // //             top: -30,
// // // // // // //             right: -30,
// // // // // // //             child: Container(
// // // // // // //               width: 130,
// // // // // // //               height: 130,
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 shape: BoxShape.circle,
// // // // // // //                 color: const Color(0xFF7B5FFF).withOpacity(0.3),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),

// // // // // // //           // Small accent circle (bottom-left)
// // // // // // //           Positioned(
// // // // // // //             bottom: 40,
// // // // // // //             left: -20,
// // // // // // //             child: Container(
// // // // // // //               width: 80,
// // // // // // //               height: 80,
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 shape: BoxShape.circle,
// // // // // // //                 color: Colors.white.withOpacity(0.08),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),

// // // // // // //           // Wave clip at bottom
// // // // // // //           Positioned(
// // // // // // //             bottom: 0,
// // // // // // //             left: 0,
// // // // // // //             right: 0,
// // // // // // //             child: ClipPath(
// // // // // // //               clipper: _WaveClipper(),
// // // // // // //               child: Container(height: 48, color: const Color(0xFFEFF3FF)),
// // // // // // //             ),
// // // // // // //           ),

// // // // // // //           // Logo + app name centred in header
// // // // // // //           Positioned.fill(
// // // // // // //             bottom: 24,
// // // // // // //             child: Column(
// // // // // // //               mainAxisAlignment: MainAxisAlignment.center,
// // // // // // //               children: [
// // // // // // //                 // Logo mark
// // // // // // //                 Container(
// // // // // // //                   width: 64,
// // // // // // //                   height: 64,
// // // // // // //                   decoration: BoxDecoration(
// // // // // // //                     color: Colors.white.withOpacity(0.2),
// // // // // // //                     shape: BoxShape.circle,
// // // // // // //                     border: Border.all(
// // // // // // //                       color: Colors.white.withOpacity(0.4),
// // // // // // //                       width: 2,
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                   child: const Icon(
// // // // // // //                     Icons.apartment_rounded,
// // // // // // //                     color: Colors.white,
// // // // // // //                     size: 34,
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //                 const SizedBox(height: 12),
// // // // // // //                 const Text(
// // // // // // //                   'VERTICAL LIVING',
// // // // // // //                   style: TextStyle(
// // // // // // //                     color: Colors.white,
// // // // // // //                     fontSize: 18,
// // // // // // //                     fontWeight: FontWeight.w800,
// // // // // // //                     letterSpacing: 2,
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //                 const SizedBox(height: 4),
// // // // // // //                 Text(
// // // // // // //                   'Property Management',
// // // // // // //                   style: TextStyle(
// // // // // // //                     color: Colors.white.withOpacity(0.75),
// // // // // // //                     fontSize: r.getFontSize(12),
// // // // // // //                     letterSpacing: 0.5,
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }
// // // // // // // }

// // // // // // // // ── Wave clipper ──────────────────────────────────────────────────────────

// // // // // // // class _WaveClipper extends CustomClipper<Path> {
// // // // // // //   @override
// // // // // // //   Path getClip(Size size) {
// // // // // // //     final path = Path();
// // // // // // //     path.lineTo(0, size.height);
// // // // // // //     path.quadraticBezierTo(
// // // // // // //       size.width * 0.25,
// // // // // // //       0,
// // // // // // //       size.width * 0.5,
// // // // // // //       size.height * 0.6,
// // // // // // //     );
// // // // // // //     path.quadraticBezierTo(
// // // // // // //       size.width * 0.75,
// // // // // // //       size.height * 1.2,
// // // // // // //       size.width,
// // // // // // //       size.height * 0.3,
// // // // // // //     );
// // // // // // //     path.lineTo(size.width, size.height);
// // // // // // //     path.close();
// // // // // // //     return path;
// // // // // // //   }

// // // // // // //   @override
// // // // // // //   bool shouldReclip(covariant CustomClipper<Path> old) => false;
// // // // // // // }

// // // // // // // import 'dart:convert';

// // // // // // // import 'package:flutter/gestures.dart';
// // // // // // // import 'package:flutter/material.dart';
// // // // // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // // // // import 'package:shared_preferences/shared_preferences.dart';
// // // // // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // // // // import 'package:vertical_living/models/user_role.dart';
// // // // // // // import 'package:vertical_living/theme/app_colors.dart';
// // // // // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // // // // import 'package:vertical_living/utils/validators.dart';
// // // // // // // import 'package:vertical_living/views/auth/registration_page.dart';
// // // // // // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // // // // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';
// // // // // // // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // // // // // class CommonLoginPage extends StatelessWidget {
// // // // // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
// // // // // // //   }
// // // // // // // }

// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // class _LoginView extends StatefulWidget {
// // // // // // //   const _LoginView({Key? key}) : super(key: key);

// // // // // // //   @override
// // // // // // //   State<_LoginView> createState() => _LoginViewState();
// // // // // // // }

// // // // // // // class _LoginViewState extends State<_LoginView> {
// // // // // // //   final _formKey = GlobalKey<FormState>();
// // // // // // //   final _emailCtrl = TextEditingController();
// // // // // // //   final _passCtrl = TextEditingController();
// // // // // // //   bool _obscure = true;
// // // // // // //   bool _rememberMe = false;

// // // // // // //   @override
// // // // // // //   void dispose() {
// // // // // // //     _emailCtrl.dispose();
// // // // // // //     _passCtrl.dispose();
// // // // // // //     super.dispose();
// // // // // // //   }

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     final isWide = MediaQuery.of(context).size.width >= 700;

// // // // // // //     return Scaffold(
// // // // // // //       backgroundColor: AppColors.bgItem,
// // // // // // //       body: BlocListener<LoginBloc, LoginState>(
// // // // // // //         listener: (ctx, state) {
// // // // // // //           if (state is LoginSuccess) {
// // // // // // //             ToastHelper.showSuccess(state.message);
// // // // // // //             SharedPreferences.getInstance().then((prefs) {
// // // // // // //               final userData = jsonDecode(prefs.getString('user_data') ?? '{}');
// // // // // // //               print('🔐 user_data keys: ${userData.keys.toList()}');
// // // // // // //               print('🔐 user_data: $userData');
// // // // // // //             });

// // // // // // //             Navigator.pushReplacement(
// // // // // // //               context,
// // // // // // //               MaterialPageRoute(
// // // // // // //                 builder: (_) => OrganizationDashboardPage(userRole: state.role),
// // // // // // //               ),
// // // // // // //             );
// // // // // // //           } else if (state is LoginFailure) {
// // // // // // //             ToastHelper.showError(state.error);
// // // // // // //             context.read<LoginBloc>().add(LoginReset());
// // // // // // //           }
// // // // // // //         },
// // // // // // //         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // // //   Widget _buildWideLayout(BuildContext context) {
// // // // // // //     final size = MediaQuery.of(context).size;
// // // // // // //     return Center(
// // // // // // //       child: Container(
// // // // // // //         width: size.width * 0.88,
// // // // // // //         height: size.height * 0.82,
// // // // // // //         decoration: BoxDecoration(
// // // // // // //           color: Colors.white,
// // // // // // //           borderRadius: BorderRadius.circular(28),
// // // // // // //           boxShadow: [
// // // // // // //             BoxShadow(
// // // // // // //               color: AppColors.accentBlue.withOpacity(0.10),
// // // // // // //               blurRadius: 48,
// // // // // // //               offset: const Offset(0, 16),
// // // // // // //             ),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //         clipBehavior: Clip.hardEdge,
// // // // // // //         child: Row(
// // // // // // //           children: [
// // // // // // //             Expanded(flex: 5, child: _LeftPanel()),
// // // // // // //             Expanded(flex: 5, child: _buildFormPanel(context, wide: true)),
// // // // // // //           ],
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // // //   Widget _buildMobileLayout(BuildContext context) {
// // // // // // //     final size = MediaQuery.of(context).size;
// // // // // // //     final r = ResponsiveHelper(context);

// // // // // // //     return SingleChildScrollView(
// // // // // // //       physics: const ClampingScrollPhysics(),
// // // // // // //       child: Column(
// // // // // // //         children: [
// // // // // // //           Container(
// // // // // // //             width: double.infinity,
// // // // // // //             constraints: BoxConstraints(
// // // // // // //               minHeight: size.height * 0.34,
// // // // // // //               maxHeight: size.height * 0.42,
// // // // // // //             ),
// // // // // // //             decoration: BoxDecoration(
// // // // // // //               gradient: LinearGradient(
// // // // // // //                 begin: Alignment.topLeft,
// // // // // // //                 end: Alignment.bottomRight,
// // // // // // //                 colors: [
// // // // // // //                   AppColors.bgItem,
// // // // // // //                   AppColors.accentBlue.withOpacity(0.08),
// // // // // // //                 ],
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //             padding: const EdgeInsets.fromLTRB(28, 52, 28, 28),
// // // // // // //             child: Column(
// // // // // // //               crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //               children: [
// // // // // // //                 Row(
// // // // // // //                   children: [
// // // // // // //                     Container(
// // // // // // //                       width: 40,
// // // // // // //                       height: 40,
// // // // // // //                       decoration: BoxDecoration(
// // // // // // //                         gradient: AppColors.gradient,
// // // // // // //                         borderRadius: BorderRadius.circular(11),
// // // // // // //                       ),
// // // // // // //                       child: const Icon(
// // // // // // //                         Icons.apartment_rounded,
// // // // // // //                         color: Colors.white,
// // // // // // //                         size: 22,
// // // // // // //                       ),
// // // // // // //                     ),
// // // // // // //                     const SizedBox(width: 10),
// // // // // // //                     const Text(
// // // // // // //                       'Vertical Living',
// // // // // // //                       style: TextStyle(
// // // // // // //                         fontSize: 17,
// // // // // // //                         fontWeight: FontWeight.w700,
// // // // // // //                         color: AppColors.textPrimary,
// // // // // // //                       ),
// // // // // // //                     ),
// // // // // // //                   ],
// // // // // // //                 ),
// // // // // // //                 const SizedBox(height: 20),
// // // // // // //                 Row(
// // // // // // //                   crossAxisAlignment: CrossAxisAlignment.center,
// // // // // // //                   children: [
// // // // // // //                     Expanded(
// // // // // // //                       child: Column(
// // // // // // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //                         children: [
// // // // // // //                           Text(
// // // // // // //                             'Secure\nWorkspace\nAccess',
// // // // // // //                             style: TextStyle(
// // // // // // //                               fontSize: r.getFontSize(22),
// // // // // // //                               fontWeight: FontWeight.w800,
// // // // // // //                               color: AppColors.textPrimary,
// // // // // // //                               height: 1.2,
// // // // // // //                             ),
// // // // // // //                           ),
// // // // // // //                           const SizedBox(height: 10),
// // // // // // //                           Text(
// // // // // // //                             'Manage projects, coordinate\nstaff and review approvals.',
// // // // // // //                             style: TextStyle(
// // // // // // //                               fontSize: r.getFontSize(12),
// // // // // // //                               color: AppColors.textSecond,
// // // // // // //                               height: 1.5,
// // // // // // //                             ),
// // // // // // //                           ),
// // // // // // //                         ],
// // // // // // //                       ),
// // // // // // //                     ),
// // // // // // //                     const SizedBox(width: 16),
// // // // // // //                     const _IllustrationMock(compact: true),
// // // // // // //                   ],
// // // // // // //                 ),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           Transform.translate(
// // // // // // //             offset: const Offset(0, -24),
// // // // // // //             child: Container(
// // // // // // //               margin: const EdgeInsets.symmetric(horizontal: 20),
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 color: Colors.white,
// // // // // // //                 borderRadius: BorderRadius.circular(24),
// // // // // // //                 boxShadow: [
// // // // // // //                   BoxShadow(
// // // // // // //                     color: AppColors.accentBlue.withOpacity(0.10),
// // // // // // //                     blurRadius: 28,
// // // // // // //                     offset: const Offset(0, 8),
// // // // // // //                   ),
// // // // // // //                 ],
// // // // // // //               ),
// // // // // // //               padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
// // // // // // //               child: _formContent(context, r, wide: false),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           const SizedBox(height: 32),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // // //   Widget _buildFormPanel(BuildContext context, {required bool wide}) {
// // // // // // //     final r = ResponsiveHelper(context);
// // // // // // //     return Container(
// // // // // // //       color: Colors.white,
// // // // // // //       padding: const EdgeInsets.symmetric(horizontal: 48),
// // // // // // //       child: Center(child: _formContent(context, r, wide: true)),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // // //   Widget _formContent(
// // // // // // //     BuildContext context,
// // // // // // //     ResponsiveHelper r, {
// // // // // // //     required bool wide,
// // // // // // //   }) {
// // // // // // //     return Form(
// // // // // // //       key: _formKey,
// // // // // // //       child: Column(
// // // // // // //         mainAxisSize: MainAxisSize.min,
// // // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //         children: [
// // // // // // //           Text(
// // // // // // //             'Welcome back',
// // // // // // //             style: TextStyle(
// // // // // // //               fontSize: r.getFontSize(wide ? 28 : 22),
// // // // // // //               fontWeight: FontWeight.w800,
// // // // // // //               color: AppColors.textPrimary,
// // // // // // //               height: 1.1,
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           const SizedBox(height: 5),
// // // // // // //           Text(
// // // // // // //             'Please login to your account',
// // // // // // //             style: TextStyle(
// // // // // // //               fontSize: r.getFontSize(13),
// // // // // // //               color: AppColors.textMuted,
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           SizedBox(height: wide ? 34 : 24),

// // // // // // //           // Email
// // // // // // //           _fieldLabel('Email Address', r),
// // // // // // //           const SizedBox(height: 8),
// // // // // // //           _buildField(
// // // // // // //             controller: _emailCtrl,
// // // // // // //             hint: 'name@company.com',
// // // // // // //             icon: Icons.email_outlined,
// // // // // // //             keyboardType: TextInputType.emailAddress,
// // // // // // //             validator: Validators.validateEmail,
// // // // // // //             r: r,
// // // // // // //           ),
// // // // // // //           SizedBox(height: wide ? 20 : 14),

// // // // // // //           // Password row
// // // // // // //           Row(
// // // // // // //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // // // // //             children: [
// // // // // // //               _fieldLabel('Password', r),
// // // // // // //               GestureDetector(
// // // // // // //                 onTap: () => Navigator.push(
// // // // // // //                   context,
// // // // // // //                   MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
// // // // // // //                 ),
// // // // // // //                 child: Text(
// // // // // // //                   'Forgot Password?',
// // // // // // //                   style: TextStyle(
// // // // // // //                     fontSize: r.getFontSize(13),
// // // // // // //                     fontWeight: FontWeight.w600,
// // // // // // //                     color: AppColors.accentBlue,
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //             ],
// // // // // // //           ),
// // // // // // //           const SizedBox(height: 8),
// // // // // // //           _buildField(
// // // // // // //             controller: _passCtrl,
// // // // // // //             hint: '••••••••',
// // // // // // //             icon: Icons.lock_outline_rounded,
// // // // // // //             obscure: _obscure,
// // // // // // //             suffix: IconButton(
// // // // // // //               icon: Icon(
// // // // // // //                 _obscure
// // // // // // //                     ? Icons.visibility_off_outlined
// // // // // // //                     : Icons.visibility_outlined,
// // // // // // //                 size: 20,
// // // // // // //                 color: AppColors.textMuted,
// // // // // // //               ),
// // // // // // //               onPressed: () => setState(() => _obscure = !_obscure),
// // // // // // //             ),
// // // // // // //             validator: (v) =>
// // // // // // //                 (v == null || v.isEmpty) ? 'Password is required' : null,
// // // // // // //             r: r,
// // // // // // //           ),
// // // // // // //           const SizedBox(height: 14),

// // // // // // //           // Remember me
// // // // // // //           GestureDetector(
// // // // // // //             onTap: () => setState(() => _rememberMe = !_rememberMe),
// // // // // // //             child: Row(
// // // // // // //               children: [
// // // // // // //                 AnimatedContainer(
// // // // // // //                   duration: const Duration(milliseconds: 200),
// // // // // // //                   width: 20,
// // // // // // //                   height: 20,
// // // // // // //                   decoration: BoxDecoration(
// // // // // // //                     shape: BoxShape.circle,
// // // // // // //                     border: Border.all(
// // // // // // //                       color: _rememberMe
// // // // // // //                           ? AppColors.accentBlue
// // // // // // //                           : const Color(0xFFD1D5DB),
// // // // // // //                       width: 2,
// // // // // // //                     ),
// // // // // // //                     color: _rememberMe
// // // // // // //                         ? AppColors.accentBlue.withOpacity(0.12)
// // // // // // //                         : Colors.transparent,
// // // // // // //                   ),
// // // // // // //                   child: _rememberMe
// // // // // // //                       ? const Center(
// // // // // // //                           child: Icon(
// // // // // // //                             Icons.check,
// // // // // // //                             size: 12,
// // // // // // //                             color: AppColors.accentBlue,
// // // // // // //                           ),
// // // // // // //                         )
// // // // // // //                       : null,
// // // // // // //                 ),
// // // // // // //                 const SizedBox(width: 8),
// // // // // // //                 Text(
// // // // // // //                   'Remember me',
// // // // // // //                   style: TextStyle(
// // // // // // //                     fontSize: r.getFontSize(13),
// // // // // // //                     color: AppColors.textSecond,
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               ],
// // // // // // //             ),
// // // // // // //           ),

// // // // // // //           SizedBox(height: wide ? 32 : 24),

// // // // // // //           // ── Login button ──────────────────────────────────────────────
// // // // // // //           BlocBuilder<LoginBloc, LoginState>(
// // // // // // //             builder: (ctx, state) {
// // // // // // //               final loading = state is LoginLoading;
// // // // // // //               return GestureDetector(
// // // // // // //                 onTap: loading
// // // // // // //                     ? null
// // // // // // //                     : () {
// // // // // // //                         if (_formKey.currentState?.validate() == true) {
// // // // // // //                           context.read<LoginBloc>().add(
// // // // // // //                             LoginSubmitted(
// // // // // // //                               email: _emailCtrl.text.trim(),
// // // // // // //                               password: _passCtrl.text,
// // // // // // //                             ),
// // // // // // //                           );
// // // // // // //                         }
// // // // // // //                       },
// // // // // // //                 child: Container(
// // // // // // //                   width: double.infinity,
// // // // // // //                   height: 52,
// // // // // // //                   decoration: BoxDecoration(
// // // // // // //                     gradient: loading ? null : AppColors.gradient,
// // // // // // //                     color: loading ? AppColors.bgItem : null,
// // // // // // //                     borderRadius: BorderRadius.circular(12),
// // // // // // //                     boxShadow: loading
// // // // // // //                         ? []
// // // // // // //                         : [
// // // // // // //                             BoxShadow(
// // // // // // //                               color: AppColors.accentBlue.withOpacity(0.32),
// // // // // // //                               blurRadius: 16,
// // // // // // //                               offset: const Offset(0, 6),
// // // // // // //                             ),
// // // // // // //                           ],
// // // // // // //                   ),
// // // // // // //                   child: Center(
// // // // // // //                     child: loading
// // // // // // //                         ? const SizedBox(
// // // // // // //                             width: 22,
// // // // // // //                             height: 22,
// // // // // // //                             child: CircularProgressIndicator(
// // // // // // //                               color: AppColors.accentBlue,
// // // // // // //                               strokeWidth: 2.5,
// // // // // // //                             ),
// // // // // // //                           )
// // // // // // //                         : Row(
// // // // // // //                             mainAxisSize: MainAxisSize.min,
// // // // // // //                             children: [
// // // // // // //                               Text(
// // // // // // //                                 'Login to Workspace',
// // // // // // //                                 style: TextStyle(
// // // // // // //                                   fontSize: r.getFontSize(15),
// // // // // // //                                   fontWeight: FontWeight.w700,
// // // // // // //                                   color: Colors.white,
// // // // // // //                                   letterSpacing: 0.3,
// // // // // // //                                 ),
// // // // // // //                               ),
// // // // // // //                               const SizedBox(width: 8),
// // // // // // //                               const Icon(
// // // // // // //                                 Icons.arrow_forward_rounded,
// // // // // // //                                 color: Colors.white,
// // // // // // //                                 size: 18,
// // // // // // //                               ),
// // // // // // //                             ],
// // // // // // //                           ),
// // // // // // //                   ),
// // // // // // //                 ),
// // // // // // //               );
// // // // // // //             },
// // // // // // //           ),

// // // // // // //           // ── Sign up link ──────────────────────────────────────────────
// // // // // // //           SizedBox(height: wide ? 20 : 14),
// // // // // // //           Center(
// // // // // // //             child: RichText(
// // // // // // //               textAlign: TextAlign.center,
// // // // // // //               text: TextSpan(
// // // // // // //                 text: "New user? ",
// // // // // // //                 style: TextStyle(
// // // // // // //                   fontSize: r.getFontSize(13),
// // // // // // //                   color: AppColors.textMuted,
// // // // // // //                 ),
// // // // // // //                 children: [
// // // // // // //                   TextSpan(
// // // // // // //                     text: 'Create an account',
// // // // // // //                     style: TextStyle(
// // // // // // //                       fontSize: r.getFontSize(13),
// // // // // // //                       fontWeight: FontWeight.w700,
// // // // // // //                       color: AppColors.accentBlue,
// // // // // // //                     ),
// // // // // // //                     recognizer: TapGestureRecognizer()
// // // // // // //                       ..onTap = () => Navigator.push(
// // // // // // //                         context,
// // // // // // //                         MaterialPageRoute(
// // // // // // //                           builder: (_) => const RegisterOrgOwnerPage(),
// // // // // // //                         ),
// // // // // // //                       ),
// // // // // // //                   ),
// // // // // // //                 ],
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }

// // // // // // //   // ── helpers ────────────────────────────────────────────────────────────────

// // // // // // //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
// // // // // // //     text,
// // // // // // //     style: TextStyle(
// // // // // // //       fontSize: r.getFontSize(13),
// // // // // // //       fontWeight: FontWeight.w600,
// // // // // // //       color: AppColors.textPrimary,
// // // // // // //     ),
// // // // // // //   );

// // // // // // //   Widget _buildField({
// // // // // // //     required TextEditingController controller,
// // // // // // //     required String hint,
// // // // // // //     required IconData icon,
// // // // // // //     required ResponsiveHelper r,
// // // // // // //     bool obscure = false,
// // // // // // //     Widget? suffix,
// // // // // // //     TextInputType? keyboardType,
// // // // // // //     String? Function(String?)? validator,
// // // // // // //   }) {
// // // // // // //     return TextFormField(
// // // // // // //       controller: controller,
// // // // // // //       obscureText: obscure,
// // // // // // //       keyboardType: keyboardType,
// // // // // // //       validator: validator,
// // // // // // //       style: TextStyle(
// // // // // // //         fontSize: r.getFontSize(14),
// // // // // // //         color: AppColors.textPrimary,
// // // // // // //       ),
// // // // // // //       decoration: InputDecoration(
// // // // // // //         hintText: hint,
// // // // // // //         hintStyle: TextStyle(
// // // // // // //           fontSize: r.getFontSize(14),
// // // // // // //           color: AppColors.textMuted,
// // // // // // //         ),
// // // // // // //         prefixIcon: Icon(icon, size: 20, color: AppColors.textMuted),
// // // // // // //         suffixIcon: suffix,
// // // // // // //         filled: true,
// // // // // // //         fillColor: AppColors.bgItem,
// // // // // // //         contentPadding: const EdgeInsets.symmetric(
// // // // // // //           horizontal: 16,
// // // // // // //           vertical: 16,
// // // // // // //         ),
// // // // // // //         border: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // // //           borderSide: BorderSide.none,
// // // // // // //         ),
// // // // // // //         enabledBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // // //           borderSide: BorderSide(
// // // // // // //             color: AppColors.borderColor.withOpacity(0.15),
// // // // // // //             width: 1,
// // // // // // //           ),
// // // // // // //         ),
// // // // // // //         focusedBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // // //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// // // // // // //         ),
// // // // // // //         errorBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // // // // // //         ),
// // // // // // //         focusedErrorBorder: OutlineInputBorder(
// // // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // // // // // //         ),
// // // // // // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }
// // // // // // // }

// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // // LEFT PANEL — wide layout only
// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // class _LeftPanel extends StatelessWidget {
// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     return Container(
// // // // // // //       decoration: BoxDecoration(
// // // // // // //         gradient: LinearGradient(
// // // // // // //           begin: Alignment.topLeft,
// // // // // // //           end: Alignment.bottomRight,
// // // // // // //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // // // // // //         ),
// // // // // // //       ),
// // // // // // //       padding: const EdgeInsets.all(40),
// // // // // // //       child: Column(
// // // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // // //         children: [
// // // // // // //           Row(
// // // // // // //             children: [
// // // // // // //               Container(
// // // // // // //                 width: 44,
// // // // // // //                 height: 44,
// // // // // // //                 decoration: BoxDecoration(
// // // // // // //                   gradient: AppColors.gradient,
// // // // // // //                   borderRadius: BorderRadius.circular(12),
// // // // // // //                 ),
// // // // // // //                 child: const Icon(
// // // // // // //                   Icons.apartment_rounded,
// // // // // // //                   color: Colors.white,
// // // // // // //                   size: 24,
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //               const SizedBox(width: 12),
// // // // // // //               const Text(
// // // // // // //                 'Vertical Living',
// // // // // // //                 style: TextStyle(
// // // // // // //                   fontSize: 18,
// // // // // // //                   fontWeight: FontWeight.w700,
// // // // // // //                   color: AppColors.textPrimary,
// // // // // // //                 ),
// // // // // // //               ),
// // // // // // //             ],
// // // // // // //           ),
// // // // // // //           const Spacer(),
// // // // // // //           const Text(
// // // // // // //             'Secure Workspace\nAccess',
// // // // // // //             style: TextStyle(
// // // // // // //               fontSize: 30,
// // // // // // //               fontWeight: FontWeight.w800,
// // // // // // //               color: AppColors.textPrimary,
// // // // // // //               height: 1.2,
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           const SizedBox(height: 14),
// // // // // // //           const Text(
// // // // // // //             'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
// // // // // // //             style: TextStyle(
// // // // // // //               fontSize: 14,
// // // // // // //               color: AppColors.textSecond,
// // // // // // //               height: 1.6,
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           const SizedBox(height: 40),
// // // // // // //           const Center(child: _IllustrationMock()),
// // // // // // //           const Spacer(),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }
// // // // // // // }

// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // // ILLUSTRATION
// // // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // class _IllustrationMock extends StatelessWidget {
// // // // // // //   final bool compact;
// // // // // // //   const _IllustrationMock({this.compact = false});

// // // // // // //   @override
// // // // // // //   Widget build(BuildContext context) {
// // // // // // //     final w = compact ? 130.0 : 220.0;
// // // // // // //     final h = compact ? 140.0 : 200.0;
// // // // // // //     final cardW = compact ? 100.0 : 160.0;
// // // // // // //     final cardH = compact ? 120.0 : 180.0;
// // // // // // //     final avatarSize = compact ? 36.0 : 52.0;
// // // // // // //     final badgeSize = compact ? 36.0 : 52.0;

// // // // // // //     return SizedBox(
// // // // // // //       width: w,
// // // // // // //       height: h,
// // // // // // //       child: Stack(
// // // // // // //         alignment: Alignment.center,
// // // // // // //         children: [
// // // // // // //           Positioned(
// // // // // // //             bottom: 0,
// // // // // // //             child: Container(
// // // // // // //               width: cardW,
// // // // // // //               height: cardH,
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 color: Colors.white,
// // // // // // //                 borderRadius: BorderRadius.circular(compact ? 14 : 20),
// // // // // // //                 boxShadow: [
// // // // // // //                   BoxShadow(
// // // // // // //                     color: AppColors.accentBlue.withOpacity(0.12),
// // // // // // //                     blurRadius: 24,
// // // // // // //                     offset: const Offset(0, 8),
// // // // // // //                   ),
// // // // // // //                 ],
// // // // // // //               ),
// // // // // // //               child: Column(
// // // // // // //                 mainAxisAlignment: MainAxisAlignment.center,
// // // // // // //                 children: [
// // // // // // //                   Row(
// // // // // // //                     mainAxisAlignment: MainAxisAlignment.center,
// // // // // // //                     children: List.generate(
// // // // // // //                       3,
// // // // // // //                       (i) => Container(
// // // // // // //                         margin: const EdgeInsets.symmetric(horizontal: 3),
// // // // // // //                         width: compact ? 5 : 6,
// // // // // // //                         height: compact ? 5 : 6,
// // // // // // //                         decoration: BoxDecoration(
// // // // // // //                           shape: BoxShape.circle,
// // // // // // //                           color: AppColors.accentBlue.withOpacity(
// // // // // // //                             i == 0 ? 0.8 : 0.2,
// // // // // // //                           ),
// // // // // // //                         ),
// // // // // // //                       ),
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // // //                   Container(
// // // // // // //                     width: avatarSize,
// // // // // // //                     height: avatarSize,
// // // // // // //                     decoration: BoxDecoration(
// // // // // // //                       shape: BoxShape.circle,
// // // // // // //                       color: AppColors.bgItem,
// // // // // // //                       border: Border.all(
// // // // // // //                         color: AppColors.accentBlue.withOpacity(0.2),
// // // // // // //                         width: 2,
// // // // // // //                       ),
// // // // // // //                     ),
// // // // // // //                     child: Icon(
// // // // // // //                       Icons.person_outline_rounded,
// // // // // // //                       color: AppColors.accentBlue.withOpacity(0.5),
// // // // // // //                       size: compact ? 20 : 28,
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                   SizedBox(height: compact ? 10 : 14),
// // // // // // //                   Container(
// // // // // // //                     width: compact ? 60 : 90,
// // // // // // //                     height: 7,
// // // // // // //                     decoration: BoxDecoration(
// // // // // // //                       color: AppColors.bgItem,
// // // // // // //                       borderRadius: BorderRadius.circular(4),
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                   const SizedBox(height: 6),
// // // // // // //                   Container(
// // // // // // //                     width: compact ? 40 : 60,
// // // // // // //                     height: 7,
// // // // // // //                     decoration: BoxDecoration(
// // // // // // //                       color: AppColors.bgItem,
// // // // // // //                       borderRadius: BorderRadius.circular(4),
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // // //                   Container(
// // // // // // //                     width: compact ? 70 : 100,
// // // // // // //                     height: 20,
// // // // // // //                     decoration: BoxDecoration(
// // // // // // //                       color: AppColors.bgItem,
// // // // // // //                       borderRadius: BorderRadius.circular(10),
// // // // // // //                     ),
// // // // // // //                     child: Row(
// // // // // // //                       children: [
// // // // // // //                         const SizedBox(width: 6),
// // // // // // //                         Container(
// // // // // // //                           width: 10,
// // // // // // //                           height: 10,
// // // // // // //                           decoration: const BoxDecoration(
// // // // // // //                             shape: BoxShape.circle,
// // // // // // //                             color: Color(0xFF10B981),
// // // // // // //                           ),
// // // // // // //                         ),
// // // // // // //                         const SizedBox(width: 5),
// // // // // // //                         Container(
// // // // // // //                           width: compact ? 34 : 52,
// // // // // // //                           height: 5,
// // // // // // //                           decoration: BoxDecoration(
// // // // // // //                             gradient: AppColors.gradient,
// // // // // // //                             borderRadius: BorderRadius.circular(3),
// // // // // // //                           ),
// // // // // // //                         ),
// // // // // // //                       ],
// // // // // // //                     ),
// // // // // // //                   ),
// // // // // // //                 ],
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           Positioned(
// // // // // // //             top: 0,
// // // // // // //             left: compact ? 16 : 30,
// // // // // // //             child: Container(
// // // // // // //               width: badgeSize,
// // // // // // //               height: badgeSize,
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 gradient: AppColors.gradient,
// // // // // // //                 borderRadius: BorderRadius.circular(compact ? 10 : 14),
// // // // // // //                 boxShadow: [
// // // // // // //                   BoxShadow(
// // // // // // //                     color: AppColors.accentBlue.withOpacity(0.4),
// // // // // // //                     blurRadius: 12,
// // // // // // //                     offset: const Offset(0, 4),
// // // // // // //                   ),
// // // // // // //                 ],
// // // // // // //               ),
// // // // // // //               child: Icon(
// // // // // // //                 Icons.verified_user_rounded,
// // // // // // //                 color: Colors.white,
// // // // // // //                 size: compact ? 18 : 26,
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           Positioned(
// // // // // // //             left: 0,
// // // // // // //             top: compact ? 60 : 90,
// // // // // // //             child: Container(
// // // // // // //               width: 8,
// // // // // // //               height: 8,
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 shape: BoxShape.circle,
// // // // // // //                 color: AppColors.accentBlue.withOpacity(0.3),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //           Positioned(
// // // // // // //             right: 0,
// // // // // // //             top: compact ? 70 : 100,
// // // // // // //             child: Container(
// // // // // // //               width: 8,
// // // // // // //               height: 8,
// // // // // // //               decoration: BoxDecoration(
// // // // // // //                 shape: BoxShape.circle,
// // // // // // //                 color: AppColors.accentBlue.withOpacity(0.2),
// // // // // // //               ),
// // // // // // //             ),
// // // // // // //           ),
// // // // // // //         ],
// // // // // // //       ),
// // // // // // //     );
// // // // // // //   }
// // // // // // // }
// // // // // // import 'dart:convert';

// // // // // // import 'package:flutter/gestures.dart';
// // // // // // import 'package:flutter/material.dart';
// // // // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // // // import 'package:shared_preferences/shared_preferences.dart';
// // // // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // // // import 'package:vertical_living/models/organization.dart';
// // // // // // import 'package:vertical_living/models/user_role.dart';
// // // // // // import 'package:vertical_living/theme/app_colors.dart';
// // // // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // // // import 'package:vertical_living/utils/validators.dart';
// // // // // // import 'package:vertical_living/views/auth/registration_page.dart';
// // // // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';
// // // // // // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // // // // class CommonLoginPage extends StatelessWidget {
// // // // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _LoginView extends StatefulWidget {
// // // // // //   const _LoginView({Key? key}) : super(key: key);

// // // // // //   @override
// // // // // //   State<_LoginView> createState() => _LoginViewState();
// // // // // // }

// // // // // // class _LoginViewState extends State<_LoginView> {
// // // // // //   final _formKey = GlobalKey<FormState>();
// // // // // //   final _emailCtrl = TextEditingController();
// // // // // //   final _passCtrl = TextEditingController();
// // // // // //   bool _obscure = true;
// // // // // //   bool _rememberMe = false;

// // // // // //   @override
// // // // // //   void dispose() {
// // // // // //     _emailCtrl.dispose();
// // // // // //     _passCtrl.dispose();
// // // // // //     super.dispose();
// // // // // //   }

// // // // // //   /// Parses an Organization from the raw API response data map.
// // // // // //   /// Tries nested object first, then flat fields.
// // // // // //   static Organization _orgFromData(Map<String, dynamic> data) {
// // // // // //     // Pattern 1: data['organization'] is a full nested object
// // // // // //     final orgMap = data['organization'] as Map<String, dynamic>?;
// // // // // //     if (orgMap != null && orgMap['_id'] != null) {
// // // // // //       return Organization.fromJson(orgMap);
// // // // // //     }

// // // // // //     // Pattern 2: flat fields on the data object itself
// // // // // //     final id = data['organizationId']?.toString() ??
// // // // // //         data['orgId']?.toString() ??
// // // // // //         orgMap?['_id']?.toString() ??
// // // // // //         '';

// // // // // //     return Organization(
// // // // // //       id: id,
// // // // // //       name: data['organizationName']?.toString() ??
// // // // // //           orgMap?['name']?.toString() ??
// // // // // //           '',
// // // // // //       type: data['organizationType']?.toString() ??
// // // // // //           orgMap?['type']?.toString() ??
// // // // // //           'interior',
// // // // // //       address: data['address']?.toString() ??
// // // // // //           orgMap?['address']?.toString() ??
// // // // // //           '',
// // // // // //       phoneNumber: data['organizationPhoneNo']?.toString() ??
// // // // // //           orgMap?['phoneNumber']?.toString() ??
// // // // // //           '',
// // // // // //       staff: const [],
// // // // // //     );
// // // // // //   }

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     final isWide = MediaQuery.of(context).size.width >= 700;

// // // // // //     return Scaffold(
// // // // // //       backgroundColor: AppColors.bgItem,
// // // // // //       body: BlocListener<LoginBloc, LoginState>(
// // // // // //         listener: (ctx, state) async {
// // // // // //           if (state is LoginSuccess) {
// // // // // //             ToastHelper.showSuccess(state.message);

// // // // // //             // LoginBloc saves the raw API response under 'user_data'
// // // // // //             final prefs    = await SharedPreferences.getInstance();
// // // // // //             final raw      = prefs.getString('user_data') ?? '{}';
// // // // // //             final data     = jsonDecode(raw) as Map<String, dynamic>;
// // // // // //             final organization = _orgFromData(data);

// // // // // //             debugPrint('🏢 org id=${organization.id} name=${organization.name}');

// // // // // //             if (!mounted) return;
// // // // // //             Navigator.pushReplacement(
// // // // // //               context,
// // // // // //               MaterialPageRoute(
// // // // // //                 builder: (_) => OrganizationDetailsPage(
// // // // // //                   organization: organization,
// // // // // //                   userRole: state.role,
// // // // // //                 ),
// // // // // //               ),
// // // // // //             );
// // // // // //           } else if (state is LoginFailure) {
// // // // // //             ToastHelper.showError(state.error);
// // // // // //             context.read<LoginBloc>().add(LoginReset());
// // // // // //           }
// // // // // //         },
// // // // // //         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildWideLayout(BuildContext context) {
// // // // // //     final size = MediaQuery.of(context).size;
// // // // // //     return Center(
// // // // // //       child: Container(
// // // // // //         width: size.width * 0.88,
// // // // // //         height: size.height * 0.82,
// // // // // //         decoration: BoxDecoration(
// // // // // //           color: Colors.white,
// // // // // //           borderRadius: BorderRadius.circular(28),
// // // // // //           boxShadow: [
// // // // // //             BoxShadow(
// // // // // //               color: AppColors.accentBlue.withOpacity(0.10),
// // // // // //               blurRadius: 48,
// // // // // //               offset: const Offset(0, 16),
// // // // // //             ),
// // // // // //           ],
// // // // // //         ),
// // // // // //         clipBehavior: Clip.hardEdge,
// // // // // //         child: Row(
// // // // // //           children: [
// // // // // //             Expanded(flex: 5, child: _LeftPanel()),
// // // // // //             Expanded(flex: 5, child: _buildFormPanel(context, wide: true)),
// // // // // //           ],
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildMobileLayout(BuildContext context) {
// // // // // //     final size = MediaQuery.of(context).size;
// // // // // //     final r = ResponsiveHelper(context);

// // // // // //     return SingleChildScrollView(
// // // // // //       physics: const ClampingScrollPhysics(),
// // // // // //       child: Column(
// // // // // //         children: [
// // // // // //           Container(
// // // // // //             width: double.infinity,
// // // // // //             constraints: BoxConstraints(
// // // // // //               minHeight: size.height * 0.34,
// // // // // //               maxHeight: size.height * 0.42,
// // // // // //             ),
// // // // // //             decoration: BoxDecoration(
// // // // // //               gradient: LinearGradient(
// // // // // //                 begin: Alignment.topLeft,
// // // // // //                 end: Alignment.bottomRight,
// // // // // //                 colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // // // // //               ),
// // // // // //             ),
// // // // // //             padding: const EdgeInsets.fromLTRB(28, 52, 28, 28),
// // // // // //             child: Column(
// // // // // //               crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //               children: [
// // // // // //                 Row(
// // // // // //                   children: [
// // // // // //                     Container(
// // // // // //                       width: 40, height: 40,
// // // // // //                       decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(11)),
// // // // // //                       child: const Icon(Icons.apartment_rounded, color: Colors.white, size: 22),
// // // // // //                     ),
// // // // // //                     const SizedBox(width: 10),
// // // // // //                     const Text('Vertical Living',
// // // // // //                       style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
// // // // // //                   ],
// // // // // //                 ),
// // // // // //                 const SizedBox(height: 20),
// // // // // //                 Row(
// // // // // //                   crossAxisAlignment: CrossAxisAlignment.center,
// // // // // //                   children: [
// // // // // //                     Expanded(
// // // // // //                       child: Column(
// // // // // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //                         children: [
// // // // // //                           Text('Secure\nWorkspace\nAccess',
// // // // // //                             style: TextStyle(fontSize: r.getFontSize(22), fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.2)),
// // // // // //                           const SizedBox(height: 10),
// // // // // //                           Text('Manage projects, coordinate\nstaff and review approvals.',
// // // // // //                             style: TextStyle(fontSize: r.getFontSize(12), color: AppColors.textSecond, height: 1.5)),
// // // // // //                         ],
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                     const SizedBox(width: 16),
// // // // // //                     const _IllustrationMock(compact: true),
// // // // // //                   ],
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),
// // // // // //           Transform.translate(
// // // // // //             offset: const Offset(0, -24),
// // // // // //             child: Container(
// // // // // //               margin: const EdgeInsets.symmetric(horizontal: 20),
// // // // // //               decoration: BoxDecoration(
// // // // // //                 color: Colors.white,
// // // // // //                 borderRadius: BorderRadius.circular(24),
// // // // // //                 boxShadow: [BoxShadow(color: AppColors.accentBlue.withOpacity(0.10), blurRadius: 28, offset: const Offset(0, 8))],
// // // // // //               ),
// // // // // //               padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
// // // // // //               child: _formContent(context, r, wide: false),
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 32),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _buildFormPanel(BuildContext context, {required bool wide}) {
// // // // // //     final r = ResponsiveHelper(context);
// // // // // //     return Container(
// // // // // //       color: Colors.white,
// // // // // //       padding: const EdgeInsets.symmetric(horizontal: 48),
// // // // // //       child: Center(child: _formContent(context, r, wide: true)),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _formContent(BuildContext context, ResponsiveHelper r, {required bool wide}) {
// // // // // //     return Form(
// // // // // //       key: _formKey,
// // // // // //       child: Column(
// // // // // //         mainAxisSize: MainAxisSize.min,
// // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //         children: [
// // // // // //           Text('Welcome back',
// // // // // //             style: TextStyle(fontSize: r.getFontSize(wide ? 28 : 22), fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.1)),
// // // // // //           const SizedBox(height: 5),
// // // // // //           Text('Please login to your account',
// // // // // //             style: TextStyle(fontSize: r.getFontSize(13), color: AppColors.textMuted)),
// // // // // //           SizedBox(height: wide ? 34 : 24),

// // // // // //           _fieldLabel('Email Address', r),
// // // // // //           const SizedBox(height: 8),
// // // // // //           _buildField(controller: _emailCtrl, hint: 'name@company.com', icon: Icons.email_outlined,
// // // // // //             keyboardType: TextInputType.emailAddress, validator: Validators.validateEmail, r: r),
// // // // // //           SizedBox(height: wide ? 20 : 14),

// // // // // //           Row(
// // // // // //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // // // //             children: [
// // // // // //               _fieldLabel('Password', r),
// // // // // //               GestureDetector(
// // // // // //                 onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage())),
// // // // // //                 child: Text('Forgot Password?',
// // // // // //                   style: TextStyle(fontSize: r.getFontSize(13), fontWeight: FontWeight.w600, color: AppColors.accentBlue)),
// // // // // //               ),
// // // // // //             ],
// // // // // //           ),
// // // // // //           const SizedBox(height: 8),
// // // // // //           _buildField(
// // // // // //             controller: _passCtrl, hint: '••••••••', icon: Icons.lock_outline_rounded, obscure: _obscure,
// // // // // //             suffix: IconButton(
// // // // // //               icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: AppColors.textMuted),
// // // // // //               onPressed: () => setState(() => _obscure = !_obscure),
// // // // // //             ),
// // // // // //             validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
// // // // // //             r: r,
// // // // // //           ),
// // // // // //           const SizedBox(height: 14),

// // // // // //           GestureDetector(
// // // // // //             onTap: () => setState(() => _rememberMe = !_rememberMe),
// // // // // //             child: Row(
// // // // // //               children: [
// // // // // //                 AnimatedContainer(
// // // // // //                   duration: const Duration(milliseconds: 200),
// // // // // //                   width: 20, height: 20,
// // // // // //                   decoration: BoxDecoration(
// // // // // //                     shape: BoxShape.circle,
// // // // // //                     border: Border.all(color: _rememberMe ? AppColors.accentBlue : const Color(0xFFD1D5DB), width: 2),
// // // // // //                     color: _rememberMe ? AppColors.accentBlue.withOpacity(0.12) : Colors.transparent,
// // // // // //                   ),
// // // // // //                   child: _rememberMe ? const Center(child: Icon(Icons.check, size: 12, color: AppColors.accentBlue)) : null,
// // // // // //                 ),
// // // // // //                 const SizedBox(width: 8),
// // // // // //                 Text('Remember me', style: TextStyle(fontSize: r.getFontSize(13), color: AppColors.textSecond)),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),

// // // // // //           SizedBox(height: wide ? 32 : 24),

// // // // // //           BlocBuilder<LoginBloc, LoginState>(
// // // // // //             builder: (ctx, state) {
// // // // // //               final loading = state is LoginLoading;
// // // // // //               return GestureDetector(
// // // // // //                 onTap: loading ? null : () {
// // // // // //                   if (_formKey.currentState?.validate() == true) {
// // // // // //                     context.read<LoginBloc>().add(
// // // // // //                       LoginSubmitted(email: _emailCtrl.text.trim(), password: _passCtrl.text),
// // // // // //                     );
// // // // // //                   }
// // // // // //                 },
// // // // // //                 child: Container(
// // // // // //                   width: double.infinity, height: 52,
// // // // // //                   decoration: BoxDecoration(
// // // // // //                     gradient: loading ? null : AppColors.gradient,
// // // // // //                     color: loading ? AppColors.bgItem : null,
// // // // // //                     borderRadius: BorderRadius.circular(12),
// // // // // //                     boxShadow: loading ? [] : [BoxShadow(color: AppColors.accentBlue.withOpacity(0.32), blurRadius: 16, offset: const Offset(0, 6))],
// // // // // //                   ),
// // // // // //                   child: Center(
// // // // // //                     child: loading
// // // // // //                         ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: AppColors.accentBlue, strokeWidth: 2.5))
// // // // // //                         : Row(
// // // // // //                             mainAxisSize: MainAxisSize.min,
// // // // // //                             children: [
// // // // // //                               Text('Login to Workspace',
// // // // // //                                 style: TextStyle(fontSize: r.getFontSize(15), fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.3)),
// // // // // //                               const SizedBox(width: 8),
// // // // // //                               const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
// // // // // //                             ],
// // // // // //                           ),
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               );
// // // // // //             },
// // // // // //           ),

// // // // // //           SizedBox(height: wide ? 20 : 14),
// // // // // //           Center(
// // // // // //             child: RichText(
// // // // // //               textAlign: TextAlign.center,
// // // // // //               text: TextSpan(
// // // // // //                 text: "New user? ",
// // // // // //                 style: TextStyle(fontSize: r.getFontSize(13), color: AppColors.textMuted),
// // // // // //                 children: [
// // // // // //                   TextSpan(
// // // // // //                     text: 'Create an account',
// // // // // //                     style: TextStyle(fontSize: r.getFontSize(13), fontWeight: FontWeight.w700, color: AppColors.accentBlue),
// // // // // //                     recognizer: TapGestureRecognizer()
// // // // // //                       ..onTap = () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterOrgOwnerPage())),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(text,
// // // // // //     style: TextStyle(fontSize: r.getFontSize(13), fontWeight: FontWeight.w600, color: AppColors.textPrimary));

// // // // // //   Widget _buildField({
// // // // // //     required TextEditingController controller,
// // // // // //     required String hint,
// // // // // //     required IconData icon,
// // // // // //     required ResponsiveHelper r,
// // // // // //     bool obscure = false,
// // // // // //     Widget? suffix,
// // // // // //     TextInputType? keyboardType,
// // // // // //     String? Function(String?)? validator,
// // // // // //   }) {
// // // // // //     return TextFormField(
// // // // // //       controller: controller,
// // // // // //       obscureText: obscure,
// // // // // //       keyboardType: keyboardType,
// // // // // //       validator: validator,
// // // // // //       style: TextStyle(fontSize: r.getFontSize(14), color: AppColors.textPrimary),
// // // // // //       decoration: InputDecoration(
// // // // // //         hintText: hint,
// // // // // //         hintStyle: TextStyle(fontSize: r.getFontSize(14), color: AppColors.textMuted),
// // // // // //         prefixIcon: Icon(icon, size: 20, color: AppColors.textMuted),
// // // // // //         suffixIcon: suffix,
// // // // // //         filled: true,
// // // // // //         fillColor: AppColors.bgItem,
// // // // // //         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
// // // // // //         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
// // // // // //         enabledBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.15), width: 1),
// // // // // //         ),
// // // // // //         focusedBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// // // // // //         ),
// // // // // //         errorBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // // // // //         ),
// // // // // //         focusedErrorBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // // // // //         ),
// // // // // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // LEFT PANEL
// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _LeftPanel extends StatelessWidget {
// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return Container(
// // // // // //       decoration: BoxDecoration(
// // // // // //         gradient: LinearGradient(
// // // // // //           begin: Alignment.topLeft,
// // // // // //           end: Alignment.bottomRight,
// // // // // //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // // // // //         ),
// // // // // //       ),
// // // // // //       padding: const EdgeInsets.all(40),
// // // // // //       child: Column(
// // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //         children: [
// // // // // //           Row(
// // // // // //             children: [
// // // // // //               Container(
// // // // // //                 width: 44, height: 44,
// // // // // //                 decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(12)),
// // // // // //                 child: const Icon(Icons.apartment_rounded, color: Colors.white, size: 24),
// // // // // //               ),
// // // // // //               const SizedBox(width: 12),
// // // // // //               const Text('Vertical Living',
// // // // // //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
// // // // // //             ],
// // // // // //           ),
// // // // // //           const Spacer(),
// // // // // //           const Text('Secure Workspace\nAccess',
// // // // // //             style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.2)),
// // // // // //           const SizedBox(height: 14),
// // // // // //           const Text('Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
// // // // // //             style: TextStyle(fontSize: 14, color: AppColors.textSecond, height: 1.6)),
// // // // // //           const SizedBox(height: 40),
// // // // // //           const Center(child: _IllustrationMock()),
// // // // // //           const Spacer(),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // ILLUSTRATION
// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _IllustrationMock extends StatelessWidget {
// // // // // //   final bool compact;
// // // // // //   const _IllustrationMock({this.compact = false});

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     final w = compact ? 130.0 : 220.0;
// // // // // //     final h = compact ? 140.0 : 200.0;
// // // // // //     final cardW = compact ? 100.0 : 160.0;
// // // // // //     final cardH = compact ? 120.0 : 180.0;
// // // // // //     final avatarSize = compact ? 36.0 : 52.0;
// // // // // //     final badgeSize = compact ? 36.0 : 52.0;

// // // // // //     return SizedBox(
// // // // // //       width: w, height: h,
// // // // // //       child: Stack(
// // // // // //         alignment: Alignment.center,
// // // // // //         children: [
// // // // // //           Positioned(
// // // // // //             bottom: 0,
// // // // // //             child: Container(
// // // // // //               width: cardW, height: cardH,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 color: Colors.white,
// // // // // //                 borderRadius: BorderRadius.circular(compact ? 14 : 20),
// // // // // //                 boxShadow: [BoxShadow(color: AppColors.accentBlue.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, 8))],
// // // // // //               ),
// // // // // //               child: Column(
// // // // // //                 mainAxisAlignment: MainAxisAlignment.center,
// // // // // //                 children: [
// // // // // //                   Row(
// // // // // //                     mainAxisAlignment: MainAxisAlignment.center,
// // // // // //                     children: List.generate(3, (i) => Container(
// // // // // //                       margin: const EdgeInsets.symmetric(horizontal: 3),
// // // // // //                       width: compact ? 5 : 6, height: compact ? 5 : 6,
// // // // // //                       decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accentBlue.withOpacity(i == 0 ? 0.8 : 0.2)),
// // // // // //                     )),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // //                   Container(
// // // // // //                     width: avatarSize, height: avatarSize,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       shape: BoxShape.circle, color: AppColors.bgItem,
// // // // // //                       border: Border.all(color: AppColors.accentBlue.withOpacity(0.2), width: 2),
// // // // // //                     ),
// // // // // //                     child: Icon(Icons.person_outline_rounded, color: AppColors.accentBlue.withOpacity(0.5), size: compact ? 20 : 28),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 14),
// // // // // //                   Container(width: compact ? 60 : 90, height: 7,
// // // // // //                     decoration: BoxDecoration(color: AppColors.bgItem, borderRadius: BorderRadius.circular(4))),
// // // // // //                   const SizedBox(height: 6),
// // // // // //                   Container(width: compact ? 40 : 60, height: 7,
// // // // // //                     decoration: BoxDecoration(color: AppColors.bgItem, borderRadius: BorderRadius.circular(4))),
// // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // //                   Container(
// // // // // //                     width: compact ? 70 : 100, height: 20,
// // // // // //                     decoration: BoxDecoration(color: AppColors.bgItem, borderRadius: BorderRadius.circular(10)),
// // // // // //                     child: Row(
// // // // // //                       children: [
// // // // // //                         const SizedBox(width: 6),
// // // // // //                         Container(width: 10, height: 10,
// // // // // //                           decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF10B981))),
// // // // // //                         const SizedBox(width: 5),
// // // // // //                         Container(
// // // // // //                           width: compact ? 34 : 52, height: 5,
// // // // // //                           decoration: BoxDecoration(gradient: AppColors.gradient, borderRadius: BorderRadius.circular(3)),
// // // // // //                         ),
// // // // // //                       ],
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(
// // // // // //             top: 0, left: compact ? 16 : 30,
// // // // // //             child: Container(
// // // // // //               width: badgeSize, height: badgeSize,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 gradient: AppColors.gradient,
// // // // // //                 borderRadius: BorderRadius.circular(compact ? 10 : 14),
// // // // // //                 boxShadow: [BoxShadow(color: AppColors.accentBlue.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))],
// // // // // //               ),
// // // // // //               child: Icon(Icons.verified_user_rounded, color: Colors.white, size: compact ? 18 : 26),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(left: 0, top: compact ? 60 : 90,
// // // // // //             child: Container(width: 8, height: 8,
// // // // // //               decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accentBlue.withOpacity(0.3)))),
// // // // // //           Positioned(right: 0, top: compact ? 70 : 100,
// // // // // //             child: Container(width: 8, height: 8,
// // // // // //               decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accentBlue.withOpacity(0.2)))),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }
// // // // // // import 'dart:convert';

// // // // // // import 'package:flutter/gestures.dart';
// // // // // // import 'package:flutter/material.dart';
// // // // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // // // import 'package:shared_preferences/shared_preferences.dart';
// // // // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // // // import 'package:vertical_living/models/user_role.dart';
// // // // // // import 'package:vertical_living/theme/app_colors.dart';
// // // // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // // // import 'package:vertical_living/utils/validators.dart';
// // // // // // import 'package:vertical_living/views/auth/registration_page.dart';
// // // // // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // // // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';
// // // // // // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // // // // class CommonLoginPage extends StatelessWidget {
// // // // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _LoginView extends StatefulWidget {
// // // // // //   const _LoginView({Key? key}) : super(key: key);

// // // // // //   @override
// // // // // //   State<_LoginView> createState() => _LoginViewState();
// // // // // // }

// // // // // // class _LoginViewState extends State<_LoginView> {
// // // // // //   final _formKey = GlobalKey<FormState>();
// // // // // //   final _emailCtrl = TextEditingController();
// // // // // //   final _passCtrl = TextEditingController();
// // // // // //   bool _obscure = true;
// // // // // //   bool _rememberMe = false;

// // // // // //   @override
// // // // // //   void dispose() {
// // // // // //     _emailCtrl.dispose();
// // // // // //     _passCtrl.dispose();
// // // // // //     super.dispose();
// // // // // //   }

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     final isWide = MediaQuery.of(context).size.width >= 700;

// // // // // //     return Scaffold(
// // // // // //       backgroundColor: AppColors.bgItem,
// // // // // //       body: BlocListener<LoginBloc, LoginState>(
// // // // // //         listener: (ctx, state) {
// // // // // //           if (state is LoginSuccess) {
// // // // // //             ToastHelper.showSuccess(state.message);
// // // // // //             SharedPreferences.getInstance().then((prefs) {
// // // // // //               final userData = jsonDecode(prefs.getString('user_data') ?? '{}');
// // // // // //               print('🔐 user_data keys: ${userData.keys.toList()}');
// // // // // //               print('🔐 user_data: $userData');
// // // // // //             });

// // // // // //             Navigator.pushReplacement(
// // // // // //               context,
// // // // // //               MaterialPageRoute(
// // // // // //                 builder: (_) => OrganizationDashboardPage(userRole: state.role),
// // // // // //               ),
// // // // // //             );
// // // // // //           } else if (state is LoginFailure) {
// // // // // //             ToastHelper.showError(state.error);
// // // // // //             context.read<LoginBloc>().add(LoginReset());
// // // // // //           }
// // // // // //         },
// // // // // //         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildWideLayout(BuildContext context) {
// // // // // //     final size = MediaQuery.of(context).size;
// // // // // //     return Center(
// // // // // //       child: Container(
// // // // // //         width: size.width * 0.88,
// // // // // //         height: size.height * 0.82,
// // // // // //         decoration: BoxDecoration(
// // // // // //           color: Colors.white,
// // // // // //           borderRadius: BorderRadius.circular(28),
// // // // // //           boxShadow: [
// // // // // //             BoxShadow(
// // // // // //               color: AppColors.accentBlue.withOpacity(0.10),
// // // // // //               blurRadius: 48,
// // // // // //               offset: const Offset(0, 16),
// // // // // //             ),
// // // // // //           ],
// // // // // //         ),
// // // // // //         clipBehavior: Clip.hardEdge,
// // // // // //         child: Row(
// // // // // //           children: [
// // // // // //             Expanded(flex: 5, child: _LeftPanel()),
// // // // // //             Expanded(flex: 5, child: _buildFormPanel(context, wide: true)),
// // // // // //           ],
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildMobileLayout(BuildContext context) {
// // // // // //     final size = MediaQuery.of(context).size;
// // // // // //     final r = ResponsiveHelper(context);

// // // // // //     return SingleChildScrollView(
// // // // // //       physics: const ClampingScrollPhysics(),
// // // // // //       child: Column(
// // // // // //         children: [
// // // // // //           Container(
// // // // // //             width: double.infinity,
// // // // // //             constraints: BoxConstraints(
// // // // // //               minHeight: size.height * 0.34,
// // // // // //               maxHeight: size.height * 0.42,
// // // // // //             ),
// // // // // //             decoration: BoxDecoration(
// // // // // //               gradient: LinearGradient(
// // // // // //                 begin: Alignment.topLeft,
// // // // // //                 end: Alignment.bottomRight,
// // // // // //                 colors: [
// // // // // //                   AppColors.bgItem,
// // // // // //                   AppColors.accentBlue.withOpacity(0.08),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //             padding: const EdgeInsets.fromLTRB(28, 52, 28, 28),
// // // // // //             child: Column(
// // // // // //               crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //               children: [
// // // // // //                 Row(
// // // // // //                   children: [
// // // // // //                     Container(
// // // // // //                       width: 40,
// // // // // //                       height: 40,
// // // // // //                       decoration: BoxDecoration(
// // // // // //                         gradient: AppColors.gradient,
// // // // // //                         borderRadius: BorderRadius.circular(11),
// // // // // //                       ),
// // // // // //                       child: const Icon(
// // // // // //                         Icons.apartment_rounded,
// // // // // //                         color: Colors.white,
// // // // // //                         size: 22,
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                     const SizedBox(width: 10),
// // // // // //                     const Text(
// // // // // //                       'Vertical Living',
// // // // // //                       style: TextStyle(
// // // // // //                         fontSize: 17,
// // // // // //                         fontWeight: FontWeight.w700,
// // // // // //                         color: AppColors.textPrimary,
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                   ],
// // // // // //                 ),
// // // // // //                 const SizedBox(height: 20),
// // // // // //                 Row(
// // // // // //                   crossAxisAlignment: CrossAxisAlignment.center,
// // // // // //                   children: [
// // // // // //                     Expanded(
// // // // // //                       child: Column(
// // // // // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //                         children: [
// // // // // //                           Text(
// // // // // //                             'Secure\nWorkspace\nAccess',
// // // // // //                             style: TextStyle(
// // // // // //                               fontSize: r.getFontSize(22),
// // // // // //                               fontWeight: FontWeight.w800,
// // // // // //                               color: AppColors.textPrimary,
// // // // // //                               height: 1.2,
// // // // // //                             ),
// // // // // //                           ),
// // // // // //                           const SizedBox(height: 10),
// // // // // //                           Text(
// // // // // //                             'Manage projects, coordinate\nstaff and review approvals.',
// // // // // //                             style: TextStyle(
// // // // // //                               fontSize: r.getFontSize(12),
// // // // // //                               color: AppColors.textSecond,
// // // // // //                               height: 1.5,
// // // // // //                             ),
// // // // // //                           ),
// // // // // //                         ],
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                     const SizedBox(width: 16),
// // // // // //                     const _IllustrationMock(compact: true),
// // // // // //                   ],
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),
// // // // // //           Transform.translate(
// // // // // //             offset: const Offset(0, -24),
// // // // // //             child: Container(
// // // // // //               margin: const EdgeInsets.symmetric(horizontal: 20),
// // // // // //               decoration: BoxDecoration(
// // // // // //                 color: Colors.white,
// // // // // //                 borderRadius: BorderRadius.circular(24),
// // // // // //                 boxShadow: [
// // // // // //                   BoxShadow(
// // // // // //                     color: AppColors.accentBlue.withOpacity(0.10),
// // // // // //                     blurRadius: 28,
// // // // // //                     offset: const Offset(0, 8),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //               padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
// // // // // //               child: _formContent(context, r, wide: false),
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 32),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildFormPanel(BuildContext context, {required bool wide}) {
// // // // // //     final r = ResponsiveHelper(context);
// // // // // //     return Container(
// // // // // //       color: Colors.white,
// // // // // //       padding: const EdgeInsets.symmetric(horizontal: 48),
// // // // // //       child: Center(child: _formContent(context, r, wide: true)),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _formContent(
// // // // // //     BuildContext context,
// // // // // //     ResponsiveHelper r, {
// // // // // //     required bool wide,
// // // // // //   }) {
// // // // // //     return Form(
// // // // // //       key: _formKey,
// // // // // //       child: Column(
// // // // // //         mainAxisSize: MainAxisSize.min,
// // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //         children: [
// // // // // //           Text(
// // // // // //             'Welcome back',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: r.getFontSize(wide ? 28 : 22),
// // // // // //               fontWeight: FontWeight.w800,
// // // // // //               color: AppColors.textPrimary,
// // // // // //               height: 1.1,
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 5),
// // // // // //           Text(
// // // // // //             'Please login to your account',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: r.getFontSize(13),
// // // // // //               color: AppColors.textMuted,
// // // // // //             ),
// // // // // //           ),
// // // // // //           SizedBox(height: wide ? 34 : 24),

// // // // // //           // Email
// // // // // //           _fieldLabel('Email Address', r),
// // // // // //           const SizedBox(height: 8),
// // // // // //           _buildField(
// // // // // //             controller: _emailCtrl,
// // // // // //             hint: 'name@company.com',
// // // // // //             icon: Icons.email_outlined,
// // // // // //             keyboardType: TextInputType.emailAddress,
// // // // // //             validator: Validators.validateEmail,
// // // // // //             r: r,
// // // // // //           ),
// // // // // //           SizedBox(height: wide ? 20 : 14),

// // // // // //           // Password row
// // // // // //           Row(
// // // // // //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // // // //             children: [
// // // // // //               _fieldLabel('Password', r),
// // // // // //               GestureDetector(
// // // // // //                 onTap: () => Navigator.push(
// // // // // //                   context,
// // // // // //                   MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
// // // // // //                 ),
// // // // // //                 child: Text(
// // // // // //                   'Forgot Password?',
// // // // // //                   style: TextStyle(
// // // // // //                     fontSize: r.getFontSize(13),
// // // // // //                     fontWeight: FontWeight.w600,
// // // // // //                     color: AppColors.accentBlue,
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               ),
// // // // // //             ],
// // // // // //           ),
// // // // // //           const SizedBox(height: 8),
// // // // // //           _buildField(
// // // // // //             controller: _passCtrl,
// // // // // //             hint: '••••••••',
// // // // // //             icon: Icons.lock_outline_rounded,
// // // // // //             obscure: _obscure,
// // // // // //             suffix: IconButton(
// // // // // //               icon: Icon(
// // // // // //                 _obscure
// // // // // //                     ? Icons.visibility_off_outlined
// // // // // //                     : Icons.visibility_outlined,
// // // // // //                 size: 20,
// // // // // //                 color: AppColors.textMuted,
// // // // // //               ),
// // // // // //               onPressed: () => setState(() => _obscure = !_obscure),
// // // // // //             ),
// // // // // //             validator: (v) =>
// // // // // //                 (v == null || v.isEmpty) ? 'Password is required' : null,
// // // // // //             r: r,
// // // // // //           ),
// // // // // //           const SizedBox(height: 14),

// // // // // //           // Remember me
// // // // // //           GestureDetector(
// // // // // //             onTap: () => setState(() => _rememberMe = !_rememberMe),
// // // // // //             child: Row(
// // // // // //               children: [
// // // // // //                 AnimatedContainer(
// // // // // //                   duration: const Duration(milliseconds: 200),
// // // // // //                   width: 20,
// // // // // //                   height: 20,
// // // // // //                   decoration: BoxDecoration(
// // // // // //                     shape: BoxShape.circle,
// // // // // //                     border: Border.all(
// // // // // //                       color: _rememberMe
// // // // // //                           ? AppColors.accentBlue
// // // // // //                           : const Color(0xFFD1D5DB),
// // // // // //                       width: 2,
// // // // // //                     ),
// // // // // //                     color: _rememberMe
// // // // // //                         ? AppColors.accentBlue.withOpacity(0.12)
// // // // // //                         : Colors.transparent,
// // // // // //                   ),
// // // // // //                   child: _rememberMe
// // // // // //                       ? const Center(
// // // // // //                           child: Icon(
// // // // // //                             Icons.check,
// // // // // //                             size: 12,
// // // // // //                             color: AppColors.accentBlue,
// // // // // //                           ),
// // // // // //                         )
// // // // // //                       : null,
// // // // // //                 ),
// // // // // //                 const SizedBox(width: 8),
// // // // // //                 Text(
// // // // // //                   'Remember me',
// // // // // //                   style: TextStyle(
// // // // // //                     fontSize: r.getFontSize(13),
// // // // // //                     color: AppColors.textSecond,
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),

// // // // // //           SizedBox(height: wide ? 32 : 24),

// // // // // //           // ── Login button ──────────────────────────────────────────────
// // // // // //           BlocBuilder<LoginBloc, LoginState>(
// // // // // //             builder: (ctx, state) {
// // // // // //               final loading = state is LoginLoading;
// // // // // //               return GestureDetector(
// // // // // //                 onTap: loading
// // // // // //                     ? null
// // // // // //                     : () {
// // // // // //                         if (_formKey.currentState?.validate() == true) {
// // // // // //                           context.read<LoginBloc>().add(
// // // // // //                             LoginSubmitted(
// // // // // //                               email: _emailCtrl.text.trim(),
// // // // // //                               password: _passCtrl.text,
// // // // // //                             ),
// // // // // //                           );
// // // // // //                         }
// // // // // //                       },
// // // // // //                 child: Container(
// // // // // //                   width: double.infinity,
// // // // // //                   height: 52,
// // // // // //                   decoration: BoxDecoration(
// // // // // //                     gradient: loading ? null : AppColors.gradient,
// // // // // //                     color: loading ? AppColors.bgItem : null,
// // // // // //                     borderRadius: BorderRadius.circular(12),
// // // // // //                     boxShadow: loading
// // // // // //                         ? []
// // // // // //                         : [
// // // // // //                             BoxShadow(
// // // // // //                               color: AppColors.accentBlue.withOpacity(0.32),
// // // // // //                               blurRadius: 16,
// // // // // //                               offset: const Offset(0, 6),
// // // // // //                             ),
// // // // // //                           ],
// // // // // //                   ),
// // // // // //                   child: Center(
// // // // // //                     child: loading
// // // // // //                         ? const SizedBox(
// // // // // //                             width: 22,
// // // // // //                             height: 22,
// // // // // //                             child: CircularProgressIndicator(
// // // // // //                               color: AppColors.accentBlue,
// // // // // //                               strokeWidth: 2.5,
// // // // // //                             ),
// // // // // //                           )
// // // // // //                         : Row(
// // // // // //                             mainAxisSize: MainAxisSize.min,
// // // // // //                             children: [
// // // // // //                               Text(
// // // // // //                                 'Login to Workspace',
// // // // // //                                 style: TextStyle(
// // // // // //                                   fontSize: r.getFontSize(15),
// // // // // //                                   fontWeight: FontWeight.w700,
// // // // // //                                   color: Colors.white,
// // // // // //                                   letterSpacing: 0.3,
// // // // // //                                 ),
// // // // // //                               ),
// // // // // //                               const SizedBox(width: 8),
// // // // // //                               const Icon(
// // // // // //                                 Icons.arrow_forward_rounded,
// // // // // //                                 color: Colors.white,
// // // // // //                                 size: 18,
// // // // // //                               ),
// // // // // //                             ],
// // // // // //                           ),
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               );
// // // // // //             },
// // // // // //           ),

// // // // // //           // ── Sign up link ──────────────────────────────────────────────
// // // // // //           SizedBox(height: wide ? 20 : 14),
// // // // // //           Center(
// // // // // //             child: RichText(
// // // // // //               textAlign: TextAlign.center,
// // // // // //               text: TextSpan(
// // // // // //                 text: "New user? ",
// // // // // //                 style: TextStyle(
// // // // // //                   fontSize: r.getFontSize(13),
// // // // // //                   color: AppColors.textMuted,
// // // // // //                 ),
// // // // // //                 children: [
// // // // // //                   TextSpan(
// // // // // //                     text: 'Create an account',
// // // // // //                     style: TextStyle(
// // // // // //                       fontSize: r.getFontSize(13),
// // // // // //                       fontWeight: FontWeight.w700,
// // // // // //                       color: AppColors.accentBlue,
// // // // // //                     ),
// // // // // //                     recognizer: TapGestureRecognizer()
// // // // // //                       ..onTap = () => Navigator.push(
// // // // // //                         context,
// // // // // //                         MaterialPageRoute(
// // // // // //                           builder: (_) => const RegisterOrgOwnerPage(),
// // // // // //                         ),
// // // // // //                       ),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ── helpers ────────────────────────────────────────────────────────────────

// // // // // //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
// // // // // //     text,
// // // // // //     style: TextStyle(
// // // // // //       fontSize: r.getFontSize(13),
// // // // // //       fontWeight: FontWeight.w600,
// // // // // //       color: AppColors.textPrimary,
// // // // // //     ),
// // // // // //   );

// // // // // //   Widget _buildField({
// // // // // //     required TextEditingController controller,
// // // // // //     required String hint,
// // // // // //     required IconData icon,
// // // // // //     required ResponsiveHelper r,
// // // // // //     bool obscure = false,
// // // // // //     Widget? suffix,
// // // // // //     TextInputType? keyboardType,
// // // // // //     String? Function(String?)? validator,
// // // // // //   }) {
// // // // // //     return TextFormField(
// // // // // //       controller: controller,
// // // // // //       obscureText: obscure,
// // // // // //       keyboardType: keyboardType,
// // // // // //       validator: validator,
// // // // // //       style: TextStyle(
// // // // // //         fontSize: r.getFontSize(14),
// // // // // //         color: AppColors.textPrimary,
// // // // // //       ),
// // // // // //       decoration: InputDecoration(
// // // // // //         hintText: hint,
// // // // // //         hintStyle: TextStyle(
// // // // // //           fontSize: r.getFontSize(14),
// // // // // //           color: AppColors.textMuted,
// // // // // //         ),
// // // // // //         prefixIcon: Icon(icon, size: 20, color: AppColors.textMuted),
// // // // // //         suffixIcon: suffix,
// // // // // //         filled: true,
// // // // // //         fillColor: AppColors.bgItem,
// // // // // //         contentPadding: const EdgeInsets.symmetric(
// // // // // //           horizontal: 16,
// // // // // //           vertical: 16,
// // // // // //         ),
// // // // // //         border: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: BorderSide.none,
// // // // // //         ),
// // // // // //         enabledBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: BorderSide(
// // // // // //             color: AppColors.borderColor.withOpacity(0.15),
// // // // // //             width: 1,
// // // // // //           ),
// // // // // //         ),
// // // // // //         focusedBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// // // // // //         ),
// // // // // //         errorBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // // // // //         ),
// // // // // //         focusedErrorBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // // // // //         ),
// // // // // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // LEFT PANEL — wide layout only
// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _LeftPanel extends StatelessWidget {
// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return Container(
// // // // // //       decoration: BoxDecoration(
// // // // // //         gradient: LinearGradient(
// // // // // //           begin: Alignment.topLeft,
// // // // // //           end: Alignment.bottomRight,
// // // // // //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // // // // //         ),
// // // // // //       ),
// // // // // //       padding: const EdgeInsets.all(40),
// // // // // //       child: Column(
// // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //         children: [
// // // // // //           Row(
// // // // // //             children: [
// // // // // //               Container(
// // // // // //                 width: 44,
// // // // // //                 height: 44,
// // // // // //                 decoration: BoxDecoration(
// // // // // //                   gradient: AppColors.gradient,
// // // // // //                   borderRadius: BorderRadius.circular(12),
// // // // // //                 ),
// // // // // //                 child: const Icon(
// // // // // //                   Icons.apartment_rounded,
// // // // // //                   color: Colors.white,
// // // // // //                   size: 24,
// // // // // //                 ),
// // // // // //               ),
// // // // // //               const SizedBox(width: 12),
// // // // // //               const Text(
// // // // // //                 'Vertical Living',
// // // // // //                 style: TextStyle(
// // // // // //                   fontSize: 18,
// // // // // //                   fontWeight: FontWeight.w700,
// // // // // //                   color: AppColors.textPrimary,
// // // // // //                 ),
// // // // // //               ),
// // // // // //             ],
// // // // // //           ),
// // // // // //           const Spacer(),
// // // // // //           const Text(
// // // // // //             'Secure Workspace\nAccess',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: 30,
// // // // // //               fontWeight: FontWeight.w800,
// // // // // //               color: AppColors.textPrimary,
// // // // // //               height: 1.2,
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 14),
// // // // // //           const Text(
// // // // // //             'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: 14,
// // // // // //               color: AppColors.textSecond,
// // // // // //               height: 1.6,
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 40),
// // // // // //           const Center(child: _IllustrationMock()),
// // // // // //           const Spacer(),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // ILLUSTRATION
// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _IllustrationMock extends StatelessWidget {
// // // // // //   final bool compact;
// // // // // //   const _IllustrationMock({this.compact = false});

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     final w = compact ? 130.0 : 220.0;
// // // // // //     final h = compact ? 140.0 : 200.0;
// // // // // //     final cardW = compact ? 100.0 : 160.0;
// // // // // //     final cardH = compact ? 120.0 : 180.0;
// // // // // //     final avatarSize = compact ? 36.0 : 52.0;
// // // // // //     final badgeSize = compact ? 36.0 : 52.0;

// // // // // //     return SizedBox(
// // // // // //       width: w,
// // // // // //       height: h,
// // // // // //       child: Stack(
// // // // // //         alignment: Alignment.center,
// // // // // //         children: [
// // // // // //           Positioned(
// // // // // //             bottom: 0,
// // // // // //             child: Container(
// // // // // //               width: cardW,
// // // // // //               height: cardH,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 color: Colors.white,
// // // // // //                 borderRadius: BorderRadius.circular(compact ? 14 : 20),
// // // // // //                 boxShadow: [
// // // // // //                   BoxShadow(
// // // // // //                     color: AppColors.accentBlue.withOpacity(0.12),
// // // // // //                     blurRadius: 24,
// // // // // //                     offset: const Offset(0, 8),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //               child: Column(
// // // // // //                 mainAxisAlignment: MainAxisAlignment.center,
// // // // // //                 children: [
// // // // // //                   Row(
// // // // // //                     mainAxisAlignment: MainAxisAlignment.center,
// // // // // //                     children: List.generate(
// // // // // //                       3,
// // // // // //                       (i) => Container(
// // // // // //                         margin: const EdgeInsets.symmetric(horizontal: 3),
// // // // // //                         width: compact ? 5 : 6,
// // // // // //                         height: compact ? 5 : 6,
// // // // // //                         decoration: BoxDecoration(
// // // // // //                           shape: BoxShape.circle,
// // // // // //                           color: AppColors.accentBlue.withOpacity(
// // // // // //                             i == 0 ? 0.8 : 0.2,
// // // // // //                           ),
// // // // // //                         ),
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // //                   Container(
// // // // // //                     width: avatarSize,
// // // // // //                     height: avatarSize,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       shape: BoxShape.circle,
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       border: Border.all(
// // // // // //                         color: AppColors.accentBlue.withOpacity(0.2),
// // // // // //                         width: 2,
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                     child: Icon(
// // // // // //                       Icons.person_outline_rounded,
// // // // // //                       color: AppColors.accentBlue.withOpacity(0.5),
// // // // // //                       size: compact ? 20 : 28,
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 14),
// // // // // //                   Container(
// // // // // //                     width: compact ? 60 : 90,
// // // // // //                     height: 7,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       borderRadius: BorderRadius.circular(4),
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   const SizedBox(height: 6),
// // // // // //                   Container(
// // // // // //                     width: compact ? 40 : 60,
// // // // // //                     height: 7,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       borderRadius: BorderRadius.circular(4),
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // //                   Container(
// // // // // //                     width: compact ? 70 : 100,
// // // // // //                     height: 20,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       borderRadius: BorderRadius.circular(10),
// // // // // //                     ),
// // // // // //                     child: Row(
// // // // // //                       children: [
// // // // // //                         const SizedBox(width: 6),
// // // // // //                         Container(
// // // // // //                           width: 10,
// // // // // //                           height: 10,
// // // // // //                           decoration: const BoxDecoration(
// // // // // //                             shape: BoxShape.circle,
// // // // // //                             color: Color(0xFF10B981),
// // // // // //                           ),
// // // // // //                         ),
// // // // // //                         const SizedBox(width: 5),
// // // // // //                         Container(
// // // // // //                           width: compact ? 34 : 52,
// // // // // //                           height: 5,
// // // // // //                           decoration: BoxDecoration(
// // // // // //                             gradient: AppColors.gradient,
// // // // // //                             borderRadius: BorderRadius.circular(3),
// // // // // //                           ),
// // // // // //                         ),
// // // // // //                       ],
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(
// // // // // //             top: 0,
// // // // // //             left: compact ? 16 : 30,
// // // // // //             child: Container(
// // // // // //               width: badgeSize,
// // // // // //               height: badgeSize,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 gradient: AppColors.gradient,
// // // // // //                 borderRadius: BorderRadius.circular(compact ? 10 : 14),
// // // // // //                 boxShadow: [
// // // // // //                   BoxShadow(
// // // // // //                     color: AppColors.accentBlue.withOpacity(0.4),
// // // // // //                     blurRadius: 12,
// // // // // //                     offset: const Offset(0, 4),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //               child: Icon(
// // // // // //                 Icons.verified_user_rounded,
// // // // // //                 color: Colors.white,
// // // // // //                 size: compact ? 18 : 26,
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(
// // // // // //             left: 0,
// // // // // //             top: compact ? 60 : 90,
// // // // // //             child: Container(
// // // // // //               width: 8,
// // // // // //               height: 8,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 shape: BoxShape.circle,
// // // // // //                 color: AppColors.accentBlue.withOpacity(0.3),
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(
// // // // // //             right: 0,
// // // // // //             top: compact ? 70 : 100,
// // // // // //             child: Container(
// // // // // //               width: 8,
// // // // // //               height: 8,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 shape: BoxShape.circle,
// // // // // //                 color: AppColors.accentBlue.withOpacity(0.2),
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }
// // // // // // import 'dart:convert';

// // // // // // import 'package:flutter/gestures.dart';
// // // // // // import 'package:flutter/material.dart';
// // // // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // // // import 'package:shared_preferences/shared_preferences.dart';
// // // // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // // // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // // // // // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // // // // // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // // // // // import 'package:vertical_living/models/user_role.dart';
// // // // // // import 'package:vertical_living/theme/app_colors.dart';
// // // // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // // // import 'package:vertical_living/utils/validators.dart';
// // // // // // import 'package:vertical_living/views/auth/registration_page.dart';
// // // // // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // // // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';
// // // // // // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // // // // class CommonLoginPage extends StatelessWidget {
// // // // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _LoginView extends StatefulWidget {
// // // // // //   const _LoginView({Key? key}) : super(key: key);

// // // // // //   @override
// // // // // //   State<_LoginView> createState() => _LoginViewState();
// // // // // // }

// // // // // // class _LoginViewState extends State<_LoginView> {
// // // // // //   final _formKey = GlobalKey<FormState>();
// // // // // //   final _emailCtrl = TextEditingController();
// // // // // //   final _passCtrl = TextEditingController();
// // // // // //   bool _obscure = true;
// // // // // //   bool _rememberMe = false;

// // // // // //   @override
// // // // // //   void dispose() {
// // // // // //     _emailCtrl.dispose();
// // // // // //     _passCtrl.dispose();
// // // // // //     super.dispose();
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Future<void> _goToDetails(BuildContext context, UserRole role) async {
// // // // // //     showDialog(
// // // // // //       context: context,
// // // // // //       barrierDismissible: false,
// // // // // //       builder: (_) => const Center(
// // // // // //         child: CircularProgressIndicator(color: AppColors.accentBlue),
// // // // // //       ),
// // // // // //     );

// // // // // //     try {
// // // // // //       final bloc = context.read<OrganizationBloc>();
// // // // // //       bloc.add(LoadOrganizations());

// // // // // //       final orgState = await bloc.stream.firstWhere(
// // // // // //         (s) => s is OrganizationLoaded || s is OrganizationError,
// // // // // //       );

// // // // // //       if (!context.mounted) return;
// // // // // //       Navigator.pop(context); // close loading dialog

// // // // // //       if (orgState is OrganizationLoaded && orgState.organizations.isNotEmpty) {
// // // // // //         Navigator.pushReplacement(
// // // // // //           context,
// // // // // //           MaterialPageRoute(
// // // // // //             builder: (_) => BlocProvider.value(
// // // // // //               value: bloc,
// // // // // //               child: OrganizationDetailsPage(
// // // // // //                 organization: orgState.organizations.first,
// // // // // //                 userRole: role,
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //         );
// // // // // //       } else {
// // // // // //         // no orgs yet — go to dashboard to create one
// // // // // //         Navigator.pushReplacement(
// // // // // //           context,
// // // // // //           MaterialPageRoute(
// // // // // //             builder: (_) => OrganizationDashboardPage(userRole: role),
// // // // // //           ),
// // // // // //         );
// // // // // //       }
// // // // // //     } catch (e) {
// // // // // //       if (context.mounted) {
// // // // // //         Navigator.pop(context);
// // // // // //         Navigator.pushReplacement(
// // // // // //           context,
// // // // // //           MaterialPageRoute(
// // // // // //             builder: (_) => OrganizationDashboardPage(userRole: role),
// // // // // //           ),
// // // // // //         );
// // // // // //       }
// // // // // //     }
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     final isWide = MediaQuery.of(context).size.width >= 700;

// // // // // //     return Scaffold(
// // // // // //       backgroundColor: AppColors.bgItem,
// // // // // //       body: BlocListener<LoginBloc, LoginState>(
// // // // // //         listener: (ctx, state) {
// // // // // //           if (state is LoginSuccess) {
// // // // // //             ToastHelper.showSuccess(state.message);
// // // // // //             _goToDetails(context, state.role);
// // // // // //           } else if (state is LoginFailure) {
// // // // // //             ToastHelper.showError(state.error);
// // // // // //             context.read<LoginBloc>().add(LoginReset());
// // // // // //           }
// // // // // //         },
// // // // // //         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildWideLayout(BuildContext context) {
// // // // // //     final size = MediaQuery.of(context).size;
// // // // // //     return Center(
// // // // // //       child: Container(
// // // // // //         width: size.width * 0.88,
// // // // // //         height: size.height * 0.82,
// // // // // //         decoration: BoxDecoration(
// // // // // //           color: Colors.white,
// // // // // //           borderRadius: BorderRadius.circular(28),
// // // // // //           boxShadow: [
// // // // // //             BoxShadow(
// // // // // //               color: AppColors.accentBlue.withOpacity(0.10),
// // // // // //               blurRadius: 48,
// // // // // //               offset: const Offset(0, 16),
// // // // // //             ),
// // // // // //           ],
// // // // // //         ),
// // // // // //         clipBehavior: Clip.hardEdge,
// // // // // //         child: Row(
// // // // // //           children: [
// // // // // //             Expanded(flex: 5, child: _LeftPanel()),
// // // // // //             Expanded(flex: 5, child: _buildFormPanel(context, wide: true)),
// // // // // //           ],
// // // // // //         ),
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildMobileLayout(BuildContext context) {
// // // // // //     final size = MediaQuery.of(context).size;
// // // // // //     final r = ResponsiveHelper(context);

// // // // // //     return SingleChildScrollView(
// // // // // //       physics: const ClampingScrollPhysics(),
// // // // // //       child: Column(
// // // // // //         children: [
// // // // // //           Container(
// // // // // //             width: double.infinity,
// // // // // //             constraints: BoxConstraints(
// // // // // //               minHeight: size.height * 0.34,
// // // // // //               maxHeight: size.height * 0.42,
// // // // // //             ),
// // // // // //             decoration: BoxDecoration(
// // // // // //               gradient: LinearGradient(
// // // // // //                 begin: Alignment.topLeft,
// // // // // //                 end: Alignment.bottomRight,
// // // // // //                 colors: [
// // // // // //                   AppColors.bgItem,
// // // // // //                   AppColors.accentBlue.withOpacity(0.08),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //             padding: const EdgeInsets.fromLTRB(28, 52, 28, 28),
// // // // // //             child: Column(
// // // // // //               crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //               children: [
// // // // // //                 Row(
// // // // // //                   children: [
// // // // // //                     Container(
// // // // // //                       width: 40,
// // // // // //                       height: 40,
// // // // // //                       decoration: BoxDecoration(
// // // // // //                         gradient: AppColors.gradient,
// // // // // //                         borderRadius: BorderRadius.circular(11),
// // // // // //                       ),
// // // // // //                       child: const Icon(
// // // // // //                         Icons.apartment_rounded,
// // // // // //                         color: Colors.white,
// // // // // //                         size: 22,
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                     const SizedBox(width: 10),
// // // // // //                     const Text(
// // // // // //                       'Vertical Living',
// // // // // //                       style: TextStyle(
// // // // // //                         fontSize: 17,
// // // // // //                         fontWeight: FontWeight.w700,
// // // // // //                         color: AppColors.textPrimary,
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                   ],
// // // // // //                 ),
// // // // // //                 const SizedBox(height: 20),
// // // // // //                 Row(
// // // // // //                   crossAxisAlignment: CrossAxisAlignment.center,
// // // // // //                   children: [
// // // // // //                     Expanded(
// // // // // //                       child: Column(
// // // // // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //                         children: [
// // // // // //                           Text(
// // // // // //                             'Secure\nWorkspace\nAccess',
// // // // // //                             style: TextStyle(
// // // // // //                               fontSize: r.getFontSize(22),
// // // // // //                               fontWeight: FontWeight.w800,
// // // // // //                               color: AppColors.textPrimary,
// // // // // //                               height: 1.2,
// // // // // //                             ),
// // // // // //                           ),
// // // // // //                           const SizedBox(height: 10),
// // // // // //                           Text(
// // // // // //                             'Manage projects, coordinate\nstaff and review approvals.',
// // // // // //                             style: TextStyle(
// // // // // //                               fontSize: r.getFontSize(12),
// // // // // //                               color: AppColors.textSecond,
// // // // // //                               height: 1.5,
// // // // // //                             ),
// // // // // //                           ),
// // // // // //                         ],
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                     const SizedBox(width: 16),
// // // // // //                     const _IllustrationMock(compact: true),
// // // // // //                   ],
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),
// // // // // //           Transform.translate(
// // // // // //             offset: const Offset(0, -24),
// // // // // //             child: Container(
// // // // // //               margin: const EdgeInsets.symmetric(horizontal: 20),
// // // // // //               decoration: BoxDecoration(
// // // // // //                 color: Colors.white,
// // // // // //                 borderRadius: BorderRadius.circular(24),
// // // // // //                 boxShadow: [
// // // // // //                   BoxShadow(
// // // // // //                     color: AppColors.accentBlue.withOpacity(0.10),
// // // // // //                     blurRadius: 28,
// // // // // //                     offset: const Offset(0, 8),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //               padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
// // // // // //               child: _formContent(context, r, wide: false),
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 32),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _buildFormPanel(BuildContext context, {required bool wide}) {
// // // // // //     final r = ResponsiveHelper(context);
// // // // // //     return Container(
// // // // // //       color: Colors.white,
// // // // // //       padding: const EdgeInsets.symmetric(horizontal: 48),
// // // // // //       child: Center(child: _formContent(context, r, wide: true)),
// // // // // //     );
// // // // // //   }

// // // // // //   // ══════════════════════════════════════════════════════════════════════════
// // // // // //   Widget _formContent(
// // // // // //     BuildContext context,
// // // // // //     ResponsiveHelper r, {
// // // // // //     required bool wide,
// // // // // //   }) {
// // // // // //     return Form(
// // // // // //       key: _formKey,
// // // // // //       child: Column(
// // // // // //         mainAxisSize: MainAxisSize.min,
// // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //         children: [
// // // // // //           Text(
// // // // // //             'Welcome back',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: r.getFontSize(wide ? 28 : 22),
// // // // // //               fontWeight: FontWeight.w800,
// // // // // //               color: AppColors.textPrimary,
// // // // // //               height: 1.1,
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 5),
// // // // // //           Text(
// // // // // //             'Please login to your account',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: r.getFontSize(13),
// // // // // //               color: AppColors.textMuted,
// // // // // //             ),
// // // // // //           ),
// // // // // //           SizedBox(height: wide ? 34 : 24),

// // // // // //           // Email
// // // // // //           _fieldLabel('Email Address', r),
// // // // // //           const SizedBox(height: 8),
// // // // // //           _buildField(
// // // // // //             controller: _emailCtrl,
// // // // // //             hint: 'name@company.com',
// // // // // //             icon: Icons.email_outlined,
// // // // // //             keyboardType: TextInputType.emailAddress,
// // // // // //             validator: Validators.validateEmail,
// // // // // //             r: r,
// // // // // //           ),
// // // // // //           SizedBox(height: wide ? 20 : 14),

// // // // // //           // Password row
// // // // // //           Row(
// // // // // //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // // // //             children: [
// // // // // //               _fieldLabel('Password', r),
// // // // // //               GestureDetector(
// // // // // //                 onTap: () => Navigator.push(
// // // // // //                   context,
// // // // // //                   MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
// // // // // //                 ),
// // // // // //                 child: Text(
// // // // // //                   'Forgot Password?',
// // // // // //                   style: TextStyle(
// // // // // //                     fontSize: r.getFontSize(13),
// // // // // //                     fontWeight: FontWeight.w600,
// // // // // //                     color: AppColors.accentBlue,
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               ),
// // // // // //             ],
// // // // // //           ),
// // // // // //           const SizedBox(height: 8),
// // // // // //           _buildField(
// // // // // //             controller: _passCtrl,
// // // // // //             hint: '••••••••',
// // // // // //             icon: Icons.lock_outline_rounded,
// // // // // //             obscure: _obscure,
// // // // // //             suffix: IconButton(
// // // // // //               icon: Icon(
// // // // // //                 _obscure
// // // // // //                     ? Icons.visibility_off_outlined
// // // // // //                     : Icons.visibility_outlined,
// // // // // //                 size: 20,
// // // // // //                 color: AppColors.textMuted,
// // // // // //               ),
// // // // // //               onPressed: () => setState(() => _obscure = !_obscure),
// // // // // //             ),
// // // // // //             validator: (v) =>
// // // // // //                 (v == null || v.isEmpty) ? 'Password is required' : null,
// // // // // //             r: r,
// // // // // //           ),
// // // // // //           const SizedBox(height: 14),

// // // // // //           // Remember me
// // // // // //           GestureDetector(
// // // // // //             onTap: () => setState(() => _rememberMe = !_rememberMe),
// // // // // //             child: Row(
// // // // // //               children: [
// // // // // //                 AnimatedContainer(
// // // // // //                   duration: const Duration(milliseconds: 200),
// // // // // //                   width: 20,
// // // // // //                   height: 20,
// // // // // //                   decoration: BoxDecoration(
// // // // // //                     shape: BoxShape.circle,
// // // // // //                     border: Border.all(
// // // // // //                       color: _rememberMe
// // // // // //                           ? AppColors.accentBlue
// // // // // //                           : const Color(0xFFD1D5DB),
// // // // // //                       width: 2,
// // // // // //                     ),
// // // // // //                     color: _rememberMe
// // // // // //                         ? AppColors.accentBlue.withOpacity(0.12)
// // // // // //                         : Colors.transparent,
// // // // // //                   ),
// // // // // //                   child: _rememberMe
// // // // // //                       ? const Center(
// // // // // //                           child: Icon(
// // // // // //                             Icons.check,
// // // // // //                             size: 12,
// // // // // //                             color: AppColors.accentBlue,
// // // // // //                           ),
// // // // // //                         )
// // // // // //                       : null,
// // // // // //                 ),
// // // // // //                 const SizedBox(width: 8),
// // // // // //                 Text(
// // // // // //                   'Remember me',
// // // // // //                   style: TextStyle(
// // // // // //                     fontSize: r.getFontSize(13),
// // // // // //                     color: AppColors.textSecond,
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               ],
// // // // // //             ),
// // // // // //           ),

// // // // // //           SizedBox(height: wide ? 32 : 24),

// // // // // //           // ── Login button ──────────────────────────────────────────────
// // // // // //           BlocBuilder<LoginBloc, LoginState>(
// // // // // //             builder: (ctx, state) {
// // // // // //               final loading = state is LoginLoading;
// // // // // //               return GestureDetector(
// // // // // //                 onTap: loading
// // // // // //                     ? null
// // // // // //                     : () {
// // // // // //                         if (_formKey.currentState?.validate() == true) {
// // // // // //                           context.read<LoginBloc>().add(
// // // // // //                             LoginSubmitted(
// // // // // //                               email: _emailCtrl.text.trim(),
// // // // // //                               password: _passCtrl.text,
// // // // // //                             ),
// // // // // //                           );
// // // // // //                         }
// // // // // //                       },
// // // // // //                 child: Container(
// // // // // //                   width: double.infinity,
// // // // // //                   height: 52,
// // // // // //                   decoration: BoxDecoration(
// // // // // //                     gradient: loading ? null : AppColors.gradient,
// // // // // //                     color: loading ? AppColors.bgItem : null,
// // // // // //                     borderRadius: BorderRadius.circular(12),
// // // // // //                     boxShadow: loading
// // // // // //                         ? []
// // // // // //                         : [
// // // // // //                             BoxShadow(
// // // // // //                               color: AppColors.accentBlue.withOpacity(0.32),
// // // // // //                               blurRadius: 16,
// // // // // //                               offset: const Offset(0, 6),
// // // // // //                             ),
// // // // // //                           ],
// // // // // //                   ),
// // // // // //                   child: Center(
// // // // // //                     child: loading
// // // // // //                         ? const SizedBox(
// // // // // //                             width: 22,
// // // // // //                             height: 22,
// // // // // //                             child: CircularProgressIndicator(
// // // // // //                               color: AppColors.accentBlue,
// // // // // //                               strokeWidth: 2.5,
// // // // // //                             ),
// // // // // //                           )
// // // // // //                         : Row(
// // // // // //                             mainAxisSize: MainAxisSize.min,
// // // // // //                             children: [
// // // // // //                               Text(
// // // // // //                                 'Login to Workspace',
// // // // // //                                 style: TextStyle(
// // // // // //                                   fontSize: r.getFontSize(15),
// // // // // //                                   fontWeight: FontWeight.w700,
// // // // // //                                   color: Colors.white,
// // // // // //                                   letterSpacing: 0.3,
// // // // // //                                 ),
// // // // // //                               ),
// // // // // //                               const SizedBox(width: 8),
// // // // // //                               const Icon(
// // // // // //                                 Icons.arrow_forward_rounded,
// // // // // //                                 color: Colors.white,
// // // // // //                                 size: 18,
// // // // // //                               ),
// // // // // //                             ],
// // // // // //                           ),
// // // // // //                   ),
// // // // // //                 ),
// // // // // //               );
// // // // // //             },
// // // // // //           ),

// // // // // //           // ── Sign up link ──────────────────────────────────────────────
// // // // // //           SizedBox(height: wide ? 20 : 14),
// // // // // //           Center(
// // // // // //             child: RichText(
// // // // // //               textAlign: TextAlign.center,
// // // // // //               text: TextSpan(
// // // // // //                 text: "New user? ",
// // // // // //                 style: TextStyle(
// // // // // //                   fontSize: r.getFontSize(13),
// // // // // //                   color: AppColors.textMuted,
// // // // // //                 ),
// // // // // //                 children: [
// // // // // //                   TextSpan(
// // // // // //                     text: 'Create an account',
// // // // // //                     style: TextStyle(
// // // // // //                       fontSize: r.getFontSize(13),
// // // // // //                       fontWeight: FontWeight.w700,
// // // // // //                       color: AppColors.accentBlue,
// // // // // //                     ),
// // // // // //                     recognizer: TapGestureRecognizer()
// // // // // //                       ..onTap = () => Navigator.push(
// // // // // //                         context,
// // // // // //                         MaterialPageRoute(
// // // // // //                           builder: (_) => const RegisterOrgOwnerPage(),
// // // // // //                         ),
// // // // // //                       ),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }

// // // // // //   // ── helpers ────────────────────────────────────────────────────────────────

// // // // // //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
// // // // // //     text,
// // // // // //     style: TextStyle(
// // // // // //       fontSize: r.getFontSize(13),
// // // // // //       fontWeight: FontWeight.w600,
// // // // // //       color: AppColors.textPrimary,
// // // // // //     ),
// // // // // //   );

// // // // // //   Widget _buildField({
// // // // // //     required TextEditingController controller,
// // // // // //     required String hint,
// // // // // //     required IconData icon,
// // // // // //     required ResponsiveHelper r,
// // // // // //     bool obscure = false,
// // // // // //     Widget? suffix,
// // // // // //     TextInputType? keyboardType,
// // // // // //     String? Function(String?)? validator,
// // // // // //   }) {
// // // // // //     return TextFormField(
// // // // // //       controller: controller,
// // // // // //       obscureText: obscure,
// // // // // //       keyboardType: keyboardType,
// // // // // //       validator: validator,
// // // // // //       style: TextStyle(
// // // // // //         fontSize: r.getFontSize(14),
// // // // // //         color: AppColors.textPrimary,
// // // // // //       ),
// // // // // //       decoration: InputDecoration(
// // // // // //         hintText: hint,
// // // // // //         hintStyle: TextStyle(
// // // // // //           fontSize: r.getFontSize(14),
// // // // // //           color: AppColors.textMuted,
// // // // // //         ),
// // // // // //         prefixIcon: Icon(icon, size: 20, color: AppColors.textMuted),
// // // // // //         suffixIcon: suffix,
// // // // // //         filled: true,
// // // // // //         fillColor: AppColors.bgItem,
// // // // // //         contentPadding: const EdgeInsets.symmetric(
// // // // // //           horizontal: 16,
// // // // // //           vertical: 16,
// // // // // //         ),
// // // // // //         border: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: BorderSide.none,
// // // // // //         ),
// // // // // //         enabledBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: BorderSide(
// // // // // //             color: AppColors.borderColor.withOpacity(0.15),
// // // // // //             width: 1,
// // // // // //           ),
// // // // // //         ),
// // // // // //         focusedBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// // // // // //         ),
// // // // // //         errorBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // // // // //         ),
// // // // // //         focusedErrorBorder: OutlineInputBorder(
// // // // // //           borderRadius: BorderRadius.circular(12),
// // // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // // // // //         ),
// // // // // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // LEFT PANEL — wide layout only
// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _LeftPanel extends StatelessWidget {
// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     return Container(
// // // // // //       decoration: BoxDecoration(
// // // // // //         gradient: LinearGradient(
// // // // // //           begin: Alignment.topLeft,
// // // // // //           end: Alignment.bottomRight,
// // // // // //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // // // // //         ),
// // // // // //       ),
// // // // // //       padding: const EdgeInsets.all(40),
// // // // // //       child: Column(
// // // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // // //         children: [
// // // // // //           Row(
// // // // // //             children: [
// // // // // //               Container(
// // // // // //                 width: 44,
// // // // // //                 height: 44,
// // // // // //                 decoration: BoxDecoration(
// // // // // //                   gradient: AppColors.gradient,
// // // // // //                   borderRadius: BorderRadius.circular(12),
// // // // // //                 ),
// // // // // //                 child: const Icon(
// // // // // //                   Icons.apartment_rounded,
// // // // // //                   color: Colors.white,
// // // // // //                   size: 24,
// // // // // //                 ),
// // // // // //               ),
// // // // // //               const SizedBox(width: 12),
// // // // // //               const Text(
// // // // // //                 'Vertical Living',
// // // // // //                 style: TextStyle(
// // // // // //                   fontSize: 18,
// // // // // //                   fontWeight: FontWeight.w700,
// // // // // //                   color: AppColors.textPrimary,
// // // // // //                 ),
// // // // // //               ),
// // // // // //             ],
// // // // // //           ),
// // // // // //           const Spacer(),
// // // // // //           const Text(
// // // // // //             'Secure Workspace\nAccess',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: 30,
// // // // // //               fontWeight: FontWeight.w800,
// // // // // //               color: AppColors.textPrimary,
// // // // // //               height: 1.2,
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 14),
// // // // // //           const Text(
// // // // // //             'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
// // // // // //             style: TextStyle(
// // // // // //               fontSize: 14,
// // // // // //               color: AppColors.textSecond,
// // // // // //               height: 1.6,
// // // // // //             ),
// // // // // //           ),
// // // // // //           const SizedBox(height: 40),
// // // // // //           const Center(child: _IllustrationMock()),
// // // // // //           const Spacer(),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }

// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // // ILLUSTRATION
// // // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // class _IllustrationMock extends StatelessWidget {
// // // // // //   final bool compact;
// // // // // //   const _IllustrationMock({this.compact = false});

// // // // // //   @override
// // // // // //   Widget build(BuildContext context) {
// // // // // //     final w = compact ? 130.0 : 220.0;
// // // // // //     final h = compact ? 140.0 : 200.0;
// // // // // //     final cardW = compact ? 100.0 : 160.0;
// // // // // //     final cardH = compact ? 120.0 : 180.0;
// // // // // //     final avatarSize = compact ? 36.0 : 52.0;
// // // // // //     final badgeSize = compact ? 36.0 : 52.0;

// // // // // //     return SizedBox(
// // // // // //       width: w,
// // // // // //       height: h,
// // // // // //       child: Stack(
// // // // // //         alignment: Alignment.center,
// // // // // //         children: [
// // // // // //           Positioned(
// // // // // //             bottom: 0,
// // // // // //             child: Container(
// // // // // //               width: cardW,
// // // // // //               height: cardH,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 color: Colors.white,
// // // // // //                 borderRadius: BorderRadius.circular(compact ? 14 : 20),
// // // // // //                 boxShadow: [
// // // // // //                   BoxShadow(
// // // // // //                     color: AppColors.accentBlue.withOpacity(0.12),
// // // // // //                     blurRadius: 24,
// // // // // //                     offset: const Offset(0, 8),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //               child: Column(
// // // // // //                 mainAxisAlignment: MainAxisAlignment.center,
// // // // // //                 children: [
// // // // // //                   Row(
// // // // // //                     mainAxisAlignment: MainAxisAlignment.center,
// // // // // //                     children: List.generate(
// // // // // //                       3,
// // // // // //                       (i) => Container(
// // // // // //                         margin: const EdgeInsets.symmetric(horizontal: 3),
// // // // // //                         width: compact ? 5 : 6,
// // // // // //                         height: compact ? 5 : 6,
// // // // // //                         decoration: BoxDecoration(
// // // // // //                           shape: BoxShape.circle,
// // // // // //                           color: AppColors.accentBlue.withOpacity(
// // // // // //                             i == 0 ? 0.8 : 0.2,
// // // // // //                           ),
// // // // // //                         ),
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // //                   Container(
// // // // // //                     width: avatarSize,
// // // // // //                     height: avatarSize,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       shape: BoxShape.circle,
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       border: Border.all(
// // // // // //                         color: AppColors.accentBlue.withOpacity(0.2),
// // // // // //                         width: 2,
// // // // // //                       ),
// // // // // //                     ),
// // // // // //                     child: Icon(
// // // // // //                       Icons.person_outline_rounded,
// // // // // //                       color: AppColors.accentBlue.withOpacity(0.5),
// // // // // //                       size: compact ? 20 : 28,
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 14),
// // // // // //                   Container(
// // // // // //                     width: compact ? 60 : 90,
// // // // // //                     height: 7,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       borderRadius: BorderRadius.circular(4),
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   const SizedBox(height: 6),
// // // // // //                   Container(
// // // // // //                     width: compact ? 40 : 60,
// // // // // //                     height: 7,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       borderRadius: BorderRadius.circular(4),
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                   SizedBox(height: compact ? 10 : 16),
// // // // // //                   Container(
// // // // // //                     width: compact ? 70 : 100,
// // // // // //                     height: 20,
// // // // // //                     decoration: BoxDecoration(
// // // // // //                       color: AppColors.bgItem,
// // // // // //                       borderRadius: BorderRadius.circular(10),
// // // // // //                     ),
// // // // // //                     child: Row(
// // // // // //                       children: [
// // // // // //                         const SizedBox(width: 6),
// // // // // //                         Container(
// // // // // //                           width: 10,
// // // // // //                           height: 10,
// // // // // //                           decoration: const BoxDecoration(
// // // // // //                             shape: BoxShape.circle,
// // // // // //                             color: Color(0xFF10B981),
// // // // // //                           ),
// // // // // //                         ),
// // // // // //                         const SizedBox(width: 5),
// // // // // //                         Container(
// // // // // //                           width: compact ? 34 : 52,
// // // // // //                           height: 5,
// // // // // //                           decoration: BoxDecoration(
// // // // // //                             gradient: AppColors.gradient,
// // // // // //                             borderRadius: BorderRadius.circular(3),
// // // // // //                           ),
// // // // // //                         ),
// // // // // //                       ],
// // // // // //                     ),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(
// // // // // //             top: 0,
// // // // // //             left: compact ? 16 : 30,
// // // // // //             child: Container(
// // // // // //               width: badgeSize,
// // // // // //               height: badgeSize,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 gradient: AppColors.gradient,
// // // // // //                 borderRadius: BorderRadius.circular(compact ? 10 : 14),
// // // // // //                 boxShadow: [
// // // // // //                   BoxShadow(
// // // // // //                     color: AppColors.accentBlue.withOpacity(0.4),
// // // // // //                     blurRadius: 12,
// // // // // //                     offset: const Offset(0, 4),
// // // // // //                   ),
// // // // // //                 ],
// // // // // //               ),
// // // // // //               child: Icon(
// // // // // //                 Icons.verified_user_rounded,
// // // // // //                 color: Colors.white,
// // // // // //                 size: compact ? 18 : 26,
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(
// // // // // //             left: 0,
// // // // // //             top: compact ? 60 : 90,
// // // // // //             child: Container(
// // // // // //               width: 8,
// // // // // //               height: 8,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 shape: BoxShape.circle,
// // // // // //                 color: AppColors.accentBlue.withOpacity(0.3),
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //           Positioned(
// // // // // //             right: 0,
// // // // // //             top: compact ? 70 : 100,
// // // // // //             child: Container(
// // // // // //               width: 8,
// // // // // //               height: 8,
// // // // // //               decoration: BoxDecoration(
// // // // // //                 shape: BoxShape.circle,
// // // // // //                 color: AppColors.accentBlue.withOpacity(0.2),
// // // // // //               ),
// // // // // //             ),
// // // // // //           ),
// // // // // //         ],
// // // // // //       ),
// // // // // //     );
// // // // // //   }
// // // // // // }
// // // // // import 'dart:convert';

// // // // // import 'package:flutter/gestures.dart';
// // // // // import 'package:flutter/material.dart';
// // // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // // import 'package:shared_preferences/shared_preferences.dart';
// // // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // // // // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // // // // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // // // // import 'package:vertical_living/models/user_role.dart';
// // // // // import 'package:vertical_living/theme/app_colors.dart';
// // // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // // import 'package:vertical_living/utils/validators.dart';
// // // // // import 'package:vertical_living/views/auth/registration_page.dart';
// // // // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';
// // // // // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // // // class CommonLoginPage extends StatelessWidget {
// // // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // // //   @override
// // // // //   Widget build(BuildContext context) {
// // // // //     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
// // // // //   }
// // // // // }

// // // // // class _LoginView extends StatefulWidget {
// // // // //   const _LoginView({Key? key}) : super(key: key);

// // // // //   @override
// // // // //   State<_LoginView> createState() => _LoginViewState();
// // // // // }

// // // // // class _LoginViewState extends State<_LoginView> {
// // // // //   final _formKey = GlobalKey<FormState>();
// // // // //   final _emailCtrl = TextEditingController();
// // // // //   final _passCtrl = TextEditingController();
// // // // //   bool _obscure = true;
// // // // //   bool _rememberMe = false;

// // // // //   @override
// // // // //   void dispose() {
// // // // //     _emailCtrl.dispose();
// // // // //     _passCtrl.dispose();
// // // // //     super.dispose();
// // // // //   }

// // // // //   Future<void> _goToDetails(BuildContext context, UserRole role) async {
// // // // //     showDialog(
// // // // //       context: context,
// // // // //       barrierDismissible: false,
// // // // //       builder: (_) => const Center(
// // // // //         child: CircularProgressIndicator(color: AppColors.accentBlue),
// // // // //       ),
// // // // //     );
// // // // //     try {
// // // // //       final bloc = context.read<OrganizationBloc>();
// // // // //       bloc.add(LoadOrganizations());
// // // // //       final orgState = await bloc.stream.firstWhere(
// // // // //         (s) => s is OrganizationLoaded || s is OrganizationError,
// // // // //       );
// // // // //       if (!context.mounted) return;
// // // // //       Navigator.pop(context);
// // // // //       if (orgState is OrganizationLoaded && orgState.organizations.isNotEmpty) {
// // // // //         Navigator.pushReplacement(
// // // // //           context,
// // // // //           MaterialPageRoute(
// // // // //             builder: (_) => BlocProvider.value(
// // // // //               value: bloc,
// // // // //               child: OrganizationDetailsPage(
// // // // //                 organization: orgState.organizations.first,
// // // // //                 userRole: role,
// // // // //               ),
// // // // //             ),
// // // // //           ),
// // // // //         );
// // // // //       } else {
// // // // //         Navigator.pushReplacement(
// // // // //           context,
// // // // //           MaterialPageRoute(
// // // // //             builder: (_) => OrganizationDashboardPage(userRole: role),
// // // // //           ),
// // // // //         );
// // // // //       }
// // // // //     } catch (e) {
// // // // //       if (context.mounted) {
// // // // //         Navigator.pop(context);
// // // // //         Navigator.pushReplacement(
// // // // //           context,
// // // // //           MaterialPageRoute(
// // // // //             builder: (_) => OrganizationDashboardPage(userRole: role),
// // // // //           ),
// // // // //         );
// // // // //       }
// // // // //     }
// // // // //   }

// // // // //   @override
// // // // //   Widget build(BuildContext context) {
// // // // //     final isWide = MediaQuery.of(context).size.width >= 700;
// // // // //     return Scaffold(
// // // // //       backgroundColor: AppColors.bgItem,
// // // // //       body: BlocListener<LoginBloc, LoginState>(
// // // // //         listener: (ctx, state) {
// // // // //           if (state is LoginSuccess) {
// // // // //             ToastHelper.showSuccess(state.message);
// // // // //             _goToDetails(context, state.role);
// // // // //           } else if (state is LoginFailure) {
// // // // //             ToastHelper.showError(state.error);
// // // // //             context.read<LoginBloc>().add(LoginReset());
// // // // //           }
// // // // //         },
// // // // //         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _buildWideLayout(BuildContext context) {
// // // // //     final size = MediaQuery.of(context).size;
// // // // //     return Center(
// // // // //       child: Container(
// // // // //         width: size.width * 0.88,
// // // // //         height: size.height * 0.82,
// // // // //         decoration: BoxDecoration(
// // // // //           color: Colors.white,
// // // // //           borderRadius: BorderRadius.circular(28),
// // // // //           boxShadow: [
// // // // //             BoxShadow(
// // // // //               color: AppColors.accentBlue.withOpacity(0.10),
// // // // //               blurRadius: 48,
// // // // //               offset: const Offset(0, 16),
// // // // //             ),
// // // // //           ],
// // // // //         ),
// // // // //         clipBehavior: Clip.hardEdge,
// // // // //         child: Row(
// // // // //           children: [
// // // // //             Expanded(flex: 5, child: _LeftPanel()),
// // // // //             Expanded(flex: 5, child: _buildFormPanel(context)),
// // // // //           ],
// // // // //         ),
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   // ── Mobile layout using Stack for the overlap effect ──────────────────────
// // // // //   Widget _buildMobileLayout(BuildContext context) {
// // // // //     final size = MediaQuery.of(context).size;
// // // // //     final r = ResponsiveHelper(context);
// // // // //     final isSmallHeight = size.height < 650;
// // // // //     final isVeryNarrow = size.width < 360;
// // // // //     // How tall the hero banner is (content-driven, no fixed constraint)
// // // // //     // The overlap amount
// // // // //     const overlapAmount = 24.0;

// // // // //     return SingleChildScrollView(
// // // // //       physics: const ClampingScrollPhysics(),
// // // // //       child: Column(
// // // // //         children: [
// // // // //           // Hero banner — no fixed min/max height, purely content-driven
// // // // //           Container(
// // // // //             width: double.infinity,
// // // // //             decoration: BoxDecoration(
// // // // //               gradient: LinearGradient(
// // // // //                 begin: Alignment.topLeft,
// // // // //                 end: Alignment.bottomRight,
// // // // //                 colors: [
// // // // //                   AppColors.bgItem,
// // // // //                   AppColors.accentBlue.withOpacity(0.08),
// // // // //                 ],
// // // // //               ),
// // // // //             ),
// // // // //             padding: EdgeInsets.fromLTRB(
// // // // //               isVeryNarrow ? 20 : 28,
// // // // //               isSmallHeight ? 36 : 52,
// // // // //               isVeryNarrow ? 20 : 28,
// // // // //               // Extra bottom padding = overlap amount so the card peeks over
// // // // //               isSmallHeight ? 20 + overlapAmount : 28 + overlapAmount,
// // // // //             ),
// // // // //             child: Column(
// // // // //               crossAxisAlignment: CrossAxisAlignment.start,
// // // // //               children: [
// // // // //                 // Logo row
// // // // //                 Row(
// // // // //                   children: [
// // // // //                     Container(
// // // // //                       width: 36,
// // // // //                       height: 36,
// // // // //                       decoration: BoxDecoration(
// // // // //                         gradient: AppColors.gradient,
// // // // //                         borderRadius: BorderRadius.circular(10),
// // // // //                       ),
// // // // //                       child: const Icon(
// // // // //                         Icons.apartment_rounded,
// // // // //                         color: Colors.white,
// // // // //                         size: 20,
// // // // //                       ),
// // // // //                     ),
// // // // //                     const SizedBox(width: 10),
// // // // //                     const Text(
// // // // //                       'Vertical Living',
// // // // //                       style: TextStyle(
// // // // //                         fontSize: 16,
// // // // //                         fontWeight: FontWeight.w700,
// // // // //                         color: AppColors.textPrimary,
// // // // //                       ),
// // // // //                     ),
// // // // //                   ],
// // // // //                 ),
// // // // //                 SizedBox(height: isSmallHeight ? 14 : 20),
// // // // //                 // Headline row
// // // // //                 isVeryNarrow
// // // // //                     ? _buildHeroText(r, isSmallHeight)
// // // // //                     : Row(
// // // // //                         crossAxisAlignment: CrossAxisAlignment.center,
// // // // //                         children: [
// // // // //                           Expanded(child: _buildHeroText(r, isSmallHeight)),
// // // // //                           if (!isSmallHeight) ...[
// // // // //                             const SizedBox(width: 12),
// // // // //                             const _IllustrationMock(compact: true),
// // // // //                           ],
// // // // //                         ],
// // // // //                       ),
// // // // //               ],
// // // // //             ),
// // // // //           ),

// // // // //           // Form card — uses negative Transform.translate which is fine for
// // // // //           // visual overlap; the scroll extent is determined by the Column,
// // // // //           // so we compensate with a negative SizedBox height trick:
// // // // //           // We achieve the overlap by wrapping in a Transform and offsetting
// // // // //           // the subsequent SizedBox to reclaim the space.
// // // // //           Transform.translate(
// // // // //             offset: const Offset(0, -overlapAmount),
// // // // //             child: Padding(
// // // // //               padding: EdgeInsets.symmetric(horizontal: isVeryNarrow ? 12 : 20),
// // // // //               child: Container(
// // // // //                 decoration: BoxDecoration(
// // // // //                   color: Colors.white,
// // // // //                   borderRadius: BorderRadius.circular(24),
// // // // //                   boxShadow: [
// // // // //                     BoxShadow(
// // // // //                       color: AppColors.accentBlue.withOpacity(0.10),
// // // // //                       blurRadius: 28,
// // // // //                       offset: const Offset(0, 8),
// // // // //                     ),
// // // // //                   ],
// // // // //                 ),
// // // // //                 padding: EdgeInsets.fromLTRB(
// // // // //                   isVeryNarrow ? 16 : 24,
// // // // //                   24,
// // // // //                   isVeryNarrow ? 16 : 24,
// // // // //                   24,
// // // // //                 ),
// // // // //                 child: _formContent(context, r, wide: false),
// // // // //               ),
// // // // //             ),
// // // // //           ),
// // // // //           // Compensate for the translate so total scroll height is correct
// // // // //           const SizedBox(height: 32 - overlapAmount),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _buildHeroText(ResponsiveHelper r, bool isSmallHeight) {
// // // // //     return Column(
// // // // //       crossAxisAlignment: CrossAxisAlignment.start,
// // // // //       children: [
// // // // //         Text(
// // // // //           'Secure\nWorkspace\nAccess',
// // // // //           style: TextStyle(
// // // // //             fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
// // // // //             fontWeight: FontWeight.w800,
// // // // //             color: AppColors.textPrimary,
// // // // //             height: 1.2,
// // // // //           ),
// // // // //         ),
// // // // //         const SizedBox(height: 8),
// // // // //         Text(
// // // // //           'Manage projects, coordinate\nstaff and review approvals.',
// // // // //           style: TextStyle(
// // // // //             fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
// // // // //             color: AppColors.textSecond,
// // // // //             height: 1.5,
// // // // //           ),
// // // // //         ),
// // // // //       ],
// // // // //     );
// // // // //   }

// // // // //   Widget _buildFormPanel(BuildContext context) {
// // // // //     final r = ResponsiveHelper(context);
// // // // //     return Container(
// // // // //       color: Colors.white,
// // // // //       padding: const EdgeInsets.symmetric(horizontal: 48),
// // // // //       child: Center(child: _formContent(context, r, wide: true)),
// // // // //     );
// // // // //   }

// // // // //   Widget _formContent(
// // // // //     BuildContext context,
// // // // //     ResponsiveHelper r, {
// // // // //     required bool wide,
// // // // //   }) {
// // // // //     return Form(
// // // // //       key: _formKey,
// // // // //       child: Column(
// // // // //         mainAxisSize: MainAxisSize.min,
// // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // //         children: [
// // // // //           Text(
// // // // //             'Welcome back',
// // // // //             style: TextStyle(
// // // // //               fontSize: r.getFontSize(wide ? 28 : 22),
// // // // //               fontWeight: FontWeight.w800,
// // // // //               color: AppColors.textPrimary,
// // // // //               height: 1.1,
// // // // //             ),
// // // // //           ),
// // // // //           const SizedBox(height: 5),
// // // // //           Text(
// // // // //             'Please login to your account',
// // // // //             style: TextStyle(
// // // // //               fontSize: r.getFontSize(13),
// // // // //               color: AppColors.textMuted,
// // // // //             ),
// // // // //           ),
// // // // //           SizedBox(height: wide ? 34 : 20),

// // // // //           _fieldLabel('Email Address', r),
// // // // //           const SizedBox(height: 6),
// // // // //           _buildField(
// // // // //             controller: _emailCtrl,
// // // // //             hint: 'name@company.com',
// // // // //             icon: Icons.email_outlined,
// // // // //             keyboardType: TextInputType.emailAddress,
// // // // //             validator: Validators.validateEmail,
// // // // //             r: r,
// // // // //           ),
// // // // //           SizedBox(height: wide ? 20 : 12),

// // // // //           Row(
// // // // //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // // //             children: [
// // // // //               _fieldLabel('Password', r),
// // // // //               GestureDetector(
// // // // //                 onTap: () => Navigator.push(
// // // // //                   context,
// // // // //                   MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
// // // // //                 ),
// // // // //                 child: Text(
// // // // //                   'Forgot Password?',
// // // // //                   style: TextStyle(
// // // // //                     fontSize: r.getFontSize(12),
// // // // //                     fontWeight: FontWeight.w600,
// // // // //                     color: AppColors.accentBlue,
// // // // //                   ),
// // // // //                 ),
// // // // //               ),
// // // // //             ],
// // // // //           ),
// // // // //           const SizedBox(height: 6),
// // // // //           _buildField(
// // // // //             controller: _passCtrl,
// // // // //             hint: '••••••••',
// // // // //             icon: Icons.lock_outline_rounded,
// // // // //             obscure: _obscure,
// // // // //             suffix: IconButton(
// // // // //               icon: Icon(
// // // // //                 _obscure
// // // // //                     ? Icons.visibility_off_outlined
// // // // //                     : Icons.visibility_outlined,
// // // // //                 size: 18,
// // // // //                 color: AppColors.textMuted,
// // // // //               ),
// // // // //               onPressed: () => setState(() => _obscure = !_obscure),
// // // // //             ),
// // // // //             validator: (v) =>
// // // // //                 (v == null || v.isEmpty) ? 'Password is required' : null,
// // // // //             r: r,
// // // // //           ),
// // // // //           const SizedBox(height: 12),

// // // // //           // Remember me
// // // // //           GestureDetector(
// // // // //             onTap: () => setState(() => _rememberMe = !_rememberMe),
// // // // //             child: Row(
// // // // //               children: [
// // // // //                 AnimatedContainer(
// // // // //                   duration: const Duration(milliseconds: 200),
// // // // //                   width: 20,
// // // // //                   height: 20,
// // // // //                   decoration: BoxDecoration(
// // // // //                     shape: BoxShape.circle,
// // // // //                     border: Border.all(
// // // // //                       color: _rememberMe
// // // // //                           ? AppColors.accentBlue
// // // // //                           : const Color(0xFFD1D5DB),
// // // // //                       width: 2,
// // // // //                     ),
// // // // //                     color: _rememberMe
// // // // //                         ? AppColors.accentBlue.withOpacity(0.12)
// // // // //                         : Colors.transparent,
// // // // //                   ),
// // // // //                   child: _rememberMe
// // // // //                       ? const Center(
// // // // //                           child: Icon(
// // // // //                             Icons.check,
// // // // //                             size: 12,
// // // // //                             color: AppColors.accentBlue,
// // // // //                           ),
// // // // //                         )
// // // // //                       : null,
// // // // //                 ),
// // // // //                 const SizedBox(width: 8),
// // // // //                 Text(
// // // // //                   'Remember me',
// // // // //                   style: TextStyle(
// // // // //                     fontSize: r.getFontSize(13),
// // // // //                     color: AppColors.textSecond,
// // // // //                   ),
// // // // //                 ),
// // // // //               ],
// // // // //             ),
// // // // //           ),

// // // // //           SizedBox(height: wide ? 32 : 20),

// // // // //           BlocBuilder<LoginBloc, LoginState>(
// // // // //             builder: (ctx, state) {
// // // // //               final loading = state is LoginLoading;
// // // // //               return GestureDetector(
// // // // //                 onTap: loading
// // // // //                     ? null
// // // // //                     : () {
// // // // //                         if (_formKey.currentState?.validate() == true) {
// // // // //                           context.read<LoginBloc>().add(
// // // // //                             LoginSubmitted(
// // // // //                               email: _emailCtrl.text.trim(),
// // // // //                               password: _passCtrl.text,
// // // // //                             ),
// // // // //                           );
// // // // //                         }
// // // // //                       },
// // // // //                 child: Container(
// // // // //                   width: double.infinity,
// // // // //                   height: 50,
// // // // //                   decoration: BoxDecoration(
// // // // //                     gradient: loading ? null : AppColors.gradient,
// // // // //                     color: loading ? AppColors.bgItem : null,
// // // // //                     borderRadius: BorderRadius.circular(12),
// // // // //                     boxShadow: loading
// // // // //                         ? []
// // // // //                         : [
// // // // //                             BoxShadow(
// // // // //                               color: AppColors.accentBlue.withOpacity(0.32),
// // // // //                               blurRadius: 16,
// // // // //                               offset: const Offset(0, 6),
// // // // //                             ),
// // // // //                           ],
// // // // //                   ),
// // // // //                   child: Center(
// // // // //                     child: loading
// // // // //                         ? const SizedBox(
// // // // //                             width: 22,
// // // // //                             height: 22,
// // // // //                             child: CircularProgressIndicator(
// // // // //                               color: AppColors.accentBlue,
// // // // //                               strokeWidth: 2.5,
// // // // //                             ),
// // // // //                           )
// // // // //                         : Row(
// // // // //                             mainAxisSize: MainAxisSize.min,
// // // // //                             children: [
// // // // //                               Text(
// // // // //                                 'Login to Workspace',
// // // // //                                 style: TextStyle(
// // // // //                                   fontSize: r.getFontSize(14),
// // // // //                                   fontWeight: FontWeight.w700,
// // // // //                                   color: Colors.white,
// // // // //                                   letterSpacing: 0.3,
// // // // //                                 ),
// // // // //                               ),
// // // // //                               const SizedBox(width: 8),
// // // // //                               const Icon(
// // // // //                                 Icons.arrow_forward_rounded,
// // // // //                                 color: Colors.white,
// // // // //                                 size: 17,
// // // // //                               ),
// // // // //                             ],
// // // // //                           ),
// // // // //                   ),
// // // // //                 ),
// // // // //               );
// // // // //             },
// // // // //           ),

// // // // //           SizedBox(height: wide ? 20 : 14),
// // // // //           Center(
// // // // //             child: RichText(
// // // // //               textAlign: TextAlign.center,
// // // // //               text: TextSpan(
// // // // //                 text: "New user? ",
// // // // //                 style: TextStyle(
// // // // //                   fontSize: r.getFontSize(13),
// // // // //                   color: AppColors.textMuted,
// // // // //                 ),
// // // // //                 children: [
// // // // //                   TextSpan(
// // // // //                     text: 'Create an account',
// // // // //                     style: TextStyle(
// // // // //                       fontSize: r.getFontSize(13),
// // // // //                       fontWeight: FontWeight.w700,
// // // // //                       color: AppColors.accentBlue,
// // // // //                     ),
// // // // //                     recognizer: TapGestureRecognizer()
// // // // //                       ..onTap = () => Navigator.push(
// // // // //                         context,
// // // // //                         MaterialPageRoute(
// // // // //                           builder: (_) => const RegisterOrgOwnerPage(),
// // // // //                         ),
// // // // //                       ),
// // // // //                   ),
// // // // //                 ],
// // // // //               ),
// // // // //             ),
// // // // //           ),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }

// // // // //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
// // // // //     text,
// // // // //     style: TextStyle(
// // // // //       fontSize: r.getFontSize(13),
// // // // //       fontWeight: FontWeight.w600,
// // // // //       color: AppColors.textPrimary,
// // // // //     ),
// // // // //   );

// // // // //   Widget _buildField({
// // // // //     required TextEditingController controller,
// // // // //     required String hint,
// // // // //     required IconData icon,
// // // // //     required ResponsiveHelper r,
// // // // //     bool obscure = false,
// // // // //     Widget? suffix,
// // // // //     TextInputType? keyboardType,
// // // // //     String? Function(String?)? validator,
// // // // //   }) {
// // // // //     return TextFormField(
// // // // //       controller: controller,
// // // // //       obscureText: obscure,
// // // // //       keyboardType: keyboardType,
// // // // //       validator: validator,
// // // // //       style: TextStyle(
// // // // //         fontSize: r.getFontSize(13),
// // // // //         color: AppColors.textPrimary,
// // // // //       ),
// // // // //       decoration: InputDecoration(
// // // // //         hintText: hint,
// // // // //         hintStyle: TextStyle(
// // // // //           fontSize: r.getFontSize(13),
// // // // //           color: AppColors.textMuted,
// // // // //         ),
// // // // //         prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
// // // // //         suffixIcon: suffix,
// // // // //         filled: true,
// // // // //         fillColor: AppColors.bgItem,
// // // // //         contentPadding: const EdgeInsets.symmetric(
// // // // //           horizontal: 14,
// // // // //           vertical: 14,
// // // // //         ),
// // // // //         border: OutlineInputBorder(
// // // // //           borderRadius: BorderRadius.circular(12),
// // // // //           borderSide: BorderSide.none,
// // // // //         ),
// // // // //         enabledBorder: OutlineInputBorder(
// // // // //           borderRadius: BorderRadius.circular(12),
// // // // //           borderSide: BorderSide(
// // // // //             color: AppColors.borderColor.withOpacity(0.15),
// // // // //             width: 1,
// // // // //           ),
// // // // //         ),
// // // // //         focusedBorder: OutlineInputBorder(
// // // // //           borderRadius: BorderRadius.circular(12),
// // // // //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// // // // //         ),
// // // // //         errorBorder: OutlineInputBorder(
// // // // //           borderRadius: BorderRadius.circular(12),
// // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // // // //         ),
// // // // //         focusedErrorBorder: OutlineInputBorder(
// // // // //           borderRadius: BorderRadius.circular(12),
// // // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // // // //         ),
// // // // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// // // // //       ),
// // // // //     );
// // // // //   }
// // // // // }

// // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // LEFT PANEL — wide layout only
// // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // class _LeftPanel extends StatelessWidget {
// // // // //   @override
// // // // //   Widget build(BuildContext context) {
// // // // //     return Container(
// // // // //       decoration: BoxDecoration(
// // // // //         gradient: LinearGradient(
// // // // //           begin: Alignment.topLeft,
// // // // //           end: Alignment.bottomRight,
// // // // //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // // // //         ),
// // // // //       ),
// // // // //       padding: const EdgeInsets.all(40),
// // // // //       child: Column(
// // // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // // //         children: [
// // // // //           Row(
// // // // //             children: [
// // // // //               Container(
// // // // //                 width: 44,
// // // // //                 height: 44,
// // // // //                 decoration: BoxDecoration(
// // // // //                   gradient: AppColors.gradient,
// // // // //                   borderRadius: BorderRadius.circular(12),
// // // // //                 ),
// // // // //                 child: const Icon(
// // // // //                   Icons.apartment_rounded,
// // // // //                   color: Colors.white,
// // // // //                   size: 24,
// // // // //                 ),
// // // // //               ),
// // // // //               const SizedBox(width: 12),
// // // // //               const Text(
// // // // //                 'Vertical Living',
// // // // //                 style: TextStyle(
// // // // //                   fontSize: 18,
// // // // //                   fontWeight: FontWeight.w700,
// // // // //                   color: AppColors.textPrimary,
// // // // //                 ),
// // // // //               ),
// // // // //             ],
// // // // //           ),
// // // // //           const Spacer(),
// // // // //           const Text(
// // // // //             'Secure Workspace\nAccess',
// // // // //             style: TextStyle(
// // // // //               fontSize: 30,
// // // // //               fontWeight: FontWeight.w800,
// // // // //               color: AppColors.textPrimary,
// // // // //               height: 1.2,
// // // // //             ),
// // // // //           ),
// // // // //           const SizedBox(height: 14),
// // // // //           const Text(
// // // // //             'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
// // // // //             style: TextStyle(
// // // // //               fontSize: 14,
// // // // //               color: AppColors.textSecond,
// // // // //               height: 1.6,
// // // // //             ),
// // // // //           ),
// // // // //           const SizedBox(height: 40),
// // // // //           const Center(child: _IllustrationMock()),
// // // // //           const Spacer(),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }
// // // // // }

// // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // // ILLUSTRATION
// // // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // class _IllustrationMock extends StatelessWidget {
// // // // //   final bool compact;
// // // // //   const _IllustrationMock({this.compact = false});

// // // // //   @override
// // // // //   Widget build(BuildContext context) {
// // // // //     final w = compact ? 120.0 : 220.0;
// // // // //     final h = compact ? 130.0 : 200.0;
// // // // //     final cardW = compact ? 90.0 : 160.0;
// // // // //     final cardH = compact ? 110.0 : 180.0;
// // // // //     final avatarSize = compact ? 32.0 : 52.0;
// // // // //     final badgeSize = compact ? 32.0 : 52.0;

// // // // //     return SizedBox(
// // // // //       width: w,
// // // // //       height: h,
// // // // //       child: Stack(
// // // // //         alignment: Alignment.center,
// // // // //         children: [
// // // // //           Positioned(
// // // // //             bottom: 0,
// // // // //             child: Container(
// // // // //               width: cardW,
// // // // //               height: cardH,
// // // // //               decoration: BoxDecoration(
// // // // //                 color: Colors.white,
// // // // //                 borderRadius: BorderRadius.circular(compact ? 12 : 20),
// // // // //                 boxShadow: [
// // // // //                   BoxShadow(
// // // // //                     color: AppColors.accentBlue.withOpacity(0.12),
// // // // //                     blurRadius: 24,
// // // // //                     offset: const Offset(0, 8),
// // // // //                   ),
// // // // //                 ],
// // // // //               ),
// // // // //               child: Column(
// // // // //                 mainAxisAlignment: MainAxisAlignment.center,
// // // // //                 children: [
// // // // //                   Row(
// // // // //                     mainAxisAlignment: MainAxisAlignment.center,
// // // // //                     children: List.generate(
// // // // //                       3,
// // // // //                       (i) => Container(
// // // // //                         margin: const EdgeInsets.symmetric(horizontal: 3),
// // // // //                         width: 5,
// // // // //                         height: 5,
// // // // //                         decoration: BoxDecoration(
// // // // //                           shape: BoxShape.circle,
// // // // //                           color: AppColors.accentBlue.withOpacity(
// // // // //                             i == 0 ? 0.8 : 0.2,
// // // // //                           ),
// // // // //                         ),
// // // // //                       ),
// // // // //                     ),
// // // // //                   ),
// // // // //                   SizedBox(height: compact ? 8 : 16),
// // // // //                   Container(
// // // // //                     width: avatarSize,
// // // // //                     height: avatarSize,
// // // // //                     decoration: BoxDecoration(
// // // // //                       shape: BoxShape.circle,
// // // // //                       color: AppColors.bgItem,
// // // // //                       border: Border.all(
// // // // //                         color: AppColors.accentBlue.withOpacity(0.2),
// // // // //                         width: 2,
// // // // //                       ),
// // // // //                     ),
// // // // //                     child: Icon(
// // // // //                       Icons.person_outline_rounded,
// // // // //                       color: AppColors.accentBlue.withOpacity(0.5),
// // // // //                       size: compact ? 18 : 28,
// // // // //                     ),
// // // // //                   ),
// // // // //                   SizedBox(height: compact ? 8 : 14),
// // // // //                   Container(
// // // // //                     width: compact ? 52 : 90,
// // // // //                     height: 6,
// // // // //                     decoration: BoxDecoration(
// // // // //                       color: AppColors.bgItem,
// // // // //                       borderRadius: BorderRadius.circular(4),
// // // // //                     ),
// // // // //                   ),
// // // // //                   const SizedBox(height: 5),
// // // // //                   Container(
// // // // //                     width: compact ? 36 : 60,
// // // // //                     height: 6,
// // // // //                     decoration: BoxDecoration(
// // // // //                       color: AppColors.bgItem,
// // // // //                       borderRadius: BorderRadius.circular(4),
// // // // //                     ),
// // // // //                   ),
// // // // //                   SizedBox(height: compact ? 8 : 16),
// // // // //                   Container(
// // // // //                     width: compact ? 64 : 100,
// // // // //                     height: 18,
// // // // //                     decoration: BoxDecoration(
// // // // //                       color: AppColors.bgItem,
// // // // //                       borderRadius: BorderRadius.circular(9),
// // // // //                     ),
// // // // //                     child: Row(
// // // // //                       children: [
// // // // //                         const SizedBox(width: 6),
// // // // //                         Container(
// // // // //                           width: 8,
// // // // //                           height: 8,
// // // // //                           decoration: const BoxDecoration(
// // // // //                             shape: BoxShape.circle,
// // // // //                             color: Color(0xFF10B981),
// // // // //                           ),
// // // // //                         ),
// // // // //                         const SizedBox(width: 4),
// // // // //                         Container(
// // // // //                           width: compact ? 30 : 52,
// // // // //                           height: 5,
// // // // //                           decoration: BoxDecoration(
// // // // //                             gradient: AppColors.gradient,
// // // // //                             borderRadius: BorderRadius.circular(3),
// // // // //                           ),
// // // // //                         ),
// // // // //                       ],
// // // // //                     ),
// // // // //                   ),
// // // // //                 ],
// // // // //               ),
// // // // //             ),
// // // // //           ),
// // // // //           Positioned(
// // // // //             top: 0,
// // // // //             left: compact ? 12 : 30,
// // // // //             child: Container(
// // // // //               width: badgeSize,
// // // // //               height: badgeSize,
// // // // //               decoration: BoxDecoration(
// // // // //                 gradient: AppColors.gradient,
// // // // //                 borderRadius: BorderRadius.circular(compact ? 9 : 14),
// // // // //                 boxShadow: [
// // // // //                   BoxShadow(
// // // // //                     color: AppColors.accentBlue.withOpacity(0.4),
// // // // //                     blurRadius: 12,
// // // // //                     offset: const Offset(0, 4),
// // // // //                   ),
// // // // //                 ],
// // // // //               ),
// // // // //               child: Icon(
// // // // //                 Icons.verified_user_rounded,
// // // // //                 color: Colors.white,
// // // // //                 size: compact ? 16 : 26,
// // // // //               ),
// // // // //             ),
// // // // //           ),
// // // // //         ],
// // // // //       ),
// // // // //     );
// // // // //   }
// // // // // }
// // // // import 'dart:convert';

// // // // import 'package:flutter/gestures.dart';
// // // // import 'package:flutter/material.dart';
// // // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // // import 'package:shared_preferences/shared_preferences.dart';
// // // // import 'package:vertical_living/bloc/login_bloc.dart';
// // // // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // // // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // // // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // // // import 'package:vertical_living/models/user_role.dart';
// // // // import 'package:vertical_living/services/SessionpermissionService.dart';
// // // // import 'package:vertical_living/theme/app_colors.dart';
// // // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // // import 'package:vertical_living/utils/toast_helper.dart';
// // // // import 'package:vertical_living/utils/validators.dart';
// // // // import 'package:vertical_living/views/auth/registration_page.dart';
// // // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // // // import 'package:vertical_living/views/auth/forgot_password_page.dart';
// // // // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // // // class CommonLoginPage extends StatelessWidget {
// // // //   const CommonLoginPage({Key? key}) : super(key: key);

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
// // // //   }
// // // // }

// // // // class _LoginView extends StatefulWidget {
// // // //   const _LoginView({Key? key}) : super(key: key);

// // // //   @override
// // // //   State<_LoginView> createState() => _LoginViewState();
// // // // }

// // // // class _LoginViewState extends State<_LoginView> {
// // // //   final _formKey = GlobalKey<FormState>();
// // // //   final _emailCtrl = TextEditingController();
// // // //   final _passCtrl = TextEditingController();
// // // //   bool _obscure = true;
// // // //   bool _rememberMe = false;

// // // //   @override
// // // //   void dispose() {
// // // //     _emailCtrl.dispose();
// // // //     _passCtrl.dispose();
// // // //     super.dispose();
// // // //   }

// // // //   Future<void> _goToDetails(BuildContext context, UserRole role) async {
// // // //     showDialog(
// // // //       context: context,
// // // //       barrierDismissible: false,
// // // //       builder: (_) => const Center(
// // // //         child: CircularProgressIndicator(color: AppColors.accentBlue),
// // // //       ),
// // // //     );
// // // //     try {
// // // //       // Load the logged-in user's own module permissions BEFORE navigating
// // // //       // anywhere — the drawer needs this ready on its very first build.

// // // //       final bloc = context.read<OrganizationBloc>();
// // // //       bloc.add(LoadOrganizations());
// // // //       final orgState = await bloc.stream.firstWhere(
// // // //         (s) => s is OrganizationLoaded || s is OrganizationError,
// // // //       );
// // // //       if (!context.mounted) return;
// // // //       Navigator.pop(context);
// // // //       if (orgState is OrganizationLoaded && orgState.organizations.isNotEmpty) {
// // // //         Navigator.pushReplacement(
// // // //           context,
// // // //           MaterialPageRoute(
// // // //             builder: (_) => BlocProvider.value(
// // // //               value: bloc,
// // // //               child: OrganizationDetailsPage(
// // // //                 organization: orgState.organizations.first,
// // // //                 userRole: role,
// // // //               ),
// // // //             ),
// // // //           ),
// // // //         );
// // // //       } else {
// // // //         Navigator.pushReplacement(
// // // //           context,
// // // //           MaterialPageRoute(
// // // //             builder: (_) => OrganizationDashboardPage(userRole: role),
// // // //           ),
// // // //         );
// // // //       }
// // // //     } catch (e) {
// // // //       if (context.mounted) {
// // // //         Navigator.pop(context);
// // // //         Navigator.pushReplacement(
// // // //           context,
// // // //           MaterialPageRoute(
// // // //             builder: (_) => OrganizationDashboardPage(userRole: role),
// // // //           ),
// // // //         );
// // // //       }
// // // //     }
// // // //   }

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     final isWide = MediaQuery.of(context).size.width >= 700;
// // // //     return Scaffold(
// // // //       backgroundColor: AppColors.bgItem,
// // // //       body: BlocListener<LoginBloc, LoginState>(
// // // //         listener: (ctx, state) {
// // // //           if (state is LoginSuccess) {
// // // //             ToastHelper.showSuccess(state.message);
// // // //             _goToDetails(context, state.role);
// // // //           } else if (state is LoginFailure) {
// // // //             ToastHelper.showError(state.error);
// // // //             context.read<LoginBloc>().add(LoginReset());
// // // //           }
// // // //         },
// // // //         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _buildWideLayout(BuildContext context) {
// // // //     final size = MediaQuery.of(context).size;
// // // //     return Center(
// // // //       child: Container(
// // // //         width: size.width * 0.88,
// // // //         height: size.height * 0.82,
// // // //         decoration: BoxDecoration(
// // // //           color: Colors.white,
// // // //           borderRadius: BorderRadius.circular(28),
// // // //           boxShadow: [
// // // //             BoxShadow(
// // // //               color: AppColors.accentBlue.withOpacity(0.10),
// // // //               blurRadius: 48,
// // // //               offset: const Offset(0, 16),
// // // //             ),
// // // //           ],
// // // //         ),
// // // //         clipBehavior: Clip.hardEdge,
// // // //         child: Row(
// // // //           children: [
// // // //             Expanded(flex: 5, child: _LeftPanel()),
// // // //             Expanded(flex: 5, child: _buildFormPanel(context)),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }

// // // //   // ── Mobile layout using Stack for the overlap effect ──────────────────────
// // // //   Widget _buildMobileLayout(BuildContext context) {
// // // //     final size = MediaQuery.of(context).size;
// // // //     final r = ResponsiveHelper(context);
// // // //     final isSmallHeight = size.height < 650;
// // // //     final isVeryNarrow = size.width < 360;
// // // //     // How tall the hero banner is (content-driven, no fixed constraint)
// // // //     // The overlap amount
// // // //     const overlapAmount = 24.0;

// // // //     return SingleChildScrollView(
// // // //       physics: const ClampingScrollPhysics(),
// // // //       child: Column(
// // // //         children: [
// // // //           // Hero banner — no fixed min/max height, purely content-driven
// // // //           Container(
// // // //             width: double.infinity,
// // // //             decoration: BoxDecoration(
// // // //               gradient: LinearGradient(
// // // //                 begin: Alignment.topLeft,
// // // //                 end: Alignment.bottomRight,
// // // //                 colors: [
// // // //                   AppColors.bgItem,
// // // //                   AppColors.accentBlue.withOpacity(0.08),
// // // //                 ],
// // // //               ),
// // // //             ),
// // // //             padding: EdgeInsets.fromLTRB(
// // // //               isVeryNarrow ? 20 : 28,
// // // //               isSmallHeight ? 36 : 52,
// // // //               isVeryNarrow ? 20 : 28,
// // // //               // Extra bottom padding = overlap amount so the card peeks over
// // // //               isSmallHeight ? 20 + overlapAmount : 28 + overlapAmount,
// // // //             ),
// // // //             child: Column(
// // // //               crossAxisAlignment: CrossAxisAlignment.start,
// // // //               children: [
// // // //                 // Logo row
// // // //                 Row(
// // // //                   children: [
// // // //                     Container(
// // // //                       width: 36,
// // // //                       height: 36,
// // // //                       decoration: BoxDecoration(
// // // //                         gradient: AppColors.gradient,
// // // //                         borderRadius: BorderRadius.circular(10),
// // // //                       ),
// // // //                       child: const Icon(
// // // //                         Icons.apartment_rounded,
// // // //                         color: Colors.white,
// // // //                         size: 20,
// // // //                       ),
// // // //                     ),
// // // //                     const SizedBox(width: 10),
// // // //                     const Text(
// // // //                       'Vertical Living',
// // // //                       style: TextStyle(
// // // //                         fontSize: 16,
// // // //                         fontWeight: FontWeight.w700,
// // // //                         color: AppColors.textPrimary,
// // // //                       ),
// // // //                     ),
// // // //                   ],
// // // //                 ),
// // // //                 SizedBox(height: isSmallHeight ? 14 : 20),
// // // //                 // Headline row
// // // //                 isVeryNarrow
// // // //                     ? _buildHeroText(r, isSmallHeight)
// // // //                     : Row(
// // // //                         crossAxisAlignment: CrossAxisAlignment.center,
// // // //                         children: [
// // // //                           Expanded(child: _buildHeroText(r, isSmallHeight)),
// // // //                           if (!isSmallHeight) ...[
// // // //                             const SizedBox(width: 12),
// // // //                             const _IllustrationMock(compact: true),
// // // //                           ],
// // // //                         ],
// // // //                       ),
// // // //               ],
// // // //             ),
// // // //           ),

// // // //           // Form card — uses negative Transform.translate which is fine for
// // // //           // visual overlap; the scroll extent is determined by the Column,
// // // //           // so we compensate with a negative SizedBox height trick:
// // // //           // We achieve the overlap by wrapping in a Transform and offsetting
// // // //           // the subsequent SizedBox to reclaim the space.
// // // //           Transform.translate(
// // // //             offset: const Offset(0, -overlapAmount),
// // // //             child: Padding(
// // // //               padding: EdgeInsets.symmetric(horizontal: isVeryNarrow ? 12 : 20),
// // // //               child: Container(
// // // //                 decoration: BoxDecoration(
// // // //                   color: Colors.white,
// // // //                   borderRadius: BorderRadius.circular(24),
// // // //                   boxShadow: [
// // // //                     BoxShadow(
// // // //                       color: AppColors.accentBlue.withOpacity(0.10),
// // // //                       blurRadius: 28,
// // // //                       offset: const Offset(0, 8),
// // // //                     ),
// // // //                   ],
// // // //                 ),
// // // //                 padding: EdgeInsets.fromLTRB(
// // // //                   isVeryNarrow ? 16 : 24,
// // // //                   24,
// // // //                   isVeryNarrow ? 16 : 24,
// // // //                   24,
// // // //                 ),
// // // //                 child: _formContent(context, r, wide: false),
// // // //               ),
// // // //             ),
// // // //           ),
// // // //           // Compensate for the translate so total scroll height is correct
// // // //           const SizedBox(height: 32 - overlapAmount),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _buildHeroText(ResponsiveHelper r, bool isSmallHeight) {
// // // //     return Column(
// // // //       crossAxisAlignment: CrossAxisAlignment.start,
// // // //       children: [
// // // //         Text(
// // // //           'Secure\nWorkspace\nAccess',
// // // //           style: TextStyle(
// // // //             fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
// // // //             fontWeight: FontWeight.w800,
// // // //             color: AppColors.textPrimary,
// // // //             height: 1.2,
// // // //           ),
// // // //         ),
// // // //         const SizedBox(height: 8),
// // // //         Text(
// // // //           'Manage projects, coordinate\nstaff and review approvals.',
// // // //           style: TextStyle(
// // // //             fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
// // // //             color: AppColors.textSecond,
// // // //             height: 1.5,
// // // //           ),
// // // //         ),
// // // //       ],
// // // //     );
// // // //   }

// // // //   Widget _buildFormPanel(BuildContext context) {
// // // //     final r = ResponsiveHelper(context);
// // // //     return Container(
// // // //       color: Colors.white,
// // // //       padding: const EdgeInsets.symmetric(horizontal: 48),
// // // //       child: Center(child: _formContent(context, r, wide: true)),
// // // //     );
// // // //   }

// // // //   Widget _formContent(
// // // //     BuildContext context,
// // // //     ResponsiveHelper r, {
// // // //     required bool wide,
// // // //   }) {
// // // //     return Form(
// // // //       key: _formKey,
// // // //       child: Column(
// // // //         mainAxisSize: MainAxisSize.min,
// // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // //         children: [
// // // //           Text(
// // // //             'Welcome back',
// // // //             style: TextStyle(
// // // //               fontSize: r.getFontSize(wide ? 28 : 22),
// // // //               fontWeight: FontWeight.w800,
// // // //               color: AppColors.textPrimary,
// // // //               height: 1.1,
// // // //             ),
// // // //           ),
// // // //           const SizedBox(height: 5),
// // // //           Text(
// // // //             'Please login to your account',
// // // //             style: TextStyle(
// // // //               fontSize: r.getFontSize(13),
// // // //               color: AppColors.textMuted,
// // // //             ),
// // // //           ),
// // // //           SizedBox(height: wide ? 34 : 20),

// // // //           _fieldLabel('Email Address', r),
// // // //           const SizedBox(height: 6),
// // // //           _buildField(
// // // //             controller: _emailCtrl,
// // // //             hint: 'name@company.com',
// // // //             icon: Icons.email_outlined,
// // // //             keyboardType: TextInputType.emailAddress,
// // // //             validator: Validators.validateEmail,
// // // //             r: r,
// // // //           ),
// // // //           SizedBox(height: wide ? 20 : 12),

// // // //           Row(
// // // //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // //             children: [
// // // //               _fieldLabel('Password', r),
// // // //               GestureDetector(
// // // //                 onTap: () => Navigator.push(
// // // //                   context,
// // // //                   MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
// // // //                 ),
// // // //                 child: Text(
// // // //                   'Forgot Password?',
// // // //                   style: TextStyle(
// // // //                     fontSize: r.getFontSize(12),
// // // //                     fontWeight: FontWeight.w600,
// // // //                     color: AppColors.accentBlue,
// // // //                   ),
// // // //                 ),
// // // //               ),
// // // //             ],
// // // //           ),
// // // //           const SizedBox(height: 6),
// // // //           _buildField(
// // // //             controller: _passCtrl,
// // // //             hint: '••••••••',
// // // //             icon: Icons.lock_outline_rounded,
// // // //             obscure: _obscure,
// // // //             suffix: IconButton(
// // // //               icon: Icon(
// // // //                 _obscure
// // // //                     ? Icons.visibility_off_outlined
// // // //                     : Icons.visibility_outlined,
// // // //                 size: 18,
// // // //                 color: AppColors.textMuted,
// // // //               ),
// // // //               onPressed: () => setState(() => _obscure = !_obscure),
// // // //             ),
// // // //             validator: (v) =>
// // // //                 (v == null || v.isEmpty) ? 'Password is required' : null,
// // // //             r: r,
// // // //           ),
// // // //           const SizedBox(height: 12),

// // // //           // Remember me
// // // //           GestureDetector(
// // // //             onTap: () => setState(() => _rememberMe = !_rememberMe),
// // // //             child: Row(
// // // //               children: [
// // // //                 AnimatedContainer(
// // // //                   duration: const Duration(milliseconds: 200),
// // // //                   width: 20,
// // // //                   height: 20,
// // // //                   decoration: BoxDecoration(
// // // //                     shape: BoxShape.circle,
// // // //                     border: Border.all(
// // // //                       color: _rememberMe
// // // //                           ? AppColors.accentBlue
// // // //                           : const Color(0xFFD1D5DB),
// // // //                       width: 2,
// // // //                     ),
// // // //                     color: _rememberMe
// // // //                         ? AppColors.accentBlue.withOpacity(0.12)
// // // //                         : Colors.transparent,
// // // //                   ),
// // // //                   child: _rememberMe
// // // //                       ? const Center(
// // // //                           child: Icon(
// // // //                             Icons.check,
// // // //                             size: 12,
// // // //                             color: AppColors.accentBlue,
// // // //                           ),
// // // //                         )
// // // //                       : null,
// // // //                 ),
// // // //                 const SizedBox(width: 8),
// // // //                 Text(
// // // //                   'Remember me',
// // // //                   style: TextStyle(
// // // //                     fontSize: r.getFontSize(13),
// // // //                     color: AppColors.textSecond,
// // // //                   ),
// // // //                 ),
// // // //               ],
// // // //             ),
// // // //           ),

// // // //           SizedBox(height: wide ? 32 : 20),

// // // //           BlocBuilder<LoginBloc, LoginState>(
// // // //             builder: (ctx, state) {
// // // //               final loading = state is LoginLoading;
// // // //               return GestureDetector(
// // // //                 onTap: loading
// // // //                     ? null
// // // //                     : () {
// // // //                         if (_formKey.currentState?.validate() == true) {
// // // //                           context.read<LoginBloc>().add(
// // // //                             LoginSubmitted(
// // // //                               email: _emailCtrl.text.trim(),
// // // //                               password: _passCtrl.text,
// // // //                             ),
// // // //                           );
// // // //                         }
// // // //                       },
// // // //                 child: Container(
// // // //                   width: double.infinity,
// // // //                   height: 50,
// // // //                   decoration: BoxDecoration(
// // // //                     gradient: loading ? null : AppColors.gradient,
// // // //                     color: loading ? AppColors.bgItem : null,
// // // //                     borderRadius: BorderRadius.circular(12),
// // // //                     boxShadow: loading
// // // //                         ? []
// // // //                         : [
// // // //                             BoxShadow(
// // // //                               color: AppColors.accentBlue.withOpacity(0.32),
// // // //                               blurRadius: 16,
// // // //                               offset: const Offset(0, 6),
// // // //                             ),
// // // //                           ],
// // // //                   ),
// // // //                   child: Center(
// // // //                     child: loading
// // // //                         ? const SizedBox(
// // // //                             width: 22,
// // // //                             height: 22,
// // // //                             child: CircularProgressIndicator(
// // // //                               color: AppColors.accentBlue,
// // // //                               strokeWidth: 2.5,
// // // //                             ),
// // // //                           )
// // // //                         : Row(
// // // //                             mainAxisSize: MainAxisSize.min,
// // // //                             children: [
// // // //                               Text(
// // // //                                 'Login to Workspace',
// // // //                                 style: TextStyle(
// // // //                                   fontSize: r.getFontSize(14),
// // // //                                   fontWeight: FontWeight.w700,
// // // //                                   color: Colors.white,
// // // //                                   letterSpacing: 0.3,
// // // //                                 ),
// // // //                               ),
// // // //                               const SizedBox(width: 8),
// // // //                               const Icon(
// // // //                                 Icons.arrow_forward_rounded,
// // // //                                 color: Colors.white,
// // // //                                 size: 17,
// // // //                               ),
// // // //                             ],
// // // //                           ),
// // // //                   ),
// // // //                 ),
// // // //               );
// // // //             },
// // // //           ),

// // // //           SizedBox(height: wide ? 20 : 14),
// // // //           Center(
// // // //             child: RichText(
// // // //               textAlign: TextAlign.center,
// // // //               text: TextSpan(
// // // //                 text: "New user? ",
// // // //                 style: TextStyle(
// // // //                   fontSize: r.getFontSize(13),
// // // //                   color: AppColors.textMuted,
// // // //                 ),
// // // //                 children: [
// // // //                   TextSpan(
// // // //                     text: 'Create an account',
// // // //                     style: TextStyle(
// // // //                       fontSize: r.getFontSize(13),
// // // //                       fontWeight: FontWeight.w700,
// // // //                       color: AppColors.accentBlue,
// // // //                     ),
// // // //                     recognizer: TapGestureRecognizer()
// // // //                       ..onTap = () => Navigator.push(
// // // //                         context,
// // // //                         MaterialPageRoute(
// // // //                           builder: (_) => const RegisterOrgOwnerPage(),
// // // //                         ),
// // // //                       ),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }

// // // //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
// // // //     text,
// // // //     style: TextStyle(
// // // //       fontSize: r.getFontSize(13),
// // // //       fontWeight: FontWeight.w600,
// // // //       color: AppColors.textPrimary,
// // // //     ),
// // // //   );

// // // //   Widget _buildField({
// // // //     required TextEditingController controller,
// // // //     required String hint,
// // // //     required IconData icon,
// // // //     required ResponsiveHelper r,
// // // //     bool obscure = false,
// // // //     Widget? suffix,
// // // //     TextInputType? keyboardType,
// // // //     String? Function(String?)? validator,
// // // //   }) {
// // // //     return TextFormField(
// // // //       controller: controller,
// // // //       obscureText: obscure,
// // // //       keyboardType: keyboardType,
// // // //       validator: validator,
// // // //       style: TextStyle(
// // // //         fontSize: r.getFontSize(13),
// // // //         color: AppColors.textPrimary,
// // // //       ),
// // // //       decoration: InputDecoration(
// // // //         hintText: hint,
// // // //         hintStyle: TextStyle(
// // // //           fontSize: r.getFontSize(13),
// // // //           color: AppColors.textMuted,
// // // //         ),
// // // //         prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
// // // //         suffixIcon: suffix,
// // // //         filled: true,
// // // //         fillColor: AppColors.bgItem,
// // // //         contentPadding: const EdgeInsets.symmetric(
// // // //           horizontal: 14,
// // // //           vertical: 14,
// // // //         ),
// // // //         border: OutlineInputBorder(
// // // //           borderRadius: BorderRadius.circular(12),
// // // //           borderSide: BorderSide.none,
// // // //         ),
// // // //         enabledBorder: OutlineInputBorder(
// // // //           borderRadius: BorderRadius.circular(12),
// // // //           borderSide: BorderSide(
// // // //             color: AppColors.borderColor.withOpacity(0.15),
// // // //             width: 1,
// // // //           ),
// // // //         ),
// // // //         focusedBorder: OutlineInputBorder(
// // // //           borderRadius: BorderRadius.circular(12),
// // // //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// // // //         ),
// // // //         errorBorder: OutlineInputBorder(
// // // //           borderRadius: BorderRadius.circular(12),
// // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // // //         ),
// // // //         focusedErrorBorder: OutlineInputBorder(
// // // //           borderRadius: BorderRadius.circular(12),
// // // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // // //         ),
// // // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // LEFT PANEL — wide layout only
// // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // class _LeftPanel extends StatelessWidget {
// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Container(
// // // //       decoration: BoxDecoration(
// // // //         gradient: LinearGradient(
// // // //           begin: Alignment.topLeft,
// // // //           end: Alignment.bottomRight,
// // // //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // // //         ),
// // // //       ),
// // // //       padding: const EdgeInsets.all(40),
// // // //       child: Column(
// // // //         crossAxisAlignment: CrossAxisAlignment.start,
// // // //         children: [
// // // //           Row(
// // // //             children: [
// // // //               Container(
// // // //                 width: 44,
// // // //                 height: 44,
// // // //                 decoration: BoxDecoration(
// // // //                   gradient: AppColors.gradient,
// // // //                   borderRadius: BorderRadius.circular(12),
// // // //                 ),
// // // //                 child: const Icon(
// // // //                   Icons.apartment_rounded,
// // // //                   color: Colors.white,
// // // //                   size: 24,
// // // //                 ),
// // // //               ),
// // // //               const SizedBox(width: 12),
// // // //               const Text(
// // // //                 'Vertical Living',
// // // //                 style: TextStyle(
// // // //                   fontSize: 18,
// // // //                   fontWeight: FontWeight.w700,
// // // //                   color: AppColors.textPrimary,
// // // //                 ),
// // // //               ),
// // // //             ],
// // // //           ),
// // // //           const Spacer(),
// // // //           const Text(
// // // //             'Secure Workspace\nAccess',
// // // //             style: TextStyle(
// // // //               fontSize: 30,
// // // //               fontWeight: FontWeight.w800,
// // // //               color: AppColors.textPrimary,
// // // //               height: 1.2,
// // // //             ),
// // // //           ),
// // // //           const SizedBox(height: 14),
// // // //           const Text(
// // // //             'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
// // // //             style: TextStyle(
// // // //               fontSize: 14,
// // // //               color: AppColors.textSecond,
// // // //               height: 1.6,
// // // //             ),
// // // //           ),
// // // //           const SizedBox(height: 40),
// // // //           const Center(child: _IllustrationMock()),
// // // //           const Spacer(),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // // }

// // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // // ILLUSTRATION
// // // // // ═══════════════════════════════════════════════════════════════════════════
// // // // class _IllustrationMock extends StatelessWidget {
// // // //   final bool compact;
// // // //   const _IllustrationMock({this.compact = false});

// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     final w = compact ? 120.0 : 220.0;
// // // //     final h = compact ? 130.0 : 200.0;
// // // //     final cardW = compact ? 90.0 : 160.0;
// // // //     final cardH = compact ? 110.0 : 180.0;
// // // //     final avatarSize = compact ? 32.0 : 52.0;
// // // //     final badgeSize = compact ? 32.0 : 52.0;

// // // //     return SizedBox(
// // // //       width: w,
// // // //       height: h,
// // // //       child: Stack(
// // // //         alignment: Alignment.center,
// // // //         children: [
// // // //           Positioned(
// // // //             bottom: 0,
// // // //             child: Container(
// // // //               width: cardW,
// // // //               height: cardH,
// // // //               decoration: BoxDecoration(
// // // //                 color: Colors.white,
// // // //                 borderRadius: BorderRadius.circular(compact ? 12 : 20),
// // // //                 boxShadow: [
// // // //                   BoxShadow(
// // // //                     color: AppColors.accentBlue.withOpacity(0.12),
// // // //                     blurRadius: 24,
// // // //                     offset: const Offset(0, 8),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //               child: Column(
// // // //                 mainAxisAlignment: MainAxisAlignment.center,
// // // //                 children: [
// // // //                   Row(
// // // //                     mainAxisAlignment: MainAxisAlignment.center,
// // // //                     children: List.generate(
// // // //                       3,
// // // //                       (i) => Container(
// // // //                         margin: const EdgeInsets.symmetric(horizontal: 3),
// // // //                         width: 5,
// // // //                         height: 5,
// // // //                         decoration: BoxDecoration(
// // // //                           shape: BoxShape.circle,
// // // //                           color: AppColors.accentBlue.withOpacity(
// // // //                             i == 0 ? 0.8 : 0.2,
// // // //                           ),
// // // //                         ),
// // // //                       ),
// // // //                     ),
// // // //                   ),
// // // //                   SizedBox(height: compact ? 8 : 16),
// // // //                   Container(
// // // //                     width: avatarSize,
// // // //                     height: avatarSize,
// // // //                     decoration: BoxDecoration(
// // // //                       shape: BoxShape.circle,
// // // //                       color: AppColors.bgItem,
// // // //                       border: Border.all(
// // // //                         color: AppColors.accentBlue.withOpacity(0.2),
// // // //                         width: 2,
// // // //                       ),
// // // //                     ),
// // // //                     child: Icon(
// // // //                       Icons.person_outline_rounded,
// // // //                       color: AppColors.accentBlue.withOpacity(0.5),
// // // //                       size: compact ? 18 : 28,
// // // //                     ),
// // // //                   ),
// // // //                   SizedBox(height: compact ? 8 : 14),
// // // //                   Container(
// // // //                     width: compact ? 52 : 90,
// // // //                     height: 6,
// // // //                     decoration: BoxDecoration(
// // // //                       color: AppColors.bgItem,
// // // //                       borderRadius: BorderRadius.circular(4),
// // // //                     ),
// // // //                   ),
// // // //                   const SizedBox(height: 5),
// // // //                   Container(
// // // //                     width: compact ? 36 : 60,
// // // //                     height: 6,
// // // //                     decoration: BoxDecoration(
// // // //                       color: AppColors.bgItem,
// // // //                       borderRadius: BorderRadius.circular(4),
// // // //                     ),
// // // //                   ),
// // // //                   SizedBox(height: compact ? 8 : 16),
// // // //                   Container(
// // // //                     width: compact ? 64 : 100,
// // // //                     height: 18,
// // // //                     decoration: BoxDecoration(
// // // //                       color: AppColors.bgItem,
// // // //                       borderRadius: BorderRadius.circular(9),
// // // //                     ),
// // // //                     child: Row(
// // // //                       children: [
// // // //                         const SizedBox(width: 6),
// // // //                         Container(
// // // //                           width: 8,
// // // //                           height: 8,
// // // //                           decoration: const BoxDecoration(
// // // //                             shape: BoxShape.circle,
// // // //                             color: Color(0xFF10B981),
// // // //                           ),
// // // //                         ),
// // // //                         const SizedBox(width: 4),
// // // //                         Container(
// // // //                           width: compact ? 30 : 52,
// // // //                           height: 5,
// // // //                           decoration: BoxDecoration(
// // // //                             gradient: AppColors.gradient,
// // // //                             borderRadius: BorderRadius.circular(3),
// // // //                           ),
// // // //                         ),
// // // //                       ],
// // // //                     ),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //             ),
// // // //           ),
// // // //           Positioned(
// // // //             top: 0,
// // // //             left: compact ? 12 : 30,
// // // //             child: Container(
// // // //               width: badgeSize,
// // // //               height: badgeSize,
// // // //               decoration: BoxDecoration(
// // // //                 gradient: AppColors.gradient,
// // // //                 borderRadius: BorderRadius.circular(compact ? 9 : 14),
// // // //                 boxShadow: [
// // // //                   BoxShadow(
// // // //                     color: AppColors.accentBlue.withOpacity(0.4),
// // // //                     blurRadius: 12,
// // // //                     offset: const Offset(0, 4),
// // // //                   ),
// // // //                 ],
// // // //               ),
// // // //               child: Icon(
// // // //                 Icons.verified_user_rounded,
// // // //                 color: Colors.white,
// // // //                 size: compact ? 16 : 26,
// // // //               ),
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // // }
// // import 'dart:convert';

// // import 'package:flutter/gestures.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:vertical_living/bloc/login_bloc.dart';
// // import 'package:vertical_living/models/user_role.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:vertical_living/utils/validators.dart';
// // import 'package:vertical_living/views/auth/registration_page.dart';
// // import 'package:vertical_living/views/auth/forgot_password_page.dart';

// // // ── FIX ──────────────────────────────────────────────────────────────────
// // // CommonLoginPage no longer navigates itself on a successful login (it used
// // // to push OrganizationDetailsPage / OrganizationDashboardPage directly via
// // // _goToDetails). That created two competing sources of navigation truth:
// // // this page's own Navigator.pushReplacement, and MyApp's `home:` swap based
// // // on _currentIsLoggedIn. Whichever fired second silently discarded the
// // // other's screen and its freshly-loaded data — which is what made the app
// // // look like it was "loading the old organization" after signing in.
// // //
// // // Now this page's only job on success is to call onLoginSuccess(role).
// // // MyApp owns loading the organization and deciding what screen comes next.
// // class CommonLoginPage extends StatelessWidget {
// //   final Future<void> Function(UserRole role) onLoginSuccess;

// //   const CommonLoginPage({Key? key, required this.onLoginSuccess})
// //     : super(key: key);

// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocProvider(
// //       create: (_) => LoginBloc(),
// //       child: _LoginView(onLoginSuccess: onLoginSuccess),
// //     );
// //   }
// // }

// // class _LoginView extends StatefulWidget {
// //   final Future<void> Function(UserRole role) onLoginSuccess;

// //   const _LoginView({Key? key, required this.onLoginSuccess}) : super(key: key);

// //   @override
// //   State<_LoginView> createState() => _LoginViewState();
// // }

// // class _LoginViewState extends State<_LoginView> {
// //   final _formKey = GlobalKey<FormState>();
// //   final _emailCtrl = TextEditingController();
// //   final _passCtrl = TextEditingController();
// //   bool _obscure = true;
// //   bool _rememberMe = false;

// //   @override
// //   void dispose() {
// //     _emailCtrl.dispose();
// //     _passCtrl.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final isWide = MediaQuery.of(context).size.width >= 700;
// //     return Scaffold(
// //       backgroundColor: AppColors.bgItem,
// //       body: BlocListener<LoginBloc, LoginState>(
// //         listener: (ctx, state) {
// //           if (state is LoginSuccess) {
// //             ToastHelper.showSuccess(state.message);
// //             // MyApp takes it from here: loads the org, decides the screen.
// //             widget.onLoginSuccess(state.role);
// //           } else if (state is LoginFailure) {
// //             ToastHelper.showError(state.error);
// //             context.read<LoginBloc>().add(LoginReset());
// //           }
// //         },
// //         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
// //       ),
// //     );
// //   }

// //   Widget _buildWideLayout(BuildContext context) {
// //     final size = MediaQuery.of(context).size;
// //     return Center(
// //       child: Container(
// //         width: size.width * 0.88,
// //         height: size.height * 0.82,
// //         decoration: BoxDecoration(
// //           color: Colors.white,
// //           borderRadius: BorderRadius.circular(28),
// //           boxShadow: [
// //             BoxShadow(
// //               color: AppColors.accentBlue.withOpacity(0.10),
// //               blurRadius: 48,
// //               offset: const Offset(0, 16),
// //             ),
// //           ],
// //         ),
// //         clipBehavior: Clip.hardEdge,
// //         child: Row(
// //           children: [
// //             Expanded(flex: 5, child: _LeftPanel()),
// //             Expanded(flex: 5, child: _buildFormPanel(context)),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ── Mobile layout using Stack for the overlap effect ──────────────────────
// //   Widget _buildMobileLayout(BuildContext context) {
// //     final size = MediaQuery.of(context).size;
// //     final r = ResponsiveHelper(context);
// //     final isSmallHeight = size.height < 650;
// //     final isVeryNarrow = size.width < 360;
// //     const overlapAmount = 24.0;

// //     return SingleChildScrollView(
// //       physics: const ClampingScrollPhysics(),
// //       child: Column(
// //         children: [
// //           Container(
// //             width: double.infinity,
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 begin: Alignment.topLeft,
// //                 end: Alignment.bottomRight,
// //                 colors: [
// //                   AppColors.bgItem,
// //                   AppColors.accentBlue.withOpacity(0.08),
// //                 ],
// //               ),
// //             ),
// //             padding: EdgeInsets.fromLTRB(
// //               isVeryNarrow ? 20 : 28,
// //               isSmallHeight ? 36 : 52,
// //               isVeryNarrow ? 20 : 28,
// //               isSmallHeight ? 20 + overlapAmount : 28 + overlapAmount,
// //             ),
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Row(
// //                   children: [
// //                     Container(
// //                       width: 36,
// //                       height: 36,
// //                       decoration: BoxDecoration(
// //                         gradient: AppColors.gradient,
// //                         borderRadius: BorderRadius.circular(10),
// //                       ),
// //                       child: const Icon(
// //                         Icons.apartment_rounded,
// //                         color: Colors.white,
// //                         size: 20,
// //                       ),
// //                     ),
// //                     const SizedBox(width: 10),
// //                     const Text(
// //                       'Vertical Living',
// //                       style: TextStyle(
// //                         fontSize: 16,
// //                         fontWeight: FontWeight.w700,
// //                         color: AppColors.textPrimary,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //                 SizedBox(height: isSmallHeight ? 14 : 20),
// //                 isVeryNarrow
// //                     ? _buildHeroText(r, isSmallHeight)
// //                     : Row(
// //                         crossAxisAlignment: CrossAxisAlignment.center,
// //                         children: [
// //                           Expanded(child: _buildHeroText(r, isSmallHeight)),
// //                           if (!isSmallHeight) ...[
// //                             const SizedBox(width: 12),
// //                             const _IllustrationMock(compact: true),
// //                           ],
// //                         ],
// //                       ),
// //               ],
// //             ),
// //           ),
// //           Transform.translate(
// //             offset: const Offset(0, -overlapAmount),
// //             child: Padding(
// //               padding: EdgeInsets.symmetric(horizontal: isVeryNarrow ? 12 : 20),
// //               child: Container(
// //                 decoration: BoxDecoration(
// //                   color: Colors.white,
// //                   borderRadius: BorderRadius.circular(24),
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: AppColors.accentBlue.withOpacity(0.10),
// //                       blurRadius: 28,
// //                       offset: const Offset(0, 8),
// //                     ),
// //                   ],
// //                 ),
// //                 padding: EdgeInsets.fromLTRB(
// //                   isVeryNarrow ? 16 : 24,
// //                   24,
// //                   isVeryNarrow ? 16 : 24,
// //                   24,
// //                 ),
// //                 child: _formContent(context, r, wide: false),
// //               ),
// //             ),
// //           ),
// //           const SizedBox(height: 32 - overlapAmount),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHeroText(ResponsiveHelper r, bool isSmallHeight) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           'Secure\nWorkspace\nAccess',
// //           style: TextStyle(
// //             fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
// //             fontWeight: FontWeight.w800,
// //             color: AppColors.textPrimary,
// //             height: 1.2,
// //           ),
// //         ),
// //         const SizedBox(height: 8),
// //         Text(
// //           'Manage projects, coordinate\nstaff and review approvals.',
// //           style: TextStyle(
// //             fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
// //             color: AppColors.textSecond,
// //             height: 1.5,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildFormPanel(BuildContext context) {
// //     final r = ResponsiveHelper(context);
// //     return Container(
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 48),
// //       child: Center(child: _formContent(context, r, wide: true)),
// //     );
// //   }

// //   Widget _formContent(
// //     BuildContext context,
// //     ResponsiveHelper r, {
// //     required bool wide,
// //   }) {
// //     return Form(
// //       key: _formKey,
// //       child: Column(
// //         mainAxisSize: MainAxisSize.min,
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             'Welcome back',
// //             style: TextStyle(
// //               fontSize: r.getFontSize(wide ? 28 : 22),
// //               fontWeight: FontWeight.w800,
// //               color: AppColors.textPrimary,
// //               height: 1.1,
// //             ),
// //           ),
// //           const SizedBox(height: 5),
// //           Text(
// //             'Please login to your account',
// //             style: TextStyle(
// //               fontSize: r.getFontSize(13),
// //               color: AppColors.textMuted,
// //             ),
// //           ),
// //           SizedBox(height: wide ? 34 : 20),

// //           _fieldLabel('Email Address', r),
// //           const SizedBox(height: 6),
// //           _buildField(
// //             controller: _emailCtrl,
// //             hint: 'name@company.com',
// //             icon: Icons.email_outlined,
// //             keyboardType: TextInputType.emailAddress,
// //             validator: Validators.validateEmail,
// //             r: r,
// //           ),
// //           SizedBox(height: wide ? 20 : 12),

// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               _fieldLabel('Password', r),
// //               GestureDetector(
// //                 onTap: () => Navigator.push(
// //                   context,
// //                   MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
// //                 ),
// //                 child: Text(
// //                   'Forgot Password?',
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(12),
// //                     fontWeight: FontWeight.w600,
// //                     color: AppColors.accentBlue,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 6),
// //           _buildField(
// //             controller: _passCtrl,
// //             hint: '••••••••',
// //             icon: Icons.lock_outline_rounded,
// //             obscure: _obscure,
// //             suffix: IconButton(
// //               icon: Icon(
// //                 _obscure
// //                     ? Icons.visibility_off_outlined
// //                     : Icons.visibility_outlined,
// //                 size: 18,
// //                 color: AppColors.textMuted,
// //               ),
// //               onPressed: () => setState(() => _obscure = !_obscure),
// //             ),
// //             validator: (v) =>
// //                 (v == null || v.isEmpty) ? 'Password is required' : null,
// //             r: r,
// //           ),
// //           const SizedBox(height: 12),

// //           GestureDetector(
// //             onTap: () => setState(() => _rememberMe = !_rememberMe),
// //             child: Row(
// //               children: [
// //                 AnimatedContainer(
// //                   duration: const Duration(milliseconds: 200),
// //                   width: 20,
// //                   height: 20,
// //                   decoration: BoxDecoration(
// //                     shape: BoxShape.circle,
// //                     border: Border.all(
// //                       color: _rememberMe
// //                           ? AppColors.accentBlue
// //                           : const Color(0xFFD1D5DB),
// //                       width: 2,
// //                     ),
// //                     color: _rememberMe
// //                         ? AppColors.accentBlue.withOpacity(0.12)
// //                         : Colors.transparent,
// //                   ),
// //                   child: _rememberMe
// //                       ? const Center(
// //                           child: Icon(
// //                             Icons.check,
// //                             size: 12,
// //                             color: AppColors.accentBlue,
// //                           ),
// //                         )
// //                       : null,
// //                 ),
// //                 const SizedBox(width: 8),
// //                 Text(
// //                   'Remember me',
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(13),
// //                     color: AppColors.textSecond,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           SizedBox(height: wide ? 32 : 20),

// //           BlocBuilder<LoginBloc, LoginState>(
// //             builder: (ctx, state) {
// //               final loading = state is LoginLoading;
// //               return GestureDetector(
// //                 onTap: loading
// //                     ? null
// //                     : () {
// //                         if (_formKey.currentState?.validate() == true) {
// //                           context.read<LoginBloc>().add(
// //                             LoginSubmitted(
// //                               email: _emailCtrl.text.trim(),
// //                               password: _passCtrl.text,
// //                             ),
// //                           );
// //                         }
// //                       },
// //                 child: Container(
// //                   width: double.infinity,
// //                   height: 50,
// //                   decoration: BoxDecoration(
// //                     gradient: loading ? null : AppColors.gradient,
// //                     color: loading ? AppColors.bgItem : null,
// //                     borderRadius: BorderRadius.circular(12),
// //                     boxShadow: loading
// //                         ? []
// //                         : [
// //                             BoxShadow(
// //                               color: AppColors.accentBlue.withOpacity(0.32),
// //                               blurRadius: 16,
// //                               offset: const Offset(0, 6),
// //                             ),
// //                           ],
// //                   ),
// //                   child: Center(
// //                     child: loading
// //                         ? const SizedBox(
// //                             width: 22,
// //                             height: 22,
// //                             child: CircularProgressIndicator(
// //                               color: AppColors.accentBlue,
// //                               strokeWidth: 2.5,
// //                             ),
// //                           )
// //                         : Row(
// //                             mainAxisSize: MainAxisSize.min,
// //                             children: [
// //                               Text(
// //                                 'Login to Workspace',
// //                                 style: TextStyle(
// //                                   fontSize: r.getFontSize(14),
// //                                   fontWeight: FontWeight.w700,
// //                                   color: Colors.white,
// //                                   letterSpacing: 0.3,
// //                                 ),
// //                               ),
// //                               const SizedBox(width: 8),
// //                               const Icon(
// //                                 Icons.arrow_forward_rounded,
// //                                 color: Colors.white,
// //                                 size: 17,
// //                               ),
// //                             ],
// //                           ),
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),

// //           SizedBox(height: wide ? 20 : 14),
// //           Center(
// //             child: RichText(
// //               textAlign: TextAlign.center,
// //               text: TextSpan(
// //                 text: "New user? ",
// //                 style: TextStyle(
// //                   fontSize: r.getFontSize(13),
// //                   color: AppColors.textMuted,
// //                 ),
// //                 children: [
// //                   TextSpan(
// //                     text: 'Create an account',
// //                     style: TextStyle(
// //                       fontSize: r.getFontSize(13),
// //                       fontWeight: FontWeight.w700,
// //                       color: AppColors.accentBlue,
// //                     ),
// //                     recognizer: TapGestureRecognizer()
// //                       ..onTap = () => Navigator.push(
// //                         context,
// //                         MaterialPageRoute(
// //                           builder: (_) => const RegisterOrgOwnerPage(),
// //                         ),
// //                       ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
// //     text,
// //     style: TextStyle(
// //       fontSize: r.getFontSize(13),
// //       fontWeight: FontWeight.w600,
// //       color: AppColors.textPrimary,
// //     ),
// //   );

// //   Widget _buildField({
// //     required TextEditingController controller,
// //     required String hint,
// //     required IconData icon,
// //     required ResponsiveHelper r,
// //     bool obscure = false,
// //     Widget? suffix,
// //     TextInputType? keyboardType,
// //     String? Function(String?)? validator,
// //   }) {
// //     return TextFormField(
// //       controller: controller,
// //       obscureText: obscure,
// //       keyboardType: keyboardType,
// //       validator: validator,
// //       style: TextStyle(
// //         fontSize: r.getFontSize(13),
// //         color: AppColors.textPrimary,
// //       ),
// //       decoration: InputDecoration(
// //         hintText: hint,
// //         hintStyle: TextStyle(
// //           fontSize: r.getFontSize(13),
// //           color: AppColors.textMuted,
// //         ),
// //         prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
// //         suffixIcon: suffix,
// //         filled: true,
// //         fillColor: AppColors.bgItem,
// //         contentPadding: const EdgeInsets.symmetric(
// //           horizontal: 14,
// //           vertical: 14,
// //         ),
// //         border: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: BorderSide.none,
// //         ),
// //         enabledBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: BorderSide(
// //             color: AppColors.borderColor.withOpacity(0.15),
// //             width: 1,
// //           ),
// //         ),
// //         focusedBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// //         ),
// //         errorBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// //         ),
// //         focusedErrorBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// //         ),
// //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
// //       ),
// //     );
// //   }
// // }

// // // ═══════════════════════════════════════════════════════════════════════════
// // // LEFT PANEL — wide layout only
// // // ═══════════════════════════════════════════════════════════════════════════
// // class _LeftPanel extends StatelessWidget {
// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// //         ),
// //       ),
// //       padding: const EdgeInsets.all(40),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Container(
// //                 width: 44,
// //                 height: 44,
// //                 decoration: BoxDecoration(
// //                   gradient: AppColors.gradient,
// //                   borderRadius: BorderRadius.circular(12),
// //                 ),
// //                 child: const Icon(
// //                   Icons.apartment_rounded,
// //                   color: Colors.white,
// //                   size: 24,
// //                 ),
// //               ),
// //               const SizedBox(width: 12),
// //               const Text(
// //                 'Vertical Living',
// //                 style: TextStyle(
// //                   fontSize: 18,
// //                   fontWeight: FontWeight.w700,
// //                   color: AppColors.textPrimary,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const Spacer(),
// //           const Text(
// //             'Secure Workspace\nAccess',
// //             style: TextStyle(
// //               fontSize: 30,
// //               fontWeight: FontWeight.w800,
// //               color: AppColors.textPrimary,
// //               height: 1.2,
// //             ),
// //           ),
// //           const SizedBox(height: 14),
// //           const Text(
// //             'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
// //             style: TextStyle(
// //               fontSize: 14,
// //               color: AppColors.textSecond,
// //               height: 1.6,
// //             ),
// //           ),
// //           const SizedBox(height: 40),
// //           const Center(child: _IllustrationMock()),
// //           const Spacer(),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ═══════════════════════════════════════════════════════════════════════════
// // // ILLUSTRATION
// // // ═══════════════════════════════════════════════════════════════════════════
// // class _IllustrationMock extends StatelessWidget {
// //   final bool compact;
// //   const _IllustrationMock({this.compact = false});

// //   @override
// //   Widget build(BuildContext context) {
// //     final w = compact ? 120.0 : 220.0;
// //     final h = compact ? 130.0 : 200.0;
// //     final cardW = compact ? 90.0 : 160.0;
// //     final cardH = compact ? 110.0 : 180.0;
// //     final avatarSize = compact ? 32.0 : 52.0;
// //     final badgeSize = compact ? 32.0 : 52.0;

// //     return SizedBox(
// //       width: w,
// //       height: h,
// //       child: Stack(
// //         alignment: Alignment.center,
// //         children: [
// //           Positioned(
// //             bottom: 0,
// //             child: Container(
// //               width: cardW,
// //               height: cardH,
// //               decoration: BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.circular(compact ? 12 : 20),
// //                 boxShadow: [
// //                   BoxShadow(
// //                     color: AppColors.accentBlue.withOpacity(0.12),
// //                     blurRadius: 24,
// //                     offset: const Offset(0, 8),
// //                   ),
// //                 ],
// //               ),
// //               child: Column(
// //                 mainAxisAlignment: MainAxisAlignment.center,
// //                 children: [
// //                   Row(
// //                     mainAxisAlignment: MainAxisAlignment.center,
// //                     children: List.generate(
// //                       3,
// //                       (i) => Container(
// //                         margin: const EdgeInsets.symmetric(horizontal: 3),
// //                         width: 5,
// //                         height: 5,
// //                         decoration: BoxDecoration(
// //                           shape: BoxShape.circle,
// //                           color: AppColors.accentBlue.withOpacity(
// //                             i == 0 ? 0.8 : 0.2,
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   SizedBox(height: compact ? 8 : 16),
// //                   Container(
// //                     width: avatarSize,
// //                     height: avatarSize,
// //                     decoration: BoxDecoration(
// //                       shape: BoxShape.circle,
// //                       color: AppColors.bgItem,
// //                       border: Border.all(
// //                         color: AppColors.accentBlue.withOpacity(0.2),
// //                         width: 2,
// //                       ),
// //                     ),
// //                     child: Icon(
// //                       Icons.person_outline_rounded,
// //                       color: AppColors.accentBlue.withOpacity(0.5),
// //                       size: compact ? 18 : 28,
// //                     ),
// //                   ),
// //                   SizedBox(height: compact ? 8 : 14),
// //                   Container(
// //                     width: compact ? 52 : 90,
// //                     height: 6,
// //                     decoration: BoxDecoration(
// //                       color: AppColors.bgItem,
// //                       borderRadius: BorderRadius.circular(4),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 5),
// //                   Container(
// //                     width: compact ? 36 : 60,
// //                     height: 6,
// //                     decoration: BoxDecoration(
// //                       color: AppColors.bgItem,
// //                       borderRadius: BorderRadius.circular(4),
// //                     ),
// //                   ),
// //                   SizedBox(height: compact ? 8 : 16),
// //                   Container(
// //                     width: compact ? 64 : 100,
// //                     height: 18,
// //                     decoration: BoxDecoration(
// //                       color: AppColors.bgItem,
// //                       borderRadius: BorderRadius.circular(9),
// //                     ),
// //                     child: Row(
// //                       children: [
// //                         const SizedBox(width: 6),
// //                         Container(
// //                           width: 8,
// //                           height: 8,
// //                           decoration: const BoxDecoration(
// //                             shape: BoxShape.circle,
// //                             color: Color(0xFF10B981),
// //                           ),
// //                         ),
// //                         const SizedBox(width: 4),
// //                         Container(
// //                           width: compact ? 30 : 52,
// //                           height: 5,
// //                           decoration: BoxDecoration(
// //                             gradient: AppColors.gradient,
// //                             borderRadius: BorderRadius.circular(3),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           Positioned(
// //             top: 0,
// //             left: compact ? 12 : 30,
// //             child: Container(
// //               width: badgeSize,
// //               height: badgeSize,
// //               decoration: BoxDecoration(
// //                 gradient: AppColors.gradient,
// //                 borderRadius: BorderRadius.circular(compact ? 9 : 14),
// //                 boxShadow: [
// //                   BoxShadow(
// //                     color: AppColors.accentBlue.withOpacity(0.4),
// //                     blurRadius: 12,
// //                     offset: const Offset(0, 4),
// //                   ),
// //                 ],
// //               ),
// //               child: Icon(
// //                 Icons.verified_user_rounded,
// //                 color: Colors.white,
// //                 size: compact ? 16 : 26,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'dart:convert';

// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:vertical_living/bloc/login_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_event.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/SessionpermissionService.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/validators.dart';
// import 'package:vertical_living/views/auth/registration_page.dart';
// import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// import 'package:vertical_living/views/auth/forgot_password_page.dart';
// import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// class CommonLoginPage extends StatelessWidget {
//   const CommonLoginPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
//   }
// }

// class _LoginView extends StatefulWidget {
//   const _LoginView({Key? key}) : super(key: key);

//   @override
//   State<_LoginView> createState() => _LoginViewState();
// }

// class _LoginViewState extends State<_LoginView> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailCtrl = TextEditingController();
//   final _passCtrl = TextEditingController();
//   bool _obscure = true;
//   bool _rememberMe = false;

//   @override
//   void dispose() {
//     _emailCtrl.dispose();
//     _passCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _goToDetails(BuildContext context, UserRole role) async {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       ),
//     );
//     try {
//       // Load the logged-in user's own module permissions BEFORE navigating
//       // anywhere — the drawer needs this ready on its very first build.

//       final bloc = context.read<OrganizationBloc>();
//       bloc.add(LoadOrganizations());
//       final orgState = await bloc.stream.firstWhere(
//         (s) => s is OrganizationLoaded || s is OrganizationError,
//       );
//       if (!context.mounted) return;
//       Navigator.pop(context);
//       if (orgState is OrganizationLoaded && orgState.organizations.isNotEmpty) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (_) => BlocProvider.value(
//               value: bloc,
//               child: OrganizationDetailsPage(
//                 organization: orgState.organizations.first,
//                 userRole: role,
//               ),
//             ),
//           ),
//         );
//       } else {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (_) => OrganizationDashboardPage(userRole: role),
//           ),
//         );
//       }
//     } catch (e) {
//       if (context.mounted) {
//         Navigator.pop(context);
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (_) => OrganizationDashboardPage(userRole: role),
//           ),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isWide = MediaQuery.of(context).size.width >= 700;
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       body: BlocListener<LoginBloc, LoginState>(
//         listener: (ctx, state) {
//           if (state is LoginSuccess) {
//             ToastHelper.showSuccess(state.message);
//             _goToDetails(context, state.role);
//           } else if (state is LoginFailure) {
//             ToastHelper.showError(state.error);
//             context.read<LoginBloc>().add(LoginReset());
//           }
//         },
//         child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
//       ),
//     );
//   }

//   Widget _buildWideLayout(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     return Center(
//       child: Container(
//         width: size.width * 0.88,
//         height: size.height * 0.82,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(28),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.accentBlue.withOpacity(0.10),
//               blurRadius: 48,
//               offset: const Offset(0, 16),
//             ),
//           ],
//         ),
//         clipBehavior: Clip.hardEdge,
//         child: Row(
//           children: [
//             Expanded(flex: 5, child: _LeftPanel()),
//             Expanded(flex: 5, child: _buildFormPanel(context)),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Mobile layout using Stack for the overlap effect ──────────────────────
//   Widget _buildMobileLayout(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final r = ResponsiveHelper(context);
//     final isSmallHeight = size.height < 650;
//     final isVeryNarrow = size.width < 360;
//     // How tall the hero banner is (content-driven, no fixed constraint)
//     // The overlap amount
//     const overlapAmount = 24.0;

//     return SingleChildScrollView(
//       physics: const ClampingScrollPhysics(),
//       child: Column(
//         children: [
//           // Hero banner — no fixed min/max height, purely content-driven
//           Container(
//             width: double.infinity,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   AppColors.bgItem,
//                   AppColors.accentBlue.withOpacity(0.08),
//                 ],
//               ),
//             ),
//             padding: EdgeInsets.fromLTRB(
//               isVeryNarrow ? 20 : 28,
//               isSmallHeight ? 36 : 52,
//               isVeryNarrow ? 20 : 28,
//               // Extra bottom padding = overlap amount so the card peeks over
//               isSmallHeight ? 20 + overlapAmount : 28 + overlapAmount,
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Logo row
//                 Row(
//                   children: [
//                     Container(
//                       width: 36,
//                       height: 36,
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: const Icon(
//                         Icons.apartment_rounded,
//                         color: Colors.white,
//                         size: 20,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     const Text(
//                       'Vertical Living',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: isSmallHeight ? 14 : 20),
//                 // Headline row
//                 isVeryNarrow
//                     ? _buildHeroText(r, isSmallHeight)
//                     : Row(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Expanded(child: _buildHeroText(r, isSmallHeight)),
//                           if (!isSmallHeight) ...[
//                             const SizedBox(width: 12),
//                             const _IllustrationMock(compact: true),
//                           ],
//                         ],
//                       ),
//               ],
//             ),
//           ),

//           // Form card — uses negative Transform.translate which is fine for
//           // visual overlap; the scroll extent is determined by the Column,
//           // so we compensate with a negative SizedBox height trick:
//           // We achieve the overlap by wrapping in a Transform and offsetting
//           // the subsequent SizedBox to reclaim the space.
//           Transform.translate(
//             offset: const Offset(0, -overlapAmount),
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: isVeryNarrow ? 12 : 20),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(24),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.accentBlue.withOpacity(0.10),
//                       blurRadius: 28,
//                       offset: const Offset(0, 8),
//                     ),
//                   ],
//                 ),
//                 padding: EdgeInsets.fromLTRB(
//                   isVeryNarrow ? 16 : 24,
//                   24,
//                   isVeryNarrow ? 16 : 24,
//                   24,
//                 ),
//                 child: _formContent(context, r, wide: false),
//               ),
//             ),
//           ),
//           // Compensate for the translate so total scroll height is correct
//           const SizedBox(height: 32 - overlapAmount),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeroText(ResponsiveHelper r, bool isSmallHeight) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Secure\nWorkspace\nAccess',
//           style: TextStyle(
//             fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
//             fontWeight: FontWeight.w800,
//             color: AppColors.textPrimary,
//             height: 1.2,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           'Manage projects, coordinate\nstaff and review approvals.',
//           style: TextStyle(
//             fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
//             color: AppColors.textSecond,
//             height: 1.5,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildFormPanel(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 48),
//       child: Center(child: _formContent(context, r, wide: true)),
//     );
//   }

//   Widget _formContent(
//     BuildContext context,
//     ResponsiveHelper r, {
//     required bool wide,
//   }) {
//     return Form(
//       key: _formKey,
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Welcome back',
//             style: TextStyle(
//               fontSize: r.getFontSize(wide ? 28 : 22),
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//               height: 1.1,
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             'Please login to your account',
//             style: TextStyle(
//               fontSize: r.getFontSize(13),
//               color: AppColors.textMuted,
//             ),
//           ),
//           SizedBox(height: wide ? 34 : 20),

//           _fieldLabel('Email Address', r),
//           const SizedBox(height: 6),
//           _buildField(
//             controller: _emailCtrl,
//             hint: 'name@company.com',
//             icon: Icons.email_outlined,
//             keyboardType: TextInputType.emailAddress,
//             validator: Validators.validateEmail,
//             r: r,
//           ),
//           SizedBox(height: wide ? 20 : 12),

//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _fieldLabel('Password', r),
//               GestureDetector(
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
//                 ),
//                 child: Text(
//                   'Forgot Password?',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(12),
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.accentBlue,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           _buildField(
//             controller: _passCtrl,
//             hint: '••••••••',
//             icon: Icons.lock_outline_rounded,
//             obscure: _obscure,
//             suffix: IconButton(
//               icon: Icon(
//                 _obscure
//                     ? Icons.visibility_off_outlined
//                     : Icons.visibility_outlined,
//                 size: 18,
//                 color: AppColors.textMuted,
//               ),
//               onPressed: () => setState(() => _obscure = !_obscure),
//             ),
//             validator: (v) =>
//                 (v == null || v.isEmpty) ? 'Password is required' : null,
//             r: r,
//           ),
//           const SizedBox(height: 12),

//           // Remember me
//           GestureDetector(
//             onTap: () => setState(() => _rememberMe = !_rememberMe),
//             child: Row(
//               children: [
//                 AnimatedContainer(
//                   duration: const Duration(milliseconds: 200),
//                   width: 20,
//                   height: 20,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     border: Border.all(
//                       color: _rememberMe
//                           ? AppColors.accentBlue
//                           : const Color(0xFFD1D5DB),
//                       width: 2,
//                     ),
//                     color: _rememberMe
//                         ? AppColors.accentBlue.withOpacity(0.12)
//                         : Colors.transparent,
//                   ),
//                   child: _rememberMe
//                       ? const Center(
//                           child: Icon(
//                             Icons.check,
//                             size: 12,
//                             color: AppColors.accentBlue,
//                           ),
//                         )
//                       : null,
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Remember me',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(13),
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           SizedBox(height: wide ? 32 : 20),

//           BlocBuilder<LoginBloc, LoginState>(
//             builder: (ctx, state) {
//               final loading = state is LoginLoading;
//               return GestureDetector(
//                 onTap: loading
//                     ? null
//                     : () {
//                         if (_formKey.currentState?.validate() == true) {
//                           context.read<LoginBloc>().add(
//                             LoginSubmitted(
//                               email: _emailCtrl.text.trim(),
//                               password: _passCtrl.text,
//                             ),
//                           );
//                         }
//                       },
//                 child: Container(
//                   width: double.infinity,
//                   height: 50,
//                   decoration: BoxDecoration(
//                     gradient: loading ? null : AppColors.gradient,
//                     color: loading ? AppColors.bgItem : null,
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: loading
//                         ? []
//                         : [
//                             BoxShadow(
//                               color: AppColors.accentBlue.withOpacity(0.32),
//                               blurRadius: 16,
//                               offset: const Offset(0, 6),
//                             ),
//                           ],
//                   ),
//                   child: Center(
//                     child: loading
//                         ? const SizedBox(
//                             width: 22,
//                             height: 22,
//                             child: CircularProgressIndicator(
//                               color: AppColors.accentBlue,
//                               strokeWidth: 2.5,
//                             ),
//                           )
//                         : Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Text(
//                                 'Login to Workspace',
//                                 style: TextStyle(
//                                   fontSize: r.getFontSize(14),
//                                   fontWeight: FontWeight.w700,
//                                   color: Colors.white,
//                                   letterSpacing: 0.3,
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               const Icon(
//                                 Icons.arrow_forward_rounded,
//                                 color: Colors.white,
//                                 size: 17,
//                               ),
//                             ],
//                           ),
//                   ),
//                 ),
//               );
//             },
//           ),

//           SizedBox(height: wide ? 20 : 14),
//           Center(
//             child: RichText(
//               textAlign: TextAlign.center,
//               text: TextSpan(
//                 text: "New user? ",
//                 style: TextStyle(
//                   fontSize: r.getFontSize(13),
//                   color: AppColors.textMuted,
//                 ),
//                 children: [
//                   TextSpan(
//                     text: 'Create an account',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(13),
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.accentBlue,
//                     ),
//                     recognizer: TapGestureRecognizer()
//                       ..onTap = () => Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => const RegisterOrgOwnerPage(),
//                         ),
//                       ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
//     text,
//     style: TextStyle(
//       fontSize: r.getFontSize(13),
//       fontWeight: FontWeight.w600,
//       color: AppColors.textPrimary,
//     ),
//   );

//   Widget _buildField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     required ResponsiveHelper r,
//     bool obscure = false,
//     Widget? suffix,
//     TextInputType? keyboardType,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscure,
//       keyboardType: keyboardType,
//       validator: validator,
//       style: TextStyle(
//         fontSize: r.getFontSize(13),
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: TextStyle(
//           fontSize: r.getFontSize(13),
//           color: AppColors.textMuted,
//         ),
//         prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
//         suffixIcon: suffix,
//         filled: true,
//         fillColor: AppColors.bgItem,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 14,
//           vertical: 14,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(
//             color: AppColors.borderColor.withOpacity(0.15),
//             width: 1,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
//         ),
//         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
//       ),
//     );
//   }
// }

// // ═══════════════════════════════════════════════════════════════════════════
// // LEFT PANEL — wide layout only
// // ═══════════════════════════════════════════════════════════════════════════
// class _LeftPanel extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
//         ),
//       ),
//       padding: const EdgeInsets.all(40),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 44,
//                 height: 44,
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Icon(
//                   Icons.apartment_rounded,
//                   color: Colors.white,
//                   size: 24,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               const Text(
//                 'Vertical Living',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           const Spacer(),
//           const Text(
//             'Secure Workspace\nAccess',
//             style: TextStyle(
//               fontSize: 30,
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//               height: 1.2,
//             ),
//           ),
//           const SizedBox(height: 14),
//           const Text(
//             'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
//             style: TextStyle(
//               fontSize: 14,
//               color: AppColors.textSecond,
//               height: 1.6,
//             ),
//           ),
//           const SizedBox(height: 40),
//           const Center(child: _IllustrationMock()),
//           const Spacer(),
//         ],
//       ),
//     );
//   }
// }

// // ═══════════════════════════════════════════════════════════════════════════
// // ILLUSTRATION
// // ═══════════════════════════════════════════════════════════════════════════
// class _IllustrationMock extends StatelessWidget {
//   final bool compact;
//   const _IllustrationMock({this.compact = false});

//   @override
//   Widget build(BuildContext context) {
//     final w = compact ? 120.0 : 220.0;
//     final h = compact ? 130.0 : 200.0;
//     final cardW = compact ? 90.0 : 160.0;
//     final cardH = compact ? 110.0 : 180.0;
//     final avatarSize = compact ? 32.0 : 52.0;
//     final badgeSize = compact ? 32.0 : 52.0;

//     return SizedBox(
//       width: w,
//       height: h,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Positioned(
//             bottom: 0,
//             child: Container(
//               width: cardW,
//               height: cardH,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(compact ? 12 : 20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.accentBlue.withOpacity(0.12),
//                     blurRadius: 24,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: List.generate(
//                       3,
//                       (i) => Container(
//                         margin: const EdgeInsets.symmetric(horizontal: 3),
//                         width: 5,
//                         height: 5,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: AppColors.accentBlue.withOpacity(
//                             i == 0 ? 0.8 : 0.2,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: compact ? 8 : 16),
//                   Container(
//                     width: avatarSize,
//                     height: avatarSize,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: AppColors.bgItem,
//                       border: Border.all(
//                         color: AppColors.accentBlue.withOpacity(0.2),
//                         width: 2,
//                       ),
//                     ),
//                     child: Icon(
//                       Icons.person_outline_rounded,
//                       color: AppColors.accentBlue.withOpacity(0.5),
//                       size: compact ? 18 : 28,
//                     ),
//                   ),
//                   SizedBox(height: compact ? 8 : 14),
//                   Container(
//                     width: compact ? 52 : 90,
//                     height: 6,
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                   ),
//                   const SizedBox(height: 5),
//                   Container(
//                     width: compact ? 36 : 60,
//                     height: 6,
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                   ),
//                   SizedBox(height: compact ? 8 : 16),
//                   Container(
//                     width: compact ? 64 : 100,
//                     height: 18,
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(9),
//                     ),
//                     child: Row(
//                       children: [
//                         const SizedBox(width: 6),
//                         Container(
//                           width: 8,
//                           height: 8,
//                           decoration: const BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: Color(0xFF10B981),
//                           ),
//                         ),
//                         const SizedBox(width: 4),
//                         Container(
//                           width: compact ? 30 : 52,
//                           height: 5,
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(3),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Positioned(
//             top: 0,
//             left: compact ? 12 : 30,
//             child: Container(
//               width: badgeSize,
//               height: badgeSize,
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(compact ? 9 : 14),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.accentBlue.withOpacity(0.4),
//                     blurRadius: 12,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Icon(
//                 Icons.verified_user_rounded,
//                 color: Colors.white,
//                 size: compact ? 16 : 26,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/authscope.dart';
import 'package:vertical_living/bloc/login_bloc.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/validators.dart';
import 'package:vertical_living/views/auth/registration_page.dart';
import 'package:vertical_living/views/auth/forgot_password_page.dart';

// ── FIX ──────────────────────────────────────────────────────────────────
// No longer needs onLoginSuccess passed through its constructor — it
// reaches MyApp via AuthScope.of(context).loginSuccess(role) instead, so
// `const CommonLoginPage()` (no args) still works everywhere it's already
// constructed in the codebase.
class CommonLoginPage extends StatelessWidget {
  const CommonLoginPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => LoginBloc(), child: const _LoginView());
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView({Key? key}) : super(key: key);

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      body: BlocListener<LoginBloc, LoginState>(
        listener: (ctx, state) {
          if (state is! LoginLoading && _isSubmitting) {
            if (mounted) setState(() => _isSubmitting = false);
          }
          if (state is LoginSuccess) {
            ToastHelper.showSuccess(state.message);
            // MyApp takes it from here via AuthScope.
            AuthScope.of(context).loginSuccess(state.role);
          } else if (state is LoginFailure) {
            ToastHelper.showError(state.error);
            context.read<LoginBloc>().add(LoginReset());
          }
        },
        child: isWide ? _buildWideLayout(context) : _buildMobileLayout(context),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Center(
      child: Container(
        width: size.width * 0.88,
        height: size.height * 0.82,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.10),
              blurRadius: 48,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Row(
          children: [
            Expanded(flex: 5, child: _LeftPanel()),
            Expanded(flex: 5, child: _buildFormPanel(context)),
          ],
        ),
      ),
    );
  }

  // ── Mobile layout using Stack for the overlap effect ──────────────────────
  Widget _buildMobileLayout(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final r = ResponsiveHelper(context);
    final isSmallHeight = size.height < 650;
    final isVeryNarrow = size.width < 360;
    const overlapAmount = 24.0;

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.bgItem,
                  AppColors.accentBlue.withOpacity(0.08),
                ],
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              isVeryNarrow ? 20 : 28,
              isSmallHeight ? 36 : 52,
              isVeryNarrow ? 20 : 28,
              isSmallHeight ? 20 + overlapAmount : 28 + overlapAmount,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.apartment_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Vertical Living',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isSmallHeight ? 14 : 20),
                isVeryNarrow
                    ? _buildHeroText(r, isSmallHeight)
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: _buildHeroText(r, isSmallHeight)),
                          if (!isSmallHeight) ...[
                            const SizedBox(width: 12),
                            const _IllustrationMock(compact: true),
                          ],
                        ],
                      ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -overlapAmount),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isVeryNarrow ? 12 : 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.10),
                      blurRadius: 28,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(
                  isVeryNarrow ? 16 : 24,
                  24,
                  isVeryNarrow ? 16 : 24,
                  24,
                ),
                child: _formContent(context, r, wide: false),
              ),
            ),
          ),
          const SizedBox(height: 32 - overlapAmount),
        ],
      ),
    );
  }

  Widget _buildHeroText(ResponsiveHelper r, bool isSmallHeight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Secure\nWorkspace\nAccess',
          style: TextStyle(
            fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Manage projects, coordinate\nstaff and review approvals.',
          style: TextStyle(
            fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
            color: AppColors.textSecond,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildFormPanel(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Center(child: _formContent(context, r, wide: true)),
    );
  }

  Widget _formContent(
    BuildContext context,
    ResponsiveHelper r, {
    required bool wide,
  }) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back',
            style: TextStyle(
              fontSize: r.getFontSize(wide ? 28 : 22),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Please login to your account',
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textMuted,
            ),
          ),
          SizedBox(height: wide ? 34 : 20),

          _fieldLabel('Email Address', r),
          const SizedBox(height: 6),
          _buildField(
            controller: _emailCtrl,
            hint: 'name@company.com',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
            r: r,
          ),
          SizedBox(height: wide ? 20 : 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _fieldLabel('Password', r),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
                ),
                child: Text(
                  'Forgot Password?',
                  style: TextStyle(
                    fontSize: r.getFontSize(12),
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildField(
            controller: _passCtrl,
            hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: _obscure,
            suffix: IconButton(
              icon: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18,
                color: AppColors.textMuted,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Password is required' : null,
            r: r,
          ),
          const SizedBox(height: 12),

          GestureDetector(
            onTap: () => setState(() => _rememberMe = !_rememberMe),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _rememberMe
                          ? AppColors.accentBlue
                          : const Color(0xFFD1D5DB),
                      width: 2,
                    ),
                    color: _rememberMe
                        ? AppColors.accentBlue.withOpacity(0.12)
                        : Colors.transparent,
                  ),
                  child: _rememberMe
                      ? const Center(
                          child: Icon(
                            Icons.check,
                            size: 12,
                            color: AppColors.accentBlue,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Text(
                  'Remember me',
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
                    color: AppColors.textSecond,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: wide ? 32 : 20),

          BlocBuilder<LoginBloc, LoginState>(
            builder: (ctx, state) {
              final loading = state is LoginLoading || _isSubmitting;
              return GestureDetector(
                onTap: loading
                    ? null
                    : () {
                        if (_isSubmitting) return;
                        if (_formKey.currentState?.validate() == true) {
                          setState(() => _isSubmitting = true);
                          context.read<LoginBloc>().add(
                            LoginSubmitted(
                              email: _emailCtrl.text.trim(),
                              password: _passCtrl.text,
                            ),
                          );
                        }
                      },
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: loading ? null : AppColors.gradient,
                    color: loading ? AppColors.bgItem : null,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: loading
                        ? []
                        : [
                            BoxShadow(
                              color: AppColors.accentBlue.withOpacity(0.32),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                  ),
                  child: Center(
                    child: loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: AppColors.accentBlue,
                              strokeWidth: 2,
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Login to Workspace',
                                style: TextStyle(
                                  fontSize: r.getFontSize(14),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: 17,
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),

          SizedBox(height: wide ? 20 : 14),
          Center(
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: "New user? ",
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  color: AppColors.textMuted,
                ),
                children: [
                  TextSpan(
                    text: 'Create an account',
                    style: TextStyle(
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentBlue,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterOrgOwnerPage(),
                        ),
                      ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
    text,
    style: TextStyle(
      fontSize: r.getFontSize(13),
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
  );

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required ResponsiveHelper r,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: r.getFontSize(13),
          color: AppColors.textMuted,
        ),
        prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.borderColor.withOpacity(0.15),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// LEFT PANEL — wide layout only
// ═══════════════════════════════════════════════════════════════════════════
class _LeftPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
        ),
      ),
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Vertical Living',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Spacer(),
          const Text(
            'Secure Workspace\nAccess',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Sign in to manage your projects,\ncoordinate staff tasks, and review\nclient approvals.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecond,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 40),
          const Center(child: _IllustrationMock()),
          const Spacer(),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ILLUSTRATION
// ═══════════════════════════════════════════════════════════════════════════
class _IllustrationMock extends StatelessWidget {
  final bool compact;
  const _IllustrationMock({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final w = compact ? 120.0 : 220.0;
    final h = compact ? 130.0 : 200.0;
    final cardW = compact ? 90.0 : 160.0;
    final cardH = compact ? 110.0 : 180.0;
    final avatarSize = compact ? 32.0 : 52.0;
    final badgeSize = compact ? 32.0 : 52.0;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: cardW,
              height: cardH,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(compact ? 12 : 20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accentBlue.withOpacity(
                            i == 0 ? 0.8 : 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 16),
                  Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.bgItem,
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.accentBlue.withOpacity(0.5),
                      size: compact ? 18 : 28,
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 14),
                  Container(
                    width: compact ? 52 : 90,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: compact ? 36 : 60,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 16),
                  Container(
                    width: compact ? 64 : 100,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 6),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: compact ? 30 : 52,
                          height: 5,
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: compact ? 12 : 30,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(compact ? 9 : 14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.verified_user_rounded,
                color: Colors.white,
                size: compact ? 16 : 26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
