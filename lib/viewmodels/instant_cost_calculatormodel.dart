// // instant_cost_calculator_model.dart
// //
// // TWO modes, same class, different wire formats:
// //
// // MAIN / "quick check" (org-level, single slot):
// //   GET  /api/quote/instantcostcalculator-main/getsingle/:organizationId (353)
// //   POST /api/quote/instantcostcalculator-main/upsert                    (354)
// //   Schema: MaterialItem{brand, thickness, rate, qty, dimSqft}
// //           finishes{finishType, innerLaminate[], outerLaminate[]}
// //           labour{ratePerDay, workers, days}
// //           fabrication{costPerSqft, totalAreaSqft}
// //
// // PRODUCT-SPECIFIC (per category + dimension):
// //   GET  /api/quote/instantcostcalculator/get-single/:organizationId/:categoryId/:dimensionKey (358)
// //   POST /api/quote/instantcostcalculator/upsert                                                (359)
// //   Schema: plywood[]{brandId, brandName, rate, quantity, totalCost}
// //           finishes.laminate.{inner,outer}[]{brandId, thickness, rate, quantity, totalCost}
// //           finishes.{pu,du,paint,varnish}[]{rate, quantity, totalCost}
// //           fittings[]{brandId, itemName, rate, quantity, totalCost}
// //           nailsAndGlues[]{itemName, rate, quantity, totalCost}
// //           labour{categoryId, rate, noOfDays, noOfPersons, totalCost}
// //           fabrication{sqftRate, areaSqft, totalCost}
// //
// // `config.isProductMode` (categoryId+dimensionKey both set) decides which
// // shape toJson()/fromJson() use. Core Materials UI branches on this too —
// // main mode never changes shape by finish type; product mode does.

// class MaterialItem {
//   String? brandId; // product mode only
//   String brand;
//   String?
//   thickness; // both modes — main: numeric-select, product laminate: free string
//   double rate;
//   double qty;
//   double dimSqft; // main mode only

//   MaterialItem({
//     this.brandId,
//     this.brand = '',
//     this.thickness,
//     this.rate = 0,
//     this.qty = 0,
//     this.dimSqft = 0,
//   });

//   double get total => rate * qty;

//   factory MaterialItem.fromJsonMain(Map<String, dynamic> json) => MaterialItem(
//     brand: json['brand']?.toString() ?? '',
//     thickness: json['thickness']?.toString(),
//     rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//     qty: double.tryParse(json['qty']?.toString() ?? '') ?? 0,
//     dimSqft: double.tryParse(json['dimSqft']?.toString() ?? '') ?? 0,
//   );

//   Map<String, dynamic> toJsonMain() => {
//     'brand': brand,
//     'thickness': thickness,
//     'rate': rate,
//     'qty': qty,
//     'dimSqft': dimSqft,
//   };

//   factory MaterialItem.fromJsonProductPlywood(Map<String, dynamic> json) =>
//       MaterialItem(
//         brandId: json['brandId']?.toString(),
//         brand: json['brandName']?.toString() ?? '',
//         rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//         qty: double.tryParse(json['quantity']?.toString() ?? '') ?? 0,
//       );

//   Map<String, dynamic> toJsonProductPlywood() => {
//     'brandId': brandId,
//     'brandName': brand,
//     'rate': rate,
//     'quantity': qty,
//     'totalCost': total,
//   };

//   factory MaterialItem.fromJsonProductLaminate(Map<String, dynamic> json) =>
//       MaterialItem(
//         brandId: json['brandId']?.toString(),
//         thickness: json['thickness']?.toString(),
//         rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//         qty: double.tryParse(json['quantity']?.toString() ?? '') ?? 0,
//       );

//   Map<String, dynamic> toJsonProductLaminate() => {
//     'brandId': brandId,
//     'thickness': thickness ?? '',
//     'rate': rate,
//     'quantity': qty,
//     'totalCost': total,
//   };
// }

// /// Flat finish row — product mode only (PU/DUCO/Paint/Varnish): rate+qty, no brand/thickness.
// class FinishFlatItem {
//   double rate;
//   double qty;

//   FinishFlatItem({this.rate = 0, this.qty = 0});

//   double get total => rate * qty;

//   factory FinishFlatItem.fromJson(Map<String, dynamic> json) => FinishFlatItem(
//     rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//     qty: double.tryParse(json['quantity']?.toString() ?? '') ?? 0,
//   );

