import 'dart:io';

/// A single row inside a product's "Dimensions & Area" table
/// (one row = one INNER + OUTER face configuration).
class CutlistItem {
  String? id; // Mongo _id when loaded from server, null for new/local rows
  double? height; // mm
  double? width; // mm
  String
  areaUnit; // "Sq.ft" | "Sq.mm" etc (kept as free string to match dropdown)
  double area; // computed / server-confirmed area
  double? plywoodThickness;

  double? laminateThicknessInner;
  String? laminateBrandInner;
  String? laminateNameCodeInner;

  double? laminateThicknessOuter;
  String? laminateBrandOuter;
  String? laminateNameCodeOuter;

  CutlistItem({
    this.id,
    this.height,
    this.width,
    this.areaUnit = 'Sq.ft',
    this.area = 0,
    this.plywoodThickness,
    this.laminateThicknessInner = 0.5,
    this.laminateBrandInner,
    this.laminateNameCodeInner,
    this.laminateThicknessOuter = 0.5,
    this.laminateBrandOuter,
    this.laminateNameCodeOuter,
  });

  factory CutlistItem.fromJson(
    Map<String, dynamic> json, {
    String? defaultAreaUnit,
  }) {
    // Real API shape uses short/nested keys — "h"/"w" for dimensions,
    // "plyThickness" (a STRING like "1") for plywood thickness, and nested
    // "innerFace"/"outerFace" objects for laminate details — not the flat
    // "height"/"width"/"laminateThicknessInner" etc. this used to read.
    // Both shapes are supported so this keeps working if a future/older
    // endpoint sends the flat version instead.
    final innerFace = json['innerFace'] is Map
        ? json['innerFace'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final outerFace = json['outerFace'] is Map
        ? json['outerFace'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final height =
        (json['h'] as num?)?.toDouble() ?? (json['height'] as num?)?.toDouble();
    final width =
        (json['w'] as num?)?.toDouble() ?? (json['width'] as num?)?.toDouble();
    final areaUnit = json['areaUnit']?.toString() ?? defaultAreaUnit ?? 'Sq.ft';
    final serverArea = (json['area'] as num?)?.toDouble();

    return CutlistItem(
      id: json['_id']?.toString(),
      height: height,
      width: width,
      areaUnit: areaUnit,
      // API doesn't send a computed "area" for this shape — compute it from
      // h/w so the card doesn't just sit at 0.00 until the user edits it.
      area: serverArea ?? _computeArea(height, width, areaUnit),
      plywoodThickness:
          (json['plywoodThickness'] as num?)?.toDouble() ??
          double.tryParse(json['plyThickness']?.toString() ?? ''),
      laminateThicknessInner:
          (json['laminateThicknessInner'] as num?)?.toDouble() ??
          double.tryParse(innerFace['laminateThickness']?.toString() ?? '') ??
          0.5,
      laminateBrandInner:
          json['laminateBrandInner']?.toString() ??
          innerFace['laminateBrand']?.toString(),
      laminateNameCodeInner:
          json['laminateNameCodeInner']?.toString() ??
          innerFace['laminateNameCode']?.toString(),
      laminateThicknessOuter:
          (json['laminateThicknessOuter'] as num?)?.toDouble() ??
          double.tryParse(outerFace['laminateThickness']?.toString() ?? '') ??
          0.5,
      laminateBrandOuter:
          json['laminateBrandOuter']?.toString() ??
          outerFace['laminateBrand']?.toString(),
      laminateNameCodeOuter:
          json['laminateNameCodeOuter']?.toString() ??
          outerFace['laminateNameCode']?.toString(),
    );
  }

  static double _computeArea(double? h, double? w, String unit) {
    if (h == null || w == null || h <= 0 || w <= 0) return 0;
    if (unit == 'Sq.mm') return h * w;
    // mm -> ft conversion, matches CutlistProductCard's on-screen formula
    return (h / 304.8) * (w / 304.8);
  }

  Map<String, dynamic> toJson() => {
    if (id != null) '_id': id,
    'height': height,
    'width': width,
    'areaUnit': areaUnit,
    'area': area,
    'plywoodThickness': plywoodThickness,
    'laminateThicknessInner': laminateThicknessInner,
    'laminateBrandInner': laminateBrandInner,
    'laminateNameCodeInner': laminateNameCodeInner,
    'laminateThicknessOuter': laminateThicknessOuter,
    'laminateBrandOuter': laminateBrandOuter,
    'laminateNameCodeOuter': laminateNameCodeOuter,
  };
}

/// A "Product" block inside the Cutlist screen — mirrors the numbered
/// PRODUCT card in the web app (Site Entry screen).
class CutlistProduct {
  String? id;
  String productName;
  List<CutlistItem> items;

  // Existing image URLs when loaded from server
  String? backSideLaminateImageUrl;
  String? frontSideLaminateImageUrl;

  // Newly picked local files pending upload
  File? backSideLaminateImageFile;
  File? frontSideLaminateImageFile;

  CutlistProduct({
    this.id,
    this.productName = '',
    List<CutlistItem>? items,
    this.backSideLaminateImageUrl,
    this.frontSideLaminateImageUrl,
    this.backSideLaminateImageFile,
    this.frontSideLaminateImageFile,
  }) : items = items ?? [CutlistItem()];

  factory CutlistProduct.fromJson(
    Map<String, dynamic> json, {
    String? defaultAreaUnit,
  }) {
    return CutlistProduct(
      id: json['_id']?.toString(),
      // API uses "productName" for new-style records; older/list-endpoint
      // records may only carry "roomName" for the same value, so fall back.
      productName: (json['productName'] ?? json['roomName'])?.toString() ?? '',
      items:
          (json['items'] as List?)
              ?.map(
                (e) => CutlistItem.fromJson(
                  e as Map<String, dynamic>,
                  defaultAreaUnit: defaultAreaUnit,
                ),
              )
              .toList() ??
          [CutlistItem()],
      backSideLaminateImageUrl: json['backSideLaminateImage'] is Map
          ? json['backSideLaminateImage']['url']?.toString()
          : json['backSideLaminateImage']?.toString(),
      frontSideLaminateImageUrl: json['frontSideLaminateImage'] is Map
          ? json['frontSideLaminateImage']['url']?.toString()
          : json['frontSideLaminateImage']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) '_id': id,
    'productName': productName,
    'items': items.map((e) => e.toJson()).toList(),
  };
}

/// Row inside the "Material Requirement Summary" table (plywood thickness -> sheets required).
class MaterialSummaryRow {
  final double plywoodThickness;
  final double sheetsRequired;

  MaterialSummaryRow({
    required this.plywoodThickness,
    required this.sheetsRequired,
  });

  factory MaterialSummaryRow.fromJson(Map<String, dynamic> json) {
    return MaterialSummaryRow(
      // API returns this row shape as {"thickness": "...", "sheetsNeeded": n},
      // not {"plywoodThickness": ..., "sheetsRequired": ...} — support both
      // so this keeps working regardless of which endpoint/version served it.
      plywoodThickness:
          (json['plywoodThickness'] as num?)?.toDouble() ??
          double.tryParse(json['thickness']?.toString() ?? '') ??
          0,
      sheetsRequired:
          (json['sheetsRequired'] as num?)?.toDouble() ??
          (json['sheetsNeeded'] as num?)?.toDouble() ??
          0,
    );
  }
}

/// Top level Cutlist entity — corresponds to the full record returned by
/// GET /api/cutlist/single/:id and listed by GET /api/cutlist/all
class Cutlist {
  String? id;
  String? cutlistNo;
  DateTime? date;

  String organizationId;
  String? projectId;
  String? projectName;
  String? clientId;
  String? clientName;
  String? quoteId;
  String? quoteNo; // "Confirmed Quote" dropdown value, e.g. "Quote-105"
  String version;
  String? location;

  List<CutlistProduct> products;

  double? fabricationRate;
  String fabricationRateUnit; // e.g. "per Sqmm"
  double totalArea;
  double totalCost;

  double? plywoodSheetHeight;
  double? plywoodSheetWidth;
  double? plywoodKerf;

  List<MaterialSummaryRow> materialSummary;

  String? createdByName;
  DateTime? createdAt;

  Cutlist({
    this.id,
    this.cutlistNo,
    this.date,
    required this.organizationId,
    this.projectId,
    this.projectName,
    this.clientId,
    this.clientName,
    this.quoteId,
    this.quoteNo,
    this.version = '1.0',
    this.location,
    List<CutlistProduct>? products,
    this.fabricationRate,
    this.fabricationRateUnit = 'per Sqmm',
    this.totalArea = 0,
    this.totalCost = 0,
    this.plywoodSheetHeight = 2440,
    this.plywoodSheetWidth = 1220,
    this.plywoodKerf,
    List<MaterialSummaryRow>? materialSummary,
    this.createdByName,
    this.createdAt,
  }) : products = products ?? [CutlistProduct()],
       materialSummary = materialSummary ?? [];

  // Maps any raw unit string the API might send ("sqmm", "sq.mm", "Sqmm",
  // "per Sqmm", null, etc.) to exactly one of the two values the dropdown's
  // DropdownMenuItems use. DropdownButton throws if `value` isn't an exact
  // match for one of its items' `value`s — this guarantees it always is.
  static String _normalizeRateUnit(String? raw) {
    final normalized = (raw ?? '').toLowerCase().replaceAll(
      RegExp(r'[^a-z]'),
      '',
    );
    if (normalized.contains('sqft')) return 'per Sqft';
    return 'per Sqmm'; // covers "sqmm" and any unrecognized/empty value
  }

  factory Cutlist.fromJson(Map<String, dynamic> json) {
    // ── Project — the real API populates this under "projectId" as
    // {"_id": "...", "projectName": "..."} (confirmed against the actual
    // getAllCutlists / getSingleCutlist responses). The previous version of
    // this parser checked "project" (a key that never exists) and looked
    // for a "name" field instead of "projectName" — both wrong, which is
    // why Project always rendered as "-". Some other endpoint/version might
    // still send a flat "projectId" string + separate "projectName", so
    // that shape is supported too as a fallback.
    final dynamic projectField = json['projectId'] ?? json['project'];
    String? resolvedProjectId;
    String? resolvedProjectName;
    if (projectField is Map) {
      resolvedProjectId = projectField['_id']?.toString();
      resolvedProjectName =
          (projectField['projectName'] ?? projectField['name'])?.toString();
    } else if (projectField != null) {
      resolvedProjectId = projectField.toString();
      resolvedProjectName = json['projectName']?.toString();
    }

    // ── Client — same populated-object pattern is possible here even
    // though the current sample payloads only show a flat "clientName".
    final dynamic clientField = json['client'];
    String? resolvedClientId;
    String? resolvedClientName;
    if (clientField is Map) {
      resolvedClientId = clientField['_id']?.toString();
      resolvedClientName = (clientField['clientName'] ?? clientField['name'])
          ?.toString();
    } else {
      resolvedClientId = json['clientId']?.toString();
      resolvedClientName = json['clientName']?.toString();
    }

    // The item-level Area (Sq/ft or Sq/mm) dropdown has no per-item unit in
    // the API — resolve it once from summary.unit ("sqmm"/"sqft") and pass
    // it down to every item, so a freshly-loaded item's computed area (and
    // the screen's Total Area) matches what the web app shows instead of
    // silently defaulting every item to Sq.ft.
    final summaryUnit = json['summary'] is Map
        ? json['summary']['unit']?.toString().toLowerCase()
        : null;
    final resolvedAreaUnit = (summaryUnit != null && summaryUnit.contains('mm'))
        ? 'Sq.mm'
        : 'Sq.ft';

    final parsedProducts =
        (json['rooms'] as List?)
            ?.map(
              (e) => CutlistProduct.fromJson(
                e as Map<String, dynamic>,
                defaultAreaUnit: resolvedAreaUnit,
              ),
            )
            .toList() ??
        [CutlistProduct()];

    return Cutlist(
      id: json['_id']?.toString(),
      cutlistNo: json['cutlistNo']?.toString(),
      // The real API has no top-level "date" field — it only sends
      // "createdAt" / "updatedAt". Fall back to createdAt so the list
      // screen's Date column actually populates instead of showing "-".
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString())
          : (json['createdAt'] != null
                ? DateTime.tryParse(json['createdAt'].toString())
                : null),
      organizationId: json['organizationId']?.toString() ?? '',
      projectId: resolvedProjectId,
      projectName: resolvedProjectName,
      clientId: resolvedClientId,
      clientName: resolvedClientName,
      quoteId: json['quoteId']?.toString(),
      quoteNo: json['quoteNo']?.toString(),
      version:
          json['versionNo']?.toString() ?? json['version']?.toString() ?? '1.0',
      location: json['location']?.toString(),
      products: parsedProducts,
      fabricationRate:
          (json['fabricationRate'] as num?)?.toDouble() ??
          (json['summary'] is Map
              ? (json['summary']['fabricationRate'] as num?)?.toDouble()
              : null),
      fabricationRateUnit: _normalizeRateUnit(
        json['fabricationRateUnit']?.toString() ??
            (json['summary'] is Map
                ? json['summary']['unit']?.toString()
                : null),
      ),
      totalArea: (json['totalArea'] as num?)?.toDouble() ?? 0,
      totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0,
      // API sends literal 0 for width/height/kerf when they're genuinely
      // unconfigured (the web shows these blank, not "0"). Treat 0 the same
      // as "not set" so this falls through to the real default instead of
      // displaying a misleading 0.0.
      plywoodSheetHeight:
          _firstPositive([
            (json['plywoodSheetHeight'] as num?)?.toDouble(),
            (json['summary'] is Map &&
                    json['summary']['plywoodSheetSize'] is Map
                ? (json['summary']['plywoodSheetSize']['height'] as num?)
                      ?.toDouble()
                : null),
          ]) ??
          2440,
      plywoodSheetWidth:
          _firstPositive([
            (json['plywoodSheetWidth'] as num?)?.toDouble(),
            (json['summary'] is Map &&
                    json['summary']['plywoodSheetSize'] is Map
                ? (json['summary']['plywoodSheetSize']['width'] as num?)
                      ?.toDouble()
                : null),
          ]) ??
          1220,
      plywoodKerf: _firstPositive([
        (json['plywoodKerf'] as num?)?.toDouble(),
        (json['summary'] is Map
            ? (json['summary']['kerf'] as num?)?.toDouble()
            : null),
      ]),
      materialSummary: _resolveMaterialSummary(json, parsedProducts),
      createdByName:
          json['creatorName']?.toString() ??
          (json['creatorId'] is Map
              ? (json['creatorId']['staffName'] ??
                        json['creatorId']['username'])
                    ?.toString()
              : (json['createdBy'] is Map
                    ? json['createdBy']['name']?.toString()
                    : null)),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  // Returns the first non-null, non-zero value in the list, or null if
  // every candidate is missing/zero. Used so an explicit 0 from the API
  // (meaning "unconfigured") doesn't get displayed as a real value.
  static double? _firstPositive(List<double?> candidates) {
    for (final v in candidates) {
      if (v != null && v > 0) return v;
    }
    return null;
  }

  // The server's materialSummary can come back empty even when items carry
  // real plyThickness values (confirmed against a real cutlist where the
  // web app still shows grouped rows despite an empty server list). As a
  // fallback, group the already-parsed items by plywoodThickness so the
  // screen shows something instead of "no data yet". sheetsRequired here is
  // a placeholder (1 per distinct thickness) — it is NOT a real sheet-count
  // calculation; only the server/web app currently does that math.
  static List<MaterialSummaryRow> _resolveMaterialSummary(
    Map<String, dynamic> json,
    List<CutlistProduct> parsedProducts,
  ) {
    final serverList =
        (json['materialSummary'] as List?)
            ?.map((e) => MaterialSummaryRow.fromJson(e as Map<String, dynamic>))
            .toList() ??
        (json['summary'] is Map && json['summary']['materialSummary'] is List
            ? (json['summary']['materialSummary'] as List)
                  .map(
                    (e) =>
                        MaterialSummaryRow.fromJson(e as Map<String, dynamic>),
                  )
                  .toList()
            : <MaterialSummaryRow>[]);
    if (serverList.isNotEmpty) return serverList;

    final thicknesses = <double>{};
    for (final product in parsedProducts) {
      for (final item in product.items) {
        if (item.plywoodThickness != null) {
          thicknesses.add(item.plywoodThickness!);
        }
      }
    }
    if (thicknesses.isEmpty) return [];
    final sorted = thicknesses.toList()..sort();
    return sorted
        .map((t) => MaterialSummaryRow(plywoodThickness: t, sheetsRequired: 1))
        .toList();
  }
}
