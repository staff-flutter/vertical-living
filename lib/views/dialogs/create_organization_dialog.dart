import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/validators.dart';
import 'package:vertical_living/utils/error_helper.dart';

class CreateOrganizationDialog extends StatefulWidget {
  const CreateOrganizationDialog({Key? key}) : super(key: key);

  @override
  State<CreateOrganizationDialog> createState() =>
      _CreateOrganizationDialogState();
}

class _CreateOrganizationDialogState extends State<CreateOrganizationDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _logoUrlController = TextEditingController();

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));

    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _logoUrlController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.getSpacing(16),
        vertical: responsive.getSpacing(24),
      ),
      child: SlideTransition(
        position: _slideAnimation,
        child: BlocListener<OrganizationBloc, OrganizationState>(
          listener: (context, state) {
            if (state is OrganizationCreated) {
              Navigator.pop(context);
              ToastHelper.showSuccess('Organization created successfully!');
            } else if (state is OrganizationError) {
              final userFriendlyError = ErrorHelper.getUserFriendlyError(state.message, null);
              ToastHelper.showError(userFriendlyError);
            }
          },
          child: Container(
            constraints: BoxConstraints(
              maxWidth: responsive.getDialogWidth(),
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(context, responsive),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(responsive.getSpacing(24)),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTextField(
                            responsive,
                            controller: _nameController,
                            label: 'Organization Name',
                            hint: 'Enter organization name',
                            isRequired: true,
                            validator: (value) =>
                                Validators.validateRequired(value, 'Organization name'),
                          ),
                          SizedBox(height: responsive.getSpacing(20)),
                          _buildTextField(
                            responsive,
                            controller: _typeController,
                            label: 'Type',
                            hint: 'e.g., Company, NGO, Startup',
                            isRequired: true,
                            validator: (value) =>
                                Validators.validateRequired(value, 'Type'),
                          ),
                          SizedBox(height: responsive.getSpacing(20)),
                          _buildTextField(
                            responsive,
                            controller: _phoneController,
                            label: 'Phone Number',
                            hint: 'Enter phone number',
                            keyboardType: TextInputType.phone,
                            isRequired: true,
                            validator: Validators.validatePhoneNumber,
                          ),
                          SizedBox(height: responsive.getSpacing(20)),
                          _buildTextField(
                            responsive,
                            controller: _addressController,
                            label: 'Address',
                            hint: 'Enter organization address',
                            maxLines: 3,
                            isRequired: true,
                            validator: (value) =>
                                Validators.validateRequired(value, 'Address'),
                          ),
                          SizedBox(height: responsive.getSpacing(20)),
                          _buildTextField(
                            responsive,
                            controller: _logoUrlController,
                            label: 'Logo URL',
                            hint: 'Enter logo URL (optional)',
                            keyboardType: TextInputType.url,
                            validator: Validators.validateUrl,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildActions(context, responsive),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(24)),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create New Organization',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(20),
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF111827),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                Text(
                  'Add a new organization to your account',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              size: responsive.getIconSize(24),
              color: const Color(0xFF6B7280),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
      ResponsiveHelper responsive, {
        required TextEditingController controller,
        required String label,
        required String hint,
        bool isRequired = false,
        TextInputType? keyboardType,
        int maxLines = 1,
        String? Function(String?)? validator,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF374151),
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: TextStyle(fontSize: responsive.getFontSize(14)),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: const Color(0xFF9CA3AF),
              fontSize: responsive.getFontSize(14),
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(16),
              vertical: responsive.getSpacing(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(24)),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: BlocBuilder<OrganizationBloc, OrganizationState>(
        builder: (context, state) {
          final isLoading = state is OrganizationLoading;

          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: responsive.getButtonHeight(),
                  child: OutlinedButton(
                    onPressed: isLoading ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(15),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF374151),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: responsive.getButtonHeight(),
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: isLoading
                        ? SizedBox(
                      height: responsive.getIconSize(20),
                      width: responsive.getIconSize(20),
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Text(
                      'Create Organization',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(15),
                        fontWeight: FontWeight.w600,
                        color: Colors.white
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      // ✅ FIXED: Correct parameter names matching API
      context.read<OrganizationBloc>().add(
        CreateOrganization(
          organizationName: _nameController.text.trim(),
          type: _typeController.text.trim(),
          address: _addressController.text.trim(),
          logoUrl: _logoUrlController.text.trim().isEmpty
              ? ''
              : _logoUrlController.text.trim(),
          organizationPhoneNo: _phoneController.text.trim(),
        ),
      );
    }
  }
}
