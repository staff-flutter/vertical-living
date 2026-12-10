/// Model for a single Premises document.
/// Mirrors the backend `PremisesSchema`:
///
/// ```
/// organizationId, premisesName, premisesAddress, meterLocation,
/// consumerNumber, tariffId, sanctionedLoad, billingCycleStartDate, isActive
/// ```
///
/// `tariffId` can come back from the API either as a plain ObjectId string
/// (not populated) or as a populated object (e.g. `{ _id, name, ratePerKw }`).
/// This model handles both shapes so the UI never has to guard for it.
class PremisesModel {
  final String id;
  final String organizationId;
  final String premisesName;
  final String premisesAddress;
  final String meterLocation;
  final String consumerNumber;
  final String? tariffId;
  final String? tariffName; // e.g. "industrial" — only present if populated
  final double? tariffRatePerKw; // e.g. 200 — only present if populated
  final double? sanctionedLoad;
  final DateTime? billingCycleStartDate;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PremisesModel({
    required this.id,
    required this.organizationId,
    required this.premisesName,
    this.premisesAddress = '',
    this.meterLocation = '',
    this.consumerNumber = '',
    this.tariffId,
    this.tariffName,
    this.tariffRatePerKw,
    this.sanctionedLoad,
    this.billingCycleStartDate,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory PremisesModel.fromJson(Map<String, dynamic> json) {
    String? tariffId;
    String? tariffName;
    double? tariffRate;

    final rawTariff = json['tariffId'];
    if (rawTariff is Map<String, dynamic>) {
      tariffId = (rawTariff['_id'] ?? rawTariff['id'])?.toString();
      tariffName = (rawTariff['name'] ?? rawTariff['tariffName'])?.toString();
      final rate = rawTariff['ratePerKw'] ?? rawTariff['rate'];
      if (rate != null) {
        tariffRate = double.tryParse(rate.toString());
      }
    } else if (rawTariff != null) {
      tariffId = rawTariff.toString();
    }

    return PremisesModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      organizationId:
          (json['organizationId'] is Map
                  ? json['organizationId']['_id']
                  : json['organizationId'])
              ?.toString() ??
          '',
      premisesName: json['premisesName']?.toString() ?? '',
      premisesAddress: json['premisesAddress']?.toString() ?? '',
      meterLocation: json['meterLocation']?.toString() ?? '',
      consumerNumber: json['consumerNumber']?.toString() ?? '',
      tariffId: tariffId,
      tariffName: tariffName,
      tariffRatePerKw: tariffRate,
      sanctionedLoad: json['sanctionedLoad'] != null
          ? double.tryParse(json['sanctionedLoad'].toString())
          : null,
      billingCycleStartDate: json['billingCycleStartDate'] != null
          ? DateTime.tryParse(json['billingCycleStartDate'].toString())
          : null,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  /// Body used for create/update calls. Only sends editable fields.
  Map<String, dynamic> toRequestJson() {
    return {
      'premisesName': premisesName,
      'premisesAddress': premisesAddress,
      'meterLocation': meterLocation,
      'consumerNumber': consumerNumber,
      if (tariffId != null) 'tariffId': tariffId,
      if (sanctionedLoad != null) 'sanctionedLoad': sanctionedLoad,
      if (billingCycleStartDate != null)
        'billingCycleStartDate': billingCycleStartDate!.toIso8601String(),
      'isActive': isActive,
    };
  }

  PremisesModel copyWith({
    String? premisesName,
    String? premisesAddress,
    String? meterLocation,
    String? consumerNumber,
    String? tariffId,
    String? tariffName,
    double? tariffRatePerKw,
    double? sanctionedLoad,
    DateTime? billingCycleStartDate,
    bool? isActive,
  }) {
    return PremisesModel(
      id: id,
      organizationId: organizationId,
      premisesName: premisesName ?? this.premisesName,
      premisesAddress: premisesAddress ?? this.premisesAddress,
      meterLocation: meterLocation ?? this.meterLocation,
      consumerNumber: consumerNumber ?? this.consumerNumber,
      tariffId: tariffId ?? this.tariffId,
      tariffName: tariffName ?? this.tariffName,
      tariffRatePerKw: tariffRatePerKw ?? this.tariffRatePerKw,
      sanctionedLoad: sanctionedLoad ?? this.sanctionedLoad,
      billingCycleStartDate:
          billingCycleStartDate ?? this.billingCycleStartDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
