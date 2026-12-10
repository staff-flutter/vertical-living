import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Builds the exportable PDF document for a pre-sales quote.
///
/// Usage (from QuotePreviewScreen):
///   final doc = await QuotePdfBuilder.build(
///     quote: widget.quote,
///     organizationName: ...,
///     organizationAddress: ...,
///     organizationPhone: ...,
///     whatsIncluded: ...,
///     whatsNotIncluded: ...,
///     whatIsFree: ...,
///     terms: ...,
///     disclaimer: ...,
///   );
///   final bytes = await doc.save();
class QuotePdfBuilder {
  // ── Palette ──────────────────────────────────────────────
  static const _blue = PdfColor.fromInt(0xFF5B89FF);
  static const _orange = PdfColor.fromInt(0xFFF97316);
  static const _green = PdfColor.fromInt(0xFF22C55E);
  static const _red = PdfColor.fromInt(0xFFEF4444);
  static const _slate900 = PdfColor.fromInt(0xFF0F172A);
  static const _slate700 = PdfColor.fromInt(0xFF334155);
  static const _slate500 = PdfColor.fromInt(0xFF64748B);
  static const _slate400 = PdfColor.fromInt(0xFF94A3B8);
  static const _slate200 = PdfColor.fromInt(0xFFE2E8F0);
  static const _slate50 = PdfColor.fromInt(0xFFF8FAFC);
  static const _blueLight = PdfColor.fromInt(0xFFEEF3FF);
  static const _greenBg = PdfColor.fromInt(0xFFEFFDF4);
  static const _redBg = PdfColor.fromInt(0xFFFFF5F5);
  static const _orangeBg = PdfColor.fromInt(0xFFFFF8F0);

