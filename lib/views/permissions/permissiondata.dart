class ModulePermission {
  final bool list;
  final bool create;
  final bool edit;
  final bool delete;

  const ModulePermission({
    this.list = false,
    this.create = false,
    this.edit = false,
    this.delete = false,
  });

  bool get allSelected => list && create && edit && delete;
  bool get anySelected => list || create || edit || delete;

  factory ModulePermission.fromJson(Map<String, dynamic> json) {
    return ModulePermission(
      list: json['list'] == true,
      create: json['create'] == true,
      edit: json['edit'] == true,
      delete: json['delete'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'list': list,
    'create': create,
    'edit': edit,
    'delete': delete,
  };

  ModulePermission copyWith({
    bool? list,
    bool? create,
    bool? edit,
    bool? delete,
  }) {
    return ModulePermission(
      list: list ?? this.list,
      create: create ?? this.create,
      edit: edit ?? this.edit,
      delete: delete ?? this.delete,
    );
  }

  static ModulePermission all(bool value) =>
      ModulePermission(list: value, create: value, edit: value, delete: value);
}

/// Matches the ACTUAL backend shape (verified via Network tab on
/// 2026-07-03): `permission` is a FLAT map of moduleKey -> ModulePermission.
/// e.g. {"hr": {create,edit,delete,list}, "logistics": {...}, ...}
///
/// There is no category nesting in the API at all. Any category grouping
/// shown in the UI (see PermissionCategoryMap below) is purely client-side
/// presentation and must be kept in sync separately.
class PermissionData {
  final Map<String, ModulePermission> modules;

  PermissionData({required this.modules});

  factory PermissionData.fromJson(Map<String, dynamic> json) {
    final Map<String, ModulePermission> result = {};
    json.forEach((moduleKey, permJson) {
      if (permJson is Map) {
        result[moduleKey] = ModulePermission.fromJson(
          Map<String, dynamic>.from(permJson),
        );
      }
    });
    return PermissionData(modules: result);
  }

  /// Flat output — matches what the PUT /updatepermission/:userId endpoint
  /// expects (same shape the GET endpoint returns).
  Map<String, dynamic> toJson() =>
      modules.map((key, value) => MapEntry(key, value.toJson()));

  /// Turns a camelCase / snake_case key into a readable title.
  /// e.g. "project_configuration" -> "Project Configuration"
  ///      "organizationDepartments" -> "Organization Departments"
  static String toTitle(String key) {
    if (key.toLowerCase() == 'tb') return 'tb';
    if (key.toLowerCase() == 'productinventory') return 'ProductInventory';
    final withSpaces = key
        .replaceAll('_', ' ')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}');
    return withSpaces
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}

/// TEMPORARY, client-side-only grouping used purely to visually section the
/// flat module list the way the reference web screenshots do.
///
/// Reconstructed by hand from screenshots — module keys not present in any
/// screenshot could not be placed and fall into "Other". A few keys seen in
/// real API payloads but never spotted in a screenshot (materialquote,
/// commonorder) are best-guessed below — verify against the real source of
/// truth (the web app's own category config, if one exists) and correct as
/// needed.
/// Reconstructed from the actual web frontend source (ORG_MODULES /
/// PROJECT_STAGES constants) — confirmed exact, not a guess, as of the
/// version shared 2026-07-03. If the web app's module lists change, update
/// here to match.
class PermissionCategoryMap {
  static const String other = 'Other';

  static const Map<String, List<String>> groups = {
    'Organization Departments': [
      'project_configuration',
      'hr',
      'logistics',
      'procurement',
      'archive_projects',
      'accounts',
      'payments',
      'billing',
      'toolhardware',
      'vendor',
      'customer',
      'executionpartnermain',
      'invoice',
      'expense',
      'billtemplate',
      'purchaseorder',
      'vendorpayment',
      'salesorder',
      'retailinvoice',
      'records',
      'pincode',
      'pincodeMapping', // camelCase — matches source exactly
      'subcontract',
      'cutlist',
      'leadmodule',
      'materialrateconfig',
      'presalesmaterialrateconfig',
      'materialwithlabourratequote',
      'instant_cost_calculation',
      'labourratequote',
      'presales',
      'internalquote',
      'quotevariant',
      'clientquote',
      'worktemplates',
      'referencedesign',
      'stafftask',
      'design',
      'productinventory',
      'invitecto',
      'invitestaff',
      'premises',
      'tariff',
      'tb',
      // NOTE: 'commonorder', 'materialquote', and 'shopmaterialdoc' are
      // commented out in the source ORG_MODULES array — not currently
      // active permission modules. Deliberately excluded here; re-add if
      // the web app re-enables them.
    ],
    'Project Stages': [
      'inventory',
      'inviteclient',
      'inviteworker',
      'onboarding',
      'prerequisites',
      'clientrequirement',
      'sitemeasurement',
      'sampledesign',
      'designapproval',
      'workschedule',
      'technicalconsultant',
      'paymentconfirmation',
      'modularunit',
      'ordermaterial',
      'materialarrival',
      'installation',
      'qualitycheck',
      'cleaning',
      'projectdelivery',
    ],
  };

  static const Map<String, String> shortTags = {
    'Organization Departments': 'ORG',
    'Project Stages': 'PROJECTS',
    other: 'OTHER',
  };

  static List<String> get allModuleKeys =>
      groups.values.expand((keys) => keys).toList();

  static String categoryFor(String moduleKey) {
    final normalized = moduleKey.toLowerCase();
    for (final entry in groups.entries) {
      if (entry.value.contains(normalized)) return entry.key;
    }
    return other;
  }

  static String tagFor(String categoryLabel) =>
      shortTags[categoryLabel] ?? categoryLabel.toUpperCase();
}