//   Map<String, dynamic> toJson() => {
//     'rate': rate,
//     'quantity': qty,
//     'totalCost': total,
//   };
// }

// class FittingItem {
//   String? brandId; // product mode
//   String? brand; // main mode
//   String category; // main: category label / product: itemName
//   double rate;
//   double qty;

//   FittingItem({
//     this.brandId,
//     this.brand,
//     this.category = '',
//     this.rate = 0,
//     this.qty = 1,
//   });

//   double get total => rate * qty;

//   factory FittingItem.fromJsonMain(Map<String, dynamic> json) => FittingItem(
//     category: json['category']?.toString() ?? '',
//     brand: json['brand']?.toString(),
//     rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//     qty: double.tryParse(json['qty']?.toString() ?? '') ?? 1,
//   );

//   Map<String, dynamic> toJsonMain() => {
//     'category': category,
//     'brand': brand,
//     'rate': rate,
//     'qty': qty,
//   };

//   factory FittingItem.fromJsonProduct(Map<String, dynamic> json) => FittingItem(
//     brandId: json['brandId']?.toString(),
//     category: json['itemName']?.toString() ?? '',
//     rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//     qty: double.tryParse(json['quantity']?.toString() ?? '') ?? 0,
//   );

//   Map<String, dynamic> toJsonProduct() => {
//     'brandId': brandId,
//     'itemName': category,
//     'rate': rate,
//     'quantity': qty,
//     'totalCost': total,
//   };
// }

// class NailsGlueItem {
//   String itemName;
//   double rate;
//   double qty;

//   NailsGlueItem({this.itemName = '', this.rate = 0, this.qty = 1});

//   double get total => rate * qty;

//   factory NailsGlueItem.fromJson(Map<String, dynamic> json) => NailsGlueItem(
//     itemName: json['itemName']?.toString() ?? '',
//     rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//     qty:
//         double.tryParse((json['qty'] ?? json['quantity'])?.toString() ?? '') ??
//         1,
//   );

//   Map<String, dynamic> toJsonMain() => {
//     'itemName': itemName,
//     'rate': rate,
//     'qty': qty,
//   };

//   Map<String, dynamic> toJsonProduct() => {
//     'itemName': itemName,
//     'rate': rate,
//     'quantity': qty,
//     'totalCost': total,
//   };
// }

// class LabourOutput {
//   String? categoryId; // product mode
//   double rate; // main: ratePerDay, product: rate — same meaning
//   int workers; // product: noOfPersons
//   int days; // product: noOfDays

//   LabourOutput({
//     this.categoryId,
//     this.rate = 0,
//     this.workers = 1,
//     this.days = 1,
//   });

//   double get total => rate * workers * days;

//   factory LabourOutput.fromJsonMain(Map<String, dynamic> json) => LabourOutput(
//     rate: double.tryParse(json['ratePerDay']?.toString() ?? '') ?? 0,
//     workers: int.tryParse(json['workers']?.toString() ?? '') ?? 1,
//     days: int.tryParse(json['days']?.toString() ?? '') ?? 1,
//   );

//   Map<String, dynamic> toJsonMain() => {
//     'ratePerDay': rate,
//     'workers': workers,
//     'days': days,
//   };

//   factory LabourOutput.fromJsonProduct(Map<String, dynamic> json) =>
//       LabourOutput(
//         categoryId: json['categoryId']?.toString(),
//         rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
//         days: int.tryParse(json['noOfDays']?.toString() ?? '') ?? 1,
//         workers: int.tryParse(json['noOfPersons']?.toString() ?? '') ?? 1,
//       );

//   Map<String, dynamic> toJsonProduct() => {
//     'categoryId': categoryId,
//     'rate': rate,
//     'noOfDays': days,
//     'noOfPersons': workers,
//     'totalCost': total,
//   };
// }

// class FabricationCost {
//   double rate; // main: costPerSqft, product: sqftRate
//   double area; // main: totalAreaSqft, product: areaSqft

//   FabricationCost({this.rate = 0, this.area = 0});

//   double get total => rate * area;

//   factory FabricationCost.fromJsonMain(Map<String, dynamic> json) =>
//       FabricationCost(
//         rate: double.tryParse(json['costPerSqft']?.toString() ?? '') ?? 0,
//         area: double.tryParse(json['totalAreaSqft']?.toString() ?? '') ?? 0,
//       );

