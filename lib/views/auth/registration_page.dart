// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // import 'package:vertical_living/bloc/registration_bloc.dart';
// // // import 'package:vertical_living/theme/app_colors.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/utils/toast_helper.dart';
// // // import 'package:vertical_living/utils/validators.dart';
// // // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';

// // // class RegisterOrgOwnerPage extends StatelessWidget {
// // //   const RegisterOrgOwnerPage({Key? key}) : super(key: key);

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return BlocProvider(
// // //       create: (_) => RegistrationBloc(),
// // //       child: const _RegisterOrgOwnerView(),
// // //     );
// // //   }
// // // }

// // // // ═══════════════════════════════════════════════════════════════════════════
// // // class _RegisterOrgOwnerView extends StatefulWidget {
// // //   const _RegisterOrgOwnerView();

// // //   @override
// // //   State<_RegisterOrgOwnerView> createState() => _RegisterOrgOwnerViewState();
// // // }

// // // class _RegisterOrgOwnerViewState extends State<_RegisterOrgOwnerView> {
// // //   // Step tracking
// // //   int _step = 1;

// // //   // Step 1 — Owner Details
// // //   final _step1Key = GlobalKey<FormState>();
// // //   final _nameCtrl = TextEditingController();
// // //   final _emailCtrl = TextEditingController();
// // //   final _phoneCtrl = TextEditingController();
// // //   final _passwordCtrl = TextEditingController();
// // //   final _confirmCtrl = TextEditingController();
// // //   bool _obscurePass = true;
// // //   bool _obscureConfirm = true;

// // //   // Step 2 — Firm Details
// // //   final _step2Key = GlobalKey<FormState>();
// // //   final _orgNameCtrl = TextEditingController();
// // //   final _addressCtrl = TextEditingController();
// // //   final _orgPhoneCtrl = TextEditingController();
// // //   final _officialEmailCtrl = TextEditingController();

// // //   @override
// // //   void dispose() {
// // //     _nameCtrl.dispose();
// // //     _emailCtrl.dispose();
// // //     _phoneCtrl.dispose();
// // //     _passwordCtrl.dispose();
// // //     _confirmCtrl.dispose();
// // //     _orgNameCtrl.dispose();
// // //     _addressCtrl.dispose();
// // //     _orgPhoneCtrl.dispose();
// // //     _officialEmailCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   String get _stepSubtitle => _step == 1
// // //       ? 'Create your owner credentials to manage staff,\nclients, and interior projects securely.'
// // //       : "Register your firm's details to initialize your\ncustomized workforce dashboard.";

// // //   IconData get _stepIcon =>
// // //       _step == 1 ? Icons.person_outline_rounded : Icons.apartment_rounded;

// // //   void _nextStep() {
// // //     if (_step1Key.currentState?.validate() == true) {
// // //       setState(() => _step = 2);
// // //     }
// // //   }

// // //   void _submit(BuildContext ctx) {
// // //     if (_step2Key.currentState?.validate() == true) {
// // //       ctx.read<RegistrationBloc>().add(
// // //         OrgOwnerRegistrationSubmitted(
// // //           username: _nameCtrl.text.trim(),
// // //           email: _emailCtrl.text.trim(),
// // //           phoneNo: _phoneCtrl.text.trim(),
// // //           password: _passwordCtrl.text,
// // //           confirmPassword: _confirmCtrl.text,
// // //           organizationName: _orgNameCtrl.text.trim(),
// // //           type: 'interior',
// // //           address: _addressCtrl.text.trim(),
// // //           registeredEntity: _orgNameCtrl.text.trim(),
// // //           organizationPhoneNo: _orgPhoneCtrl.text.trim().isEmpty
// // //               ? null
// // //               : _orgPhoneCtrl.text.trim(),
// // //         ),
// // //       );
// // //     }
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final r = ResponsiveHelper(context);
// // //     final size = MediaQuery.of(context).size;

// // //     return Scaffold(
// // //       backgroundColor: AppColors.bgItem,
// // //       body: BlocListener<RegistrationBloc, RegistrationState>(
// // //         listener: (ctx, state) {
// // //           if (state is RegistrationSuccess) {
// // //             ToastHelper.showSuccess(state.message);
// // //             Navigator.pushReplacement(
// // //               context,
// // //               MaterialPageRoute(
// // //                 builder: (_) => OrganizationDashboardPage(userRole: state.role),
// // //               ),
// // //             );
// // //           } else if (state is RegistrationFailure) {
// // //             ToastHelper.showError(state.error);
// // //             ctx.read<RegistrationBloc>().add(RegistrationReset());
// // //           }
// // //         },
// // //         child: SingleChildScrollView(
// // //           physics: const ClampingScrollPhysics(),
// // //           child: Column(
// // //             children: [
// // //               _buildHeroBanner(size, r),
// // //               Transform.translate(
// // //                 offset: const Offset(0, -24),
// // //                 child: Container(
// // //                   margin: const EdgeInsets.symmetric(horizontal: 20),
// // //                   decoration: BoxDecoration(
// // //                     color: Colors.white,
// // //                     borderRadius: BorderRadius.circular(24),
// // //                     boxShadow: [
// // //                       BoxShadow(
// // //                         color: AppColors.accentBlue.withOpacity(0.10),
// // //                         blurRadius: 28,
// // //                         offset: const Offset(0, 8),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                   padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
// // //                   child: IndexedStack(
// // //                     index: _step - 1,
// // //                     children: [
// // //                       _buildStep1(context, r),
// // //                       _buildStep2(context, r),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ),
// // //               const SizedBox(height: 32),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ══════════════════════════════════════════════════════════════════════════
// // //   Widget _buildHeroBanner(Size size, ResponsiveHelper r) {
// // //     return Container(
// // //       width: double.infinity,
// // //       constraints: BoxConstraints(
// // //         minHeight: size.height * 0.34,
// // //         maxHeight: size.height * 0.42,
// // //       ),
// // //       decoration: BoxDecoration(
// // //         gradient: LinearGradient(
// // //           begin: Alignment.topLeft,
// // //           end: Alignment.bottomRight,
// // //           colors: [AppColors.bgItem, AppColors.accentBlue.withOpacity(0.08)],
// // //         ),
// // //       ),
// // //       padding: const EdgeInsets.fromLTRB(28, 52, 28, 28),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           // Brand row
// // //           Row(
// // //             children: [
// // //               Container(
// // //                 width: 40,
// // //                 height: 40,
// // //                 decoration: BoxDecoration(
// // //                   gradient: AppColors.gradient,
// // //                   borderRadius: BorderRadius.circular(11),
// // //                 ),
// // //                 child: const Icon(
// // //                   Icons.apartment_rounded,
// // //                   color: Colors.white,
// // //                   size: 22,
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 10),
// // //               const Text(
// // //                 'Vertical Living',
// // //                 style: TextStyle(
// // //                   fontSize: 17,
// // //                   fontWeight: FontWeight.w700,
// // //                   color: AppColors.textPrimary,
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           const SizedBox(height: 20),
// // //           Row(
// // //             crossAxisAlignment: CrossAxisAlignment.center,
// // //             children: [
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     AnimatedSwitcher(
// // //                       duration: const Duration(milliseconds: 300),
// // //                       child: Text(
// // //                         key: ValueKey(_step),
// // //                         _step == 1
// // //                             ? 'Setup\nAdministrator\nAccount'
// // //                             : 'Configure\nOrganization\nProfile',
// // //                         style: TextStyle(
// // //                           fontSize: r.getFontSize(22),
// // //                           fontWeight: FontWeight.w800,
// // //                           color: AppColors.textPrimary,
// // //                           height: 1.2,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                     const SizedBox(height: 10),
// // //                     AnimatedSwitcher(
// // //                       duration: const Duration(milliseconds: 300),
// // //                       child: Text(
// // //                         key: ValueKey('sub$_step'),
// // //                         _stepSubtitle,
// // //                         style: TextStyle(
// // //                           fontSize: r.getFontSize(12),
// // //                           color: AppColors.textSecond,
// // //                           height: 1.5,
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 16),
// // //               _buildHeroIllustration(),
// // //             ],
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ══════════════════════════════════════════════════════════════════════════
// // //   Widget _buildHeroIllustration() {
// // //     return SizedBox(
// // //       width: 130,
// // //       height: 140,
// // //       child: Stack(
// // //         alignment: Alignment.center,
// // //         children: [
// // //           Positioned(
// // //             bottom: 0,
// // //             child: Container(
// // //               width: 100,
// // //               height: 120,
// // //               decoration: BoxDecoration(
// // //                 color: Colors.white,
// // //                 borderRadius: BorderRadius.circular(14),
// // //                 boxShadow: [
// // //                   BoxShadow(
// // //                     color: AppColors.accentBlue.withOpacity(0.12),
// // //                     blurRadius: 24,
// // //                     offset: const Offset(0, 8),
// // //                   ),
// // //                 ],
// // //               ),
// // //               child: Column(
// // //                 mainAxisAlignment: MainAxisAlignment.center,
// // //                 children: [
// // //                   Row(
// // //                     mainAxisAlignment: MainAxisAlignment.center,
// // //                     children: [_dot(0.8), _dot(0.2), _dot(0.2)],
// // //                   ),
// // //                   const SizedBox(height: 10),
// // //                   Container(
// // //                     width: 36,
// // //                     height: 36,
// // //                     decoration: BoxDecoration(
// // //                       shape: BoxShape.circle,
// // //                       color: AppColors.bgItem,
// // //                       border: Border.all(
// // //                         color: AppColors.accentBlue.withOpacity(0.2),
// // //                         width: 2,
// // //                       ),
// // //                     ),
// // //                     child: Icon(
// // //                       _stepIcon,
// // //                       color: AppColors.accentBlue.withOpacity(0.5),
// // //                       size: 20,
// // //                     ),
// // //                   ),
// // //                   const SizedBox(height: 10),
// // //                   _bar(60, 7),
// // //                   const SizedBox(height: 6),
// // //                   _bar(40, 7),
// // //                   const SizedBox(height: 10),
// // //                   Container(
// // //                     width: 70,
// // //                     height: 20,
// // //                     decoration: BoxDecoration(
// // //                       color: AppColors.bgItem,
// // //                       borderRadius: BorderRadius.circular(10),
// // //                     ),
// // //                     child: Row(
// // //                       children: [
// // //                         const SizedBox(width: 6),
// // //                         Container(
// // //                           width: 10,
// // //                           height: 10,
// // //                           decoration: const BoxDecoration(
// // //                             shape: BoxShape.circle,
// // //                             color: Color(0xFF10B981),
// // //                           ),
// // //                         ),
// // //                         const SizedBox(width: 5),
// // //                         Container(
// // //                           width: 34,
// // //                           height: 5,
// // //                           decoration: BoxDecoration(
// // //                             gradient: AppColors.gradient,
// // //                             borderRadius: BorderRadius.circular(3),
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //           ),
// // //           Positioned(
// // //             top: 0,
// // //             left: 16,
// // //             child: Container(
// // //               width: 36,
// // //               height: 36,
// // //               decoration: BoxDecoration(
// // //                 gradient: AppColors.gradient,
// // //                 borderRadius: BorderRadius.circular(10),
// // //                 boxShadow: [
// // //                   BoxShadow(
// // //                     color: AppColors.accentBlue.withOpacity(0.4),
// // //                     blurRadius: 12,
// // //                     offset: const Offset(0, 4),
// // //                   ),
// // //                 ],
// // //               ),
// // //               child: Icon(
// // //                 _step == 1
// // //                     ? Icons.verified_user_rounded
// // //                     : Icons.business_rounded,
// // //                 color: Colors.white,
// // //                 size: 18,
// // //               ),
// // //             ),
// // //           ),
// // //           Positioned(
// // //             left: 0,
// // //             top: 60,
// // //             child: Container(
// // //               width: 8,
// // //               height: 8,
// // //               decoration: BoxDecoration(
// // //                 shape: BoxShape.circle,
// // //                 color: AppColors.accentBlue.withOpacity(0.3),
// // //               ),
// // //             ),
// // //           ),
// // //           Positioned(
// // //             right: 0,
// // //             top: 70,
// // //             child: Container(
// // //               width: 8,
// // //               height: 8,
// // //               decoration: BoxDecoration(
// // //                 shape: BoxShape.circle,
// // //                 color: AppColors.accentBlue.withOpacity(0.2),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _dot(double opacity) => Container(
// // //     margin: const EdgeInsets.symmetric(horizontal: 3),
// // //     width: 5,
// // //     height: 5,
// // //     decoration: BoxDecoration(
// // //       shape: BoxShape.circle,
// // //       color: AppColors.accentBlue.withOpacity(opacity),
// // //     ),
// // //   );

