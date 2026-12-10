import 'package:flutter/material.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/services/userorgservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/toast_helper.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/permissions/appuser.dart';
import 'package:vertical_living/views/permissions/permissionmanagement.dart';

const _kFont = 'Poppins';

/// Lists every user under an organization so the OWNER can pick one to
/// view/edit their module permissions, or create a brand new user.
/// Tapping a row pushes [PermissionManagementPage] for that [AppUser].
class RolesAndPermissionsPage extends StatefulWidget {
  final Organization organization;

  const RolesAndPermissionsPage({super.key, required this.organization});

  @override
  State<RolesAndPermissionsPage> createState() =>
      _RolesAndPermissionsPageState();
}

class _RolesAndPermissionsPageState extends State<RolesAndPermissionsPage> {
  bool _isLoading = true;
  String? _loadError;
  List<AppUser> _users = [];
  String _roleFilter = 'ALL';
  String _query = '';

  static const _roleFilters = ['ALL', 'CTO', 'WORKER', 'CLIENT', 'STAFF'];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final response = await OrgUserService.getAllUsers(widget.organization.id);
    if (!mounted) return;
    if (response.success) {
      setState(() {
        _users = response.data ?? [];
        _isLoading = false;
      });
    } else {
      setState(() {
        _loadError = response.message;
        _isLoading = false;
      });
    }
  }

  List<AppUser> get _filteredUsers {
    return _users.where((u) {
      final matchesRole =
          _roleFilter == 'ALL' || u.role.toUpperCase() == _roleFilter;
      final q = _query.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
      return matchesRole && matchesQuery;
    }).toList();
  }

  Future<void> _openCreateUserDialog() async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CreateUserDialog(organizationId: widget.organization.id),
    );
    if (created == true) {
      _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgSurface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, responsive),
            _buildSearchAndFilters(responsive),
            Expanded(child: _buildBody(responsive)),
          ],
        ),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, ResponsiveHelper responsive) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      padding: EdgeInsets.fromLTRB(
        responsive.getSpacing(4),
        responsive.getSpacing(8),
        responsive.getSpacing(16),
        responsive.getSpacing(16),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Roles & Permissions',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: _kFont,
                    fontWeight: FontWeight.w700,
                    fontSize: responsive.getFontSize(17),
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: responsive.getSpacing(2)),
                Text(
                  'Manage users and their access',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: _kFont,
                    fontSize: responsive.getFontSize(12),
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: responsive.getSpacing(8)),
          Builder(
            builder: (context) {
              // Collapse to icon-only on very narrow screens so this row
              // never overflows next to the title.
              final compact = MediaQuery.of(context).size.width < 380;
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _openCreateUserDialog,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 8 : 12,
                      vertical: 9,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_add_alt_1,
                          size: 16,
                          color: AppColors.accentBlue,
                        ),
                        if (!compact) ...[
                          const SizedBox(width: 6),
                          Text(
                            'Create User',
                            style: TextStyle(
                              fontFamily: _kFont,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── SEARCH + FILTERS ─────────────────────────────────────────────────
  Widget _buildSearchAndFilters(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.getSpacing(16),
        responsive.getSpacing(12),
        responsive.getSpacing(16),
        responsive.getSpacing(8),
      ),
      child: Column(
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            style: const TextStyle(fontFamily: _kFont, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search by name or email',
              hintStyle: TextStyle(
                fontFamily: _kFont,
                fontSize: 13,
                color: AppColors.textMuted,
              ),
              prefixIcon: Icon(
                Icons.search,
                size: 20,
                color: AppColors.textMuted,
              ),
              filled: true,
              fillColor: AppColors.bgItem,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: responsive.getSpacing(10)),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _roleFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final role = _roleFilters[index];
                final selected = _roleFilter == role;
                return ChoiceChip(
                  label: Text(
                    role == 'ALL'
                        ? 'All'
                        : (role == 'CTO'
                              ? 'CTO'
                              : role[0] + role.substring(1).toLowerCase()),
                    style: TextStyle(
                      fontFamily: _kFont,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textSecond,
                    ),
                  ),
                  selected: selected,
                  onSelected: (_) => setState(() => _roleFilter = role),
                  selectedColor: AppColors.accentBlue,
                  backgroundColor: AppColors.bgItem,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── BODY ──────────────────────────────────────────────────────────────
  Widget _buildBody(ResponsiveHelper responsive) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Failed to load users: $_loadError',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _kFont,
                  fontSize: 13,
                  color: AppColors.textSecond,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadUsers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(fontFamily: _kFont),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final users = _filteredUsers;
    if (users.isEmpty) {
      return Center(
        child: Text(
          _users.isEmpty
              ? 'No users found for this organization.'
              : 'No users match your search.',
          style: TextStyle(
            fontFamily: _kFont,
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      color: AppColors.accentBlue,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Wide screens (tablet/desktop preview) get a 2-column grid,
          // phones stay single column.
          final columns = constraints.maxWidth > 720 ? 2 : 1;
          if (columns == 1) {
            return ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(16),
                vertical: responsive.getSpacing(8),
              ),
              itemCount: users.length,
              separatorBuilder: (_, __) =>
                  SizedBox(height: responsive.getSpacing(10)),
              itemBuilder: (context, index) =>
                  _buildUserCard(users[index], responsive),
            );
          }
          return GridView.builder(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(16),
              vertical: responsive.getSpacing(8),
            ),
            itemCount: users.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 4.2,
            ),
            itemBuilder: (context, index) =>
                _buildUserCard(users[index], responsive),
          );
        },
      ),
    );
  }

  Widget _buildUserCard(AppUser user, ResponsiveHelper responsive) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PermissionManagementPage(user: user),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.textMuted.withOpacity(0.12)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Accent strip — same left-border-card pattern used
                  // throughout the rest of the app.
                  Container(width: 4, color: AppColors.accentBlue),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(responsive.getSpacing(12)),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.accentBlue.withOpacity(
                              0.12,
                            ),
                            child: Text(
                              user.avatarInitial,
                              style: TextStyle(
                                fontFamily: _kFont,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accentBlue,
                              ),
                            ),
                          ),
                          SizedBox(width: responsive.getSpacing(12)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  user.name.isNotEmpty
                                      ? user.name
                                      : 'Unnamed user',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: _kFont,
                                    fontWeight: FontWeight.w600,
                                    fontSize: responsive.getFontSize(14),
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (user.email.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      user.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: _kFont,
                                        fontSize: responsive.getFontSize(12),
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: responsive.getSpacing(8)),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentBlue.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.accentBlue.withOpacity(0.25),
                                ),
                              ),
                              child: Text(
                                user.role,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: _kFont,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Create New User" dialog, styled to match the app's gradient-header /
/// AppColors look. Responsive: stacks fields into a single column below
/// ~420px width so nothing overflows on small phones, and scrolls if the
/// keyboard pushes content up.
class _CreateUserDialog extends StatefulWidget {
  final String organizationId;

  const _CreateUserDialog({required this.organizationId});

  @override
  State<_CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<_CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  // Matches the exact casing your backend stores/expects (see real API
  // payloads: role is "CTO", "worker", "client", or "staff").
  static const _roles = ['CTO', 'worker', 'client', 'staff'];
  String _selectedRole = 'staff';

  bool _submitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final response = await OrgUserService.registerUser(
      organizationId: widget.organizationId,
      role: _selectedRole,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phoneNo: _phoneController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (response.success) {
      ToastHelper.showSuccess(response.message);
      Navigator.of(context).pop(true);
    } else {
      ToastHelper.showError(response.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _fieldLabel('ASSIGN ROLE'),
                      const SizedBox(height: 6),
                      _buildRoleDropdown(),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked = constraints.maxWidth < 420;
                          final nameField = _buildTextField(
                            label: 'Full Name',
                            controller: _nameController,
                            hint: 'e.g. John Doe',
                            icon: Icons.person_outline,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Name is required'
                                : null,
                          );
                          final emailField = _buildTextField(
                            label: 'Email Address',
                            controller: _emailController,
                            hint: 'john@example.com',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              final value = v?.trim() ?? '';
                              if (value.isEmpty) return 'Email is required';
                              final ok = RegExp(
                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                              ).hasMatch(value);
                              return ok ? null : 'Enter a valid email';
                            },
                          );
                          if (stacked) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                nameField,
                                const SizedBox(height: 14),
                                emailField,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: nameField),
                              const SizedBox(width: 14),
                              Expanded(child: emailField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked = constraints.maxWidth < 420;
                          final phoneField = _buildTextField(
                            label: 'Phone Number',
                            controller: _phoneController,
                            hint: '+91 98765 43210',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Phone number is required'
                                : null,
                          );
                          final passwordField = _buildTextField(
                            label: 'Set Password',
                            controller: _passwordController,
                            hint: '••••••••',
                            icon: Icons.lock_outline,
                            obscure: _obscurePassword,
                            suffix: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 6)
                                ? 'Min. 6 characters'
                                : null,
                          );
                          if (stacked) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                phoneField,
                                const SizedBox(height: 14),
                                passwordField,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: phoneField),
                              const SizedBox(width: 14),
                              Expanded(child: passwordField),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecond,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        backgroundColor: AppColors.bgItem,
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: _kFont,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.check, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'Create User',
                                  style: TextStyle(
                                    fontFamily: _kFont,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.person_add_alt_1,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Create New User',
                  style: TextStyle(
                    fontFamily: _kFont,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Add a new member to your organization',
                  style: TextStyle(
                    fontFamily: _kFont,
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(
    text,
    style: TextStyle(
      fontFamily: _kFont,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: AppColors.textMuted,
    ),
  );

  Widget _buildRoleDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.textMuted.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedRole,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
          style: TextStyle(
            fontFamily: _kFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          items: _roles.map((role) {
            return DropdownMenuItem(
              value: role,
              child: Row(
                children: [
                  Icon(
                    Icons.work_outline,
                    size: 16,
                    color: AppColors.accentBlue,
                  ),
                  const SizedBox(width: 8),
                  Text(role),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) setState(() => _selectedRole = value);
          },
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: _kFont,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecond,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(
            fontFamily: _kFont,
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: _kFont,
              fontSize: 13,
              color: AppColors.textMuted.withOpacity(0.7),
            ),
            prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
            suffixIcon: suffix,
            filled: true,
            fillColor: AppColors.bgItem,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppColors.accentBlue, width: 1.4),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 1.2),
            ),
            errorStyle: const TextStyle(fontFamily: _kFont, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
