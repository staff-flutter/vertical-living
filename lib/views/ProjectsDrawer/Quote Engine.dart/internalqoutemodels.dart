// ──────────────────────────────────────────────
// Models for Internal Quote Module
// ──────────────────────────────────────────────

class QuoteSummary {
  final String id;
  final String mainQuoteName;
  final String projectName;
  final String quoteNo;
  final String quoteType; // 'basic' | 'sqft_rate'
  final String quoteCategory; // 'residential' | 'commercial'
  final String createdAt;
  final double grandTotal;

  const QuoteSummary({
    required this.id,
    required this.mainQuoteName,
    required this.projectName,
    required this.quoteNo,
    required this.quoteType,
    required this.quoteCategory,
    required this.createdAt,
    required this.grandTotal,
  });

  factory QuoteSummary.fromJson(Map<String, dynamic> j) => QuoteSummary(
    id: j['_id'] ?? '',
    mainQuoteName: j['mainQuoteName'] ?? '',
    projectName: (j['projectId'] is Map)
        ? (j['projectId']['projectName'] ?? '')
        : '',
    quoteNo: j['quoteNo'] ?? 'N/A',
    quoteType: j['quoteType'] ?? 'basic',
    quoteCategory: j['quoteCategory'] ?? 'residential',
    createdAt: j['createdAt'] ?? '',
    grandTotal: (j['grandTotal'] ?? 0).toDouble(),
  );
}

// ── Plywood / Laminate sub-objects ──────────────
class QuantityThickness {
  final double quantity;
  final double thickness;

  const QuantityThickness({this.quantity = 0, this.thickness = 0});

  factory QuantityThickness.fromJson(Map<String, dynamic>? j) =>
      QuantityThickness(
        quantity: (j?['quantity'] ?? 0).toDouble(),
        thickness: (j?['thickness'] ?? 0).toDouble(),
      );

  Map<String, dynamic> toJson() => {
    'quantity': quantity,
    'thickness': thickness,
  };

  QuantityThickness copyWith({double? quantity, double? thickness}) =>
      QuantityThickness(
        quantity: quantity ?? this.quantity,
        thickness: thickness ?? this.thickness,
      );
}

// ── Core Material Row ───────────────────────────
class CoreMaterialRow {
  final String itemName;
  final QuantityThickness plywoodNos;
  final QuantityThickness innerLaminate;
  final QuantityThickness outerLaminate;
  final double carpenters;
  final double days;
  final double profitOnMaterial;
  final double profitOnLabour;
  final double rowTotal;
  final String remarks;
  final String imageUrl;

  const CoreMaterialRow({
    this.itemName = '',
    this.plywoodNos = const QuantityThickness(),
    this.innerLaminate = const QuantityThickness(),
    this.outerLaminate = const QuantityThickness(),
    this.carpenters = 0,
    this.days = 0,
    this.profitOnMaterial = 0,
    this.profitOnLabour = 0,
    this.rowTotal = 0,
    this.remarks = '',
    this.imageUrl = '',
  });

  factory CoreMaterialRow.fromJson(Map<String, dynamic> j) => CoreMaterialRow(
    itemName: j['itemName'] ?? '',
    plywoodNos: QuantityThickness.fromJson(j['plywoodNos']),
    innerLaminate: QuantityThickness.fromJson(j['innerLaminate']),
    outerLaminate: QuantityThickness.fromJson(j['outerLaminate']),
    carpenters: (j['carpenters'] ?? 0).toDouble(),
    days: (j['days'] ?? 0).toDouble(),
    profitOnMaterial: (j['profitOnMaterial'] ?? 0).toDouble(),
    profitOnLabour: (j['profitOnLabour'] ?? 0).toDouble(),
    rowTotal: (j['rowTotal'] ?? 0).toDouble(),
    remarks: j['remarks'] ?? '',
    imageUrl: j['imageUrl'] ?? '',
  );