//   Map<String, dynamic> toJsonMain() => {
//     'costPerSqft': rate,
//     'totalAreaSqft': area,
//   };

//   factory FabricationCost.fromJsonProduct(Map<String, dynamic> json) =>
//       FabricationCost(
//         rate: double.tryParse(json['sqftRate']?.toString() ?? '') ?? 0,
//         area: double.tryParse(json['areaSqft']?.toString() ?? '') ?? 0,
//       );

//   Map<String, dynamic> toJsonProduct() => {
//     'sqftRate': rate,
//     'areaSqft': area,
//     'totalCost': total,
//   };
// }

// class InstantCostCalculatorConfig {
//   String organizationId;
//   String? categoryId;
//   String? dimensionKey;
//   String? finishType;

//   double width;
//   double height;

//   List<MaterialItem> plywood;
//   List<MaterialItem> innerLaminate;
//   List<MaterialItem> outerLaminate;

//   // product-mode-only flat finish arrays
//   List<FinishFlatItem> pu;
//   List<FinishFlatItem> du;
//   List<FinishFlatItem> paint;
//   List<FinishFlatItem> varnish;

//   List<FittingItem> fittings;
//   List<NailsGlueItem> nailsAndGlues;

//   LabourOutput labour;
//   FabricationCost fabrication;

//   InstantCostCalculatorConfig({
//     required this.organizationId,
//     this.categoryId,
//     this.dimensionKey,
//     this.finishType,
//     this.width = 0,
//     this.height = 0,
//     List<MaterialItem>? plywood,
//     List<MaterialItem>? innerLaminate,
//     List<MaterialItem>? outerLaminate,
//     List<FinishFlatItem>? pu,
//     List<FinishFlatItem>? du,
//     List<FinishFlatItem>? paint,
//     List<FinishFlatItem>? varnish,
//     List<FittingItem>? fittings,
//     List<NailsGlueItem>? nailsAndGlues,
//     LabourOutput? labour,
//     FabricationCost? fabrication,
//   }) : plywood = plywood ?? [MaterialItem()],
//        innerLaminate = innerLaminate ?? [MaterialItem()],
//        outerLaminate = outerLaminate ?? [MaterialItem()],
//        pu = pu ?? [FinishFlatItem()],
//        du = du ?? [FinishFlatItem()],
//        paint = paint ?? [FinishFlatItem()],
//        varnish = varnish ?? [FinishFlatItem()],
//        fittings = fittings ?? [],
//        nailsAndGlues = nailsAndGlues ?? [],
//        labour = labour ?? LabourOutput(),
//        fabrication = fabrication ?? FabricationCost();

//   bool get isProductMode => categoryId != null && dimensionKey != null;

//   double get totalAreaSqft => width * height;

//   double get plywoodTotal => plywood.fold(0, (s, e) => s + e.total);
//   double get innerLamTotal => innerLaminate.fold(0, (s, e) => s + e.total);
//   double get outerLamTotal => outerLaminate.fold(0, (s, e) => s + e.total);
//   double get puTotal => pu.fold(0, (s, e) => s + e.total);
//   double get duTotal => du.fold(0, (s, e) => s + e.total);
//   double get paintTotal => paint.fold(0, (s, e) => s + e.total);
//   double get varnishTotal => varnish.fold(0, (s, e) => s + e.total);

//   double get finishTotal {
//     if (!isProductMode) return innerLamTotal + outerLamTotal;
//     if (finishType == 'Laminate Finish') return innerLamTotal + outerLamTotal;
//     switch (finishType) {
//       case 'PU Finish':
//         return puTotal;
//       case 'DUCO Finish':
//         return duTotal;
//       case 'Varnish Finish':
//         return varnishTotal;
//       case 'Paint Finish':
//         return paintTotal;
//       default:
//         return 0;
//     }
//   }

//   double get fittingsTotal => fittings.fold(0, (s, e) => s + e.total);
//   double get nailsGluesTotal => nailsAndGlues.fold(0, (s, e) => s + e.total);
//   double get labourTotal => labour.total;
//   double get fabricationTotal => fabrication.total;

//   double get totalProductAmount =>
//       plywoodTotal +
//       finishTotal +
//       fittingsTotal +
//       nailsGluesTotal +
//       labourTotal +
//       fabricationTotal;

