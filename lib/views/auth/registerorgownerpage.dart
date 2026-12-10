// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:vertical_living/bloc/registration_bloc.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/validators.dart';
// import 'package:vertical_living/views/dashboard/organization_dashboard.dart';

// class RegisterOrgOwnerPage extends StatelessWidget {
//   const RegisterOrgOwnerPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => RegistrationBloc(),
//       child: const _RegisterOrgOwnerView(),
//     );
//   }
// }

// // ═══════════════════════════════════════════════════════════════════════════
// class _RegisterOrgOwnerView extends StatefulWidget {
//   const _RegisterOrgOwnerView();

//   @override
//   State<_RegisterOrgOwnerView> createState() => _RegisterOrgOwnerViewState();
// }

// class _RegisterOrgOwnerViewState extends State<_RegisterOrgOwnerView> {
//   final _formKey = GlobalKey<FormState>();

//   // Owner fields
//   final _usernameCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();
//   final _phoneCtrl = TextEditingController();
//   final _passwordCtrl = TextEditingController();
//   final _confirmCtrl = TextEditingController();

//   // Org fields
//   final _orgNameCtrl = TextEditingController();
//   final _orgTypeCtrl = TextEditingController();
//   final _addressCtrl = TextEditingController();
//   final _registeredEntityCtrl = TextEditingController();
//   final _orgPhoneCtrl = TextEditingController();
//   final _secondaryPhoneCtrl = TextEditingController();
//   final _websiteCtrl = TextEditingController();
//   final _gstinCtrl = TextEditingController();
//   final _logoUrlCtrl = TextEditingController();

//   bool _obscurePassword = true;
//   bool _obscureConfirm = true;

//   @override
//   void dispose() {
//     _usernameCtrl.dispose();
//     _emailCtrl.dispose();
//     _phoneCtrl.dispose();
//     _passwordCtrl.dispose();
//     _confirmCtrl.dispose();
//     _orgNameCtrl.dispose();
//     _orgTypeCtrl.dispose();
//     _addressCtrl.dispose();
//     _registeredEntityCtrl.dispose();
//     _orgPhoneCtrl.dispose();
//     _secondaryPhoneCtrl.dispose();
//     _websiteCtrl.dispose();
//     _gstinCtrl.dispose();
//     _logoUrlCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     final isWide = MediaQuery.of(context).size.width >= 700;

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.accentBlue),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           'Register Organization',
//           style: TextStyle(
//             fontSize: r.getFontSize(16),
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//         ),
//       ),
//       body: BlocListener<RegistrationBloc, RegistrationState>(
//         listener: (ctx, state) {
//           if (state is RegistrationSuccess) {
//             ToastHelper.showSuccess(state.message);
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => OrganizationDashboardPage(userRole: state.role),
//               ),
//             );
//           } else if (state is RegistrationFailure) {
//             ToastHelper.showError(state.error);
//             ctx.read<RegistrationBloc>().add(RegistrationReset());
//           }
//         },
//         child: SafeArea(
//           child: Center(
//             child: SingleChildScrollView(
//               padding: EdgeInsets.symmetric(
//                 horizontal: isWide ? 48 : 24,
//                 vertical: 24,
//               ),
//               child: Container(
//                 constraints: BoxConstraints(maxWidth: r.getMaxCardWidth()),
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
//                 padding: r.getCardPadding(),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // ── Header ───────────────────────────────────────
//                       Center(
//                         child: Column(
//                           children: [
//                             Container(
//                               width: 64,
//                               height: 64,
//                               decoration: BoxDecoration(
//                                 gradient: AppColors.gradient,
//                                 borderRadius: BorderRadius.circular(16),
//                               ),
//                               child: const Icon(
//                                 Icons.apartment_rounded,
//                                 color: Colors.white,
//                                 size: 32,
//                               ),
//                             ),
//                             SizedBox(height: r.getSpacing(14)),
//                             Text(
//                               'New Organization',
//                               style: TextStyle(
//                                 fontSize: r.getFontSize(24),
//                                 fontWeight: FontWeight.w800,
//                                 color: AppColors.textPrimary,
//                               ),
//                             ),
//                             SizedBox(height: r.getSpacing(6)),
//                             Text(
//                               'Set up your organization and\nowner account in one step.',
//                               style: TextStyle(
//                                 fontSize: r.getFontSize(13),
//                                 color: AppColors.textMuted,
//                                 height: 1.5,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ],
//                         ),
//                       ),

//                       SizedBox(height: r.getSpacing(28)),

//                       // ══════════════════════════════════════════════════
//                       // SECTION — Owner Details
//                       // ══════════════════════════════════════════════════
//                       _sectionHeader('Owner Details', Icons.person_rounded, r),
//                       SizedBox(height: r.getSpacing(16)),

