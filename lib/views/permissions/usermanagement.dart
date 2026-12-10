import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/userorgservice.dart';
import 'package:vertical_living/views/permissions/appuser.dart';
import 'package:vertical_living/views/permissions/createuser.dart';
import 'package:vertical_living/views/permissions/permissionmanagement.dart';
// TODO: swap raw Color(0x...) values for your real AppColors tokens
// (accentBlue, background, cardBackground, border, etc.) and 'Poppins'
// for however your TextTheme is set up.

class UserManagementPage extends StatefulWidget {
  final String organizationId;

  const UserManagementPage({super.key, required this.organizationId});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  bool _isLoading = true;
  String? _error;
  List<AppUser> _allUsers = [];

  String _nameQuery = '';
  String? _roleFilter;
  String _emailQuery = '';
  String _phoneQuery = '';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final users = await OrgUserService.getAllUsers(widget.organizationId);
      setState(() {
        _allUsers = users as List<AppUser>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // API 70 doesn't take filter params, so filtering happens client-side
  // against the full list it returns.
  List<AppUser> get _filteredUsers {
    return _allUsers.where((u) {
      if (_nameQuery.isNotEmpty &&
          !u.name.toLowerCase().contains(_nameQuery.toLowerCase())) {
        return false;
      }
      if (_roleFilter != null &&
          _roleFilter != 'All Roles' &&
          u.role != _roleFilter) {
        return false;
      }
      if (_emailQuery.isNotEmpty &&
          !u.email.toLowerCase().contains(_emailQuery.toLowerCase())) {
        return false;
      }
      if (_phoneQuery.isNotEmpty && !u.phone.contains(_phoneQuery)) {
        return false;
      }
      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _nameQuery = '';
      _roleFilter = null;
      _emailQuery = '';
      _phoneQuery = '';
    });
  }

  Color _roleBadgeColor(String role) {
    switch (role) {
      case 'CTO':
        return const Color(0xFFEDE9FE);
      case 'WORKER':
        return const Color(0xFFFFEDD5);
      case 'CLIENT':
        return const Color(0xFFD1FAE5);
      case 'STAFF':
        return const Color(0xFFDBEAFE);
      default:
        return const Color(0xFFE5E7EB);
    }
  }

  Color _roleTextColor(String role) {
    switch (role) {
      case 'CTO':
        return const Color(0xFF7C3AED);
      case 'WORKER':
        return const Color(0xFFD97706);
      case 'CLIENT':
        return const Color(0xFF059669);
      case 'STAFF':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFF374151);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildFilterBar(),
            const Divider(height: 1),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          const Icon(
            Icons.groups_2_outlined,
            color: Color(0xFF5B89FF),
            size: 26,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'User Management',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
                Text(
                  'Manage Staff, Workers, Clients and their permissions.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: _openCreateUserDialog,
            icon: const Icon(Icons.person_add_alt_1, size: 18),
            label: const Text('Create User'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5B89FF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (v) => setState(() => _nameQuery = v),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _roleFilter,
                  isDense: true,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: ['All Roles', 'CTO', 'WORKER', 'CLIENT', 'STAFF']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setState(() => _roleFilter = v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Email',
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (v) => setState(() => _emailQuery = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              labelText: 'Phone No',
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            keyboardType: TextInputType.phone,
            onChanged: (v) => setState(() => _phoneQuery = v),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Failed to load users: $_error', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadUsers, child: const Text('Retry')),
          ],
        ),
      );
    }
    final users = _filteredUsers;
    if (users.isEmpty) {
      return const Center(child: Text('No users match these filters.'));
    }
    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _buildUserCard(users[index]),
      ),
    );
  }

  Widget _buildUserCard(AppUser user) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFDBEAFE),
            child: Text(
              user.avatarInitial,
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _roleBadgeColor(user.role),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.role,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _roleTextColor(user.role),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.email_outlined,
                      size: 13,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (user.phone.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 13,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        user.phone,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
                if (user.joinedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Joined ${DateFormat('M/d/yyyy').format(user.joinedAt!)}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: Color(0xFF5B89FF),
                ),
                tooltip: 'Permissions',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PermissionManagementPage(user: user),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: Colors.red,
                ),
                tooltip: 'Delete',
                onPressed: () => _confirmDelete(user),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateUserDialog() async {
    final newUser = await showCreateUserDialog(
      context,
      organizationId: widget.organizationId,
    );
    if (newUser == null || !mounted) return;
    setState(() => _allUsers = [newUser, ..._allUsers]);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${newUser.name} created.')));
  }

  void _confirmDelete(AppUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete user'),
        content: Text('Delete ${user.name}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => _deleteUser(context, user),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteUser(BuildContext dialogContext, AppUser user) async {
    Navigator.pop(dialogContext);
    try {
      await OrgUserService.deleteUser(user.id);
      if (!mounted) return;
      setState(() => _allUsers.removeWhere((u) => u.id == user.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${user.name} deleted.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
    }
  }
}