  CoreMaterialRow copyWith({
    String? itemName,
    QuantityThickness? plywoodNos,
    QuantityThickness? innerLaminate,
    QuantityThickness? outerLaminate,
    double? carpenters,
    double? days,
    double? profitOnMaterial,
    double? profitOnLabour,
    double? rowTotal,
    String? remarks,
    String? imageUrl,
  }) => CoreMaterialRow(
    itemName: itemName ?? this.itemName,
    plywoodNos: plywoodNos ?? this.plywoodNos,
    innerLaminate: innerLaminate ?? this.innerLaminate,
    outerLaminate: outerLaminate ?? this.outerLaminate,
    carpenters: carpenters ?? this.carpenters,
    days: days ?? this.days,
    profitOnMaterial: profitOnMaterial ?? this.profitOnMaterial,
    profitOnLabour: profitOnLabour ?? this.profitOnLabour,
    rowTotal: rowTotal ?? this.rowTotal,
    remarks: remarks ?? this.remarks,
    imageUrl: imageUrl ?? this.imageUrl,
  );

  Map<String, dynamic> toJson() => {
    'itemName': itemName,
    'plywoodNos': plywoodNos.toJson(),
    'innerLaminate': innerLaminate.toJson(),
    'outerLaminate': outerLaminate.toJson(),
    'carpenters': carpenters,
    'days': days,
    'profitOnMaterial': profitOnMaterial,
    'profitOnLabour': profitOnLabour,
    'rowTotal': rowTotal,
    'remarks': remarks,
    'imageUrl': imageUrl,
  };
}

// ── Simple Item Row (Fittings / Glues / NBM / Common) ──
class SimpleItemRow {
  final String itemName;
  final String description;
  final String brandName;
  final String brandId;
  final String imageUrl;
  final double quantity;
  final double cost;
  final double rowTotal;
  final double profitOnMaterial;

  const SimpleItemRow({
    this.itemName = '',
    this.description = '',
    this.brandName = '',
    this.brandId = '',
    this.imageUrl = '',
    this.quantity = 0,
    this.cost = 0,
    this.rowTotal = 0,
    this.profitOnMaterial = 0,
  });

  factory SimpleItemRow.fromJson(Map<String, dynamic> j) => SimpleItemRow(
    itemName: j['itemName'] ?? '',
    description: j['description'] ?? '',
    brandName: j['brandName'] ?? '',
    brandId: j['brandId'] ?? '',
    imageUrl: j['imageUrl'] ?? '',
    quantity: (j['quantity'] ?? 0).toDouble(),
    cost: (j['cost'] ?? 0).toDouble(),
    rowTotal: (j['rowTotal'] ?? 0).toDouble(),
    profitOnMaterial: (j['profitOnMaterial'] ?? 0).toDouble(),
  );

  SimpleItemRow copyWith({
    String? itemName,
    String? description,
    String? brandName,
    String? brandId,
    String? imageUrl,
    double? quantity,
    double? cost,
    double? rowTotal,
    double? profitOnMaterial,
  }) => SimpleItemRow(
    itemName: itemName ?? this.itemName,
    description: description ?? this.description,
    brandName: brandName ?? this.brandName,
    brandId: brandId ?? this.brandId,
    imageUrl: imageUrl ?? this.imageUrl,
    quantity: quantity ?? this.quantity,
    cost: cost ?? this.cost,
    rowTotal: rowTotal ?? this.rowTotal,
    profitOnMaterial: profitOnMaterial ?? this.profitOnMaterial,
  );

  Map<String, dynamic> toJson() => {
    'itemName': itemName,
    'description': description,
    'brandName': brandName,
    'brandId': brandId,
    'imageUrl': imageUrl,
    'quantity': quantity,
    'cost': cost,
    'rowTotal': rowTotal,
    'profitOnMaterial': profitOnMaterial,
  };
}

// ── Non-Modular Work Row ─────────────────────────
class NonModularWorkRow {
  final String workName;
  final double totalSqft;
  final double sqftRate;
  final double noofLabours;
  final double noofDays;
  final double labourRate;
  final double totalAmount;

  const NonModularWorkRow({
    this.workName = '',
    this.totalSqft = 0,
    this.sqftRate = 0,
    this.noofLabours = 0,
    this.noofDays = 0,
    this.labourRate = 0,
    this.totalAmount = 0,
  });

  factory NonModularWorkRow.fromJson(Map<String, dynamic> j) =>
      NonModularWorkRow(
        workName: j['workName'] ?? '',
        totalSqft: (j['totalSqft'] ?? 0).toDouble(),
        sqftRate: (j['sqftRate'] ?? 0).toDouble(),
        noofLabours: (j['noofLabours'] ?? 0).toDouble(),
        noofDays: (j['noofDays'] ?? 0).toDouble(),
        labourRate: (j['labourRate'] ?? 0).toDouble(),
        totalAmount: (j['totalAmount'] ?? 0).toDouble(),
      );