//   double get finalRatePerSqft =>
//       totalAreaSqft > 0 ? totalProductAmount / totalAreaSqft : 0;

//   factory InstantCostCalculatorConfig.empty(String organizationId) =>
//       InstantCostCalculatorConfig(organizationId: organizationId);

//   static ({double width, double height}) _parseDimensionKey(String? key) {
//     if (key == null || key.isEmpty) return (width: 0, height: 0);
//     final h = RegExp(
//       r'([\d.]+)\s*ft\s*h',
//       caseSensitive: false,
//     ).firstMatch(key);
//     final w = RegExp(
//       r'([\d.]+)\s*ft\s*w',
//       caseSensitive: false,
//     ).firstMatch(key);
//     return (
//       width: w != null ? double.tryParse(w.group(1)!) ?? 0 : 0,
//       height: h != null ? double.tryParse(h.group(1)!) ?? 0 : 0,
//     );
//   }

//   factory InstantCostCalculatorConfig.fromJsonMain(Map<String, dynamic> json) {
//     final finishes = json['finishes'] as Map<String, dynamic>? ?? {};
//     final dimension = json['dimension'] as Map<String, dynamic>? ?? {};
//     List<MaterialItem> _list(dynamic raw) => (raw as List? ?? [])
//         .whereType<Map<String, dynamic>>()
//         .map((e) => MaterialItem.fromJsonMain(e))
//         .toList();

//     return InstantCostCalculatorConfig(
//       organizationId: json['organizationId']?.toString() ?? '',
//       finishType: finishes['finishType']?.toString(),
//       width: double.tryParse(dimension['width']?.toString() ?? '') ?? 0,
//       height: double.tryParse(dimension['height']?.toString() ?? '') ?? 0,
//       plywood: _list(json['plywood']),
//       innerLaminate: _list(finishes['innerLaminate']),
//       outerLaminate: _list(finishes['outerLaminate']),
//       fittings: (json['fittings'] as List? ?? [])
//           .whereType<Map<String, dynamic>>()
//           .map((e) => FittingItem.fromJsonMain(e))
//           .toList(),
//       nailsAndGlues: (json['nailsAndGlues'] as List? ?? [])
//           .whereType<Map<String, dynamic>>()
//           .map((e) => NailsGlueItem.fromJson(e))
//           .toList(),
//       labour: LabourOutput.fromJsonMain(
//         json['labour'] as Map<String, dynamic>? ?? {},
//       ),
//       fabrication: FabricationCost.fromJsonMain(
//         json['fabrication'] as Map<String, dynamic>? ?? {},
//       ),
//     );
//   }

//   Map<String, dynamic> toJsonMain() => {
//     'organizationId': organizationId,
//     'dimension': {'width': width, 'height': height},
//     'plywood': plywood.map((e) => e.toJsonMain()).toList(),
//     'finishes': {
//       'finishType': finishType,
//       'innerLaminate': innerLaminate.map((e) => e.toJsonMain()).toList(),
//       'outerLaminate': outerLaminate.map((e) => e.toJsonMain()).toList(),
//     },
//     'fittings': fittings.map((e) => e.toJsonMain()).toList(),
//     'nailsAndGlues': nailsAndGlues.map((e) => e.toJsonMain()).toList(),
//     'labour': labour.toJsonMain(),
//     'fabrication': fabrication.toJsonMain(),
//     'totalProductAmount': totalProductAmount,
//   };

//   factory InstantCostCalculatorConfig.fromJsonProduct(
//     Map<String, dynamic> json,
//   ) {
//     final finishes = json['finishes'] as Map<String, dynamic>? ?? {};
//     final laminate = finishes['laminate'] as Map<String, dynamic>? ?? {};
//     final dimensionKey = json['dimensionKey']?.toString();
//     final parsed = _parseDimensionKey(dimensionKey);

//     List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) f) =>
//         (raw as List? ?? []).whereType<Map<String, dynamic>>().map(f).toList();

