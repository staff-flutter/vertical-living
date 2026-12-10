/// A single slab in a tariff's slab table.
/// `upto == null` means this is the last / open-ended slab (no upper limit).
class TariffSlab {
  final String? id; // present once saved (Mongoose subdocument _id)
  final double? upto;
  final double ratePerUnit;

  const TariffSlab({this.id, this.upto, required this.ratePerUnit});

  factory TariffSlab.fromJson(Map<String, dynamic> json) {
    return TariffSlab(
      id: (json['_id'] ?? json['id'])?.toString(),
      upto: json['upto'] != null
          ? double.tryParse(json['upto'].toString())
          : null,
      ratePerUnit: double.tryParse(json['ratePerUnit'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'upto': upto, 'ratePerUnit': ratePerUnit};
  }

  TariffSlab copyWith({
    double? upto,
    bool clearUpto = false,
    double? ratePerUnit,
  }) {
    return TariffSlab(
      id: id,
      upto: clearUpto ? null : (upto ?? this.upto),
      ratePerUnit: ratePerUnit ?? this.ratePerUnit,
    );
  }
}

/// Model for a single Tariff document.
/// Mirrors the backend `TariffSchema`:
///
/// ```
/// organizationId, tariffName, fixedChargePerKw, slabs[], isActive, isTelescopic
/// ```
class TariffModel {
  final String id;
  final String organizationId;
  final String tariffName;
  final double fixedChargePerKw;
  final List<TariffSlab> slabs;
  final bool isActive;
  final bool isTelescopic;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TariffModel({
    required this.id,
    required this.organizationId,
    required this.tariffName,
    required this.fixedChargePerKw,
    this.slabs = const [],
    this.isActive = true,
    this.isTelescopic = false,
    this.createdAt,
    this.updatedAt,
  });

  factory TariffModel.fromJson(Map<String, dynamic> json) {
    return TariffModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      organizationId:
          (json['organizationId'] is Map
                  ? json['organizationId']['_id']
                  : json['organizationId'])
              ?.toString() ??
          '',
      tariffName: json['tariffName']?.toString() ?? '',
      fixedChargePerKw:
          double.tryParse(json['fixedChargePerKw'].toString()) ?? 0,
      slabs: json['slabs'] is List
          ? (json['slabs'] as List)
                .map((e) => TariffSlab.fromJson(e as Map<String, dynamic>))
                .toList()
          : const [],
      isActive: json['isActive'] ?? true,
      isTelescopic: json['isTelescopic'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  /// Body used for create/update calls.
  Map<String, dynamic> toRequestJson() {
    return {
      'tariffName': tariffName,
      'fixedChargePerKw': fixedChargePerKw,
      'slabs': slabs.map((s) => s.toJson()).toList(),
      'isActive': isActive,
      'isTelescopic': isTelescopic,
    };
  }

  TariffModel copyWith({
    String? tariffName,
    double? fixedChargePerKw,
    List<TariffSlab>? slabs,
    bool? isActive,
    bool? isTelescopic,
  }) {
    return TariffModel(
      id: id,
      organizationId: organizationId,
      tariffName: tariffName ?? this.tariffName,
      fixedChargePerKw: fixedChargePerKw ?? this.fixedChargePerKw,
      slabs: slabs ?? this.slabs,
      isActive: isActive ?? this.isActive,
      isTelescopic: isTelescopic ?? this.isTelescopic,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