  NonModularWorkRow copyWith({
    String? workName,
    double? totalSqft,
    double? sqftRate,
    double? noofLabours,
    double? noofDays,
    double? labourRate,
    double? totalAmount,
  }) => NonModularWorkRow(
    workName: workName ?? this.workName,
    totalSqft: totalSqft ?? this.totalSqft,
    sqftRate: sqftRate ?? this.sqftRate,
    noofLabours: noofLabours ?? this.noofLabours,
    noofDays: noofDays ?? this.noofDays,
    labourRate: labourRate ?? this.labourRate,
    totalAmount: totalAmount ?? this.totalAmount,
  );

  Map<String, dynamic> toJson() => {
    'workName': workName,
    'totalSqft': totalSqft,
    'sqftRate': sqftRate,
    'noofLabours': noofLabours,
    'noofDays': noofDays,
    'labourRate': labourRate,
    'totalAmount': totalAmount,
  };
}

// ── FurnitureTotals ──────────────────────────────
class FurnitureTotals {
  final double core;
  final double fittings;
  final double glues;
  final double nbms;
  final double furnitureTotal;

  const FurnitureTotals({
    this.core = 0,
    this.fittings = 0,
    this.glues = 0,
    this.nbms = 0,
    this.furnitureTotal = 0,
  });

  FurnitureTotals copyWith({
    double? core,
    double? fittings,
    double? glues,
    double? nbms,
    double? furnitureTotal,
  }) => FurnitureTotals(
    core: core ?? this.core,
    fittings: fittings ?? this.fittings,
    glues: glues ?? this.glues,
    nbms: nbms ?? this.nbms,
    furnitureTotal: furnitureTotal ?? this.furnitureTotal,
  );
}

// ── Furniture Block (Product) ────────────────────
class FurnitureBlock {
  final String furnitureName;
  final double furnitureProfit;
  final double fabricationCost;
  final List<CoreMaterialRow> coreMaterials;
  final List<SimpleItemRow> fittingsAndAccessories;
  final List<SimpleItemRow> glues;
  final List<SimpleItemRow> nonBrandMaterials;
  final FurnitureTotals totals;
  final String typeOfWork; // 'modular' | 'non-modular'
  final String? typeOfNonModularWork; // 'civil' | 'electrical' | 'plumbing'
  final List<NonModularWorkRow> works;
  final double height;
  final double width;
  final double depth;

  const FurnitureBlock({
    required this.furnitureName,
    this.furnitureProfit = 0,
    this.fabricationCost = 0,
    this.coreMaterials = const [],
    this.fittingsAndAccessories = const [],
    this.glues = const [],
    this.nonBrandMaterials = const [],
    this.totals = const FurnitureTotals(),
    this.typeOfWork = 'modular',
    this.typeOfNonModularWork,
    this.works = const [],
    this.height = 0,
    this.width = 0,
    this.depth = 0,
  });

  factory FurnitureBlock.fromJson(Map<String, dynamic> j) => FurnitureBlock(
    furnitureName: j['furnitureName'] ?? '',
    furnitureProfit: (j['furnitureProfit'] ?? 0).toDouble(),
    fabricationCost: (j['fabricationCost'] ?? 0).toDouble(),
    coreMaterials: (j['coreMaterials'] as List? ?? [])
        .map((e) => CoreMaterialRow.fromJson(e))
        .toList(),
    fittingsAndAccessories: (j['fittingsAndAccessories'] as List? ?? [])
        .map((e) => SimpleItemRow.fromJson(e))
        .toList(),
    glues: (j['glues'] as List? ?? [])
        .map((e) => SimpleItemRow.fromJson(e))
        .toList(),
    nonBrandMaterials: (j['nonBrandMaterials'] as List? ?? [])
        .map((e) => SimpleItemRow.fromJson(e))
        .toList(),
    totals: FurnitureTotals(
      core: (j['coreMaterialsTotal'] ?? 0).toDouble(),
      fittings: (j['fittingsAndAccessoriesTotal'] ?? 0).toDouble(),
      glues: (j['gluesTotal'] ?? 0).toDouble(),
      nbms: (j['nonBrandMaterialsTotal'] ?? 0).toDouble(),
      furnitureTotal: (j['furnitureTotal'] ?? 0).toDouble(),
    ),
    typeOfWork: j['typeOfWork'] ?? 'modular',
    typeOfNonModularWork: j['typeOfNonModularWork'],
    works: (j['works'] as List? ?? [])
        .map((e) => NonModularWorkRow.fromJson(e))
        .toList(),
    height: (j['dimention']?['height'] ?? 0).toDouble(),
    width: (j['dimention']?['width'] ?? 0).toDouble(),
    depth: (j['dimention']?['depth'] ?? 0).toDouble(),
  );

