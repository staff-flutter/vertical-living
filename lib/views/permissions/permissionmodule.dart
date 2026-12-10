import 'dart:async';
import 'package:flutter/material.dart';

import 'package:vertical_living/services/userorgservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/permissions/appuser.dart';
import 'package:vertical_living/views/permissions/permissiondata.dart';
import 'package:vertical_living/views/permissions/permissionmodule.dart';

enum _SaveState { idle, saving, saved, error }

// NOTE: this page reads/writes PermissionData.modules (a flat map) — see
// permissiondata.dart for why. Category sections below are built via
// PermissionCategoryMap purely for display; they are not part of the
// underlying data model or the API contract.

class PermissionManagementPage extends StatefulWidget {
  final AppUser user;

  const PermissionManagementPage({super.key, required this.user});

  @override
  State<PermissionManagementPage> createState() =>
      _PermissionManagementPageState();
}

class _PermissionManagementPageState extends State<PermissionManagementPage> {
  bool _isLoading = true;
  String? _loadError;
  PermissionData? _permission;
  _SaveState _saveState = _SaveState.idle;
  Timer? _debounce;

  // Colors per (display-only) category label. Add an entry here if you add
  // a new group to PermissionCategoryMap.groups.
  // All categories share the same accent (AppColors.accentBlue) at
  // different opacities, so nothing outside the app's design system is
  // introduced — no invented hex colors.
  static const Map<String, Color> _categoryColors = {
    'Organization Departments': AppColors.accentBlue,
    'Project Stages': AppColors.accentBlue,
    'Other': AppColors.accentBlue,
  };

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadUser() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final response = await OrgUserService.getSingleUser(widget.user.id);
    if (!mounted) return;
    if (response.success && response.data != null) {
      final loaded = response.data!.permission ?? PermissionData(modules: {});
      // Merge in the full known catalog so every module shows up (toggled
      // off by default), matching what the web app displays — the backend
      // only returns entries the user already has, not the full list.
      final merged = Map<String, ModulePermission>.from(loaded.modules);
      for (final key in PermissionCategoryMap.allModuleKeys) {
        merged.putIfAbsent(key, () => const ModulePermission());
      }
      setState(() {
        _permission = PermissionData(modules: merged);
        _isLoading = false;
      });
    } else {
      setState(() {
        _loadError = response.message;
        _isLoading = false;
      });
    }
  }

  void _scheduleSave() {
    _debounce?.cancel();
    setState(() => _saveState = _SaveState.saving);
    _debounce = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save() async {
    if (_permission == null) return;
    final response = await OrgUserService.updatePermission(
      widget.user.id,
      _permission!,
    );
    if (!mounted) return;
    if (response.success) {
      setState(() => _saveState = _SaveState.saved);
    } else {
      setState(() => _saveState = _SaveState.error);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: ${response.message}')),
      );
    }
  }

  void _updateModule(String moduleKey, ModulePermission newPerm) {
    if (_permission == null) return;
    setState(() {
      _permission!.modules[moduleKey] = newPerm;
    });
    _scheduleSave();
  }

  void _setCategory(String categoryLabel, bool value) {
    if (_permission == null) return;
    setState(() {
      for (final key in _permission!.modules.keys.toList()) {
        if (PermissionCategoryMap.categoryFor(key) == categoryLabel) {
          _permission!.modules[key] = ModulePermission.all(value);
        }
      }
    });
    _scheduleSave();
  }

  void _setGlobal(bool value) {
    if (_permission == null) return;
    setState(() {
      _permission!.modules.updateAll(
        (key, perm) => ModulePermission.all(value),
      );
    });
    _scheduleSave();
  }

  /// Groups the flat module map into display-only sections via
  /// PermissionCategoryMap. Known categories render their modules in the
  /// exact catalog order (matching the reference screenshots); anything
  /// present in the data but outside the known catalog falls into "Other"
  /// so nothing silently disappears.
  Map<String, Map<String, ModulePermission>> _groupedModules() {
    if (_permission == null) return {};
    final ordered = <String, Map<String, ModulePermission>>{};

    for (final categoryEntry in PermissionCategoryMap.groups.entries) {
      final modules = <String, ModulePermission>{};
      for (final key in categoryEntry.value) {
        final perm = _permission!.modules[key];
        if (perm != null) modules[key] = perm;
      }
      if (modules.isNotEmpty) ordered[categoryEntry.key] = modules;
    }

    final knownKeys = PermissionCategoryMap.allModuleKeys.toSet();
    final leftovers = <String, ModulePermission>{};
    for (final entry in _permission!.modules.entries) {
      if (!knownKeys.contains(entry.key.toLowerCase())) {
        leftovers[entry.key] = entry.value;
      }
    }
    if (leftovers.isNotEmpty) {
      ordered[PermissionCategoryMap.other] = leftovers;
    }

    return ordered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgSurface,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Divider(height: 1, color: AppColors.accentBlue.withOpacity(0.12)),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  // ── HEADER ─────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    final responsive = ResponsiveHelper(context);
    final narrow = MediaQuery.of(context).size.width < 600;

    final titleRow = Row(
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Permission Management',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: responsive.getFontSize(17),
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      widget.user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: responsive.getFontSize(12),
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.user.role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: responsive.getFontSize(12),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // On wide screens the action controls fit on the same row as the
        // title; on narrow screens they move to their own row below.
        if (!narrow) _buildHeaderActions(narrow: false),
      ],
    );

    if (!narrow) {
      return Container(
        color: AppColors.bgSurface,
        padding: EdgeInsets.fromLTRB(
          responsive.getSpacing(4),
          responsive.getSpacing(8),
          responsive.getSpacing(16),
          responsive.getSpacing(8),
        ),
        child: titleRow,
      );
    }

    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.fromLTRB(
        responsive.getSpacing(4),
        responsive.getSpacing(8),
        responsive.getSpacing(16),
        responsive.getSpacing(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titleRow,
          const SizedBox(height: 8),
          _buildHeaderActions(narrow: true),
        ],
      ),
    );
  }

  Widget _buildHeaderActions({required bool narrow}) {
    final row = Row(
      mainAxisSize: narrow ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: narrow
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        if (!narrow) ...[
          Text(
            'GLOBAL:',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
        ],
        _pillButton(
          label: 'Select All',
          filled: true,
          onTap: () => _setGlobal(true),
        ),
        const SizedBox(width: 8),
        _pillButton(
          label: 'Clear All',
          filled: false,
          onTap: () => _setGlobal(false),
        ),
        const SizedBox(width: 10),
        _buildSaveIndicator(),
      ],
    );
    return row;
  }

  Widget _pillButton({
    required String label,
    required bool filled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: filled ? AppColors.accentBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: filled
                ? null
                : Border.all(color: AppColors.accentBlue.withOpacity(0.4)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: filled ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveIndicator() {
    switch (_saveState) {
      case _SaveState.saving:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case _SaveState.saved:
        return Text(
          'SAVED',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.green.shade600,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        );
      case _SaveState.error:
        return Text(
          'FAILED',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.red.shade600,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        );
      case _SaveState.idle:
        return const SizedBox.shrink();
    }
  }

  // ── BODY ───────────────────────────────────────────────────────────────
  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Failed to load permissions: $_loadError',
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadUser, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_permission == null || _permission!.modules.isEmpty) {
      return Center(
        child: Text(
          'No permission modules found for this user.',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        ),
      );
    }

    final grouped = _groupedModules();
    final categories = grouped.entries.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final entry = categories[index];
        final color = _categoryColors[entry.key] ?? AppColors.accentBlue;
        return _buildCategorySection(entry.key, entry.value, color, index > 0);
      },
    );
  }

  IconData _categoryIcon(String categoryLabel) {
    final key = categoryLabel.toLowerCase();
    if (key.contains('org')) return Icons.apartment_outlined;
    if (key.contains('project') || key.contains('stage')) {
      return Icons.assistant_navigation;
    }
    return Icons.layers_outlined;
  }

  /// Small pill used for "SELECT ALL X" / "DESELECT X". Select-all is a
  /// filled brand-blue chip (white text — never blue or grey text);
  /// deselect is an outlined destructive-red chip, consistent with "red
  /// only for destructive actions" used elsewhere in the app.
  Widget _chipButton({
    required String label,
    required bool filled,
    required VoidCallback onTap,
  }) {
    final destructive = !filled;
    return Material(
      color: filled ? AppColors.accentBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: destructive ? Border.all(color: Colors.red.shade300) : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: filled ? Colors.white : Colors.red.shade600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    String categoryLabel,
    Map<String, ModulePermission> modules,
    Color color,
    bool addTopSpacing,
  ) {
    final tag = PermissionCategoryMap.tagFor(categoryLabel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (addTopSpacing) const SizedBox(height: 22),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_categoryIcon(categoryLabel), size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                categoryLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Deliberately its own row (not nested inside the Row above) —
        // a Wrap nested inside another Wrap/Row can mis-measure its
        // intrinsic width and overflow instead of actually wrapping.
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _chipButton(
              label: 'SELECT ALL $tag',
              filled: true,
              onTap: () => _setCategory(categoryLabel, true),
            ),
            _chipButton(
              label: 'DESELECT $tag',
              filled: false,
              onTap: () => _setCategory(categoryLabel, false),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 1200
                ? 5
                : constraints.maxWidth > 950
                ? 4
                : constraints.maxWidth > 700
                ? 3
                : constraints.maxWidth > 420
                ? 2
                : 1;
            const spacing = 12.0;
            final cardWidth =
                (constraints.maxWidth - (columns - 1) * spacing) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: modules.entries.map((e) {
                return SizedBox(
                  width: cardWidth,
                  child: _ModuleCard(
                    moduleKey: e.key,
                    permission: e.value,
                    color: color,
                    onChanged: (newPerm) => _updateModule(e.key, newPerm),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

/// Single module card: icon + name + "select all in this module" checkbox
/// header, then List / Create / Edit / Delete toggle rows.
///
/// NOTE: assumes `ModulePermission` exposes `list`, `create`, `edit`,
/// `delete` bools plus a `copyWith({list, create, edit, delete})` method
/// and a `ModulePermission.all(bool)` constructor (already used elsewhere
/// in this file). Rename the four field accesses below if your real
/// model uses different names (e.g. canList/canCreate/...).
class _ModuleCard extends StatelessWidget {
  final String moduleKey;
  final ModulePermission permission;
  final Color color;
  final ValueChanged<ModulePermission> onChanged;

  const _ModuleCard({
    required this.moduleKey,
    required this.permission,
    required this.color,
    required this.onChanged,
  });

  bool get _allSelected =>
      permission.list &&
      permission.create &&
      permission.edit &&
      permission.delete;

  @override
  Widget build(BuildContext context) {
    final title = PermissionData.toTitle(moduleKey);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.textMuted.withOpacity(0.12)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(Icons.layers_outlined, size: 15, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(
                width: 20,
                height: 20,
                child: Checkbox(
                  value: _allSelected,
                  activeColor: color,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (value) =>
                      onChanged(ModulePermission.all(value ?? false)),
                ),
              ),
            ],
          ),
          Divider(height: 16, color: AppColors.textMuted.withOpacity(0.12)),
          _ActionRow(
            label: 'List',
            value: permission.list,
            color: color,
            onChanged: (v) => onChanged(permission.copyWith(list: v)),
          ),
          _ActionRow(
            label: 'Create',
            value: permission.create,
            color: color,
            onChanged: (v) => onChanged(permission.copyWith(create: v)),
          ),
          _ActionRow(
            label: 'Edit',
            value: permission.edit,
            color: color,
            onChanged: (v) => onChanged(permission.copyWith(edit: v)),
          ),
          _ActionRow(
            label: 'Delete',
            value: permission.delete,
            color: color,
            onChanged: (v) => onChanged(permission.copyWith(delete: v)),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final String label;
  final bool value;
  final Color color;
  final ValueChanged<bool> onChanged;

  const _ActionRow({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.white,
              activeTrackColor: color,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: AppColors.textMuted.withOpacity(0.25),
            ),
          ),
        ],
      ),
    );
  }
}
