
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/widgets/oragnization_drawer.dart';
import 'package:vertical_living/widgets/projects_drawer.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';

class AccountDataDeletionPage extends StatelessWidget {
  final Organization? organization;
  final Project? project;
  final UserRole? userRole;
  final String? drawerType;

  const AccountDataDeletionPage({
    super.key,
    this.organization,
    this.project,
    this.userRole,
    this.drawerType,
  });

  void _launchEmail(BuildContext context) async {
    final String email = 'verticalsupport@gmail.com';
    Clipboard.setData(ClipboardData(text: email));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Email copied to clipboard '),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(

      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.privacy_tip_outlined,
              color: const Color(0xFF1F3A5F), // professional blue
              size: responsive.getFontSize(24),
            ),
            SizedBox(width: responsive.getSpacing(8)),
            Text(
              'Account & Data Deletion',
              style: TextStyle(
                fontSize: responsive.getFontSize(20),
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        actions: [
          if (_buildDrawer() != null)
            Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu, color: const Color(0xFF374151), size: responsive.getIconSize(24)),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
        ],
      ),
      drawer: _buildDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: responsive.getAdaptivePadding(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Account & Data Deletion Request',
                style: TextStyle(
                  fontSize: responsive.getFontSize(22),
                  color: Colors.black,
                  fontWeight: FontWeight.bold,

                ),
              ),
              SizedBox(height: responsive.getSpacing(8)),
              Text(
                'We respect your privacy. If you wish to delete your account and associated data from the Vertical Living platform, please follow the instructions below.',
                style: TextStyle(fontSize: responsive.getFontSize(14)),
              ),
              SizedBox(height: responsive.getSpacing(24)),
              _buildHowToRequestDeletion(context, responsive),
              SizedBox(height: responsive.getSpacing(24)),
              _buildWhatDataWillBeDeleted(responsive),
              SizedBox(height: responsive.getSpacing(24)),
              _buildProcessingTimeline(responsive),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHowToRequestDeletion(
      BuildContext context, ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How to Request Deletion',
          style: TextStyle(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Text(
          'To process your data deletion request efficiently and securely, please send an email to our support team.',
          style: TextStyle(fontSize: responsive.getFontSize(14)),
        ),
        SizedBox(height: responsive.getSpacing(16)),
        Card(
          elevation: 2,
          child: Padding(
            padding: responsive.getCardPadding(),
            child: Column(
              children: [
                _buildStep(
                  responsive: responsive,
                  step: '1',
                  title: 'Email To',
                  contentWidget: InkWell(
                    onTap: () => _launchEmail(context),
                    child: Text(
                      'verticalsupport@gmail.com',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(14),
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                const Divider(),
                _buildStep(
                  responsive: responsive,
                  step: '2',
                  title: 'Subject Line',
                  content: 'Request For Account Deletion',
                ),
                const Divider(),
                _buildStep(
                  responsive: responsive,
                  step: '3',
                  title: 'Include Details',
                  contentWidget: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Please include the following details in your email body so we can identify your account:',
                        style: TextStyle(fontSize: responsive.getFontSize(14)),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      _buildDetailItem(responsive, 'Registered Phone Number'),
                      _buildDetailItem(responsive, 'Registered Email Address'),
                      _buildDetailItem(responsive, 'Full Name'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: responsive.getSpacing(16)),
        Text(
          'Note: We may contact you to verify your identity before deleting your account to prevent accidental deletion.',
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildWhatDataWillBeDeleted(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What data will be deleted?',
          style: TextStyle(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Text(
          'Upon verification, the following data will be permanently removed from our active databases:',
          style: TextStyle(fontSize: responsive.getFontSize(14)),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        _buildDetailItem(
            responsive, 'Your personal profile information (Name, Email, Phone)'),
        _buildDetailItem(responsive, 'Saved addresses and preferences'),
      ],
    );
  }

  Widget _buildProcessingTimeline(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Processing Timeline',
          style: TextStyle(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        Text(
          'Once we receive your request, our team will complete the deletion process within 7 days.',
          style: TextStyle(fontSize: responsive.getFontSize(14)),
        ),
      ],
    );
  }

  Widget _buildStep({
    required ResponsiveHelper responsive,
    required String step,
    required String title,
    String? content,
    Widget? contentWidget,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: responsive.getIconSize(12),
            child: Text(step, style: TextStyle(fontSize: responsive.getFontSize(12))),
          ),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                if (content != null)
                  Text(
                    content,
                    style: TextStyle(fontSize: responsive.getFontSize(14)),
                  ),
                if (contentWidget != null) contentWidget,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(ResponsiveHelper responsive, String text) {
    return Padding(
      padding: EdgeInsets.only(left: responsive.getSpacing(16), top: responsive.getSpacing(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• '),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: responsive.getFontSize(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildDrawer() {
    if (drawerType == null || organization == null || userRole == null) {
      return null;
    }

    switch (drawerType) {
      case 'organization':
        return OrganizationrolesDrawer(
          currentRole: userRole!,
          onRoleSelected: (role) {},
          organization: organization!,
        );
      case 'projects':
        return ProjectsDrawer(
          organizationName: organization!.name,
          userRole: userRole!,
          organization: organization,
          currentProject: project,
        );
      case 'project_detail':
        if (project != null) {
          return ProjectDetailPageDrawer(
            project: project!,
            organization: organization!,
            userRole: userRole!,
          );
        }
        return null;
      default:
        return null;
    }
  }
}


