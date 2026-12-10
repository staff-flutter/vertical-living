// design_lab_model.dart
// Models for the Design Lab module — maps directly to the
// /api/designlab/* response schema (designLab, components, materials,
// referenceImages, sequenceOfOperations).

class DLMedia {
  final String type;
  final String url;
  final String originalName;
  final DateTime? uploadedAt;
  final String? id;

  DLMedia({
    required this.type,
    required this.url,
    this.originalName = '',
    this.uploadedAt,
    this.id,
  });

  factory DLMedia.fromJson(Map<String, dynamic> json) {
    return DLMedia(
      type: json['type']?.toString() ?? 'image',
      url: json['url']?.toString() ?? '',
      originalName: json['originalName']?.toString() ?? '',
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.tryParse(json['uploadedAt'].toString())
          : null,
      id: json['_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'url': url,
      'originalName': originalName,
      if (uploadedAt != null) 'uploadedAt': uploadedAt!.toIso8601String(),
      if (id != null) '_id': id,
    };
  }
}

class DesignMaterial {
  final String? id;
  DLMedia? image;
  String materialName;
  String? vendorId;
  String vendorName;
  double? rate;
  String unit;
  double? labourCost;
  String specsNotes;

  DesignMaterial({
    this.id,
    this.image,
    this.materialName = '',
    this.vendorId,
    this.vendorName = '',
    this.rate,
    this.unit = 'Nos',
    this.labourCost,
    this.specsNotes = '',
  });

  factory DesignMaterial.fromJson(Map<String, dynamic> json) {
    return DesignMaterial(
      id: json['_id']?.toString(),
      image: json['image'] != null
          ? DLMedia.fromJson(json['image'] as Map<String, dynamic>)
          : null,
      materialName: json['materialName']?.toString() ?? '',
      vendorId: json['vendorId']?.toString(),
      vendorName: json['vendorName']?.toString() ?? '',
      rate: json['rate'] == null ? null : (json['rate'] as num).toDouble(),
      unit: json['unit']?.toString() ?? 'Nos',
      labourCost: json['labourCost'] == null
          ? null
          : (json['labourCost'] as num).toDouble(),
      specsNotes: json['specsNotes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'image': image?.toJson(),
      'materialName': materialName,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'rate': rate,
      'unit': unit,
      'labourCost': labourCost,
      'specsNotes': specsNotes,
    };
  }
}

class DesignComponent {
  final String? id;
  String componentName;
  List<DesignMaterial> materials;

  DesignComponent({
    this.id,
    this.componentName = 'New Component',
    List<DesignMaterial>? materials,
  }) : materials = materials ?? [];

  factory DesignComponent.fromJson(Map<String, dynamic> json) {
    return DesignComponent(
      id: json['_id']?.toString(),
      componentName: json['componentName']?.toString() ?? 'New Component',
      materials: (json['materials'] as List<dynamic>? ?? [])
          .map((m) => DesignMaterial.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'componentName': componentName,
      'materials': materials.map((m) => m.toJson()).toList(),
    };
  }
}

class SequenceStep {
  final String? id;
  int stepNumber;
  String description;

  SequenceStep({this.id, required this.stepNumber, this.description = ''});

  factory SequenceStep.fromJson(Map<String, dynamic> json) {
    return SequenceStep(
      id: json['_id']?.toString(),
      stepNumber: json['stepNumber'] is int
          ? json['stepNumber'] as int
          : int.tryParse(json['stepNumber'].toString()) ?? 0,
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'stepNumber': stepNumber,
      'description': description,
    };
  }
}

class DesignLab {
  final String? id;
  final String? organizationId;
  String designerName;
  final String? designerId;
  final String? designerModel;
  DateTime designDate;
  final String? designCode;
  String productName;
  String spaceType;
  String difficultyLevel;
  List<DLMedia> referenceImages;
  List<DesignComponent> components;
  String pros;
  String cons;
  String mistakes;
  String visualLogic;
  String variations;
  List<SequenceStep> sequenceOfOperations;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DesignLab({
    this.id,
    this.organizationId,
    this.designerName = '',
    this.designerId,
    this.designerModel,
    DateTime? designDate,
    this.designCode,
    this.productName = '',
    this.spaceType = '',
    this.difficultyLevel = 'Intermediate',
    List<DLMedia>? referenceImages,
    List<DesignComponent>? components,
    this.pros = '',
    this.cons = '',
    this.mistakes = '',
    this.visualLogic = '',
    this.variations = '',
    List<SequenceStep>? sequenceOfOperations,
    this.status = 'draft',
    this.createdAt,
    this.updatedAt,
  }) : designDate = designDate ?? DateTime.now(),
       referenceImages = referenceImages ?? [],
       components = components ?? [DesignComponent()],
       sequenceOfOperations =
           sequenceOfOperations ?? [SequenceStep(stepNumber: 1)];

