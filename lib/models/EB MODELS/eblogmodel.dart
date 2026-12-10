/// Model for a single EB (Electricity Billing) Log document.
/// Mirrors the backend `EBLogSchema`:
///
/// ```
/// organizationId, premisesId, ebLogNo, date, time, meterReading, kwUsed, note
/// ```
///
/// `premisesId` can come back either as a plain ObjectId string (not
/// populated) or as a populated object (e.g. `{ _id, premisesName }`).
class EBLogModel {
  final String id;
  final String organizationId;
  final String premisesId;
  final String? premisesName; // only present if populated
  final String? ebLogNo;
  final DateTime? date;
  final String? time; // e.g. "17:17"
  final double? meterReading;
  final double? kwUsed; // consumption since previous log — server-computed
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EBLogModel({
    required this.id,
    required this.organizationId,
    required this.premisesId,
    this.premisesName,
    this.ebLogNo,
    this.date,
    this.time,
    this.meterReading,
    this.kwUsed,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  factory EBLogModel.fromJson(Map<String, dynamic> json) {
    String premisesId = '';
    String? premisesName;

    final rawPremises = json['premisesId'];
    if (rawPremises is Map<String, dynamic>) {
      premisesId = (rawPremises['_id'] ?? rawPremises['id'])?.toString() ?? '';
      premisesName = rawPremises['premisesName']?.toString();
    } else if (rawPremises != null) {
      premisesId = rawPremises.toString();
    }

    return EBLogModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      organizationId:
          (json['organizationId'] is Map
                  ? json['organizationId']['_id']
                  : json['organizationId'])
              ?.toString() ??
          '',
      premisesId: premisesId,
      premisesName: premisesName ?? json['premisesName']?.toString(),
      ebLogNo: json['ebLogNo']?.toString(),
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString())
          : null,
      time: json['time']?.toString(),
      meterReading: json['meterReading'] != null
          ? double.tryParse(json['meterReading'].toString())
          : null,
      kwUsed: json['kwUsed'] != null
          ? double.tryParse(json['kwUsed'].toString())
          : null,
      note: json['note']?.toString(),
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
      'premisesId': premisesId,
      if (date != null) 'date': date!.toIso8601String(),
      if (time != null) 'time': time,
      if (meterReading != null) 'meterReading': meterReading,
      if (note != null) 'note': note,
    };
  }
}