//                       _fieldLabel('Full Name', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _usernameCtrl,
//                         hint: 'John Doe',
//                         icon: Icons.person_outline_rounded,
//                         validator: Validators.validateFullName,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Email Address', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _emailCtrl,
//                         hint: 'john@company.com',
//                         icon: Icons.email_outlined,
//                         keyboardType: TextInputType.emailAddress,
//                         validator: Validators.validateEmail,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Phone Number', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _phoneCtrl,
//                         hint: '+91 9876543210',
//                         icon: Icons.phone_outlined,
//                         keyboardType: TextInputType.phone,
//                         validator: Validators.validatePhoneNumber,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Password', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _passwordCtrl,
//                         hint: '••••••••',
//                         icon: Icons.lock_outline_rounded,
//                         obscure: _obscurePassword,
//                         suffix: IconButton(
//                           icon: Icon(
//                             _obscurePassword
//                                 ? Icons.visibility_off_outlined
//                                 : Icons.visibility_outlined,
//                             size: 20,
//                             color: AppColors.textMuted,
//                           ),
//                           onPressed: () => setState(
//                             () => _obscurePassword = !_obscurePassword,
//                           ),
//                         ),
//                         validator: Validators.validatePassword,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Confirm Password', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _confirmCtrl,
//                         hint: '••••••••',
//                         icon: Icons.lock_outline_rounded,
//                         obscure: _obscureConfirm,
//                         suffix: IconButton(
//                           icon: Icon(
//                             _obscureConfirm
//                                 ? Icons.visibility_off_outlined
//                                 : Icons.visibility_outlined,
//                             size: 20,
//                             color: AppColors.textMuted,
//                           ),
//                           onPressed: () => setState(
//                             () => _obscureConfirm = !_obscureConfirm,
//                           ),
//                         ),
//                         validator: (v) => Validators.validateConfirmPassword(
//                           v,
//                           _passwordCtrl.text,
//                         ),
//                         r: r,
//                       ),

//                       SizedBox(height: r.getSpacing(28)),

//                       // ══════════════════════════════════════════════════
//                       // SECTION — Organization Details
//                       // ══════════════════════════════════════════════════
//                       _sectionHeader(
//                         'Organization Details',
//                         Icons.business_rounded,
//                         r,
//                       ),
//                       SizedBox(height: r.getSpacing(16)),

//                       _fieldLabel('Organization Name', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _orgNameCtrl,
//                         hint: 'Acme Constructions Pvt Ltd',
//                         icon: Icons.apartment_rounded,
//                         validator: (v) => (v == null || v.trim().isEmpty)
//                             ? 'Organization name is required'
//                             : null,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Type', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _orgTypeCtrl,
//                         hint: 'e.g. Construction, Real Estate',
//                         icon: Icons.category_outlined,
//                         validator: (v) => (v == null || v.trim().isEmpty)
//                             ? 'Organization type is required'
//                             : null,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Registered Entity', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _registeredEntityCtrl,
//                         hint: 'e.g. Pvt Ltd, LLP, Sole Proprietor',
//                         icon: Icons.verified_outlined,
//                         validator: (v) => (v == null || v.trim().isEmpty)
//                             ? 'Registered entity is required'
//                             : null,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Address', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _addressCtrl,
//                         hint: '123, Street, City, State',
//                         icon: Icons.location_on_outlined,
//                         maxLines: 2,
//                         validator: (v) => (v == null || v.trim().isEmpty)
//                             ? 'Address is required'
//                             : null,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       // ── Optional fields ────────────────────────────────
//                       _fieldLabel('Organization Phone (optional)', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _orgPhoneCtrl,
//                         hint: '+91 9876543210',
//                         icon: Icons.phone_outlined,
//                         keyboardType: TextInputType.phone,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Secondary Phone (optional)', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _secondaryPhoneCtrl,
//                         hint: '+91 9876543210',
//                         icon: Icons.phone_outlined,
//                         keyboardType: TextInputType.phone,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Website (optional)', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _websiteCtrl,
//                         hint: 'https://yourcompany.com',
//                         icon: Icons.language_outlined,
//                         keyboardType: TextInputType.url,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('GSTIN (optional)', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _gstinCtrl,
//                         hint: '22AAAAA0000A1Z5',
//                         icon: Icons.receipt_long_outlined,
//                         r: r,
//                       ),
//                       SizedBox(height: r.getSpacing(14)),

//                       _fieldLabel('Logo URL (optional)', r),
//                       SizedBox(height: r.getSpacing(8)),
//                       _buildField(
//                         controller: _logoUrlCtrl,
//                         hint: 'https://yourcompany.com/logo.png',
//                         icon: Icons.image_outlined,
//                         keyboardType: TextInputType.url,
//                         r: r,
//                       ),

//                       SizedBox(height: r.getSpacing(32)),