// // //   Widget _bar(double width, double height) => Container(
// // //     width: width,
// // //     height: height,
// // //     decoration: BoxDecoration(
// // //       color: AppColors.bgItem,
// // //       borderRadius: BorderRadius.circular(4),
// // //     ),
// // //   );

// // //   // ══════════════════════════════════════════════════════════════════════════
// // //   // STEP 1 — Owner Details
// // //   // ══════════════════════════════════════════════════════════════════════════
// // //   Widget _buildStep1(BuildContext context, ResponsiveHelper r) {
// // //     return Form(
// // //       key: _step1Key,
// // //       child: Column(
// // //         mainAxisSize: MainAxisSize.min,
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           _stepHeader('Owner Details', 'Step 1 of 2', r),
// // //           const SizedBox(height: 24),

// // //           _fieldLabel('Full Name', r),
// // //           const SizedBox(height: 8),
// // //           _buildField(
// // //             controller: _nameCtrl,
// // //             hint: 'e.g. Prabhu Kumar',
// // //             icon: Icons.person_outline_rounded,
// // //             validator: Validators.validateFullName,
// // //             r: r,
// // //           ),
// // //           const SizedBox(height: 16),

// // //           // Email + Phone
// // //           Row(
// // //             children: [
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     _fieldLabel('Email Address', r),
// // //                     const SizedBox(height: 8),
// // //                     _buildField(
// // //                       controller: _emailCtrl,
// // //                       hint: 'name@example.com',
// // //                       icon: Icons.email_outlined,
// // //                       keyboardType: TextInputType.emailAddress,
// // //                       validator: Validators.validateEmail,
// // //                       r: r,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 12),
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     _fieldLabel('Mobile Number', r),
// // //                     const SizedBox(height: 8),
// // //                     _buildField(
// // //                       controller: _phoneCtrl,
// // //                       hint: '10-digit number',
// // //                       icon: Icons.phone_outlined,
// // //                       keyboardType: TextInputType.phone,
// // //                       validator: Validators.validatePhoneNumber,
// // //                       r: r,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           const SizedBox(height: 16),

// // //           // Password + Confirm
// // //           Row(
// // //             children: [
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     _fieldLabel('Password', r),
// // //                     const SizedBox(height: 8),
// // //                     _buildField(
// // //                       controller: _passwordCtrl,
// // //                       hint: '••••••••',
// // //                       icon: Icons.lock_outline_rounded,
// // //                       obscure: _obscurePass,
// // //                       suffix: IconButton(
// // //                         icon: Icon(
// // //                           _obscurePass
// // //                               ? Icons.visibility_off_outlined
// // //                               : Icons.visibility_outlined,
// // //                           size: 18,
// // //                           color: AppColors.textMuted,
// // //                         ),
// // //                         onPressed: () =>
// // //                             setState(() => _obscurePass = !_obscurePass),
// // //                       ),
// // //                       validator: Validators.validatePassword,
// // //                       r: r,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 12),
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     _fieldLabel('Confirm Password', r),
// // //                     const SizedBox(height: 8),
// // //                     _buildField(
// // //                       controller: _confirmCtrl,
// // //                       hint: '••••••••',
// // //                       icon: Icons.lock_outline_rounded,
// // //                       obscure: _obscureConfirm,
// // //                       suffix: IconButton(
// // //                         icon: Icon(
// // //                           _obscureConfirm
// // //                               ? Icons.visibility_off_outlined
// // //                               : Icons.visibility_outlined,
// // //                           size: 18,
// // //                           color: AppColors.textMuted,
// // //                         ),
// // //                         onPressed: () =>
// // //                             setState(() => _obscureConfirm = !_obscureConfirm),
// // //                       ),
// // //                       validator: (v) => Validators.validateConfirmPassword(
// // //                         v,
// // //                         _passwordCtrl.text,
// // //                       ),
// // //                       r: r,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           const SizedBox(height: 28),

// // //           _gradientButton(
// // //             label: 'Continue to Firm Details',
// // //             icon: Icons.arrow_forward_rounded,
// // //             onTap: _nextStep,
// // //             r: r,
// // //           ),
// // //           const SizedBox(height: 20),

// // //           Center(
// // //             child: GestureDetector(
// // //               onTap: () => Navigator.pop(context),
// // //               child: Text.rich(
// // //                 TextSpan(
// // //                   text: 'Already have an account? ',
// // //                   style: TextStyle(
// // //                     fontSize: r.getFontSize(13),
// // //                     color: AppColors.textMuted,
// // //                   ),
// // //                   children: [
// // //                     TextSpan(
// // //                       text: 'Sign in',
// // //                       style: TextStyle(
// // //                         fontSize: r.getFontSize(13),
// // //                         fontWeight: FontWeight.w700,
// // //                         color: AppColors.accentBlue,
// // //                       ),
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ══════════════════════════════════════════════════════════════════════════
// // //   // STEP 2 — Firm Details
// // //   // ══════════════════════════════════════════════════════════════════════════
// // //   Widget _buildStep2(BuildContext context, ResponsiveHelper r) {
// // //     return Form(
// // //       key: _step2Key,
// // //       child: Column(
// // //         mainAxisSize: MainAxisSize.min,
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           _stepHeader('Firm Details', 'Step 2 of 2', r),
// // //           const SizedBox(height: 24),

// // //           _fieldLabel('Organization Name', r),
// // //           const SizedBox(height: 8),
// // //           _buildField(
// // //             controller: _orgNameCtrl,
// // //             hint: 'e.g. Rams Tech Circle',
// // //             icon: Icons.business_outlined,
// // //             validator: (v) => (v == null || v.trim().isEmpty)
// // //                 ? 'Organization name is required'
// // //                 : null,
// // //             r: r,
// // //           ),
// // //           const SizedBox(height: 16),

// // //           _fieldLabel('Office Address', r),
// // //           const SizedBox(height: 8),
// // //           _buildField(
// // //             controller: _addressCtrl,
// // //             hint: 'Full office location',
// // //             icon: Icons.location_on_outlined,
// // //             validator: (v) =>
// // //                 (v == null || v.trim().isEmpty) ? 'Address is required' : null,
// // //             r: r,
// // //           ),
// // //           const SizedBox(height: 16),

// // //           // Office Phone + Official Email side by side
// // //           Row(
// // //             children: [
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     _fieldLabel('Office Phone', r),
// // //                     const SizedBox(height: 8),
// // //                     _buildField(
// // //                       controller: _orgPhoneCtrl,
// // //                       hint: '10-digit number',
// // //                       icon: Icons.phone_outlined,
// // //                       keyboardType: TextInputType.phone,
// // //                       r: r,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 12),
// // //               Expanded(
// // //                 child: Column(
// // //                   crossAxisAlignment: CrossAxisAlignment.start,
// // //                   children: [
// // //                     _fieldLabel('Official Email', r),
// // //                     const SizedBox(height: 8),
// // //                     _buildField(
// // //                       controller: _officialEmailCtrl,
// // //                       hint: 'contact@firm.com',
// // //                       icon: Icons.email_outlined,
// // //                       keyboardType: TextInputType.emailAddress,
// // //                       validator: Validators.validateEmail,
// // //                       r: r,
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           const SizedBox(height: 28),