  factory DesignLab.empty() => DesignLab();

  factory DesignLab.fromJson(Map<String, dynamic> json) {
    return DesignLab(
      id: json['_id']?.toString(),
      organizationId: json['organizationId']?.toString(),
      designerName: json['designerName']?.toString() ?? '',
      designerId: json['designerId']?.toString(),
      designerModel: json['designerModel']?.toString(),
      designDate: json['designDate'] != null
          ? DateTime.tryParse(json['designDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      designCode: json['designCode']?.toString(),
      productName: json['productName']?.toString() ?? '',
      spaceType: json['spaceType']?.toString() ?? '',
      difficultyLevel: json['difficultyLevel']?.toString() ?? 'Intermediate',
      referenceImages: (json['referenceImages'] as List<dynamic>? ?? [])
          .map((e) => DLMedia.fromJson(e as Map<String, dynamic>))
          .toList(),
      components: (json['components'] as List<dynamic>? ?? [])
          .map((e) => DesignComponent.fromJson(e as Map<String, dynamic>))
          .toList(),
      pros: json['pros']?.toString() ?? '',
      cons: json['cons']?.toString() ?? '',
      mistakes: json['mistakes']?.toString() ?? '',
      visualLogic: json['visualLogic']?.toString() ?? '',
      variations: json['variations']?.toString() ?? '',
      sequenceOfOperations:
          (json['sequenceOfOperations'] as List<dynamic>? ?? [])
              .map((e) => SequenceStep.fromJson(e as Map<String, dynamic>))
              .toList(),
      status: json['status']?.toString() ?? 'draft',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  /// Builds the `data` payload sent to create/update endpoints.
  /// Local (unsaved) image slots must already be replaced with
  /// placeholder tokens by the caller before this is serialized —
  /// see DesignLabApiService for the fileMapping convention.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'designerName': designerName,
      'designDate': designDate.toIso8601String(),
      'productName': productName,
      'spaceType': spaceType,
      'difficultyLevel': difficultyLevel,
      'referenceImages': referenceImages.map((e) => e.toJson()).toList(),
      'components': components.map((e) => e.toJson()).toList(),
      'pros': pros,
      'cons': cons,
      'mistakes': mistakes,
      'visualLogic': visualLogic,
      'variations': variations,
      'sequenceOfOperations': sequenceOfOperations
          .map((e) => e.toJson())
          .toList(),
    };
  }
}

class DLPagination {
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final int limit;
  final bool hasNextPage;
  final bool hasPrevPage;

  DLPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.limit,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory DLPagination.fromJson(Map<String, dynamic> json) {
    return DLPagination(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalCount: json['totalCount'] ?? 0,
      limit: json['limit'] ?? 10,
      hasNextPage: json['hasNextPage'] ?? false,
      hasPrevPage: json['hasPrevPage'] ?? false,
    );
  }
}

class DesignLabListResult {
  final List<DesignLab> designLabs;
  final DLPagination pagination;

  DesignLabListResult({required this.designLabs, required this.pagination});

  factory DesignLabListResult.fromJson(Map<String, dynamic> json) {
    return DesignLabListResult(
      designLabs: (json['designLabs'] as List<dynamic>? ?? [])
          .map((e) => DesignLab.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: DLPagination.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

/// Dropdown option sets used across the Design Lab screens.
class DesignLabOptions {
  static const List<String> spaceTypes = [
    'Living Room',
    'Bedroom',
    'Kitchen',
    'Bathroom',
    'Dining Room',
    'Office',
    'Other',
  ];

  static const List<String> difficultyLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Factory Pro',
  ];

  static const List<String> units = [
    'Nos',
    'Sheets',
    'Rft',
    'Sqft',
    'mm',
    'Box',
    'Kg',
    'Ltr',
  ];

  static const List<String> statuses = ['draft', 'published', 'archived'];
}
