import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

// Register Tool Screen
class RegisterToolPage extends StatelessWidget {
  const RegisterToolPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Register Tool',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF3B82F6),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: Text(
            'Register Tool - Coming Soon',
            style: TextStyle(
              fontSize: r.getFontSize(16),
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }
}

// Tool Details Screen
class ToolDetailsPage extends StatelessWidget {
  final String toolId;
  
  const ToolDetailsPage({Key? key, required this.toolId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Tool Details',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF3B82F6),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: Text(
            'Tool Details - Coming Soon\nTool ID: $toolId',
            style: TextStyle(
              fontSize: r.getFontSize(16),
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

// Create Tool Room Screen
class CreateToolRoomPage extends StatelessWidget {
  final Organization? organization;
  final UserRole? userRole;
  
  const CreateToolRoomPage({
    Key? key,
    this.organization,
    this.userRole,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Create Tool Room',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF3B82F6),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Center(
          child: Text(
            'Create Tool Room - Coming Soon',
            style: TextStyle(
              fontSize: r.getFontSize(16),
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
      ),
    );
  }
}