// // //           // Back + Complete
// // //           BlocBuilder<RegistrationBloc, RegistrationState>(
// // //             builder: (ctx, state) {
// // //               final loading = state is RegistrationLoading;
// // //               return Row(
// // //                 children: [
// // //                   GestureDetector(
// // //                     onTap: loading ? null : () => setState(() => _step = 1),
// // //                     child: Container(
// // //                       height: 52,
// // //                       padding: const EdgeInsets.symmetric(horizontal: 20),
// // //                       decoration: BoxDecoration(
// // //                         color: AppColors.bgItem,
// // //                         borderRadius: BorderRadius.circular(12),
// // //                         border: Border.all(
// // //                           color: AppColors.accentBlue.withOpacity(0.3),
// // //                         ),
// // //                       ),
// // //                       child: Row(
// // //                         mainAxisSize: MainAxisSize.min,
// // //                         children: [
// // //                           const Icon(
// // //                             Icons.arrow_back_rounded,
// // //                             color: AppColors.accentBlue,
// // //                             size: 18,
// // //                           ),
// // //                           const SizedBox(width: 6),
// // //                           Text(
// // //                             'Back',
// // //                             style: TextStyle(
// // //                               fontSize: r.getFontSize(14),
// // //                               fontWeight: FontWeight.w600,
// // //                               color: AppColors.accentBlue,
// // //                             ),
// // //                           ),
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 12),
// // //                   Expanded(
// // //                     child: GestureDetector(
// // //                       onTap: loading ? null : () => _submit(ctx),
// // //                       child: Container(
// // //                         height: 52,
// // //                         decoration: BoxDecoration(
// // //                           gradient: loading ? null : AppColors.gradient,
// // //                           color: loading ? AppColors.bgItem : null,
// // //                           borderRadius: BorderRadius.circular(12),
// // //                           boxShadow: loading
// // //                               ? []
// // //                               : [
// // //                                   BoxShadow(
// // //                                     color: AppColors.accentBlue.withOpacity(
// // //                                       0.32,
// // //                                     ),
// // //                                     blurRadius: 16,
// // //                                     offset: const Offset(0, 6),
// // //                                   ),
// // //                                 ],
// // //                         ),
// // //                         child: Center(
// // //                           child: loading
// // //                               ? const SizedBox(
// // //                                   width: 22,
// // //                                   height: 22,
// // //                                   child: CircularProgressIndicator(
// // //                                     color: AppColors.accentBlue,
// // //                                     strokeWidth: 2.5,
// // //                                   ),
// // //                                 )
// // //                               : Text(
// // //                                   'Complete Registration',
// // //                                   style: TextStyle(
// // //                                     fontSize: r.getFontSize(14),
// // //                                     fontWeight: FontWeight.w700,
// // //                                     color: Colors.white,
// // //                                     letterSpacing: 0.3,
// // //                                   ),
// // //                                 ),
// // //                         ),
// // //                       ),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               );
// // //             },
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ══════════════════════════════════════════════════════════════════════════
// // //   // Shared helpers
// // //   // ══════════════════════════════════════════════════════════════════════════

// // //   Widget _stepHeader(String title, String stepLabel, ResponsiveHelper r) {
// // //     return Row(
// // //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //       crossAxisAlignment: CrossAxisAlignment.center,
// // //       children: [
// // //         Text(
// // //           title,
// // //           style: TextStyle(
// // //             fontSize: r.getFontSize(20),
// // //             fontWeight: FontWeight.w800,
// // //             color: AppColors.textPrimary,
// // //           ),
// // //         ),
// // //         Container(
// // //           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
// // //           decoration: BoxDecoration(
// // //             color: AppColors.bgItem,
// // //             borderRadius: BorderRadius.circular(20),
// // //             border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
// // //           ),
// // //           child: Text(
// // //             stepLabel,
// // //             style: TextStyle(
// // //               fontSize: r.getFontSize(12),
// // //               fontWeight: FontWeight.w600,
// // //               color: AppColors.accentBlue,
// // //             ),
// // //           ),
// // //         ),
// // //       ],
// // //     );
// // //   }

// // //   Widget _gradientButton({
// // //     required String label,
// // //     required IconData icon,
// // //     required VoidCallback onTap,
// // //     required ResponsiveHelper r,
// // //   }) {
// // //     return GestureDetector(
// // //       onTap: onTap,
// // //       child: Container(
// // //         width: double.infinity,
// // //         height: 52,
// // //         decoration: BoxDecoration(
// // //           gradient: AppColors.gradient,
// // //           borderRadius: BorderRadius.circular(12),
// // //           boxShadow: [
// // //             BoxShadow(
// // //               color: AppColors.accentBlue.withOpacity(0.32),
// // //               blurRadius: 16,
// // //               offset: const Offset(0, 6),
// // //             ),
// // //           ],
// // //         ),
// // //         child: Center(
// // //           child: Row(
// // //             mainAxisSize: MainAxisSize.min,
// // //             children: [
// // //               Text(
// // //                 label,
// // //                 style: TextStyle(
// // //                   fontSize: r.getFontSize(15),
// // //                   fontWeight: FontWeight.w700,
// // //                   color: Colors.white,
// // //                   letterSpacing: 0.3,
// // //                 ),
// // //               ),
// // //               const SizedBox(width: 8),
// // //               Icon(icon, color: Colors.white, size: 18),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _fieldLabel(String text, ResponsiveHelper r) => Text(
// // //     text,
// // //     style: TextStyle(
// // //       fontSize: r.getFontSize(13),
// // //       fontWeight: FontWeight.w600,
// // //       color: AppColors.textPrimary,
// // //     ),
// // //   );

// // //   Widget _buildField({
// // //     required TextEditingController controller,
// // //     required String hint,
// // //     required IconData icon,
// // //     required ResponsiveHelper r,
// // //     bool obscure = false,
// // //     Widget? suffix,
// // //     TextInputType? keyboardType,
// // //     String? Function(String?)? validator,
// // //   }) {
// // //     return TextFormField(
// // //       controller: controller,
// // //       obscureText: obscure,
// // //       keyboardType: keyboardType,
// // //       validator: validator,
// // //       style: TextStyle(
// // //         fontSize: r.getFontSize(13),
// // //         color: AppColors.textPrimary,
// // //       ),
// // //       decoration: InputDecoration(
// // //         hintText: hint,
// // //         hintStyle: TextStyle(
// // //           fontSize: r.getFontSize(13),
// // //           color: AppColors.textMuted,
// // //         ),
// // //         prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
// // //         suffixIcon: suffix,
// // //         filled: true,
// // //         fillColor: AppColors.bgItem,
// // //         contentPadding: const EdgeInsets.symmetric(
// // //           horizontal: 12,
// // //           vertical: 14,
// // //         ),
// // //         border: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(12),
// // //           borderSide: BorderSide.none,
// // //         ),
// // //         enabledBorder: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(12),
// // //           borderSide: BorderSide(
// // //             color: AppColors.borderColor.withOpacity(0.15),
// // //             width: 1,
// // //           ),
// // //         ),
// // //         focusedBorder: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(12),
// // //           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
// // //         ),
// // //         errorBorder: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(12),
// // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
// // //         ),
// // //         focusedErrorBorder: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(12),
// // //           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
// // //         ),
// // //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// // import 'package:vertical_living/bloc/organization/organization_event.dart';
// // import 'package:vertical_living/bloc/organization/organization_state.dart';
// // import 'package:vertical_living/bloc/registration_bloc.dart';
// // import 'package:vertical_living/models/user_role.dart';
// // import 'package:vertical_living/theme/app_colors.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:vertical_living/utils/validators.dart';
// // import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// // import 'package:vertical_living/views/dashboard/organization_details_page.dart';

// // class RegisterOrgOwnerPage extends StatelessWidget {
// //   const RegisterOrgOwnerPage({Key? key}) : super(key: key);

// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocProvider(
// //       create: (_) => RegistrationBloc(),
// //       child: const _RegisterOrgOwnerView(),
// //     );
// //   }
// // }

// // class _RegisterOrgOwnerView extends StatefulWidget {
// //   const _RegisterOrgOwnerView();

// //   @override
// //   State<_RegisterOrgOwnerView> createState() => _RegisterOrgOwnerViewState();
// // }

// // class _RegisterOrgOwnerViewState extends State<_RegisterOrgOwnerView> {
// //   int _step = 1;

// //   final _step1Key = GlobalKey<FormState>();
// //   final _nameCtrl = TextEditingController();
// //   final _emailCtrl = TextEditingController();
// //   final _phoneCtrl = TextEditingController();
// //   final _passwordCtrl = TextEditingController();
// //   final _confirmCtrl = TextEditingController();
// //   bool _obscurePass = true;
// //   bool _obscureConfirm = true;

// //   final _step2Key = GlobalKey<FormState>();
// //   final _orgNameCtrl = TextEditingController();
// //   final _addressCtrl = TextEditingController();
// //   final _orgPhoneCtrl = TextEditingController();
// //   final _officialEmailCtrl = TextEditingController();

// //   @override
// //   void dispose() {
// //     _nameCtrl.dispose();
// //     _emailCtrl.dispose();
// //     _phoneCtrl.dispose();
// //     _passwordCtrl.dispose();
// //     _confirmCtrl.dispose();
// //     _orgNameCtrl.dispose();
// //     _addressCtrl.dispose();
// //     _orgPhoneCtrl.dispose();
// //     _officialEmailCtrl.dispose();
// //     super.dispose();
// //   }

// //   String get _stepSubtitle => _step == 1
// //       ? 'Create your owner credentials to manage staff,\nclients, and interior projects securely.'
// //       : "Register your firm's details to initialize your\ncustomized workforce dashboard.";

// //   IconData get _stepIcon =>
// //       _step == 1 ? Icons.person_outline_rounded : Icons.apartment_rounded;

// //   void _nextStep() {
// //     if (_step1Key.currentState?.validate() == true) {
// //       setState(() => _step = 2);
// //     }
// //   }

// //   void _submit(BuildContext ctx) {
// //     if (_step2Key.currentState?.validate() == true) {
// //       ctx.read<RegistrationBloc>().add(
// //         OrgOwnerRegistrationSubmitted(
// //           username: _nameCtrl.text.trim(),
// //           email: _emailCtrl.text.trim(),
// //           phoneNo: _phoneCtrl.text.trim(),
// //           password: _passwordCtrl.text,
// //           confirmPassword: _confirmCtrl.text,
// //           organizationName: _orgNameCtrl.text.trim(),
// //           type: 'interior',
// //           address: _addressCtrl.text.trim(),
// //           registeredEntity: _orgNameCtrl.text.trim(),
// //           organizationPhoneNo: _orgPhoneCtrl.text.trim().isEmpty
// //               ? null
// //               : _orgPhoneCtrl.text.trim(),
// //         ),
// //       );
// //     }
// //   }

