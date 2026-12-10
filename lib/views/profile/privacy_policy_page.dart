// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/profile/account_data_deletion_page.dart';

// class PrivacyPolicyPage extends StatelessWidget {
//   const PrivacyPolicyPage({super.key});

//   void _copyToClipboard(BuildContext context, String text) {
//     Clipboard.setData(ClipboardData(text: text));
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Copied to clipboard')),
//     );
//   }

//   void _launchEmail(BuildContext context) async {
//     _copyToClipboard(context, 'ramstechcircle@gmail.com');
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black87),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Row(
//           children: [
//             Image.asset('assets/icons/app_icon.png', height: 24),
//             SizedBox(width: responsive.getSpacing(8)),
//             const Text('Vertical Living', style: TextStyle(fontWeight: FontWeight.bold)),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Back to Home', style: TextStyle(color: Colors.blue)),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: responsive.getAdaptivePadding(),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Privacy Policy', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//             SizedBox(height: responsive.getSpacing(16)),

//             Text('Vertical living ("we", "our", "us") is an interior design and construction services company operating in India. We are committed to protecting the privacy and personal data of our clients, website visitors, app users, and leads generated through advertising platforms including Meta (Facebook & Instagram).'),
//             SizedBox(height: responsive.getSpacing(12)),

//             Text('This Privacy Policy explains how we collect, use, disclose, store, and protect personal information in compliance with applicable Indian laws, including the Information Technology Act, 2000, IT Rules, 2011, and the Digital Personal Data Protection Act, 2023 (DPDP Act), and aligns with standard global privacy practices.'),
//             SizedBox(height: responsive.getSpacing(12)),

//             Text('published by RAMS TECH CIRCLE OPC PVT LTD', style: TextStyle(fontStyle: FontStyle.italic)),
//             SizedBox(height: responsive.getSpacing(12)),

//             Text('This Privacy Policy applies to the Vertical living mobile application, our website houseofram.in'),
//             SizedBox(height: responsive.getSpacing(20)),

//             _buildSection(context,'1. Scope of This Policy', [
//               'This Privacy Policy applies to:',
//               '• Our website',
//               '• Our mobile application (if applicable)',
//               '• Lead forms, including Meta Ads lead forms',
//               '• Customer communications (calls, WhatsApp, email, SMS)',
//               '• Offline data collected during site visits or consultations',
//               'By accessing or using our services, you consent to the terms of this Privacy Policy.'
//             ], responsive),

//             _buildSection(context,'2. Information We Collect', [
//               'We may collect the following categories of personal data:',
//               'a) Personal Identification Information',
//               '• Name',
//               '• Phone number',
//               '• Email address',
//               '• City / location',
//               'b) Service-Related Information',
//               '• Property details shared for design or construction purposes',
//               '• Budget preferences',
//               '• Design requirements',
//               'c) Technical & Usage Information',
//               '• IP address',
//               '• Device information',
//               '• Browser type',
//               '• Cookies and tracking pixels (including Meta Pixel)',
//               'd) Marketing & Lead Information',
//               '• Information submitted via Meta Ads, Google Ads, website forms, or app forms',
//               '• Communication preferences',
//               'We do not knowingly collect sensitive personal data such as biometric data, financial passwords, or government-issued IDs unless legally required.'
//             ], responsive),

//             _buildSection(context,'3. Purpose of Data Collection', [
//               'We collect and process personal data for the following purposes:',
//               '• To contact you regarding interior design and related services',
//               '• To provide quotations, designs, and consultations',
//               '• To manage customer relationships and service delivery',
//               '• To improve our website, app, and services',
//               '• To run and optimize advertising campaigns',
//               '• To comply with legal and regulatory obligations'
//             ], responsive),

//             _buildSection(context,'4. Legal Basis for Processing', [
//               'We process personal data based on:',
//               '• Your consent (explicit or implied)',
//               '• Performance of a contract or service request',
//               '• Legitimate business interests',
//               '• Legal compliance under applicable laws'
//             ], responsive),

//             _buildSection(context,'5. Data Sharing & Disclosure', [
//               'We do not sell personal data. We may share information only with:',
//               '• Advertising platforms (e.g., Meta, Google) for lead generation and analytics',
//               '• Service providers (CRM tools, cloud storage, marketing agencies)',
//               '• Legal or regulatory authorities if required by law',
//               'All third parties are contractually obligated to maintain data confidentiality and security.'
//             ], responsive),

//             _buildSection(context,'6. Cookies & Tracking Technologies', [
//               'We use cookies, pixels, and similar technologies to:',
//               '• Analyze website traffic',
//               '• Measure ad performance',
//               '• Improve user experience',
//               'You may control cookies through your browser settings.'
//             ], responsive),

//             _buildSection(context,'7. Data Retention', [
//               'We retain personal data only for as long as necessary to:',
//               '• Fulfill the purpose for which it was collected',
//               '• Comply with legal, accounting, or regulatory requirements',
//               'When data is no longer required, it is securely deleted or anonymized.'
//             ], responsive),

//             _buildSection(context,'8. Data Security', [
//               'We implement reasonable administrative, technical, and physical safeguards to protect personal data against:',
//               '• Unauthorized access',
//               '• Loss',
//               '• Misuse',
//               '• Alteration or disclosure',
//               'However, no method of transmission over the internet is 100% secure.'
//             ], responsive),

//             _buildSection(context,'9. User Rights (DPDP Act, 2023)', [
//               'You have the right to:',
//               '• Access your personal data',
//               '• Request correction or updating of data',
//               '• Withdraw consent',
//               '• Request deletion of data (subject to legal requirements)',
//               '• Raise grievances regarding data processing',
//               'Requests can be made using the contact details below.'
//             ], responsive),

//             _buildSection(context,'10. Children\'s Privacy', [
//               'Our services are not directed at individuals under 18 years of age. We do not knowingly collect personal data from minors.'
//             ], responsive),

//             _buildSection(context,'11. Third-Party Links', [
//               'Our website or app may contain links to third-party websites. We are not responsible for their privacy practices.'
//             ], responsive),

//             _buildSection(context,'12. Updates to This Policy', [
//               'We may update this Privacy Policy from time to time. Changes will be posted on this page with a revised effective date.'
//             ], responsive),

//             _buildSection(context,'13. Account & Data Deletion', [
//               'Users have the right to request deletion of their account and associated personal data from the Vertical living platform.',
//               'Account deletion requests are reviewed and processed by an administrator to prevent unauthorized or accidental deletion.',
//               'To request account deletion, users must send an email from their registered email address to:',
//               'ramstechcircle@gmail.com',
//               'Please include your registered name, email address, and phone number in the request for verification purposes.',
//               'Upon successful verification, personal data including account information, will be permanently deleted within 7 working days',
//               'For more details, users may visit our Account Deletion page.'
//             ], responsive, hasAccountDeletionLink: true),

//             _buildContactSection(context, responsive),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSection(BuildContext context,String title, List<String> content, ResponsiveHelper responsive, {bool hasAccountDeletionLink = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//         SizedBox(height: responsive.getSpacing(8)),
//         ...content.map((text) {
//           if (hasAccountDeletionLink && text.contains('Account Deletion page')) {
//             return GestureDetector(
//               onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountDataDeletionPage())),
//               child: Text(text, style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
//             );
//           }
//           return Padding(
//             padding: EdgeInsets.only(bottom: responsive.getSpacing(4)),
//             child: Text(text),
//           );
//         }).toList(),
//         SizedBox(height: responsive.getSpacing(16)),
//       ],
//     );
//   }

//   Widget _buildContactSection(BuildContext context, ResponsiveHelper responsive) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('14. Contact Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//         SizedBox(height: responsive.getSpacing(8)),
//         const Text('Vertical living'),
//         SizedBox(height: responsive.getSpacing(4)),
//         const Text('ram Ias Academy, 13th, Main Road,anna Nagar West, Anna Nagar (chennai),\nChennai, Egmore Nungambakkam, Tamil Nadu, India, 600040.'),
//         SizedBox(height: responsive.getSpacing(8)),

//         Row(
//           children: [
//             const Text('Email: '),
//             GestureDetector(
//               onTap: () => _launchEmail(context),
//               child: const Text('ramstechcircle@gmail.com', style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
//             ),
//             IconButton(
//               onPressed: () => _copyToClipboard(context, 'ramstechcircle@gmail.com'),
//               icon: const Icon(Icons.copy, size: 16),
//             ),
//           ],
//         ),

//         Row(
//           children: [
//             const Text('Phone: +91 93639 93814'),
//             IconButton(
//               onPressed: () => _copyToClipboard(context, '+91 93639 93814'),
//               icon: const Icon(Icons.copy, size: 16),
//             ),
//           ],
//         ),

//         SizedBox(height: responsive.getSpacing(8)),
//         const Text('For privacy-related concerns or data requests, please contact us at the above details.'),
//         SizedBox(height: responsive.getSpacing(20)),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/profile/account_data_deletion_page.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard', style: TextStyle(fontSize: 12)),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
        backgroundColor: AppColors.bgItem,
        elevation: 0,
        leadingWidth: 40,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
          padding: EdgeInsets.zero,
        ),
        title: Row(
          children: [
            Image.asset('assets/icons/app_icon.png', height: 20),
            const SizedBox(width: 6),
            const Text(
              'Vertical Living',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text(
              'Back',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.accentBlue,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page title card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Privacy Policy',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Published by RAMS TECH CIRCLE OPC PVT LTD',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              _buildIntroCard(),
              const SizedBox(height: 10),

              _buildSection(context, '1. Scope of This Policy', [
                'This Privacy Policy applies to:',
                '• Our website and mobile application',
                '• Lead forms, including Meta Ads lead forms',
                '• Customer communications (calls, WhatsApp, email, SMS)',
                '• Offline data collected during site visits or consultations',
                'By accessing or using our services, you consent to this Privacy Policy.',
              ]),

              _buildSection(context, '2. Information We Collect', [
                'We may collect the following categories of personal data:',
                'a) Personal Identification Information',
                '• Name, Phone number, Email address, City / location',
                'b) Service-Related Information',
                '• Property details, Budget preferences, Design requirements',
                'c) Technical & Usage Information',
                '• IP address, Device info, Browser type, Cookies & Meta Pixel',
                'd) Marketing & Lead Information',
                '• Data from Meta Ads, Google Ads, website or app forms',
                'We do not knowingly collect sensitive personal data such as biometric data, financial passwords, or government-issued IDs unless legally required.',
              ]),

              _buildSection(context, '3. Purpose of Data Collection', [
                '• To contact you regarding interior design and related services',
                '• To provide quotations, designs, and consultations',
                '• To manage customer relationships and service delivery',
                '• To improve our website, app, and services',
                '• To run and optimize advertising campaigns',
                '• To comply with legal and regulatory obligations',
              ]),

              _buildSection(context, '4. Legal Basis for Processing', [
                '• Your consent (explicit or implied)',
                '• Performance of a contract or service request',
                '• Legitimate business interests',
                '• Legal compliance under applicable laws',
              ]),

              _buildSection(context, '5. Data Sharing & Disclosure', [
                'We do not sell personal data. We may share information only with:',
                '• Advertising platforms (Meta, Google) for lead generation and analytics',
                '• Service providers (CRM tools, cloud storage, marketing agencies)',
                '• Legal or regulatory authorities if required by law',
                'All third parties are contractually obligated to maintain data confidentiality.',
              ]),

              _buildSection(context, '6. Cookies & Tracking Technologies', [
                '• Analyze website traffic',
                '• Measure ad performance',
                '• Improve user experience',
                'You may control cookies through your browser settings.',
              ]),

              _buildSection(context, '7. Data Retention', [
                'We retain personal data only for as long as necessary to fulfill the purpose for which it was collected or comply with legal, accounting, or regulatory requirements. When no longer required, it is securely deleted or anonymized.',
              ]),

              _buildSection(context, '8. Data Security', [
                'We implement reasonable administrative, technical, and physical safeguards to protect personal data against unauthorized access, loss, misuse, alteration or disclosure. However, no method of transmission over the internet is 100% secure.',
              ]),

              _buildSection(context, '9. User Rights (DPDP Act, 2023)', [
                '• Access your personal data',
                '• Request correction or updating of data',
                '• Withdraw consent',
                '• Request deletion of data (subject to legal requirements)',
                '• Raise grievances regarding data processing',
                'Requests can be made using the contact details below.',
              ]),

              _buildSection(context, '10. Children\'s Privacy', [
                'Our services are not directed at individuals under 18 years of age. We do not knowingly collect personal data from minors.',
              ]),

              _buildSection(context, '11. Third-Party Links', [
                'Our website or app may contain links to third-party websites. We are not responsible for their privacy practices.',
              ]),

              _buildSection(context, '12. Updates to This Policy', [
                'We may update this Privacy Policy from time to time. Changes will be posted on this page with a revised effective date.',
              ]),

              _buildSection13(context),

              _buildContactSection(context),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Text(
        'Vertical Living is an interior design and construction services company operating in India. We are committed to protecting the privacy and personal data of our clients, website visitors, app users, and leads generated through advertising platforms including Meta (Facebook & Instagram). This policy complies with the Information Technology Act, 2000, IT Rules, 2011, and the Digital Personal Data Protection Act, 2023.',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          color: AppColors.textSecond,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<String> content,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...content.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textSecond,
                  height: 1.55,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection13(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '13. Account & Data Deletion',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Users have the right to request deletion of their account and associated personal data from the Vertical Living platform. Requests are reviewed by an administrator to prevent unauthorized or accidental deletion.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textSecond,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'To request account deletion, send an email from your registered email address to:',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textSecond,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => _copyToClipboard(context, 'ramstechcircle@gmail.com'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.2),
                ),
              ),
              child: const Text(
                'ramstechcircle@gmail.com',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.accentBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Please include your registered name, email address, and phone number. Data will be permanently deleted within 7 working days after verification.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textSecond,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AccountDataDeletionPage(),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(
                  Icons.open_in_new_rounded,
                  size: 12,
                  color: AppColors.accentBlue,
                ),
                SizedBox(width: 4),
                Text(
                  'Visit Account Deletion Page',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.accentBlue,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '14. Contact Information',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Vertical Living',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'ram Ias Academy, 13th Main Road, Anna Nagar West,\nChennai, Tamil Nadu, India – 600040.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textSecond,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 10),

          // Email row
          Row(
            children: [
              const Icon(
                Icons.email_outlined,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: GestureDetector(
                  onTap: () =>
                      _copyToClipboard(context, 'ramstechcircle@gmail.com'),
                  child: const Text(
                    'ramstechcircle@gmail.com',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.accentBlue,
                      decoration: TextDecoration.underline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () =>
                    _copyToClipboard(context, 'ramstechcircle@gmail.com'),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Phone row
          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  '+91 93639 93814',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textSecond,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _copyToClipboard(context, '+91 93639 93814'),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'For privacy-related concerns or data requests, please contact us at the above details.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textMuted,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
