import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/views/auth/registration_page.dart';
import 'package:vertical_living/views/forgot_password_page.dart';

import 'package:vertical_living/bloc/login_bloc.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/utiils/toast_helper.dart';

import '../dashboard/organization_dashboard.dart';


// with responsive 

class LoginPage extends StatelessWidget {
  final String role;
  const LoginPage({Key? key, required this.role}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(),
      child: LoginView(role:role),
    );
  }
}

class LoginView extends StatefulWidget {
  final String role;
  const LoginView({Key? key, required this.role}) : super(key: key);

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView>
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
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EEF5),
      body: SafeArea(
        child: BlocListener<LoginBloc, LoginState>(
          listener: (context, state) {
            if (state is LoginSuccess) {
              ToastHelper.showSuccess(state.message);
              // Navigate to dashboard based on role
              final loginBloc = context.read<LoginBloc>();
              if (loginBloc.currentRole != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrganizationDashboardPage(
                      userRole: loginBloc.currentRole!,
                    ),
                  ),
                );
              }
            } else if (state is LoginFailure) {
              ToastHelper.showError(state.error);
              context.read<LoginBloc>().add(LoginReset());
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

  Widget _buildLoginCard(BuildContext context, ResponsiveHelper responsive) {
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
            _buildEmailField(responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildPasswordField(responsive),
            SizedBox(height: responsive.getSpacing(16)),
            _buildForgotPasswordLink(responsive),
            SizedBox(height: responsive.getSpacing(30)),
            _buildSignInButton(context, responsive),
            SizedBox(height: responsive.getSpacing(20)),
            _buildRegisterLink(context, responsive),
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
          'Admin Login',
          style: TextStyle(
            fontSize: responsive.getFontSize(28),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C5AA0),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Text(
          'Sign in to access your organization dashboard',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            color: Colors.grey,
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
            color: const Color(0xFF333333),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          decoration: InputDecoration(
            hintText: 'testuser@example.com',
            hintStyle: TextStyle(
              color: const Color(0xFF9CA3AF),
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFE8EEF5),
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
        Text(
          'Password',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF333333),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          decoration: InputDecoration(
            hintText: '••••••••••',
            hintStyle: TextStyle(
              color: const Color(0xFF9CA3AF),
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFE8EEF5),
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
                color: const Color(0xFF9CA3AF),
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

  Widget _buildForgotPasswordLink(ResponsiveHelper responsive) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_)=>ForgotPasswordPage(role: widget.role)));
        },
        child: Text(
          'Forgot Password?',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E6FFF),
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
                              password: _passwordController.text, role: widget.role,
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

  Widget _buildRegisterLink(BuildContext context, ResponsiveHelper responsive) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            color: Colors.grey,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const RegistrationPage()),
            );
          },
          child: Text(
            'Register here',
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

// working  without responsive 1

// class LoginPage extends StatelessWidget {
//   const LoginPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => LoginBloc(),
//       child: const LoginView(),
//     );
//   }
// }

// class LoginView extends StatefulWidget {
//   const LoginView({Key? key}) : super(key: key);

//   @override
//   State<LoginView> createState() => _LoginViewState();
// }

// class _LoginViewState extends State<LoginView>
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
//     _emailController.dispose();
//     _passwordController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFE8EEF5),
//       body: BlocListener<LoginBloc, LoginState>(
//         listener: (context, state) {
//           if (state is LoginSuccess) {
//             ToastHelper.showSuccess(state.message);
//             // Navigate to dashboard
//             // Navigator.pushReplacement(context, ...);
//           } else if (state is LoginFailure) {
//             ToastHelper.showError(state.error);
//             context.read<LoginBloc>().add(LoginReset());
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
//                     child: _buildLoginCard(context, orientation),
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildLoginCard(BuildContext context, Orientation orientation) {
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
//             _buildEmailField(),
//             const SizedBox(height: 20),
//             _buildPasswordField(),
//             const SizedBox(height: 16),
//             _buildForgotPasswordLink(),
//             const SizedBox(height: 30),
//             _buildSignInButton(context),
//             const SizedBox(height: 20),
//             _buildRegisterLink(context),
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
//           'Admin Login',
//           style: TextStyle(
//             fontSize: 28,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF2C5AA0),
//           ),
//         ),
//         const SizedBox(height: 8),
//         const Text(
//           'Sign in to access your organization dashboard',
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.grey,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   Widget _buildEmailField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Email Address',
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: Color(0xFF333333),
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: _emailController,
//           keyboardType: TextInputType.emailAddress,
//           decoration: InputDecoration(
//             hintText: 'testuser@example.com',
//             hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
//             filled: true,
//             fillColor: const Color(0xFFE8EEF5),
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
//         const Text(
//           'Password',
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: Color(0xFF333333),
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: _passwordController,
//           obscureText: _obscurePassword,
//           decoration: InputDecoration(
//             hintText: '••••••••••',
//             hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
//             filled: true,
//             fillColor: const Color(0xFFE8EEF5),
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
//                 color: const Color(0xFF9CA3AF),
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

//   Widget _buildForgotPasswordLink() {
//     return Align(
//       alignment: Alignment.centerRight,
//       child: GestureDetector(
//         onTap: () {
//           ToastHelper.showInfo('Forgot password feature coming soon!');
//         },
//         child: const Text(
//           'forgot Password',
//           style: TextStyle(
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             color: Color(0xFF1E6FFF),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSignInButton(BuildContext context) {
//     return BlocBuilder<LoginBloc, LoginState>(
//       builder: (context, state) {
//         final isLoading = state is LoginLoading;

//         return SizedBox(
//           width: double.infinity,
//           height: 56,
//           child: ElevatedButton(
//             onPressed: isLoading
//                 ? null
//                 : () {
//                     if (_formKey.currentState?.validate() ?? false) {
//                       context.read<LoginBloc>().add(
//                             LoginSubmitted(
//                               email: _emailController.text.trim(),
//                               password: _passwordController.text,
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
//                       Icon(Icons.login, color: Colors.white),
//                       SizedBox(width: 8),
//                       Text(
//                         'Sign In',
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

//   Widget _buildRegisterLink(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         const Text(
//           "Don't have an account? ",
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.grey,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const RegistrationPage()),
//             );
//           },
//           child: const Text(
//             'Register here',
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