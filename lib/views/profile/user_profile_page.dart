import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/toast_helper.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/profile/account_data_deletion_page.dart';
import 'package:vertical_living/views/profile/privacy_policy_page.dart';
import 'package:vertical_living/widgets/UpgradeplanPage.dart';

class UserProfilePage extends StatefulWidget {
  final UserRole? userRole;
  final Organization? organization;

  const UserProfilePage({
    super.key,
    this.userRole,
    this.organization,
  });

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool _isLoading = true;
  String? _errorMessage;

  // Profile fields
  String _userId = '—';
  String _userName = 'User';
  String _email = '—';
  String _phoneNo = '—';
  String _role = '—';
  String? _profilePicUrl;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Determine active role (from widget or API)
      UserRole? role = widget.userRole;
      role ??= await ApiService.getCurrentUserRole();

      // 2. Call the corresponding isAuthenticated endpoint
      ApiResponse<Map<String, dynamic>> response;

      switch (role) {
        case UserRole.owner:
          response = await ApiService.isAuthenticated();
          break;
        case UserRole.cto:
          response = await ApiService.isAuthenticatedCTO();
          break;
        case UserRole.staff:
          response = await ApiService.isAuthenticatedStaff();
          break;
        case UserRole.worker:
          response = await ApiService.isAuthenticatedWorker();
          break;
        case UserRole.client:
          response = await ApiService.isAuthenticatedClient();
          break;
        default:
          response = await ApiService.isAuthenticated();
          break;
      }