// //   Future<void> _goToDetails(BuildContext context, UserRole role) async {
// //     showDialog(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (_) => const Center(
// //         child: CircularProgressIndicator(color: AppColors.accentBlue),
// //       ),
// //     );
// //     try {
// //       final bloc = context.read<OrganizationBloc>();
// //       bloc.add(LoadOrganizations());
// //       final orgState = await bloc.stream.firstWhere(
// //         (s) => s is OrganizationLoaded || s is OrganizationError,
// //       );
// //       if (!context.mounted) return;
// //       Navigator.pop(context);
// //       if (orgState is OrganizationLoaded && orgState.organizations.isNotEmpty) {
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(
// //             builder: (_) => BlocProvider.value(
// //               value: bloc,
// //               child: OrganizationDetailsPage(
// //                 organization: orgState.organizations.first,
// //                 userRole: role,
// //               ),
// //             ),
// //           ),
// //         );
// //       } else {
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(
// //             builder: (_) => OrganizationDashboardPage(userRole: role),
// //           ),
// //         );
// //       }
// //     } catch (e) {
// //       if (context.mounted) {
// //         Navigator.pop(context);
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(
// //             builder: (_) => OrganizationDashboardPage(userRole: role),
// //           ),
// //         );
// //       }
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);
// //     final size = MediaQuery.of(context).size;
// //     final isVeryNarrow = size.width < 360;
// //     final isSmallHeight = size.height < 650;
// //     const overlapAmount = 24.0;

// //     return Scaffold(
// //       backgroundColor: AppColors.bgItem,
// //       body: BlocListener<RegistrationBloc, RegistrationState>(
// //         listener: (ctx, state) {
// //           if (state is RegistrationSuccess) {
// //             ToastHelper.showSuccess(state.message);
// //             _goToDetails(context, state.role);
// //           } else if (state is RegistrationFailure) {
// //             ToastHelper.showError(state.error);
// //             ctx.read<RegistrationBloc>().add(RegistrationReset());
// //           }
// //         },
// //         child: SingleChildScrollView(
// //           physics: const ClampingScrollPhysics(),
// //           child: Column(
// //             children: [
// //               // ── Hero banner ──────────────────────────────────────────
// //               Container(
// //                 width: double.infinity,
// //                 decoration: BoxDecoration(
// //                   gradient: LinearGradient(
// //                     begin: Alignment.topLeft,
// //                     end: Alignment.bottomRight,
// //                     colors: [
// //                       AppColors.bgItem,
// //                       AppColors.accentBlue.withOpacity(0.08),
// //                     ],
// //                   ),
// //                 ),
// //                 padding: EdgeInsets.fromLTRB(
// //                   isVeryNarrow ? 20 : 28,
// //                   isSmallHeight ? 36 : 52,
// //                   isVeryNarrow ? 20 : 28,
// //                   isSmallHeight ? 20 + overlapAmount : 28 + overlapAmount,
// //                 ),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Row(
// //                       children: [
// //                         Container(
// //                           width: 36,
// //                           height: 36,
// //                           decoration: BoxDecoration(
// //                             gradient: AppColors.gradient,
// //                             borderRadius: BorderRadius.circular(10),
// //                           ),
// //                           child: const Icon(
// //                             Icons.apartment_rounded,
// //                             color: Colors.white,
// //                             size: 20,
// //                           ),
// //                         ),
// //                         const SizedBox(width: 10),
// //                         const Text(
// //                           'Vertical Living',
// //                           style: TextStyle(
// //                             fontSize: 16,
// //                             fontWeight: FontWeight.w700,
// //                             color: AppColors.textPrimary,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     SizedBox(height: isSmallHeight ? 14 : 20),
// //                     isVeryNarrow
// //                         ? _buildHeroTextBlock(r, isSmallHeight)
// //                         : Row(
// //                             crossAxisAlignment: CrossAxisAlignment.center,
// //                             children: [
// //                               Expanded(
// //                                 child: _buildHeroTextBlock(r, isSmallHeight),
// //                               ),
// //                               if (!isSmallHeight) ...[
// //                                 const SizedBox(width: 12),
// //                                 _buildHeroIllustration(),
// //                               ],
// //                             ],
// //                           ),
// //                   ],
// //                 ),
// //               ),

// //               // ── Form card with Transform.translate overlap ────────────
// //               Transform.translate(
// //                 offset: const Offset(0, -overlapAmount),
// //                 child: Padding(
// //                   padding: EdgeInsets.symmetric(
// //                     horizontal: isVeryNarrow ? 12 : 20,
// //                   ),
// //                   child: Container(
// //                     decoration: BoxDecoration(
// //                       color: Colors.white,
// //                       borderRadius: BorderRadius.circular(24),
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: AppColors.accentBlue.withOpacity(0.10),
// //                           blurRadius: 28,
// //                           offset: const Offset(0, 8),
// //                         ),
// //                       ],
// //                     ),
// //                     padding: EdgeInsets.fromLTRB(
// //                       isVeryNarrow ? 16 : 24,
// //                       24,
// //                       isVeryNarrow ? 16 : 24,
// //                       24,
// //                     ),
// //                     // AnimatedSwitcher instead of IndexedStack — only active
// //                     // child is in the layout tree, avoiding excess height
// //                     child: AnimatedSwitcher(
// //                       duration: const Duration(milliseconds: 250),
// //                       transitionBuilder: (child, anim) =>
// //                           FadeTransition(opacity: anim, child: child),
// //                       child: _step == 1
// //                           ? _buildStep1(
// //                               context,
// //                               r,
// //                               isVeryNarrow,
// //                               key: const ValueKey(1),
// //                             )
// //                           : _buildStep2(
// //                               context,
// //                               r,
// //                               isVeryNarrow,
// //                               key: const ValueKey(2),
// //                             ),
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               // Compensate scroll height for the translate
// //               const SizedBox(height: 32 - overlapAmount),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildHeroTextBlock(ResponsiveHelper r, bool isSmallHeight) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         AnimatedSwitcher(
// //           duration: const Duration(milliseconds: 300),
// //           child: Text(
// //             key: ValueKey(_step),
// //             _step == 1
// //                 ? 'Setup\nAdministrator\nAccount'
// //                 : 'Configure\nOrganization\nProfile',
// //             style: TextStyle(
// //               fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
// //               fontWeight: FontWeight.w800,
// //               color: AppColors.textPrimary,
// //               height: 1.2,
// //             ),
// //           ),
// //         ),
// //         const SizedBox(height: 8),
// //         AnimatedSwitcher(
// //           duration: const Duration(milliseconds: 300),
// //           child: Text(
// //             key: ValueKey('sub$_step'),
// //             _stepSubtitle,
// //             style: TextStyle(
// //               fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
// //               color: AppColors.textSecond,
// //               height: 1.5,
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildHeroIllustration() {
// //     return SizedBox(
// //       width: 120,
// //       height: 130,
// //       child: Stack(
// //         alignment: Alignment.center,
// //         children: [
// //           Positioned(
// //             bottom: 0,
// //             child: Container(
// //               width: 90,
// //               height: 110,
// //               decoration: BoxDecoration(
// //                 color: Colors.white,
// //                 borderRadius: BorderRadius.circular(13),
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
// //                     children: [_dot(0.8), _dot(0.2), _dot(0.2)],
// //                   ),
// //                   const SizedBox(height: 9),
// //                   Container(
// //                     width: 32,
// //                     height: 32,
// //                     decoration: BoxDecoration(
// //                       shape: BoxShape.circle,
// //                       color: AppColors.bgItem,
// //                       border: Border.all(
// //                         color: AppColors.accentBlue.withOpacity(0.2),
// //                         width: 2,
// //                       ),
// //                     ),
// //                     child: Icon(
// //                       _stepIcon,
// //                       color: AppColors.accentBlue.withOpacity(0.5),
// //                       size: 18,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 9),
// //                   _bar(52, 6),
// //                   const SizedBox(height: 5),
// //                   _bar(36, 6),
// //                   const SizedBox(height: 9),
// //                   Container(
// //                     width: 64,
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
// //                           width: 30,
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
// //             left: 12,
// //             child: Container(
// //               width: 32,
// //               height: 32,
// //               decoration: BoxDecoration(
// //                 gradient: AppColors.gradient,
// //                 borderRadius: BorderRadius.circular(9),
// //                 boxShadow: [
// //                   BoxShadow(
// //                     color: AppColors.accentBlue.withOpacity(0.4),
// //                     blurRadius: 12,
// //                     offset: const Offset(0, 4),
// //                   ),
// //                 ],
// //               ),
// //               child: Icon(
// //                 _step == 1
// //                     ? Icons.verified_user_rounded
// //                     : Icons.business_rounded,
// //                 color: Colors.white,
// //                 size: 16,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _dot(double opacity) => Container(
// //     margin: const EdgeInsets.symmetric(horizontal: 3),
// //     width: 5,
// //     height: 5,
// //     decoration: BoxDecoration(
// //       shape: BoxShape.circle,
// //       color: AppColors.accentBlue.withOpacity(opacity),
// //     ),
// //   );

// //   Widget _bar(double width, double height) => Container(
// //     width: width,
// //     height: height,
// //     decoration: BoxDecoration(
// //       color: AppColors.bgItem,
// //       borderRadius: BorderRadius.circular(4),
// //     ),
// //   );

// //   // ── STEP 1 ────────────────────────────────────────────────────────────────
// //   Widget _buildStep1(
// //     BuildContext context,
// //     ResponsiveHelper r,
// //     bool isVeryNarrow, {
// //     Key? key,
// //   }) {
// //     return Form(
// //       key: _step1Key,
// //       child: Column(
// //         key: key,
// //         mainAxisSize: MainAxisSize.min,
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           _stepHeader('Owner Details', 'Step 1 of 2', r),
// //           const SizedBox(height: 20),
// //           _fieldLabel('Full Name', r),
// //           const SizedBox(height: 6),
// //           _buildField(
// //             controller: _nameCtrl,
// //             hint: 'e.g. Prabhu Kumar',
// //             icon: Icons.person_outline_rounded,
// //             validator: Validators.validateFullName,
// //             r: r,
// //           ),
// //           const SizedBox(height: 14),
// //           _twoColumnOrStack(
// //             isVeryNarrow: isVeryNarrow,
// //             left: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 _fieldLabel('Email Address', r),
// //                 const SizedBox(height: 6),
// //                 _buildField(
// //                   controller: _emailCtrl,
// //                   hint: 'name@example.com',
// //                   icon: Icons.email_outlined,
// //                   keyboardType: TextInputType.emailAddress,
// //                   validator: Validators.validateEmail,
// //                   r: r,
// //                 ),
// //               ],
// //             ),
// //             right: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 _fieldLabel('Mobile Number', r),
// //                 const SizedBox(height: 6),
// //                 _buildField(
// //                   controller: _phoneCtrl,
// //                   hint: '10-digit number',
// //                   icon: Icons.phone_outlined,
// //                   keyboardType: TextInputType.phone,
// //                   validator: Validators.validatePhoneNumber,
// //                   r: r,
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 14),
// //           _twoColumnOrStack(
// //             isVeryNarrow: isVeryNarrow,
// //             left: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 _fieldLabel('Password', r),
// //                 const SizedBox(height: 6),
// //                 _buildField(
// //                   controller: _passwordCtrl,
// //                   hint: '••••••••',
// //                   icon: Icons.lock_outline_rounded,
// //                   obscure: _obscurePass,
// //                   suffix: IconButton(
// //                     icon: Icon(
// //                       _obscurePass
// //                           ? Icons.visibility_off_outlined
// //                           : Icons.visibility_outlined,
// //                       size: 17,
// //                       color: AppColors.textMuted,
// //                     ),
// //                     onPressed: () =>
// //                         setState(() => _obscurePass = !_obscurePass),
// //                   ),
// //                   validator: Validators.validatePassword,
// //                   r: r,
// //                 ),
// //               ],
// //             ),
// //             right: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 _fieldLabel('Confirm Password', r),
// //                 const SizedBox(height: 6),
// //                 _buildField(
// //                   controller: _confirmCtrl,
// //                   hint: '••••••••',
// //                   icon: Icons.lock_outline_rounded,
// //                   obscure: _obscureConfirm,
// //                   suffix: IconButton(
// //                     icon: Icon(
// //                       _obscureConfirm
// //                           ? Icons.visibility_off_outlined
// //                           : Icons.visibility_outlined,
// //                       size: 17,
// //                       color: AppColors.textMuted,
// //                     ),
// //                     onPressed: () =>
// //                         setState(() => _obscureConfirm = !_obscureConfirm),
// //                   ),
// //                   validator: (v) =>
// //                       Validators.validateConfirmPassword(v, _passwordCtrl.text),
// //                   r: r,
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 24),
// //           _gradientButton(
// //             label: 'Continue to Firm Details',
// //             icon: Icons.arrow_forward_rounded,
// //             onTap: _nextStep,
// //             r: r,
// //           ),
// //           const SizedBox(height: 16),
// //           Center(
// //             child: GestureDetector(
// //               onTap: () => Navigator.pop(context),
// //               child: Text.rich(
// //                 TextSpan(
// //                   text: 'Already have an account? ',
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(13),
// //                     color: AppColors.textMuted,
// //                   ),
// //                   children: [
// //                     TextSpan(
// //                       text: 'Sign in',
// //                       style: TextStyle(
// //                         fontSize: r.getFontSize(13),
// //                         fontWeight: FontWeight.w700,
// //                         color: AppColors.accentBlue,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ── STEP 2 ────────────────────────────────────────────────────────────────
// //   Widget _buildStep2(
// //     BuildContext context,
// //     ResponsiveHelper r,
// //     bool isVeryNarrow, {
// //     Key? key,
// //   }) {
// //     return Form(
// //       key: _step2Key,
// //       child: Column(
// //         key: key,
// //         mainAxisSize: MainAxisSize.min,
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           _stepHeader('Firm Details', 'Step 2 of 2', r),
// //           const SizedBox(height: 20),
// //           _fieldLabel('Organization Name', r),
// //           const SizedBox(height: 6),
// //           _buildField(
// //             controller: _orgNameCtrl,
// //             hint: 'e.g. Rams Tech Circle',
// //             icon: Icons.business_outlined,
// //             validator: (v) => (v == null || v.trim().isEmpty)
// //                 ? 'Organization name is required'
// //                 : null,
// //             r: r,
// //           ),
// //           const SizedBox(height: 14),
// //           _fieldLabel('Office Address', r),
// //           const SizedBox(height: 6),
// //           _buildField(
// //             controller: _addressCtrl,
// //             hint: 'Full office location',
// //             icon: Icons.location_on_outlined,
// //             validator: (v) =>
// //                 (v == null || v.trim().isEmpty) ? 'Address is required' : null,
// //             r: r,
// //           ),
// //           const SizedBox(height: 14),
// //           _twoColumnOrStack(
// //             isVeryNarrow: isVeryNarrow,
// //             left: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 _fieldLabel('Office Phone', r),
// //                 const SizedBox(height: 6),
// //                 _buildField(
// //                   controller: _orgPhoneCtrl,
// //                   hint: '10-digit number',
// //                   icon: Icons.phone_outlined,
// //                   keyboardType: TextInputType.phone,
// //                   r: r,
// //                 ),
// //               ],
// //             ),
// //             right: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 _fieldLabel('Official Email', r),
// //                 const SizedBox(height: 6),
// //                 _buildField(
// //                   controller: _officialEmailCtrl,
// //                   hint: 'contact@firm.com',
// //                   icon: Icons.email_outlined,
// //                   keyboardType: TextInputType.emailAddress,
// //                   validator: Validators.validateEmail,
// //                   r: r,
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 24),
// //           BlocBuilder<RegistrationBloc, RegistrationState>(
// //             builder: (ctx, state) {
// //               final loading = state is RegistrationLoading;
// //               return Row(
// //                 children: [
// //                   GestureDetector(
// //                     onTap: loading ? null : () => setState(() => _step = 1),
// //                     child: Container(
// //                       height: 50,
// //                       padding: const EdgeInsets.symmetric(horizontal: 18),
// //                       decoration: BoxDecoration(
// //                         color: AppColors.bgItem,
// //                         borderRadius: BorderRadius.circular(12),
// //                         border: Border.all(
// //                           color: AppColors.accentBlue.withOpacity(0.3),
// //                         ),
// //                       ),
// //                       child: Row(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           const Icon(
// //                             Icons.arrow_back_rounded,
// //                             color: AppColors.accentBlue,
// //                             size: 17,
// //                           ),
// //                           const SizedBox(width: 5),
// //                           Text(
// //                             'Back',
// //                             style: TextStyle(
// //                               fontSize: r.getFontSize(13),
// //                               fontWeight: FontWeight.w600,
// //                               color: AppColors.accentBlue,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   Expanded(
// //                     child: GestureDetector(
// //                       onTap: loading ? null : () => _submit(ctx),
// //                       child: Container(
// //                         height: 50,
// //                         decoration: BoxDecoration(
// //                           gradient: loading ? null : AppColors.gradient,
// //                           color: loading ? AppColors.bgItem : null,
// //                           borderRadius: BorderRadius.circular(12),
// //                           boxShadow: loading
// //                               ? []
// //                               : [
// //                                   BoxShadow(
// //                                     color: AppColors.accentBlue.withOpacity(
// //                                       0.32,
// //                                     ),
// //                                     blurRadius: 16,
// //                                     offset: const Offset(0, 6),
// //                                   ),
// //                                 ],
// //                         ),
// //                         child: Center(
// //                           child: loading
// //                               ? const SizedBox(
// //                                   width: 22,
// //                                   height: 22,
// //                                   child: CircularProgressIndicator(
// //                                     color: AppColors.accentBlue,
// //                                     strokeWidth: 2.5,
// //                                   ),
// //                                 )
// //                               : Text(
// //                                   'Complete Registration',
// //                                   style: TextStyle(
// //                                     fontSize: r.getFontSize(13),
// //                                     fontWeight: FontWeight.w700,
// //                                     color: Colors.white,
// //                                     letterSpacing: 0.3,
// //                                   ),
// //                                 ),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               );
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ── Helpers ───────────────────────────────────────────────────────────────