  static Future<pw.Document> build({
    required Map<String, dynamic> quote,
    required String organizationName,
    required String organizationAddress,
    required String organizationPhone,
    required String whatsIncluded,
    required String whatsNotIncluded,
    required String whatIsFree,
    required String terms,
    required String disclaimer,
  }) async {
    final doc = pw.Document();

    final client = quote['clientData'] is Map
        ? Map<String, dynamic>.from(quote['clientData'])
        : <String, dynamic>{};
    final project = quote['projectDetails'];
    final quoteNo = quote['quoteNo']?.toString() ?? '—';
    final config = quote['config'] is Map
        ? Map<String, dynamic>.from(quote['config'])
        : <String, dynamic>{};

    final projectName = (project is Map)
        ? (project['projectName']?.toString() ?? 'Not entered')
        : 'Not entered';
    final siteLocation = (project is Map)
        ? (project['siteLocation']?.toString() ?? 'Not entered')
        : 'Not entered';

    final productCards = _extractProductCards(config);

    // Sanitize all user text — remove Unicode glyphs unsupported by Helvetica
    final safeIncluded = _sanitize(whatsIncluded);
    final safeExcluded = _sanitize(whatsNotIncluded);
    final safeFree = _sanitize(whatIsFree);
    final safeTerms = _sanitize(terms);
    final safeDisclaimer = _sanitize(disclaimer);
    final safeOrgName = _sanitize(organizationName);
    final safeOrgAddress = _sanitize(organizationAddress);
    final safeOrgPhone = _sanitize(organizationPhone);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 28),
        maxPages: 200,
        header: (ctx) => ctx.pageNumber == 1
            ? pw.SizedBox()
            : pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Text(
                  'VERTICAL LIVING — $quoteNo (continued)',
                  style: pw.TextStyle(fontSize: 8, color: _slate400),
                ),
              ),
        footer: (ctx) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '(c) ${DateTime.now().year} Vertical Living - Official Quotation',
                style: pw.TextStyle(fontSize: 8, color: _slate400),
              ),
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: pw.TextStyle(fontSize: 8, color: _slate400),
              ),
            ],
          ),
        ),
        build: (ctx) => [
          // 1. Company header
          _companyHeader(quoteNo),
          pw.SizedBox(height: 14),

          // 2. Org info boxes
          _orgInfoRow(safeOrgName, safeOrgAddress, safeOrgPhone),
          pw.SizedBox(height: 14),
          pw.Divider(color: _slate200, thickness: 0.5),
          pw.SizedBox(height: 14),

          // 3. Client / site
          _clientSiteRow(
            clientName: _sanitize(client['clientName']?.toString() ?? '-'),
            whatsapp: _sanitize(
              client['phoneNumber']?.toString() ??
                  client['whatsapp']?.toString() ??
                  'Not entered',
            ),
            email: _sanitize(client['email']?.toString() ?? 'Not entered'),
            project: _sanitize(projectName),
            siteLocation: _sanitize(siteLocation),
            quoteRef: quoteNo,
          ),
          pw.SizedBox(height: 14),
          pw.Divider(color: _slate200, thickness: 0.5),
          pw.SizedBox(height: 14),

          // 4-8. Text sections
          _textSection('WHAT IS INCLUDED', _green, _greenBg, safeIncluded),
          pw.SizedBox(height: 10),
          _textSection('WHAT IS EXCLUDED', _red, _redBg, safeExcluded),
          pw.SizedBox(height: 10),
          _textSection('WHAT IS FREE', _blue, _blueLight, safeFree),
          pw.SizedBox(height: 10),
          _textSection('TERMS & CONDITIONS', _orange, _orangeBg, safeTerms),
          pw.SizedBox(height: 10),
          _textSection(
            'PROJECT DISCLAIMER',
            _slate500,
            _slate50,
            safeDisclaimer,
          ),
          pw.SizedBox(height: 20),
          pw.Divider(color: _slate200, thickness: 0.5),
          pw.SizedBox(height: 14),

          // 9. Product cards heading
          pw.Text(
            'Execution Scope & Product Estimates',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: _slate900,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Container(height: 2, color: _blue),
          pw.SizedBox(height: 14),

          // Product cards — each emitted as a separate top-level widget
          // so MultiPage can page-break between them.
          if (productCards.isEmpty)
            pw.Text(
              'No product data available.',
              style: pw.TextStyle(fontSize: 10, color: _slate400),
            ),
          for (final card in productCards) ...[
            _productCard(card),
            pw.SizedBox(height: 14),
          ],
        ],
      ),
    );

    return doc;
  }

  // ── 1. Company header ────────────────────────────────────
  static pw.Widget _companyHeader(String quoteNo) {
    final now = DateTime.now();
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Logo mark
        pw.Container(
          width: 44,
          height: 44,
          decoration: pw.BoxDecoration(
            color: _blue,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          alignment: pw.Alignment.center,
          child: pw.Text(
            'VL',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
        ),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'VERTICAL LIVING',
                style: pw.TextStyle(
                  fontSize: 17,
                  fontWeight: pw.FontWeight.bold,
                  color: _blue,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                'PRIDE OF INTERIOR DESIGN & MODULAR EXECUTION',
                style: pw.TextStyle(fontSize: 7.5, color: _slate500),
              ),
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            _metaRow('QUOTE REF', quoteNo),
            pw.SizedBox(height: 2),
            _metaRow('REVISION', '01'),
            pw.SizedBox(height: 2),
            _metaRow('DATE', '${now.day} ${_month(now.month)} ${now.year}'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _metaRow(String label, String value) => pw.Row(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      pw.Text('$label  ', style: pw.TextStyle(fontSize: 8, color: _slate400)),
      pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: _slate900,
        ),
      ),
    ],
  );

  static String _month(int m) => const [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][m];

  // ── 2. Org info ──────────────────────────────────────────
  static pw.Widget _orgInfoRow(String name, String address, String phone) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: _miniBox(
            title: 'REGISTERED ENTITY',
            color: _blue,
            text: [name, address].where((s) => s.isNotEmpty).join('\n'),
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: _miniBox(
            title: 'CONTACT DETAILS',
            color: _orange,
            text: phone.isEmpty ? 'Not entered yet' : phone,
          ),
        ),
      ],
    );
  }

  static pw.Widget _miniBox({
    required String title,
    required PdfColor color,
    required String text,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _slate200),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            text.isEmpty ? '—' : text,
            style: pw.TextStyle(fontSize: 9, color: _slate700),
          ),
        ],
      ),
    );
  }

  // ── 3. Client / site ─────────────────────────────────────
  static pw.Widget _clientSiteRow({
    required String clientName,
    required String whatsapp,
    required String email,
    required String project,
    required String siteLocation,
    required String quoteRef,
  }) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: _labeledBox(
            title: 'CLIENT INFO',
            color: _blue,
            bg: _slate50,
            lines: [
              'Client Name: $clientName',
              'WhatsApp: $whatsapp',
              'Email: $email',
            ],
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: _labeledBox(
            title: 'SITE CONTACT',
            color: _orange,
            bg: _orangeBg,
            lines: [
              'Project: $project',
              'Site Location: $siteLocation',
              'Quote Ref: $quoteRef',
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _labeledBox({
    required String title,
    required PdfColor color,
    required PdfColor bg,
    required List<String> lines,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: bg,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (final l in lines)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: pw.Text(
                    l,
                    style: pw.TextStyle(fontSize: 9, color: _slate700),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 4-8. Text sections ───────────────────────────────────
  // Returns a Column of individually-splittable widgets so MultiPage
  // can page-break inside long sections (T&C, disclaimer) instead of
  // throwing "Widget won't fit into the page" when a single Container
  // exceeds A4 page height.
  static pw.Widget _textSection(
    String title,
    PdfColor color,
    PdfColor bg,
    String text,
  ) {
    final lines = _sanitize(text.isEmpty ? '-' : text).split('\n');

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Section label
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: pw.BoxDecoration(
            color: bg,
            border: pw.Border(left: pw.BorderSide(color: color, width: 3)),
          ),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ),
        // Each line individually — MultiPage can split between them
        for (final line in lines)
          pw.Container(
            color: bg,
            padding: const pw.EdgeInsets.fromLTRB(13, 2, 10, 2),
            child: pw.Text(
              line.isEmpty ? ' ' : line,
              style: pw.TextStyle(
                fontSize: 9,
                color: _slate700,
                lineSpacing: 1.5,
              ),
            ),
          ),
        // Bottom spacer
        pw.Container(height: 6, color: bg),
      ],
    );
  }

  // ── Unicode sanitizer ────────────────────────────────────
  // The default pdf font (Helvetica) lacks many Unicode glyphs.
  // Replace common offenders so text renders without warnings.
  static String _sanitize(String s) => s
      .replaceAll('\u2022', '-') // bullet •
      .replaceAll('\u2019', "'") // right single quote '
      .replaceAll('\u2018', "'") // left single quote '
      .replaceAll('\u201C', '"') // left double quote "
      .replaceAll('\u201D', '"') // right double quote "
      .replaceAll('\u2013', '-') // en dash -
      .replaceAll('\u2014', '--') // em dash --
      .replaceAll('\u2026', '...') // ellipsis ...
      .replaceAll('\u20B9', 'Rs.') // rupee sign Rs.
      .replaceAll('\u25CF', '*') // black circle *
      .replaceAll('\u2500', '-'); // box drawing -

  // ── 9. Product cards ─────────────────────────────────────
  static List<_ProductCardData> _extractProductCards(
    Map<String, dynamic> config,
  ) {
    final cards = <_ProductCardData>[];
    int counter = 1;

    config.forEach((roomId, roomInsts) {
      if (roomInsts is! Map) return;
      roomInsts.forEach((rIdx, products) {
        if (products is! Map) return;
        products.forEach((prodId, instances) {
          if (instances is! Map) return;
          instances.forEach((pIdx, details) {
            if (details is! Map) return;

            final h = (details['h'] ?? 0) as num;
            final w = (details['w'] ?? 0) as num;
            final d = (details['d'] ?? 0) as num;
            final plywoodCost = (details['plywoodCost'] ?? 0) as num;
            final plywoodName = details['plywoodName']?.toString() ?? '';
            final productName =
                details['name']?.toString() ?? prodId.toString();
            final coreCost = h * w * plywoodCost;

            cards.add(
              _ProductCardData(
                index: counter,
                label: productName,
                length: h,
                height: w,
                depth: d,
                plywoodBrand: plywoodName,
                coreMaterialCost: coreCost,
              ),
            );
            counter++;
          });
        });
      });
    });

    return cards;
  }

  static pw.Widget _productCard(_ProductCardData c) {
    final label = _sanitize(c.label);
    final brand = _sanitize(c.plywoodBrand);
    final scopeText = _scopeText(label, brand);

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _slate200),
        borderRadius: pw.BorderRadius.circular(7),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Header strip
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: const pw.BoxDecoration(
              color: _blueLight,
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(7),
                topRight: pw.Radius.circular(7),
              ),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    '${c.index}. $label',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: _blue,
                    ),
                  ),
                ),
                pw.Text(
                  _money(c.coreMaterialCost),
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: _green,
                  ),
                ),
              ],
            ),
          ),

          // Body
          pw.Padding(
            padding: const pw.EdgeInsets.all(12),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Dimensions
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  children: [
                    _dimChip('LENGTH', c.length, _blue),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '×',
                      style: pw.TextStyle(color: _slate400, fontSize: 10),
                    ),
                    pw.SizedBox(width: 8),
                    _dimChip('HEIGHT', c.height, _orange),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '×',
                      style: pw.TextStyle(color: _slate400, fontSize: 10),
                    ),
                    pw.SizedBox(width: 8),
                    _dimChip('DEPTH', c.depth, _green),
                  ],
                ),
                pw.SizedBox(height: 10),

                // Scope
                pw.Text(
                  'SCOPE OF WORK',
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _slate500,
                    letterSpacing: 0.4,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: _slate50,
                    border: pw.Border.all(color: _slate200),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Text(
                    scopeText,
                    style: pw.TextStyle(fontSize: 9, color: _slate700),
                  ),
                ),
                pw.SizedBox(height: 10),

                // Material table
                pw.Text(
                  'MATERIAL & BRAND SPECIFICATIONS',
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _slate500,
                    letterSpacing: 0.4,
                  ),
                ),
                pw.SizedBox(height: 4),
                _materialTable(brand),
                pw.SizedBox(height: 10),

                // Cost table
                pw.Text(
                  'COST BREAK-UP',
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _slate500,
                    letterSpacing: 0.4,
                  ),
                ),
                pw.SizedBox(height: 4),
                _costTable(c.coreMaterialCost),
                pw.SizedBox(height: 10),

                // Grand total — right-aligned
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: pw.BoxDecoration(
                      color: const PdfColor.fromInt(0xFFEFFDF4),
                      border: pw.Border.all(
                        color: const PdfColor.fromInt(0xFFBBF7D0),
                      ),
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'GRAND TOTAL',
                          style: pw.TextStyle(
                            fontSize: 7.5,
                            color: _slate500,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          _money(c.coreMaterialCost),
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: _green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _dimChip(String label, num value, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 6.5, color: _slate400)),
        pw.Text(
          '$value ft',
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  static pw.Widget _materialTable(String brandName) {
    return pw.Table(
      border: pw.TableBorder.all(color: _slate200, width: 0.5),
      columnWidths: const {
        0: pw.FixedColumnWidth(70),
        1: pw.FlexColumnWidth(1),
        2: pw.FlexColumnWidth(1.5),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _slate50),
          children: [
            _thCell('Category'),
            _thCell('Brand'),
            _thCell('Description'),
          ],
        ),
        pw.TableRow(
          children: [
            _tdCell('Plywood'),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: brandName.isNotEmpty
                  ? pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: pw.BoxDecoration(
                        color: _blueLight,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        brandName.toUpperCase(),
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: _blue,
                        ),
                      ),
                    )
                  : pw.Text(
                      '—',
                      style: pw.TextStyle(fontSize: 8, color: _slate400),
                    ),
            ),
            _tdCell(''),
          ],
        ),
      ],
    );
  }

  static pw.Widget _costTable(num coreMaterialCost) {
    final lines = <MapEntry<String, num>>[
      MapEntry('Core Materials (Plywood & Laminates)', coreMaterialCost),
      const MapEntry('Fittings & Accessories', 0),
      const MapEntry('Adhesives & Glues', 0),
      const MapEntry('Non-Branded Materials', 0),
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: _slate200, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1),
        1: pw.FixedColumnWidth(80),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _blueLight),
          children: [
            _thCell('Description'),
            _thCell('Amount (Rs.)', align: pw.TextAlign.right),
          ],
        ),
        for (final l in lines)
          pw.TableRow(
            children: [
              _tdCell(l.key),
              _tdCell(_money(l.value), align: pw.TextAlign.right),
            ],
          ),
      ],
    );
  }

  static pw.Widget _thCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
          color: _slate700,
        ),
      ),
    );
  }

  static pw.Widget _tdCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(fontSize: 8, color: _slate700),
      ),
    );
  }

  static String _scopeText(String label, String brand) {
    final l = label.trim().isEmpty
        ? 'modular unit'
        : label.trim().toLowerCase();
    final b = brand.trim().isEmpty ? 'the specified material' : brand.trim();
    return 'The fabrication of the $l systems is precisely engineered utilizing $b.';
  }

  static String _money(num v) {
    final s = v.round().toString();
    final buf = StringBuffer();
    final rev = s.split('').reversed.toList();
    for (int i = 0; i < rev.length; i++) {
      if (i == 3 || (i > 3 && (i - 3) % 2 == 0)) buf.write(',');
      buf.write(rev[i]);
    }
    return 'Rs. ${buf.toString().split('').reversed.join()}';
  }
}

class _ProductCardData {
  final int index;
  final String label;
  final num length;
  final num height;
  final num depth;
  final String plywoodBrand;
  final num coreMaterialCost;

  const _ProductCardData({
    required this.index,
    required this.label,
    required this.length,
    required this.height,
    required this.depth,
    required this.plywoodBrand,
    required this.coreMaterialCost,
  });
}