      if (response.success && response.data != null) {
        final data = response.data!;
        final rawData = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;

        // Parse ID
        _userId = (rawData['userId'] ??
                rawData['CTOId'] ??
                rawData['ctoId'] ??
                rawData['staffId'] ??
                rawData['workerId'] ??
                rawData['clientId'] ??
                rawData['_id'] ??
                '—')
            .toString();

        // Parse Name
        _userName = (rawData['userName'] ??
                rawData['CTOName'] ??
                rawData['ctoName'] ??
                rawData['staffName'] ??
                rawData['workerName'] ??
                rawData['clientName'] ??
                rawData['ownerName'] ??
                rawData['name'] ??
                'User')
            .toString();

        // Parse Email
        _email = (rawData['email'] ?? '—').toString();

        // Parse Phone
        _phoneNo = (rawData['phoneNo'] ?? rawData['phonNo'] ?? '—').toString();

        // Parse Role
        _role = (rawData['role'] ?? role?.name ?? 'Member')
            .toString()
            .toUpperCase();

        // Parse Profile Picture
        final picCandidate = rawData['profilePic'] ??
            rawData['profilePicture'] ??
            rawData['profileImage'] ??
            rawData['avatar'] ??
            rawData['photoUrl'] ??
            rawData['photo'] ??
            rawData['imageUrl'] ??
            rawData['image'] ??
            rawData['profile_pic'] ??
            rawData['profile_image'] ??
            rawData['userImage'] ??
            (rawData['user'] is Map
                ? (rawData['user']['profilePic'] ??
                    rawData['user']['profileImage'] ??
                    rawData['user']['avatar'] ??
                    rawData['user']['photoUrl'])
                : null);

        if (picCandidate != null && picCandidate.toString().trim().isNotEmpty) {
          String candidateStr = picCandidate.toString().trim();
          if (!candidateStr.startsWith('http://') &&
              !candidateStr.startsWith('https://')) {
            if (candidateStr.startsWith('/')) {
              candidateStr = 'https://houseofram.in$candidateStr';
            } else {
              candidateStr = 'https://houseofram.in/$candidateStr';
            }
          }
          _profilePicUrl = candidateStr;
        }

        // Parse Auth status
        _isAuthenticated = rawData['isauthenticated'] == true ||
            rawData['isAuthenticated'] == true ||
            response.success;

        setState(() {
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = response.message.isNotEmpty
              ? response.message
              : 'Failed to retrieve profile information';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading profile: $e';
      });
    }
  }

  void _openEditDialog() {
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _email);
    final phoneController =
        TextEditingController(text: _phoneNo == '—' ? '' : _phoneNo);
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return Container(
              padding: EdgeInsets.only(
                left: 22,
                right: 22,
                top: 22,
                bottom: bottomInset + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Edit Profile',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close,
                              color: AppColors.textSecond, size: 22),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Name field
                    _buildTextField(
                      controller: nameController,
                      label: 'Full Name',
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 14),

                    // Email field
                    _buildTextField(
                      controller: emailController,
                      label: 'Email Address',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),

                    // Phone field
                    _buildTextField(
                      controller: phoneController,
                      label: 'Phone Number',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 22),

                    // Save Button
                    InkWell(
                      onTap: isSaving
                          ? null
                          : () async {
                              final name = nameController.text.trim();
                              final email = emailController.text.trim();
                              final phone = phoneController.text.trim();

                              if (name.isEmpty || email.isEmpty) {
                                ToastHelper.showError(
                                    'Name and email cannot be empty');
                                return;
                              }

                              setModalState(() => isSaving = true);

                              final res = await ApiService.updateProfile(
                                name: name,
                                email: email,
                                phoneNo: phone,
                              );

                              setModalState(() => isSaving = false);

                              if (!mounted || !ctx.mounted) return;
                              if (res.success) {
                                Navigator.pop(ctx);
                                ToastHelper.showSuccess(
                                    'Profile updated successfully');
                                setState(() {
                                  _userName = name;
                                  _email = email;
                                  _phoneNo = phone.isNotEmpty ? phone : '—';
                                });
                              } else {
                                ToastHelper.showError(res.message);
                              }
                            },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 50,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentBlue.withValues(alpha: 0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Center(
                          child: isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecond,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 20),
            filled: true,
            fillColor: AppColors.bgItem,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.borderColor.withValues(alpha: 0.25),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.borderColor.withValues(alpha: 0.25),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        backgroundColor: AppColors.bgSurface,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.borderColor.withValues(alpha: 0.2),
                ),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
        ),
        title: const Text(
          'User Profile',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          if (!_isLoading && _errorMessage == null)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.accentBlue,
                  size: 21,
                ),
                tooltip: 'Edit Profile',
                onPressed: _openEditDialog,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.accentBlue,
                ),
              )
            : _errorMessage != null
                ? _buildErrorView()
                : RefreshIndicator(
                    onRefresh: _fetchProfile,
                    color: AppColors.accentBlue,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── HERO PROFILE CARD ──────────────────────────────
                          _buildProfileHeroCard(r),
                          const SizedBox(height: 18),

                          // ── PERSONAL DETAILS CARD ──────────────────────────
                          _buildSectionHeader('Personal Information'),
                          const SizedBox(height: 8),
                          _buildDetailsCard(),
                          const SizedBox(height: 18),

                          // ── ORGANIZATION & ROLE ────────────────────────────
                          if (widget.organization != null) ...[
                            _buildSectionHeader('Organization Details'),
                            const SizedBox(height: 8),
                            _buildOrgCard(),
                            const SizedBox(height: 18),
                          ],

                          // ── ACCOUNT & SETTINGS ACTIONS ─────────────────────
                          _buildSectionHeader('Account & Preferences'),
                          const SizedBox(height: 8),
                          _buildActionsCard(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 44,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'An error occurred',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _fetchProfile,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                'Retry',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecond,
        letterSpacing: 0.4,
      ),
    );
  }

  Widget _buildProfileHeroCard(ResponsiveHelper r) {
    final initials = _userName.trim().isNotEmpty
        ? _userName.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'U';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderColor.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar circle with gradient border
          Container(
            padding: const EdgeInsets.all(3.5),
            decoration: const BoxDecoration(
              gradient: AppColors.gradient,
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: AppColors.bgItem,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: _profilePicUrl != null && _profilePicUrl!.isNotEmpty
                    ? Image.network(
                        _profilePicUrl!,
                        width: 76,
                        height: 76,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildInitialsAvatar(initials),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.accentBlue,
                              ),
                            ),
                          );
                        },
                      )
                    : _buildInitialsAvatar(initials),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // User Name
          Text(
            _userName,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),

          // Email
          Text(
            _email,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecond,
            ),
          ),
          const SizedBox(height: 12),

          // Chips row: Role + Authenticated
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Role pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.borderColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shield_rounded,
                      size: 14,
                      color: AppColors.accentBlue,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _role,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentBlue,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Authenticated pill
              if (_isAuthenticated)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.statusActiveBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: AppColors.statusActiveText,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.statusActiveText,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.borderColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          _buildInfoTile(
            icon: Icons.badge_outlined,
            title: 'User ID',
            value: _userId,
            canCopy: true,
          ),
          _divider(),
          _buildInfoTile(
            icon: Icons.person_outline_rounded,
            title: 'Full Name',
            value: _userName,
          ),
          _divider(),
          _buildInfoTile(
            icon: Icons.mail_outline_rounded,
            title: 'Email Address',
            value: _email,
            canCopy: true,
          ),
          _divider(),
          _buildInfoTile(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            value: _phoneNo,
            canCopy: true,
          ),
          _divider(),
          _buildInfoTile(
            icon: Icons.verified_user_outlined,
            title: 'Account Role',
            value: _role,
          ),
        ],
      ),
    );
  }

  Widget _buildOrgCard() {
    final org = widget.organization!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.borderColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          _buildInfoTile(
            icon: Icons.apartment_rounded,
            title: 'Organization',
            value: org.name,
          ),
          if (org.id.isNotEmpty) ...[
            _divider(),
            _buildInfoTile(
              icon: Icons.fingerprint_rounded,
              title: 'Organization ID',
              value: org.id,
              canCopy: true,
            ),
          ],
          if (org.type.isNotEmpty) ...[
            _divider(),
            _buildInfoTile(
              icon: Icons.category_outlined,
              title: 'Organization Type',
              value: org.type,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.borderColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          _buildNavTile(
            icon: Icons.star_outline_rounded,
            title: 'Upgrade Plan & Subscription',
            subtitle: 'View and manage enterprise tiers',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SubscriptionPlanPage(
                    userRole: widget.userRole ?? UserRole.owner,
                    organization: widget.organization,
                  ),
                ),
              );
            },
          ),
          _divider(),
          _buildNavTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'Review terms and data handling',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyPage(),
                ),
              );
            },
          ),
          _divider(),
          _buildNavTile(
            icon: Icons.delete_outline_rounded,
            title: 'Account Data Deletion',
            subtitle: 'Manage or request deletion of data',
            isDestructive: true,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountDataDeletionPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    bool canCopy = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: AppColors.accentBlue, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecond,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (canCopy && value != '—')
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ToastHelper.showSuccess('Copied to clipboard');
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNavTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDestructive
                    ? Colors.red.shade50
                    : AppColors.bgItem,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                color: isDestructive ? Colors.redAccent : AppColors.accentBlue,
                size: 19,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isDestructive
                          ? Colors.redAccent
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecond,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(String initials) {
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: AppColors.accentBlue,
        ),
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.borderColor.withValues(alpha: 0.08),
      indent: 68,
    );
  }
}
