// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:vertical_living/views/auth/forgot_password_page.dart';

// import 'package:vertical_living/bloc/login_bloc.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/validators.dart';
// import 'package:vertical_living/views/dashboard/organization_dashboard.dart';

// class AdminLoginPage extends StatelessWidget {
//   // ── userRole kept for UI theming (colors, labels, icons) only ──
//   // It is NOT passed to the API anymore.
//   final UserRole userRole;

//   const AdminLoginPage({Key? key, required this.userRole}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => LoginBloc(),
//       child: AdminLoginView(userRole: userRole),
//     );
//   }
// }

// class AdminLoginView extends StatefulWidget {
//   final UserRole userRole;

//   const AdminLoginView({Key? key, required this.userRole}) : super(key: key);

//   @override
//   State<AdminLoginView> createState() => _AdminLoginViewState();
// }

// class _AdminLoginViewState extends State<AdminLoginView>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();

//   bool _obscurePassword = true;

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();

//     // ── setRole() removed: role is no longer set on the bloc ──

//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
//     );

//     _slideAnimation =
//         Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
//           CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//         );

//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFE8F0FE),
//       appBar: _buildAppBar(responsive),
//       body: SafeArea(
//         child: BlocListener<LoginBloc, LoginState>(
//           listener: (context, state) {
//             if (state is LoginSuccess) {
//               ToastHelper.showSuccess(state.message);
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => OrganizationDashboardPage(
//                     // ── Role now comes from the API response via state ──
//                     userRole: state.role,
//                   ),
//                 ),
//               );
//             } else if (state is LoginFailure) {
//               ToastHelper.showError(state.error);
//               context.read<LoginBloc>().add(LoginReset());
//             }
//           },
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               return Center(
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.symmetric(
//                     horizontal:
//                         responsive.getHorizontalPadding().horizontal / 2,
//                     vertical: responsive.getVerticalPadding().vertical / 2,
//                   ),
//                   child: FadeTransition(
//                     opacity: _fadeAnimation,
//                     child: SlideTransition(
//                       position: _slideAnimation,
//                       child: _buildLoginCard(context, responsive),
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

//   AppBar _buildAppBar(ResponsiveHelper responsive) {
//     return AppBar(
//       backgroundColor: Colors.white,
//       elevation: 1,
//       leading: IconButton(
//         icon: Icon(
//           Icons.arrow_back,
//           color: const Color(0xFF374151),
//           size: responsive.getIconSize(24),
//         ),
//         onPressed: () => Navigator.pop(context),
//       ),
//       title: Row(
//         children: [
//           Container(
//             width: responsive.getIconContainerSize(32),
//             height: responsive.getIconContainerSize(32),
//             decoration: BoxDecoration(
//               color: _getRoleColor(widget.userRole),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(
//               widget.userRole.icon,
//               color: Colors.white,
//               size: responsive.getIconSize(20),
//             ),
//           ),
//           SizedBox(width: responsive.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _getRoleFullName(widget.userRole),
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//                 Text(
//                   'Vertical living',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(12),
//                     color: const Color(0xFF6B7280),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLoginCard(BuildContext context, ResponsiveHelper responsive) {
//     return Container(
//       constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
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
//             _buildEmailField(responsive),
//             SizedBox(height: responsive.getSpacing(20)),
//             _buildPasswordField(responsive),
//             SizedBox(height: responsive.getSpacing(16)),
//             _buildForgotPasswordLink(responsive),
//             SizedBox(height: responsive.getSpacing(30)),
//             _buildSignInButton(context, responsive),
//             SizedBox(height: responsive.getSpacing(24)),
//             _buildSignUpLink(responsive),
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
//             color: _getRoleColor(widget.userRole),
//             borderRadius: BorderRadius.circular(responsive.getSpacing(20)),
//           ),
//           child: Icon(
//             widget.userRole.icon,
//             color: Colors.white,
//             size: responsive.getIconSize(40),
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(20)),
//         Text(
//           _getRoleFullName(widget.userRole),
//           style: TextStyle(
//             fontSize: responsive.getFontSize(28),
//             fontWeight: FontWeight.bold,
//             color: const Color(0xFF1E293B),
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         Text(
//           'Sign in to access your organization dashboard',
//           style: TextStyle(
//             fontSize: responsive.getFontSize(14),
//             color: const Color(0xFF64748B),
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   Widget _buildEmailField(ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Email Address',
//           style: TextStyle(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.w600,
//             color: const Color(0xFF374151),
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         TextFormField(
//           controller: _emailController,
//           keyboardType: TextInputType.emailAddress,
//           style: TextStyle(fontSize: responsive.getFontSize(14)),
//           validator: Validators.validateEmail,
//           decoration: InputDecoration(
//             hintText: 'testuser@example.com',
//             hintStyle: TextStyle(
//               color: const Color(0xFF9CA3AF),
//               fontSize: responsive.getFontSize(14),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF9FAFB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(
//                 color: _getRoleColor(widget.userRole),
//                 width: 2,
//               ),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Colors.red),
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
//         Text(
//           'Password',
//           style: TextStyle(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.w600,
//             color: const Color(0xFF374151),
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         TextFormField(
//           controller: _passwordController,
//           obscureText: _obscurePassword,
//           style: TextStyle(fontSize: responsive.getFontSize(14)),
//           validator: (value) =>
//               (value == null || value.isEmpty) ? 'Password is required' : null,
//           decoration: InputDecoration(
//             hintText: '••••••••••',
//             hintStyle: TextStyle(
//               color: const Color(0xFF9CA3AF),
//               fontSize: responsive.getFontSize(14),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF9FAFB),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(
//                 color: _getRoleColor(widget.userRole),
//                 width: 2,
//               ),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Colors.red),
//             ),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: responsive.getSpacing(20),
//               vertical: responsive.getSpacing(16),
//             ),
//             suffixIcon: IconButton(
//               icon: Icon(
//                 _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                 color: const Color(0xFF9CA3AF),
//                 size: responsive.getIconSize(20),
//               ),
//               onPressed: () =>
//                   setState(() => _obscurePassword = !_obscurePassword),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildForgotPasswordLink(ResponsiveHelper responsive) {
//     return Align(
//       alignment: Alignment.centerRight,
//       child: GestureDetector(
//         onTap: () => Navigator.push(
//           context,
//           MaterialPageRoute(
//             // ── No role argument needed anymore ──
//             builder: (_) => const ForgotPasswordPage(),
//           ),
//         ),
//         child: Text(
//           'Forgot Password?',
//           style: TextStyle(
//             fontSize: responsive.getFontSize(14),
//             fontWeight: FontWeight.w600,
//             color: _getRoleColor(widget.userRole),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSignInButton(BuildContext context, ResponsiveHelper responsive) {
//     return BlocBuilder<LoginBloc, LoginState>(
//       builder: (context, state) {
//         final isLoading = state is LoginLoading;

//         return SizedBox(
//           width: double.infinity,
//           height: responsive.getButtonHeight(),
//           child: ElevatedButton(
//             onPressed: isLoading
//                 ? null
//                 : () {
//                     if (_formKey.currentState?.validate() ?? false) {
//                       context.read<LoginBloc>().add(
//                         LoginSubmitted(
//                           email: _emailController.text.trim(),
//                           password: _passwordController.text,
//                           // ── role removed from event ──
//                         ),
//                       );
//                     }
//                   },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: _getRoleColor(widget.userRole),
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
//                         Icons.login,
//                         color: Colors.white,
//                         size: responsive.getIconSize(20),
//                       ),
//                       SizedBox(width: responsive.getSpacing(8)),
//                       Text(
//                         'Sign In',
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

//   Widget _buildSignUpLink(ResponsiveHelper responsive) {
//     return Container(
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF3F4F6),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: Center(
//         child: RichText(
//           textAlign: TextAlign.center,
//           text: TextSpan(
//             text: "Don't have an account? ",
//             style: TextStyle(
//               fontSize: responsive.getFontSize(13),
//               color: const Color(0xFF6B7280),
//               height: 1.5,
//             ),
//             children: [
//               TextSpan(
//                 text: widget.userRole == UserRole.owner
//                     ? 'Contact system administrator\nfor account setup'
//                     : 'Contact your organization\nadmin for an invitation',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(13),
//                   fontWeight: FontWeight.w600,
//                   color: _getRoleColor(widget.userRole),
//                   height: 1.5,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   String _getRoleFullName(UserRole role) {
//     switch (role) {
//       case UserRole.owner:
//         return 'Admin Login';
//       case UserRole.staff:
//         return 'Staff Login';
//       case UserRole.cto:
//         return 'Chief Technical Officer Login';
//       case UserRole.worker:
//         return 'Worker Login';
//       case UserRole.client:
//         return 'Client Login';
//     }
//   }

//   Color _getRoleColor(UserRole role) {
//     switch (role) {
//       case UserRole.owner:
//         return const Color(0xFFDC2626);
//       case UserRole.staff:
//         return const Color(0xFF2563EB);
//       case UserRole.cto:
//         return const Color(0xFF7C3AED);
//       case UserRole.worker:
//         return const Color(0xFFEA580C);
//       case UserRole.client:
//         return const Color(0xFF059669);
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/authscope.dart';
import 'package:vertical_living/views/auth/forgot_password_page.dart';

import 'package:vertical_living/bloc/login_bloc.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/validators.dart';

// ── FIX ──────────────────────────────────────────────────────────────────
// This page's BlocListener used to call Navigator.pushReplacement(...,
// OrganizationDashboardPage(userRole: state.role)) directly on LoginSuccess
// — the same bug as CommonLoginPage's old _goToDetails. This page is reached
// by pushing it on top of the dashboard (role-switch flow from the drawer),
// so pushing yet another screen on top while MyApp's own
// _currentIsLoggedIn/_currentUserRole stayed untouched caused the same
// flicker-back-to-old-screen behavior everywhere else had.
//
// Now it just calls AuthScope.of(context).loginSuccess(role). MyApp updates
// its state and rebuilds `home:`, which also naturally discards this pushed
// AdminLoginPage from the stack — no explicit pop needed.
class AdminLoginPage extends StatelessWidget {
  // ── userRole kept for UI theming (colors, labels, icons) only ──
  // It is NOT passed to the API anymore.
  final UserRole userRole;

  const AdminLoginPage({Key? key, required this.userRole}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(),
      child: AdminLoginView(userRole: userRole),
    );
  }
}

class AdminLoginView extends StatefulWidget {
  final UserRole userRole;

  const AdminLoginView({Key? key, required this.userRole}) : super(key: key);

  @override
  State<AdminLoginView> createState() => _AdminLoginViewState();
}

class _AdminLoginViewState extends State<AdminLoginView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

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

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFE8F0FE),
      appBar: _buildAppBar(responsive),
      body: SafeArea(
        child: BlocListener<LoginBloc, LoginState>(
          listener: (context, state) {
            if (state is LoginSuccess) {
              ToastHelper.showSuccess(state.message);
              // MyApp takes it from here via AuthScope.
              AuthScope.of(context).loginSuccess(state.role);
            } else if (state is LoginFailure) {
              ToastHelper.showError(state.error);
              context.read<LoginBloc>().add(LoginReset());
            }
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        responsive.getHorizontalPadding().horizontal / 2,
                    vertical: responsive.getVerticalPadding().vertical / 2,
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: _buildLoginCard(context, responsive),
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

  AppBar _buildAppBar(ResponsiveHelper responsive) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: const Color(0xFF374151),
          size: responsive.getIconSize(24),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Container(
            width: responsive.getIconContainerSize(32),
            height: responsive.getIconContainerSize(32),
            decoration: BoxDecoration(
              color: _getRoleColor(widget.userRole),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              widget.userRole.icon,
              color: Colors.white,
              size: responsive.getIconSize(20),
            ),
          ),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getRoleFullName(widget.userRole),
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                Text(
                  'Vertical living',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard(BuildContext context, ResponsiveHelper responsive) {
    return Container(
      constraints: BoxConstraints(maxWidth: responsive.getMaxCardWidth()),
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
            _buildEmailField(responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildPasswordField(responsive),
            SizedBox(height: responsive.getSpacing(16)),
            _buildForgotPasswordLink(responsive),
            SizedBox(height: responsive.getSpacing(30)),
            _buildSignInButton(context, responsive),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSignUpLink(responsive),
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
            color: _getRoleColor(widget.userRole),
            borderRadius: BorderRadius.circular(responsive.getSpacing(20)),
          ),
          child: Icon(
            widget.userRole.icon,
            color: Colors.white,
            size: responsive.getIconSize(40),
          ),
        ),
        SizedBox(height: responsive.getSpacing(20)),
        Text(
          _getRoleFullName(widget.userRole),
          style: TextStyle(
            fontSize: responsive.getFontSize(28),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Text(
          'Sign in to access your organization dashboard',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            color: const Color(0xFF64748B),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmailField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email Address',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          validator: Validators.validateEmail,
          decoration: InputDecoration(
            hintText: 'testuser@example.com',
            hintStyle: TextStyle(
              color: const Color(0xFF9CA3AF),
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _getRoleColor(widget.userRole),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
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
        Text(
          'Password',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          validator: (value) =>
              (value == null || value.isEmpty) ? 'Password is required' : null,
          decoration: InputDecoration(
            hintText: '••••••••••',
            hintStyle: TextStyle(
              color: const Color(0xFF9CA3AF),
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: _getRoleColor(widget.userRole),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(20),
              vertical: responsive.getSpacing(16),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF9CA3AF),
                size: responsive.getIconSize(20),
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForgotPasswordLink(ResponsiveHelper responsive) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            // ── No role argument needed anymore ──
            builder: (_) => const ForgotPasswordPage(),
          ),
        ),
        child: Text(
          'Forgot Password?',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: _getRoleColor(widget.userRole),
          ),
        ),
      ),
    );
  }

  Widget _buildSignInButton(BuildContext context, ResponsiveHelper responsive) {
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        final isLoading = state is LoginLoading;

        return SizedBox(
          width: double.infinity,
          height: responsive.getButtonHeight(),
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () {
                    if (_formKey.currentState?.validate() ?? false) {
                      context.read<LoginBloc>().add(
                        LoginSubmitted(
                          email: _emailController.text.trim(),
                          password: _passwordController.text,
                        ),
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: _getRoleColor(widget.userRole),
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
                        Icons.login,
                        color: Colors.white,
                        size: responsive.getIconSize(20),
                      ),
                      SizedBox(width: responsive.getSpacing(8)),
                      Text(
                        'Sign In',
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

  Widget _buildSignUpLink(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Center(
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: "Don't have an account? ",
            style: TextStyle(
              fontSize: responsive.getFontSize(13),
              color: const Color(0xFF6B7280),
              height: 1.5,
            ),
            children: [
              TextSpan(
                text: widget.userRole == UserRole.owner
                    ? 'Contact system administrator\nfor account setup'
                    : 'Contact your organization\nadmin for an invitation',
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: _getRoleColor(widget.userRole),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoleFullName(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return 'Admin Login';
      case UserRole.staff:
        return 'Staff Login';
      case UserRole.cto:
        return 'Chief Technical Officer Login';
      case UserRole.worker:
        return 'Worker Login';
      case UserRole.client:
        return 'Client Login';
    }
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return const Color(0xFFDC2626);
      case UserRole.staff:
        return const Color(0xFF2563EB);
      case UserRole.cto:
        return const Color(0xFF7C3AED);
      case UserRole.worker:
        return const Color(0xFFEA580C);
      case UserRole.client:
        return const Color(0xFF059669);
    }
  }
}
