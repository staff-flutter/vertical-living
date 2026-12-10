// ─────────────────────────────────────────────────────────────────────────
// material_brand.dart
//
// Direct Dart port of the web app's:
//   - transformBrands()
//   - getDynamicRate() / getOnlyDigits()
//
// This is the piece that was completely missing from the old Flutter
// Step 4 screen — prices were always 0 because there was no rate engine.
// ─────────────────────────────────────────────────────────────────────────

/// One material brand option (plywood / inner laminate / outer laminate).
/// Mirrors the web app's `transformBrands` output shape exactly.
class MaterialBrand {
  final String id;
  final String name;
  final double cost; // flat cost, used directly for inner/outer laminate
  final dynamic thickness;
  final double rs;
  final String materialType; // e.g. "all", "commercial", "marine", etc.
  final Map<String, dynamic> data; // raw dimension-rate map for plywood

  const MaterialBrand({
    required this.id,
    required this.name,
    required this.cost,
    required this.thickness,
    required this.rs,
    required this.materialType,
    required this.data,
  });

  /// Build from a raw API map. Mirrors web's `transformBrands`:
  ///   id: b._id
  ///   name: b.data?.Brand || b.data?.brand || "Generic"
  ///   cost: parseFloat(b.data?.manufacturCostPerSqft || 0)
  ///   thickness: b.data?.["thickness (mm)"] || b.data?.thickness || 0
  ///   rs: parseFloat(b.data?.Rs || b.data?.rs || 0)
  ///   materialType: b?.materialType || "all"
  factory MaterialBrand.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map)
        ? Map<String, dynamic>.from(json['data'] as Map)
        : <String, dynamic>{};

    double numOf(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0;
    }

    return MaterialBrand(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (data['Brand'] ?? data['brand'] ?? 'Generic').toString(),
      cost: numOf(data['manufacturCostPerSqft']),
      thickness: data['thickness (mm)'] ?? data['thickness'] ?? 0,
      rs: numOf(data['Rs'] ?? data['rs']),
      materialType: (json['materialType'] ?? 'all').toString(),
      data: data,
    );
  }
}

/// Result of a dimension-matched rate lookup.
class DynamicRateResult {
  final double rate;
  final String? matchedKey;
  const DynamicRateResult({required this.rate, this.matchedKey});
}

/// Extracts the first numeric value (int or decimal) from a string.
/// Mirrors web's `getOnlyDigits`.
double? extractFirstNumber(String str) {
  final match = RegExp(r'(\d*\.?\d+)').firstMatch(str);
  if (match == null) return null;
  return double.tryParse(match.group(0)!);
}

/// Finds the plywood rate for a given unit's H × W by matching against the
/// dimension-keyed rate map in `materialData` (e.g. keys like "6 x 7",
/// "6 ft h x 7 ft w"). Mirrors web's `getDynamicRate` exactly, including
/// the flipped-dimension fallback (H×W or W×H, whichever matches).
DynamicRateResult getDynamicRate(
  Map<String, dynamic>? materialData,
  num unitH,
  num unitW,
) {
  const fallback = DynamicRateResult(rate: 0);
  if (materialData == null || materialData.isEmpty) return fallback;

  final targetH = unitH.toDouble();
  final targetW = unitW.toDouble();

  String? foundKey;
  for (final key in materialData.keys) {
    final parts = key.toLowerCase().split('x');
    if (parts.length != 2) continue;

    final val1 = extractFirstNumber(parts[0]);
    final val2 = extractFirstNumber(parts[1]);
    if (val1 == null || val2 == null) continue;

    final matchStandard = (val1 == targetH && val2 == targetW);
    final matchFlipped = (val1 == targetW && val2 == targetH);

    if (matchStandard || matchFlipped) {
      foundKey = key;
      break;
    }
  }

  if (foundKey == null) return fallback;

  final rawVal = materialData[foundKey];
  final rate = rawVal is num
      ? rawVal.toDouble()
      : double.tryParse(rawVal?.toString() ?? '') ?? 0;

  return DynamicRateResult(rate: rate, matchedKey: foundKey);
}