//     return InstantCostCalculatorConfig(
//       organizationId: json['organizationId']?.toString() ?? '',
//       categoryId: json['categoryId']?.toString(),
//       dimensionKey: dimensionKey,
//       width: parsed.width,
//       height: parsed.height,
//       plywood: _list(json['plywood'], MaterialItem.fromJsonProductPlywood),
//       innerLaminate: _list(
//         laminate['inner'],
//         MaterialItem.fromJsonProductLaminate,
//       ),
//       outerLaminate: _list(
//         laminate['outer'],
//         MaterialItem.fromJsonProductLaminate,
//       ),
//       pu: _list(finishes['pu'], FinishFlatItem.fromJson),
//       du: _list(finishes['du'], FinishFlatItem.fromJson),
//       paint: _list(finishes['paint'], FinishFlatItem.fromJson),
//       varnish: _list(finishes['varnish'], FinishFlatItem.fromJson),
//       fittings: _list(json['fittings'], FittingItem.fromJsonProduct),
//       nailsAndGlues: _list(json['nailsAndGlues'], NailsGlueItem.fromJson),
//       labour: LabourOutput.fromJsonProduct(
//         json['labour'] as Map<String, dynamic>? ?? {},
//       ),
//       fabrication: FabricationCost.fromJsonProduct(
//         json['fabrication'] as Map<String, dynamic>? ?? {},
//       ),
//     );
//   }

//   Map<String, dynamic> toJsonProduct() => {
//     'organizationId': organizationId,
//     'categoryId': categoryId,
//     'dimensionKey': dimensionKey,
//     'plywood': plywood.map((e) => e.toJsonProductPlywood()).toList(),
//     'finishes': {
//       'laminate': {
//         'inner': innerLaminate.map((e) => e.toJsonProductLaminate()).toList(),
//         'outer': outerLaminate.map((e) => e.toJsonProductLaminate()).toList(),
//       },
//       'pu': pu.map((e) => e.toJson()).toList(),
//       'du': du.map((e) => e.toJson()).toList(),
//       'paint': paint.map((e) => e.toJson()).toList(),
//       'varnish': varnish.map((e) => e.toJson()).toList(),
//     },
//     'fittings': fittings.map((e) => e.toJsonProduct()).toList(),
//     'nailsAndGlues': nailsAndGlues.map((e) => e.toJsonProduct()).toList(),
//     'labour': labour.toJsonProduct(),
//     'fabrication': fabrication.toJsonProduct(),
//     'totalProductAmount': totalProductAmount,
//   };

//   /// Auto-picks the right serialization based on isProductMode.
//   Map<String, dynamic> toJson() =>
//       isProductMode ? toJsonProduct() : toJsonMain();
// }
// instant_cost_calculator_model.dart
//
// ONE schema, shared by both modes (confirmed against the web implementation):
//   MAIN (353/354, org-level "quick check"):
//     GET  /api/quote/instantcostcalculator-main/getsingle/:organizationId
//     POST /api/quote/instantcostcalculator-main/upsert
//     Payload adds an explicit `dimension: {width, height}` object, no categoryId/dimensionKey.
//
//   PRODUCT (358/359, per category + dimension):
//     GET  /api/quote/instantcostcalculator/get-single/:organizationId/:categoryId/:dimensionKey
//     POST /api/quote/instantcostcalculator/upsert
//     Payload adds categoryId + dimensionKey, no `dimension` object (size lives in dimensionKey).
//
// Everything else is identical in both:
//   plywood[]                  { brandId, brandName, thickness, rate, quantity, totalCost }
//   finishes.laminate.inner[]  { brandId, brandName, thickness, rate, quantity, totalCost }
//   finishes.laminate.outer[]  { brandId, brandName, thickness, rate, quantity, totalCost }
//   finishes.pu/du/paint/varnish[] { rate, quantity, totalCost }  (no brand/thickness)
//   fittings[]                 { brandId, itemName (=categoryName), rate, quantity, totalCost }
//   nailsAndGlues[]             { itemName, rate, quantity, totalCost }
//   labour                     { categoryId, rate, noOfDays, noOfPersons, totalCost }
//   fabrication                 { sqftRate, areaSqft, totalCost }
//
// IMPORTANT: totalCost = rate * dimSqft * quantity for plywood/laminate/otherFinish rows
// (the web's "Dim SqFt" field is a real multiplier, not just a display value).
// Fittings and NailsAndGlues stay rate * quantity (no dimSqft field on those).

class MaterialItem {
  String? brandId;
  String brand;
  String? thickness; // laminate only — plywood has no thickness in the saved schema
  double rate;
  double quantity;
  double dimSqft; // multiplier: totalCost = rate * dimSqft * quantity

  MaterialItem({
    this.brandId,
    this.brand = '',
    this.thickness,
    this.rate = 0,
    this.quantity = 1,
    this.dimSqft = 1,
  });