//                       // ── Submit button ──────────────────────────────────
//                       BlocBuilder<RegistrationBloc, RegistrationState>(
//                         builder: (ctx, state) {
//                           final loading = state is RegistrationLoading;
//                           return GestureDetector(
//                             onTap: loading
//                                 ? null
//                                 : () {
//                                     if (_formKey.currentState?.validate() ==
//                                         true) {
//                                       ctx.read<RegistrationBloc>().add(
//                                         OrgOwnerRegistrationSubmitted(
//                                           username: _usernameCtrl.text.trim(),
//                                           email: _emailCtrl.text.trim(),
//                                           phoneNo: _phoneCtrl.text.trim(),
//                                           password: _passwordCtrl.text,
//                                           confirmPassword: _confirmCtrl.text,
//                                           organizationName: _orgNameCtrl.text
//                                               .trim(),
//                                           type: _orgTypeCtrl.text.trim(),
//                                           address: _addressCtrl.text.trim(),
//                                           registeredEntity:
//                                               _registeredEntityCtrl.text.trim(),
//                                           organizationPhoneNo:
//                                               _orgPhoneCtrl.text.trim().isEmpty
//                                               ? null
//                                               : _orgPhoneCtrl.text.trim(),
//                                           secondaryPhoneNo:
//                                               _secondaryPhoneCtrl.text
//                                                   .trim()
//                                                   .isEmpty
//                                               ? null
//                                               : _secondaryPhoneCtrl.text.trim(),
//                                           website:
//                                               _websiteCtrl.text.trim().isEmpty
//                                               ? null
//                                               : _websiteCtrl.text.trim(),
//                                           gstin: _gstinCtrl.text.trim().isEmpty
//                                               ? null
//                                               : _gstinCtrl.text.trim(),
//                                           logoUrl:
//                                               _logoUrlCtrl.text.trim().isEmpty
//                                               ? null
//                                               : _logoUrlCtrl.text.trim(),
//                                         ),
//                                       );
//                                     }
//                                   },
//                             child: Container(
//                               width: double.infinity,
//                               height: r.getButtonHeight(),
//                               decoration: BoxDecoration(
//                                 gradient: loading ? null : AppColors.gradient,
//                                 color: loading ? AppColors.bgItem : null,
//                                 borderRadius: BorderRadius.circular(12),
//                                 boxShadow: loading
//                                     ? []
//                                     : [
//                                         BoxShadow(
//                                           color: AppColors.accentBlue
//                                               .withOpacity(0.32),
//                                           blurRadius: 16,
//                                           offset: const Offset(0, 6),
//                                         ),
//                                       ],
//                               ),
//                               child: Center(
//                                 child: loading
//                                     ? const SizedBox(
//                                         width: 22,
//                                         height: 22,
//                                         child: CircularProgressIndicator(
//                                           color: AppColors.accentBlue,
//                                           strokeWidth: 2.5,
//                                         ),
//                                       )
//                                     : Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           Text(
//                                             'Register Organization',
//                                             style: TextStyle(
//                                               fontSize: r.getFontSize(15),
//                                               fontWeight: FontWeight.w700,
//                                               color: Colors.white,
//                                               letterSpacing: 0.3,
//                                             ),
//                                           ),
//                                           const SizedBox(width: 8),
//                                           const Icon(
//                                             Icons.arrow_forward_rounded,
//                                             color: Colors.white,
//                                             size: 18,
//                                           ),
//                                         ],
//                                       ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),

//                       SizedBox(height: r.getSpacing(20)),

//                       // ── Back to login ──────────────────────────────────
//                       Center(
//                         child: GestureDetector(
//                           onTap: () => Navigator.pop(context),
//                           child: Text.rich(
//                             TextSpan(
//                               text: 'Already have an account? ',
//                               style: TextStyle(
//                                 fontSize: r.getFontSize(13),
//                                 color: AppColors.textMuted,
//                               ),
//                               children: [
//                                 TextSpan(
//                                   text: 'Sign in',
//                                   style: TextStyle(
//                                     fontSize: r.getFontSize(13),
//                                     fontWeight: FontWeight.w700,
//                                     color: AppColors.accentBlue,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── helpers ──────────────────────────────────────────────────────────────

//   Widget _sectionHeader(String title, IconData icon, ResponsiveHelper r) {
//     return Row(
//       children: [
//         Icon(icon, size: 18, color: AppColors.accentBlue),
//         const SizedBox(width: 8),
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: r.getFontSize(15),
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         const SizedBox(width: 12),
//         const Expanded(child: Divider()),
//       ],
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
//     int maxLines = 1,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: obscure,
//       keyboardType: keyboardType,
//       maxLines: obscure ? 1 : maxLines,
//       validator: validator,
//       style: TextStyle(
//         fontSize: r.getFontSize(14),
//         color: AppColors.textPrimary,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: TextStyle(
//           fontSize: r.getFontSize(14),
//           color: AppColors.textMuted,
//         ),
//         prefixIcon: Icon(icon, size: 20, color: AppColors.textMuted),
//         suffixIcon: suffix,
//         filled: true,
//         fillColor: AppColors.bgItem,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 16,
//           vertical: 16,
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