// //   /// Renders two widgets side-by-side on normal screens,
// //   /// stacked vertically on very narrow (< 360px) screens.
// //   Widget _twoColumnOrStack({
// //     required bool isVeryNarrow,
// //     required Widget left,
// //     required Widget right,
// //   }) {
// //     if (isVeryNarrow) {
// //       return Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [left, const SizedBox(height: 14), right],
// //       );
// //     }
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Expanded(child: left),
// //         const SizedBox(width: 10),
// //         Expanded(child: right),
// //       ],
// //     );
// //   }

// //   Widget _stepHeader(String title, String stepLabel, ResponsiveHelper r) {
// //     return Row(
// //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //       crossAxisAlignment: CrossAxisAlignment.center,
// //       children: [
// //         Flexible(
// //           child: Text(
// //             title,
// //             style: TextStyle(
// //               fontSize: r.getFontSize(19),
// //               fontWeight: FontWeight.w800,
// //               color: AppColors.textPrimary,
// //             ),
// //           ),
// //         ),
// //         const SizedBox(width: 8),
// //         Container(
// //           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
// //           decoration: BoxDecoration(
// //             color: AppColors.bgItem,
// //             borderRadius: BorderRadius.circular(20),
// //             border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
// //           ),
// //           child: Text(
// //             stepLabel,
// //             style: TextStyle(
// //               fontSize: r.getFontSize(11),
// //               fontWeight: FontWeight.w600,
// //               color: AppColors.accentBlue,
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _gradientButton({
// //     required String label,
// //     required IconData icon,
// //     required VoidCallback onTap,
// //     required ResponsiveHelper r,
// //   }) {
// //     return GestureDetector(
// //       onTap: onTap,
// //       child: Container(
// //         width: double.infinity,
// //         height: 50,
// //         decoration: BoxDecoration(
// //           gradient: AppColors.gradient,
// //           borderRadius: BorderRadius.circular(12),
// //           boxShadow: [
// //             BoxShadow(
// //               color: AppColors.accentBlue.withOpacity(0.32),
// //               blurRadius: 16,
// //               offset: const Offset(0, 6),
// //             ),
// //           ],
// //         ),
// //         child: Center(
// //           child: Row(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               Flexible(
// //                 child: Text(
// //                   label,
// //                   overflow: TextOverflow.ellipsis,
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(14),
// //                     fontWeight: FontWeight.w700,
// //                     color: Colors.white,
// //                     letterSpacing: 0.3,
// //                   ),
// //                 ),
// //               ),
// //               const SizedBox(width: 8),
// //               Icon(icon, color: Colors.white, size: 17),
// //             ],
// //           ),
// //         ),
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
// //         prefixIcon: Icon(icon, size: 17, color: AppColors.textMuted),
// //         suffixIcon: suffix,
// //         filled: true,
// //         fillColor: AppColors.bgItem,
// //         contentPadding: const EdgeInsets.symmetric(
// //           horizontal: 12,
// //           vertical: 13,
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
// //         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_event.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/bloc/registration_bloc.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/SessionpermissionService.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/validators.dart';
// import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
// import 'package:vertical_living/views/dashboard/organization_details_page.dart';
// import 'package:vertical_living/main.dart';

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

// class _RegisterOrgOwnerView extends StatefulWidget {
//   const _RegisterOrgOwnerView();

//   @override
//   State<_RegisterOrgOwnerView> createState() => _RegisterOrgOwnerViewState();
// }

// class _RegisterOrgOwnerViewState extends State<_RegisterOrgOwnerView> {
//   int _step = 1;

//   final _step1Key = GlobalKey<FormState>();
//   final _nameCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();
//   final _phoneCtrl = TextEditingController();
//   final _passwordCtrl = TextEditingController();
//   final _confirmCtrl = TextEditingController();
//   bool _obscurePass = true;
//   bool _obscureConfirm = true;

//   final _step2Key = GlobalKey<FormState>();
//   final _orgNameCtrl = TextEditingController();
//   final _addressCtrl = TextEditingController();
//   final _orgPhoneCtrl = TextEditingController();
//   final _officialEmailCtrl = TextEditingController();

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _emailCtrl.dispose();
//     _phoneCtrl.dispose();
//     _passwordCtrl.dispose();
//     _confirmCtrl.dispose();
//     _orgNameCtrl.dispose();
//     _addressCtrl.dispose();
//     _orgPhoneCtrl.dispose();
//     _officialEmailCtrl.dispose();
//     super.dispose();
//   }

//   String get _stepSubtitle => _step == 1
//       ? 'Create your owner credentials to manage staff,\nclients, and interior projects securely.'
//       : "Register your firm's details to initialize your\ncustomized workforce dashboard.";

//   IconData get _stepIcon =>
//       _step == 1 ? Icons.person_outline_rounded : Icons.apartment_rounded;

//   void _nextStep() {
//     if (_step1Key.currentState?.validate() == true) {
//       setState(() => _step = 2);
//     }
//   }

//   void _submit(BuildContext ctx) {
//     if (_step2Key.currentState?.validate() == true) {
//       ctx.read<RegistrationBloc>().add(
//         OrgOwnerRegistrationSubmitted(
//           username: _nameCtrl.text.trim(),
//           email: _emailCtrl.text.trim(),
//           phoneNo: _phoneCtrl.text.trim(),
//           password: _passwordCtrl.text,
//           confirmPassword: _confirmCtrl.text,
//           organizationName: _orgNameCtrl.text.trim(),
//           type: 'interior',
//           address: _addressCtrl.text.trim(),
//           registeredEntity: _orgNameCtrl.text.trim(),
//           organizationPhoneNo: _orgPhoneCtrl.text.trim().isEmpty
//               ? null
//               : _orgPhoneCtrl.text.trim(),
//         ),
//       );
//     }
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
//       // Same as the login flow — owners bypass permission checks entirely,
//       // but this keeps both entry points consistent and the call is cheap.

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
//     final r = ResponsiveHelper(context);
//     final size = MediaQuery.of(context).size;
//     final isVeryNarrow = size.width < 360;
//     final isSmallHeight = size.height < 650;
//     const overlapAmount = 24.0;

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       body: BlocListener<RegistrationBloc, RegistrationState>(
//         listener: (ctx, state) {
//           if (state is RegistrationSuccess) {
//             ToastHelper.showSuccess(state.message);
//             _goToDetails(context, state.role);
//           } else if (state is RegistrationFailure) {
//             ToastHelper.showError(state.error);
//             ctx.read<RegistrationBloc>().add(RegistrationReset());
//           }
//         },
//         child: SingleChildScrollView(
//           physics: const ClampingScrollPhysics(),
//           child: Column(
//             children: [
//               // ── Hero banner ──────────────────────────────────────────
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       AppColors.bgItem,
//                       AppColors.accentBlue.withOpacity(0.08),
//                     ],
//                   ),
//                 ),
//                 padding: EdgeInsets.fromLTRB(
//                   isVeryNarrow ? 20 : 28,
//                   isSmallHeight ? 36 : 52,
//                   isVeryNarrow ? 20 : 28,
//                   isSmallHeight ? 20 + overlapAmount : 28 + overlapAmount,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           width: 36,
//                           height: 36,
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: const Icon(
//                             Icons.apartment_rounded,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         const Text(
//                           'Vertical Living',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textPrimary,
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: isSmallHeight ? 14 : 20),
//                     isVeryNarrow
//                         ? _buildHeroTextBlock(r, isSmallHeight)
//                         : Row(
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             children: [
//                               Expanded(
//                                 child: _buildHeroTextBlock(r, isSmallHeight),
//                               ),
//                               if (!isSmallHeight) ...[
//                                 const SizedBox(width: 12),
//                                 _buildHeroIllustration(),
//                               ],
//                             ],
//                           ),
//                   ],
//                 ),
//               ),

//               // ── Form card with Transform.translate overlap ────────────
//               Transform.translate(
//                 offset: const Offset(0, -overlapAmount),
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: isVeryNarrow ? 12 : 20,
//                   ),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(24),
//                       boxShadow: [
//                         BoxShadow(
//                           color: AppColors.accentBlue.withOpacity(0.10),
//                           blurRadius: 28,
//                           offset: const Offset(0, 8),
//                         ),
//                       ],
//                     ),
//                     padding: EdgeInsets.fromLTRB(
//                       isVeryNarrow ? 16 : 24,
//                       24,
//                       isVeryNarrow ? 16 : 24,
//                       24,
//                     ),
//                     // AnimatedSwitcher instead of IndexedStack — only active
//                     // child is in the layout tree, avoiding excess height
//                     child: AnimatedSwitcher(
//                       duration: const Duration(milliseconds: 250),
//                       transitionBuilder: (child, anim) =>
//                           FadeTransition(opacity: anim, child: child),
//                       child: _step == 1
//                           ? _buildStep1(
//                               context,
//                               r,
//                               isVeryNarrow,
//                               key: const ValueKey(1),
//                             )
//                           : _buildStep2(
//                               context,
//                               r,
//                               isVeryNarrow,
//                               key: const ValueKey(2),
//                             ),
//                     ),
//                   ),
//                 ),
//               ),
//               // Compensate scroll height for the translate
//               const SizedBox(height: 32 - overlapAmount),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeroTextBlock(ResponsiveHelper r, bool isSmallHeight) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AnimatedSwitcher(
//           duration: const Duration(milliseconds: 300),
//           child: Text(
//             key: ValueKey(_step),
//             _step == 1
//                 ? 'Setup\nAdministrator\nAccount'
//                 : 'Configure\nOrganization\nProfile',
//             style: TextStyle(
//               fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//               height: 1.2,
//             ),
//           ),
//         ),
//         const SizedBox(height: 8),
//         AnimatedSwitcher(
//           duration: const Duration(milliseconds: 300),
//           child: Text(
//             key: ValueKey('sub$_step'),
//             _stepSubtitle,
//             style: TextStyle(
//               fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
//               color: AppColors.textSecond,
//               height: 1.5,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildHeroIllustration() {
//     return SizedBox(
//       width: 120,
//       height: 130,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Positioned(
//             bottom: 0,
//             child: Container(
//               width: 90,
//               height: 110,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(13),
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
//                     children: [_dot(0.8), _dot(0.2), _dot(0.2)],
//                   ),
//                   const SizedBox(height: 9),
//                   Container(
//                     width: 32,
//                     height: 32,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       color: AppColors.bgItem,
//                       border: Border.all(
//                         color: AppColors.accentBlue.withOpacity(0.2),
//                         width: 2,
//                       ),
//                     ),
//                     child: Icon(
//                       _stepIcon,
//                       color: AppColors.accentBlue.withOpacity(0.5),
//                       size: 18,
//                     ),
//                   ),
//                   const SizedBox(height: 9),
//                   _bar(52, 6),
//                   const SizedBox(height: 5),
//                   _bar(36, 6),
//                   const SizedBox(height: 9),
//                   Container(
//                     width: 64,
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
//                           width: 30,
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
//             left: 12,
//             child: Container(
//               width: 32,
//               height: 32,
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(9),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.accentBlue.withOpacity(0.4),
//                     blurRadius: 12,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Icon(
//                 _step == 1
//                     ? Icons.verified_user_rounded
//                     : Icons.business_rounded,
//                 color: Colors.white,
//                 size: 16,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _dot(double opacity) => Container(
//     margin: const EdgeInsets.symmetric(horizontal: 3),
//     width: 5,
//     height: 5,
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       color: AppColors.accentBlue.withOpacity(opacity),
//     ),
//   );

//   Widget _bar(double width, double height) => Container(
//     width: width,
//     height: height,
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(4),
//     ),
//   );

//   // ── STEP 1 ────────────────────────────────────────────────────────────────
//   Widget _buildStep1(
//     BuildContext context,
//     ResponsiveHelper r,
//     bool isVeryNarrow, {
//     Key? key,
//   }) {
//     return Form(
//       key: _step1Key,
//       child: Column(
//         key: key,
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _stepHeader('Owner Details', 'Step 1 of 2', r),
//           const SizedBox(height: 20),
//           _fieldLabel('Full Name', r),
//           const SizedBox(height: 6),
//           _buildField(
//             controller: _nameCtrl,
//             hint: 'e.g. Prabhu Kumar',
//             icon: Icons.person_outline_rounded,
//             validator: Validators.validateFullName,
//             r: r,
//           ),
//           const SizedBox(height: 14),
//           _twoColumnOrStack(
//             isVeryNarrow: isVeryNarrow,
//             left: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _fieldLabel('Email Address', r),
//                 const SizedBox(height: 6),
//                 _buildField(
//                   controller: _emailCtrl,
//                   hint: 'name@example.com',
//                   icon: Icons.email_outlined,
//                   keyboardType: TextInputType.emailAddress,
//                   validator: Validators.validateEmail,
//                   r: r,
//                 ),
//               ],
//             ),
//             right: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _fieldLabel('Mobile Number', r),
//                 const SizedBox(height: 6),
//                 _buildField(
//                   controller: _phoneCtrl,
//                   hint: '10-digit number',
//                   icon: Icons.phone_outlined,
//                   keyboardType: TextInputType.phone,
//                   validator: Validators.validatePhoneNumber,
//                   r: r,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 14),
//           _twoColumnOrStack(
//             isVeryNarrow: isVeryNarrow,
//             left: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _fieldLabel('Password', r),
//                 const SizedBox(height: 6),
//                 _buildField(
//                   controller: _passwordCtrl,
//                   hint: '••••••••',
//                   icon: Icons.lock_outline_rounded,
//                   obscure: _obscurePass,
//                   suffix: IconButton(
//                     icon: Icon(
//                       _obscurePass
//                           ? Icons.visibility_off_outlined
//                           : Icons.visibility_outlined,
//                       size: 17,
//                       color: AppColors.textMuted,
//                     ),
//                     onPressed: () =>
//                         setState(() => _obscurePass = !_obscurePass),
//                   ),
//                   validator: Validators.validatePassword,
//                   r: r,
//                 ),
//               ],
//             ),
//             right: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _fieldLabel('Confirm Password', r),
//                 const SizedBox(height: 6),
//                 _buildField(
//                   controller: _confirmCtrl,
//                   hint: '••••••••',
//                   icon: Icons.lock_outline_rounded,
//                   obscure: _obscureConfirm,
//                   suffix: IconButton(
//                     icon: Icon(
//                       _obscureConfirm
//                           ? Icons.visibility_off_outlined
//                           : Icons.visibility_outlined,
//                       size: 17,
//                       color: AppColors.textMuted,
//                     ),
//                     onPressed: () =>
//                         setState(() => _obscureConfirm = !_obscureConfirm),
//                   ),
//                   validator: (v) =>
//                       Validators.validateConfirmPassword(v, _passwordCtrl.text),
//                   r: r,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 24),
//           _gradientButton(
//             label: 'Continue to Firm Details',
//             icon: Icons.arrow_forward_rounded,
//             onTap: _nextStep,
//             r: r,
//           ),
//           const SizedBox(height: 16),
//           Center(
//             child: GestureDetector(
//               onTap: () => Navigator.pop(context),
//               child: Text.rich(
//                 TextSpan(
//                   text: 'Already have an account? ',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(13),
//                     color: AppColors.textMuted,
//                   ),
//                   children: [
//                     TextSpan(
//                       text: 'Sign in',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(13),
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── STEP 2 ────────────────────────────────────────────────────────────────
//   Widget _buildStep2(
//     BuildContext context,
//     ResponsiveHelper r,
//     bool isVeryNarrow, {
//     Key? key,
//   }) {
//     return Form(
//       key: _step2Key,
//       child: Column(
//         key: key,
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _stepHeader('Firm Details', 'Step 2 of 2', r),
//           const SizedBox(height: 20),
//           _fieldLabel('Organization Name', r),
//           const SizedBox(height: 6),
//           _buildField(
//             controller: _orgNameCtrl,
//             hint: 'e.g. Rams Tech Circle',
//             icon: Icons.business_outlined,
//             validator: (v) => (v == null || v.trim().isEmpty)
//                 ? 'Organization name is required'
//                 : null,
//             r: r,
//           ),
//           const SizedBox(height: 14),
//           _fieldLabel('Office Address', r),
//           const SizedBox(height: 6),
//           _buildField(
//             controller: _addressCtrl,
//             hint: 'Full office location',
//             icon: Icons.location_on_outlined,
//             validator: (v) =>
//                 (v == null || v.trim().isEmpty) ? 'Address is required' : null,
//             r: r,
//           ),
//           const SizedBox(height: 14),
//           _twoColumnOrStack(
//             isVeryNarrow: isVeryNarrow,
//             left: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _fieldLabel('Office Phone', r),
//                 const SizedBox(height: 6),
//                 _buildField(
//                   controller: _orgPhoneCtrl,
//                   hint: '10-digit number',
//                   icon: Icons.phone_outlined,
//                   keyboardType: TextInputType.phone,
//                   r: r,
//                 ),
//               ],
//             ),
//             right: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _fieldLabel('Official Email', r),
//                 const SizedBox(height: 6),
//                 _buildField(
//                   controller: _officialEmailCtrl,
//                   hint: 'contact@firm.com',
//                   icon: Icons.email_outlined,
//                   keyboardType: TextInputType.emailAddress,
//                   validator: Validators.validateEmail,
//                   r: r,
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 24),
//           BlocBuilder<RegistrationBloc, RegistrationState>(
//             builder: (ctx, state) {
//               final loading = state is RegistrationLoading;
//               return Row(
//                 children: [
//                   GestureDetector(
//                     onTap: loading ? null : () => setState(() => _step = 1),
//                     child: Container(
//                       height: 50,
//                       padding: const EdgeInsets.symmetric(horizontal: 18),
//                       decoration: BoxDecoration(
//                         color: AppColors.bgItem,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(
//                           color: AppColors.accentBlue.withOpacity(0.3),
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Icon(
//                             Icons.arrow_back_rounded,
//                             color: AppColors.accentBlue,
//                             size: 17,
//                           ),
//                           const SizedBox(width: 5),
//                           Text(
//                             'Back',
//                             style: TextStyle(
//                               fontSize: r.getFontSize(13),
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.accentBlue,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: loading ? null : () => _submit(ctx),
//                       child: Container(
//                         height: 50,
//                         decoration: BoxDecoration(
//                           gradient: loading ? null : AppColors.gradient,
//                           color: loading ? AppColors.bgItem : null,
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: loading
//                               ? []
//                               : [
//                                   BoxShadow(
//                                     color: AppColors.accentBlue.withOpacity(
//                                       0.32,
//                                     ),
//                                     blurRadius: 16,
//                                     offset: const Offset(0, 6),
//                                   ),
//                                 ],
//                         ),
//                         child: Center(
//                           child: loading
//                               ? const SizedBox(
//                                   width: 22,
//                                   height: 22,
//                                   child: CircularProgressIndicator(
//                                     color: AppColors.accentBlue,
//                                     strokeWidth: 2.5,
//                                   ),
//                                 )
//                               : Text(
//                                   'Complete Registration',
//                                   style: TextStyle(
//                                     fontSize: r.getFontSize(13),
//                                     fontWeight: FontWeight.w700,
//                                     color: Colors.white,
//                                     letterSpacing: 0.3,
//                                   ),
//                                 ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Helpers ───────────────────────────────────────────────────────────────

//   /// Renders two widgets side-by-side on normal screens,
//   /// stacked vertically on very narrow (< 360px) screens.
//   Widget _twoColumnOrStack({
//     required bool isVeryNarrow,
//     required Widget left,
//     required Widget right,
//   }) {
//     if (isVeryNarrow) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [left, const SizedBox(height: 14), right],
//       );
//     }
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Expanded(child: left),
//         const SizedBox(width: 10),
//         Expanded(child: right),
//       ],
//     );
//   }

//   Widget _stepHeader(String title, String stepLabel, ResponsiveHelper r) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         Flexible(
//           child: Text(
//             title,
//             style: TextStyle(
//               fontSize: r.getFontSize(19),
//               fontWeight: FontWeight.w800,
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
//           ),
//           child: Text(
//             stepLabel,
//             style: TextStyle(
//               fontSize: r.getFontSize(11),
//               fontWeight: FontWeight.w600,
//               color: AppColors.accentBlue,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _gradientButton({
//     required String label,
//     required IconData icon,
//     required VoidCallback onTap,
//     required ResponsiveHelper r,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: double.infinity,
//         height: 50,
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.accentBlue.withOpacity(0.32),
//               blurRadius: 16,
//               offset: const Offset(0, 6),
//             ),
//           ],
//         ),
//         child: Center(
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Flexible(
//                 child: Text(
//                   label,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     fontWeight: FontWeight.w700,
//                     color: Colors.white,
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Icon(icon, color: Colors.white, size: 17),
//             ],
//           ),
//         ),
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
//         prefixIcon: Icon(icon, size: 17, color: AppColors.textMuted),
//         suffixIcon: suffix,
//         filled: true,
//         fillColor: AppColors.bgItem,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 13,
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
//         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/authscope.dart';
import 'package:vertical_living/bloc/registration_bloc.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/validators.dart';

// ── FIX ──────────────────────────────────────────────────────────────────
// _goToDetails used to load the org list and Navigator.pushReplacement
// directly to OrganizationDetailsPage or OrganizationDashboardPage — an
// exact copy of the bug that used to live in CommonLoginPage's own
// _goToDetails. A fresh signup would flash the dashboard, then something
// (a resize, a resume, any MyApp rebuild) would swap `home:` back to
// whatever MyApp's stale _currentIsLoggedIn/_currentUserRole said, since
// this page never told MyApp a new account had just logged in.
//
// Now on RegistrationSuccess it just calls
// AuthScope.of(context).loginSuccess(role). MyApp owns loading the org and
// deciding the screen — same as the fixed CommonLoginPage.
class RegisterOrgOwnerPage extends StatelessWidget {
  const RegisterOrgOwnerPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegistrationBloc(),
      child: const _RegisterOrgOwnerView(),
    );
  }
}

class _RegisterOrgOwnerView extends StatefulWidget {
  const _RegisterOrgOwnerView();

  @override
  State<_RegisterOrgOwnerView> createState() => _RegisterOrgOwnerViewState();
}

class _RegisterOrgOwnerViewState extends State<_RegisterOrgOwnerView> {
  int _step = 1;

  final _step1Key = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  final _step2Key = GlobalKey<FormState>();
  final _orgNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _orgPhoneCtrl = TextEditingController();
  final _officialEmailCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _orgNameCtrl.dispose();
    _addressCtrl.dispose();
    _orgPhoneCtrl.dispose();
    _officialEmailCtrl.dispose();
    super.dispose();
  }

  String get _stepSubtitle => _step == 1
      ? 'Create your owner credentials to manage staff,\nclients, and interior projects securely.'
      : "Register your firm's details to initialize your\ncustomized workforce dashboard.";

  IconData get _stepIcon =>
      _step == 1 ? Icons.person_outline_rounded : Icons.apartment_rounded;

  void _nextStep() {
    if (_step1Key.currentState?.validate() == true) {
      setState(() => _step = 2);
    }
  }

  void _submit(BuildContext ctx) {
    if (_step2Key.currentState?.validate() == true) {
      ctx.read<RegistrationBloc>().add(
        OrgOwnerRegistrationSubmitted(
          username: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phoneNo: _phoneCtrl.text.trim(),
          password: _passwordCtrl.text,
          confirmPassword: _confirmCtrl.text,
          organizationName: _orgNameCtrl.text.trim(),
          type: 'interior',
          address: _addressCtrl.text.trim(),
          registeredEntity: _orgNameCtrl.text.trim(),
          organizationPhoneNo: _orgPhoneCtrl.text.trim().isEmpty
              ? null
              : _orgPhoneCtrl.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final size = MediaQuery.of(context).size;
    final isVeryNarrow = size.width < 360;
    final isSmallHeight = size.height < 650;
    const overlapAmount = 24.0;

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      body: BlocListener<RegistrationBloc, RegistrationState>(
        listener: (ctx, state) {
          if (state is RegistrationSuccess) {
            ToastHelper.showSuccess(state.message);
            // MyApp takes it from here via AuthScope.
            AuthScope.of(context).loginSuccess(state.role);
          } else if (state is RegistrationFailure) {
            ToastHelper.showError(state.error);
            ctx.read<RegistrationBloc>().add(RegistrationReset());
          }
        },
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            children: [
              // ── Hero banner ──────────────────────────────────────────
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
                        ? _buildHeroTextBlock(r, isSmallHeight)
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: _buildHeroTextBlock(r, isSmallHeight),
                              ),
                              if (!isSmallHeight) ...[
                                const SizedBox(width: 12),
                                _buildHeroIllustration(),
                              ],
                            ],
                          ),
                  ],
                ),
              ),

              // ── Form card with Transform.translate overlap ────────────
              Transform.translate(
                offset: const Offset(0, -overlapAmount),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isVeryNarrow ? 12 : 20,
                  ),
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
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: _step == 1
                          ? _buildStep1(
                              context,
                              r,
                              isVeryNarrow,
                              key: const ValueKey(1),
                            )
                          : _buildStep2(
                              context,
                              r,
                              isVeryNarrow,
                              key: const ValueKey(2),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32 - overlapAmount),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroTextBlock(ResponsiveHelper r, bool isSmallHeight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            key: ValueKey(_step),
            _step == 1
                ? 'Setup\nAdministrator\nAccount'
                : 'Configure\nOrganization\nProfile',
            style: TextStyle(
              fontSize: r.getFontSize(isSmallHeight ? 18 : 22),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            key: ValueKey('sub$_step'),
            _stepSubtitle,
            style: TextStyle(
              fontSize: r.getFontSize(isSmallHeight ? 11 : 12),
              color: AppColors.textSecond,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroIllustration() {
    return SizedBox(
      width: 120,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 90,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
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
                    children: [_dot(0.8), _dot(0.2), _dot(0.2)],
                  ),
                  const SizedBox(height: 9),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.bgItem,
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.2),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      _stepIcon,
                      color: AppColors.accentBlue.withOpacity(0.5),
                      size: 18,
                    ),
                  ),
                  const SizedBox(height: 9),
                  _bar(52, 6),
                  const SizedBox(height: 5),
                  _bar(36, 6),
                  const SizedBox(height: 9),
                  Container(
                    width: 64,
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
                          width: 30,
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
            left: 12,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                _step == 1
                    ? Icons.verified_user_rounded
                    : Icons.business_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(double opacity) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 3),
    width: 5,
    height: 5,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.accentBlue.withOpacity(opacity),
    ),
  );

  Widget _bar(double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(4),
    ),
  );

  // ── STEP 1 ────────────────────────────────────────────────────────────────
  Widget _buildStep1(
    BuildContext context,
    ResponsiveHelper r,
    bool isVeryNarrow, {
    Key? key,
  }) {
    return Form(
      key: _step1Key,
      child: Column(
        key: key,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader('Owner Details', 'Step 1 of 2', r),
          const SizedBox(height: 20),
          _fieldLabel('Full Name', r),
          const SizedBox(height: 6),
          _buildField(
            controller: _nameCtrl,
            hint: 'e.g. Prabhu Kumar',
            icon: Icons.person_outline_rounded,
            validator: Validators.validateFullName,
            r: r,
          ),
          const SizedBox(height: 14),
          _twoColumnOrStack(
            isVeryNarrow: isVeryNarrow,
            left: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Email Address', r),
                const SizedBox(height: 6),
                _buildField(
                  controller: _emailCtrl,
                  hint: 'name@example.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                  r: r,
                ),
              ],
            ),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Mobile Number', r),
                const SizedBox(height: 6),
                _buildField(
                  controller: _phoneCtrl,
                  hint: '10-digit number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: Validators.validatePhoneNumber,
                  r: r,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _twoColumnOrStack(
            isVeryNarrow: isVeryNarrow,
            left: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Password', r),
                const SizedBox(height: 6),
                _buildField(
                  controller: _passwordCtrl,
                  hint: '••••••••',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscurePass,
                  suffix: IconButton(
                    icon: Icon(
                      _obscurePass
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 17,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                  ),
                  validator: Validators.validatePassword,
                  r: r,
                ),
              ],
            ),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Confirm Password', r),
                const SizedBox(height: 6),
                _buildField(
                  controller: _confirmCtrl,
                  hint: '••••••••',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscureConfirm,
                  suffix: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 17,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  validator: (v) =>
                      Validators.validateConfirmPassword(v, _passwordCtrl.text),
                  r: r,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _gradientButton(
            label: 'Continue to Firm Details',
            icon: Icons.arrow_forward_rounded,
            onTap: _nextStep,
            r: r,
          ),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text.rich(
                TextSpan(
                  text: 'Already have an account? ',
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
                    color: AppColors.textMuted,
                  ),
                  children: [
                    TextSpan(
                      text: 'Sign in',
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── STEP 2 ────────────────────────────────────────────────────────────────
  Widget _buildStep2(
    BuildContext context,
    ResponsiveHelper r,
    bool isVeryNarrow, {
    Key? key,
  }) {
    return Form(
      key: _step2Key,
      child: Column(
        key: key,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader('Firm Details', 'Step 2 of 2', r),
          const SizedBox(height: 20),
          _fieldLabel('Organization Name', r),
          const SizedBox(height: 6),
          _buildField(
            controller: _orgNameCtrl,
            hint: 'e.g. Rams Tech Circle',
            icon: Icons.business_outlined,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Organization name is required'
                : null,
            r: r,
          ),
          const SizedBox(height: 14),
          _fieldLabel('Office Address', r),
          const SizedBox(height: 6),
          _buildField(
            controller: _addressCtrl,
            hint: 'Full office location',
            icon: Icons.location_on_outlined,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Address is required' : null,
            r: r,
          ),
          const SizedBox(height: 14),
          _twoColumnOrStack(
            isVeryNarrow: isVeryNarrow,
            left: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Office Phone', r),
                const SizedBox(height: 6),
                _buildField(
                  controller: _orgPhoneCtrl,
                  hint: '10-digit number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  r: r,
                ),
              ],
            ),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Official Email', r),
                const SizedBox(height: 6),
                _buildField(
                  controller: _officialEmailCtrl,
                  hint: 'contact@firm.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.validateEmail,
                  r: r,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          BlocBuilder<RegistrationBloc, RegistrationState>(
            builder: (ctx, state) {
              final loading = state is RegistrationLoading;
              return Row(
                children: [
                  GestureDetector(
                    onTap: loading ? null : () => setState(() => _step = 1),
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.accentBlue.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.accentBlue,
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Back',
                            style: TextStyle(
                              fontSize: r.getFontSize(13),
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: loading ? null : () => _submit(ctx),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: loading ? null : AppColors.gradient,
                          color: loading ? AppColors.bgItem : null,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: loading
                              ? []
                              : [
                                  BoxShadow(
                                    color: AppColors.accentBlue.withOpacity(
                                      0.32,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: AppColors.accentBlue,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  'Complete Registration',
                                  style: TextStyle(
                                    fontSize: r.getFontSize(13),
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Renders two widgets side-by-side on normal screens,
  /// stacked vertically on very narrow (< 360px) screens.
  Widget _twoColumnOrStack({
    required bool isVeryNarrow,
    required Widget left,
    required Widget right,
  }) {
    if (isVeryNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [left, const SizedBox(height: 14), right],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    );
  }

  Widget _stepHeader(String title, String stepLabel, ResponsiveHelper r) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              fontSize: r.getFontSize(19),
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
          ),
          child: Text(
            stepLabel,
            style: TextStyle(
              fontSize: r.getFontSize(11),
              fontWeight: FontWeight.w600,
              color: AppColors.accentBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _gradientButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required ResponsiveHelper r,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.32),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(icon, color: Colors.white, size: 17),
            ],
          ),
        ),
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
        prefixIcon: Icon(icon, size: 17, color: AppColors.textMuted),
        suffixIcon: suffix,
        filled: true,
        fillColor: AppColors.bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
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
        errorMaxLines: 3,
        errorStyle: const TextStyle(
          color: Colors.redAccent,
          fontSize: 10,
          height: 1.25,
        ),
      ),
    );
  }
}