  double get totalCost => rate * dimSqft * quantity;

  factory MaterialItem.fromJson(Map<String, dynamic> json) => MaterialItem(
        brandId: json['brandId']?.toString(),
        brand: json['brandName']?.toString() ?? '',
        thickness: json['thickness']?.toString(),
        rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
        quantity: double.tryParse(json['quantity']?.toString() ?? '') ?? 1,
        dimSqft: double.tryParse(json['dimension']?.toString() ?? '') ?? 1,
      );

  /// Plywood save shape — no thickness key sent (confirmed against the 359 handler).
  Map<String, dynamic> toJsonPlywood() => {
        'brandId': brandId,
        'brandName': brand,
        'rate': rate,
        'quantity': quantity,
        'totalCost': totalCost,
      };

  /// Laminate save shape — includes thickness.
  Map<String, dynamic> toJsonLaminate() => {
        'brandId': brandId,
        'thickness': thickness ?? '',
        'rate': rate,
        'quantity': quantity,
        'totalCost': totalCost,
      };
}

/// Flat finish row (PU/DUCO/Paint/Varnish) — rate + dimSqft + quantity, no brand/thickness.
class FinishFlatItem {
  double rate;
  double quantity;
  double dimSqft;

  FinishFlatItem({this.rate = 0, this.quantity = 1, this.dimSqft = 1});

  double get totalCost => rate * dimSqft * quantity;

  factory FinishFlatItem.fromJson(Map<String, dynamic> json) => FinishFlatItem(
        rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
        quantity: double.tryParse(json['quantity']?.toString() ?? '') ?? 1,
        dimSqft: double.tryParse(json['dimension']?.toString() ?? '') ?? 1,
      );

  Map<String, dynamic> toJson() =>
      {'rate': rate, 'quantity': quantity, 'totalCost': totalCost};
}

class FittingItem {
  String? brandId;
  String category; // itemName / categoryName search field
  double rate;
  double quantity;

  FittingItem({
    this.brandId,
    this.category = '',
    this.rate = 0,
    this.quantity = 1,
  });

  double get totalCost => rate * quantity;

  factory FittingItem.fromJson(Map<String, dynamic> json) => FittingItem(
        brandId: json['brandId']?.toString(),
        category: json['itemName']?.toString() ?? '',
        rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
        quantity: double.tryParse(json['quantity']?.toString() ?? '') ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'brandId': brandId,
        'itemName': category,
        'rate': rate,
        'quantity': quantity,
        'totalCost': totalCost,
      };
}

class NailsGlueItem {
  String itemName;
  double rate;
  double quantity;

  NailsGlueItem({this.itemName = '', this.rate = 0, this.quantity = 1});

  double get totalCost => rate * quantity;

  factory NailsGlueItem.fromJson(Map<String, dynamic> json) => NailsGlueItem(
        itemName: json['itemName']?.toString() ?? '',
        rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
        quantity: double.tryParse(json['quantity']?.toString() ?? '') ?? 1,
      );

  Map<String, dynamic> toJson() =>
      {'itemName': itemName, 'rate': rate, 'quantity': quantity, 'totalCost': totalCost};
}

class LabourOutput {
  String? categoryId;
  String? categoryName; // display only, not sent
  double rate;
  int noOfDays;
  int noOfPersons;

  LabourOutput({
    this.categoryId,
    this.categoryName,
    this.rate = 0,
    this.noOfDays = 1,
    this.noOfPersons = 1,
  });

  double get totalCost => rate * noOfDays * noOfPersons;

  factory LabourOutput.fromJson(Map<String, dynamic> json) => LabourOutput(
        categoryId: json['categoryId']?.toString(),
        rate: double.tryParse(json['rate']?.toString() ?? '') ?? 0,
        noOfDays: int.tryParse(json['noOfDays']?.toString() ?? '') ?? 1,
        noOfPersons: int.tryParse(json['noOfPersons']?.toString() ?? '') ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'categoryId': categoryId,
        'rate': rate,
        'noOfDays': noOfDays,
        'noOfPersons': noOfPersons,
        'totalCost': totalCost,
      };
}

class FabricationCost {
  double sqftRate;
  double areaSqft;

  FabricationCost({this.sqftRate = 0, this.areaSqft = 0});

  double get totalCost => sqftRate * areaSqft;