  FurnitureBlock copyWith({
    String? furnitureName,
    double? furnitureProfit,
    double? fabricationCost,
    List<CoreMaterialRow>? coreMaterials,
    List<SimpleItemRow>? fittingsAndAccessories,
    List<SimpleItemRow>? glues,
    List<SimpleItemRow>? nonBrandMaterials,
    FurnitureTotals? totals,
    String? typeOfWork,
    String? typeOfNonModularWork,
    List<NonModularWorkRow>? works,
    double? height,
    double? width,
    double? depth,
  }) => FurnitureBlock(
    furnitureName: furnitureName ?? this.furnitureName,
    furnitureProfit: furnitureProfit ?? this.furnitureProfit,
    fabricationCost: fabricationCost ?? this.fabricationCost,
    coreMaterials: coreMaterials ?? this.coreMaterials,
    fittingsAndAccessories:
        fittingsAndAccessories ?? this.fittingsAndAccessories,
    glues: glues ?? this.glues,
    nonBrandMaterials: nonBrandMaterials ?? this.nonBrandMaterials,
    totals: totals ?? this.totals,
    typeOfWork: typeOfWork ?? this.typeOfWork,
    typeOfNonModularWork: typeOfNonModularWork ?? this.typeOfNonModularWork,
    works: works ?? this.works,
    height: height ?? this.height,
    width: width ?? this.width,
    depth: depth ?? this.depth,
  );
}

// ── Full Quote Detail ────────────────────────────
class QuoteDetail {
  final String id;
  final String mainQuoteName;
  final String projectName;
  final String projectId;
  final String quoteNo;
  final String quoteType;
  final String quoteCategory;
  final List<FurnitureBlock> furnitures;
  final List<SimpleItemRow> commonMaterials;
  final double grandTotal;
  final double globalTransportation;
  final double globalProfitPercent;
  final double commonProfitOverride;

  const QuoteDetail({
    required this.id,
    required this.mainQuoteName,
    required this.projectName,
    required this.projectId,
    required this.quoteNo,
    required this.quoteType,
    required this.quoteCategory,
    required this.furnitures,
    required this.commonMaterials,
    required this.grandTotal,
    required this.globalTransportation,
    required this.globalProfitPercent,
    required this.commonProfitOverride,
  });

  factory QuoteDetail.fromJson(Map<String, dynamic> j) => QuoteDetail(
    id: j['_id'] ?? '',
    mainQuoteName: j['mainQuoteName'] ?? '',
    projectName: (j['projectId'] is Map)
        ? (j['projectId']['projectName'] ?? '')
        : '',
    projectId: (j['projectId'] is Map)
        ? (j['projectId']['_id'] ?? '')
        : (j['projectId'] ?? ''),
    quoteNo: j['quoteNo'] ?? 'N/A',
    quoteType: j['quoteType'] ?? 'basic',
    quoteCategory: j['quoteCategory'] ?? 'residential',
    furnitures: (j['furnitures'] as List? ?? [])
        .map((e) => FurnitureBlock.fromJson(e))
        .toList(),
    commonMaterials: (j['commonMaterials'] as List? ?? [])
        .map((e) => SimpleItemRow.fromJson(e))
        .toList(),
    grandTotal: (j['grandTotal'] ?? 0).toDouble(),
    globalTransportation: (j['globalTransportation'] ?? 0).toDouble(),
    globalProfitPercent: (j['globalProfitPercent'] ?? 0).toDouble(),
    commonProfitOverride: (j['commonProfitOverride'] ?? 0).toDouble(),
  );
}
