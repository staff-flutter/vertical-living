class ProductCategoryModel {
  final String id;
  final String organizationId;
  final String name;
  final bool isProductSpecific;
  final List<CategoryFieldModel> fields;
  final String? whatsIncluded;
  final String? whatsNotIncluded;
  final String? disclaimer;

  ProductCategoryModel({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.isProductSpecific,
    required this.fields,
    this.whatsIncluded,
    this.whatsNotIncluded,
    this.disclaimer,
  });

  factory ProductCategoryModel.fromJson(Map<String, dynamic> json) {
    return ProductCategoryModel(
      id: json['_id']?.toString() ?? '',
      organizationId: json['organizationId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isProductSpecific: json['isProductSpecific'] == true,
      fields: (json['fields'] as List? ?? [])
          .map(
            (e) => CategoryFieldModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      whatsIncluded: json['whatsIncluded']?.toString(),
      whatsNotIncluded: json['whatsNotIncluded']?.toString(),
      disclaimer: json['disclaimer']?.toString(),
    );
  }
}

class CategoryFieldModel {
  final String id;
  final String key;
  final String type;
  final bool required;
  final List<String> visibleIn;

  CategoryFieldModel({
    required this.id,
    required this.key,
    required this.type,
    required this.required,
    required this.visibleIn,
  });

  factory CategoryFieldModel.fromJson(Map<String, dynamic> json) {
    return CategoryFieldModel(
      id: json['_id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      type: json['type']?.toString() ?? 'string',
      required: json['required'] == true,
      visibleIn: (json['visibleIn'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  /// A dimension/size-matrix entry = numeric field, excluding the
  /// reserved "thickness (mm)" key which is handled separately.
  bool get isDimensionField =>
      type == 'number' && key.trim().toLowerCase() != 'thickness (mm)';
}