  factory FabricationCost.fromJson(Map<String, dynamic> json) => FabricationCost(
        sqftRate: double.tryParse(json['sqftRate']?.toString() ?? '') ?? 0,
        areaSqft: double.tryParse(json['areaSqft']?.toString() ?? '') ?? 0,
      );

  Map<String, dynamic> toJson() =>
      {'sqftRate': sqftRate, 'areaSqft': areaSqft, 'totalCost': totalCost};
}

class InstantCostCalculatorConfig {
  String organizationId;
  String? categoryId; // product mode only
  String? dimensionKey; // product mode only
  String? finishType; // UI-only — decides which finishes.* group is shown/edited

  double width;
  double height;

  List<MaterialItem> plywood;
  List<MaterialItem> innerLaminate;
  List<MaterialItem> outerLaminate;

  List<FinishFlatItem> pu;
  List<FinishFlatItem> du;
  List<FinishFlatItem> paint;
  List<FinishFlatItem> varnish;

  List<FittingItem> fittings;
  List<NailsGlueItem> nailsAndGlues;

  LabourOutput labour;
  FabricationCost fabrication;

  InstantCostCalculatorConfig({
    required this.organizationId,
    this.categoryId,
    this.dimensionKey,
    this.finishType,
    this.width = 0,
    this.height = 0,
    List<MaterialItem>? plywood,
    List<MaterialItem>? innerLaminate,
    List<MaterialItem>? outerLaminate,
    List<FinishFlatItem>? pu,
    List<FinishFlatItem>? du,
    List<FinishFlatItem>? paint,
    List<FinishFlatItem>? varnish,
    List<FittingItem>? fittings,
    List<NailsGlueItem>? nailsAndGlues,
    LabourOutput? labour,
    FabricationCost? fabrication,
  })  : plywood = plywood ?? [MaterialItem()],
        innerLaminate = innerLaminate ?? [MaterialItem()],
        outerLaminate = outerLaminate ?? [MaterialItem()],
        pu = pu ?? [FinishFlatItem()],
        du = du ?? [FinishFlatItem()],
        paint = paint ?? [FinishFlatItem()],
        varnish = varnish ?? [FinishFlatItem()],
        fittings = fittings ?? [FittingItem()],
        nailsAndGlues = nailsAndGlues ?? [NailsGlueItem()],
        labour = labour ?? LabourOutput(),
        fabrication = fabrication ?? FabricationCost();

  bool get isProductMode => categoryId != null && dimensionKey != null;

  double get totalAreaSqft => width * height;

  double get plywoodTotal => plywood.fold(0, (s, e) => s + e.totalCost);
  double get innerLamTotal => innerLaminate.fold(0, (s, e) => s + e.totalCost);
  double get outerLamTotal => outerLaminate.fold(0, (s, e) => s + e.totalCost);
  double get puTotal => pu.fold(0, (s, e) => s + e.totalCost);
  double get duTotal => du.fold(0, (s, e) => s + e.totalCost);
  double get paintTotal => paint.fold(0, (s, e) => s + e.totalCost);
  double get varnishTotal => varnish.fold(0, (s, e) => s + e.totalCost);

  double get finishTotal {
    if (finishType == null || finishType == 'Laminate Finish') {
      return innerLamTotal + outerLamTotal;
    }
    switch (finishType) {
      case 'PU Finish':
        return puTotal;
      case 'DUCO Finish':
        return duTotal;
      case 'Varnish Finish':
        return varnishTotal;
      case 'Paint Finish':
        return paintTotal;
      default:
        return innerLamTotal + outerLamTotal;
    }
  }

  double get fittingsTotal => fittings.fold(0, (s, e) => s + e.totalCost);
  double get nailsGluesTotal => nailsAndGlues.fold(0, (s, e) => s + e.totalCost);
  double get labourTotal => labour.totalCost;
  double get fabricationTotal => fabrication.totalCost;

  double get totalProductAmount =>
      plywoodTotal +
      finishTotal +
      fittingsTotal +
      nailsGluesTotal +
      labourTotal +
      fabricationTotal;

  double get finalRatePerSqft =>
      totalAreaSqft > 0 ? totalProductAmount / totalAreaSqft : 0;

  factory InstantCostCalculatorConfig.empty(String organizationId) =>
      InstantCostCalculatorConfig(organizationId: organizationId);

