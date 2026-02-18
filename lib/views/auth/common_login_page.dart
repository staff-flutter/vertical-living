import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/login_bloc.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/validators.dart';
import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
import 'package:vertical_living/views/auth/forgot_password_page.dart';

class CommonLoginPage extends StatelessWidget {
  const CommonLoginPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(),
      child: const CommonLoginView(),
    );
  }
}

class CommonLoginView extends StatefulWidget {
  const CommonLoginView({Key? key}) : super(key: key);

  @override
  State<CommonLoginView> createState() => _CommonLoginViewState();
}

class _CommonLoginViewState extends State<CommonLoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  UserRole _selectedRole = UserRole.owner;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFE8F0FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            Container(
              width: responsive.getIconContainerSize(32),
              height: responsive.getIconContainerSize(32),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.apartment,
                color: Colors.white,
                size: responsive.getIconSize(20),
              ),
            ),
            SizedBox(width: responsive.getSpacing(12)),
            Text(
              'Vertical Living',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: BlocListener<LoginBloc, LoginState>(
          listener: (context, state) {
            if (state is LoginSuccess) {
              ToastHelper.showSuccess(state.message);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => OrganizationDashboardPage(
                    userRole: _selectedRole,
                  ),
                ),
              );
            } else if (state is LoginFailure) {
              ToastHelper.showError(state.error);
              context.read<LoginBloc>().add(LoginReset());
            }
          },
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(responsive.getSpacing(24)),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: responsive.getMaxCardWidth(),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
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
                      SizedBox(height: responsive.getSpacing(30)),
                      _buildRoleSelector(responsive),
                      SizedBox(height: responsive.getSpacing(20)),
                      _buildEmailField(responsive),
                      SizedBox(height: responsive.getSpacing(20)),
                      _buildPasswordField(responsive),
                      SizedBox(height: responsive.getSpacing(16)),
                      _buildForgotPasswordLink(responsive),
                      SizedBox(height: responsive.getSpacing(30)),
                      _buildSignInButton(context, responsive),
                    ],
                  ),
                ),
              ),
            ),
          ),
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
            color: const Color(0xFF2563EB),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.login,
            color: Colors.white,
            size: responsive.getIconSize(40),
          ),
        ),
        SizedBox(height: responsive.getSpacing(20)),
        Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: responsive.getFontSize(28),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Text(
          'Sign in to access your dashboard',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            color: const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleSelector(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Role',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD1D5DB)),
          ),
          child: DropdownButtonFormField<UserRole>(
            value: _selectedRole,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(20),
                vertical: responsive.getSpacing(16),
              ),
            ),
            items: UserRole.values.map((role) {
              return DropdownMenuItem(
                value: role,
                child: Row(
                  children: [
                    Icon(role.icon, size: responsive.getIconSize(20)),
                    SizedBox(width: responsive.getSpacing(12)),
                    Text(role.displayName),
                  ],
                ),
              );
            }).toList(),
            onChanged: (UserRole? newRole) {
              if (newRole != null) {
                setState(() {
                  _selectedRole = newRole;
                });
                context.read<LoginBloc>().setRole(newRole);
              }
            },
          ),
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
          validator: Validators.validateEmail,
          decoration: InputDecoration(
            hintText: 'Enter your email',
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
              borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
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
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Password is required';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: 'Enter your password',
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
              borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(20),
              vertical: responsive.getSpacing(16),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: const Color(0xFF9CA3AF),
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
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ForgotPasswordPage(
                role: _selectedRole.toString().split('.').last,
              ),
            ),
          );
        },
        child: Text(
          'Forgot Password?',
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2563EB),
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
                              role: _selectedRole.toString().split('.').last,
                            ),
                          );
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.login, color: Colors.white),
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
}