  static ({double width, double height}) _parseDimensionKey(String? key) {
    if (key == null || key.isEmpty) return (width: 0, height: 0);
    final h = RegExp(r'([\d.]+)\s*ft\s*h', caseSensitive: false).firstMatch(key);
    final w = RegExp(r'([\d.]+)\s*ft\s*w', caseSensitive: false).firstMatch(key);
    return (
      width: w != null ? double.tryParse(w.group(1)!) ?? 0 : 0,
      height: h != null ? double.tryParse(h.group(1)!) ?? 0 : 0,
    );
  }

  factory InstantCostCalculatorConfig.fromJson(Map<String, dynamic> json) {
    final finishes = json['finishes'] as Map<String, dynamic>? ?? {};
    final laminate = finishes['laminate'] as Map<String, dynamic>? ?? {};
    final dimension = json['dimension'] as Map<String, dynamic>?;
    final dimensionKey = json['dimensionKey']?.toString();

    double w, h;
    if (dimension != null) {
      w = double.tryParse(dimension['width']?.toString() ?? '') ?? 0;
      h = double.tryParse(dimension['height']?.toString() ?? '') ?? 0;
    } else {
      final parsed = _parseDimensionKey(dimensionKey);
      w = parsed.width;
      h = parsed.height;
    }

    List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) f) =>
        (raw as List? ?? []).whereType<Map<String, dynamic>>().map(f).toList();

    return InstantCostCalculatorConfig(
      organizationId: json['organizationId']?.toString() ?? '',
      categoryId: json['categoryId']?.toString(),
      dimensionKey: dimensionKey,
      width: w,
      height: h,
      plywood: _list(json['plywood'], MaterialItem.fromJson),
      innerLaminate: _list(laminate['inner'], MaterialItem.fromJson),
      outerLaminate: _list(laminate['outer'], MaterialItem.fromJson),
      pu: _list(finishes['pu'], FinishFlatItem.fromJson),
      du: _list(finishes['du'], FinishFlatItem.fromJson),
      paint: _list(finishes['paint'], FinishFlatItem.fromJson),
      varnish: _list(finishes['varnish'], FinishFlatItem.fromJson),
      finishType: finishes['pu'] is List && (finishes['pu'] as List).isNotEmpty
          ? 'PU Finish'
          : finishes['du'] is List && (finishes['du'] as List).isNotEmpty
              ? 'DUCO Finish'
              : finishes['paint'] is List && (finishes['paint'] as List).isNotEmpty
                  ? 'Paint Finish'
                  : finishes['varnish'] is List && (finishes['varnish'] as List).isNotEmpty
                      ? 'Varnish Finish'
                      : 'Laminate Finish',
      fittings: _list(json['fittings'], FittingItem.fromJson),
      nailsAndGlues: _list(json['nailsAndGlues'], NailsGlueItem.fromJson),
      labour: LabourOutput.fromJson(json['labour'] as Map<String, dynamic>? ?? {}),
      fabrication: FabricationCost.fromJson(json['fabrication'] as Map<String, dynamic>? ?? {}),
    );
  }

  /// Auto-picks the right serialization based on isProductMode.
  Map<String, dynamic> toJson() {
    final base = {
      'organizationId': organizationId,
      'plywood': plywood.map((e) => e.toJsonPlywood()).toList(),
      'finishes': {
        'laminate': {
          'inner': innerLaminate.map((e) => e.toJsonLaminate()).toList(),
          'outer': outerLaminate.map((e) => e.toJsonLaminate()).toList(),
        },
        'pu': finishType == 'PU Finish' ? pu.map((e) => e.toJson()).toList() : [],
        'du': finishType == 'DUCO Finish' ? du.map((e) => e.toJson()).toList() : [],
        'paint': finishType == 'Paint Finish' ? paint.map((e) => e.toJson()).toList() : [],
        'varnish':
            finishType == 'Varnish Finish' ? varnish.map((e) => e.toJson()).toList() : [],
      },
      'fittings': fittings.map((e) => e.toJson()).toList(),
      'nailsAndGlues': nailsAndGlues.map((e) => e.toJson()).toList(),
      'labour': labour.toJson(),
      'fabrication': fabrication.toJson(),
      'totalProductAmount': totalProductAmount,
    };

    if (isProductMode) {
      return {...base, 'categoryId': categoryId, 'dimensionKey': dimensionKey};
    }
    return {...base, 'dimension': {'width': width, 'height': height}};
  }
}