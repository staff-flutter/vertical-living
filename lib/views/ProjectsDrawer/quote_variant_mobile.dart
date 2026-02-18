import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class QuoteVariantMobile extends StatefulWidget {
  final String organizationId;
  final String baseUrl;

  const QuoteVariantMobile({
    Key? key,
    required this.organizationId,
    required this.baseUrl,
  }) : super(key: key);

  @override
  State<QuoteVariantMobile> createState() => _QuoteVariantMobileState();
}

class _QuoteVariantMobileState extends State<QuoteVariantMobile> {
  bool loading = false;
  bool actionLoading = false;
  String? error;
  List<dynamic> quotes = [];
  bool filtersOpen = true;
  String search = '';
  String selectedProject = '';

  @override
  void initState() {
    super.initState();
    _fetchAllQuotes();
  }

  Future<void> _fetchAllQuotes() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final url = Uri.parse('${widget.baseUrl}/api/quote/quotegenerate/getquotepdf/quote/${widget.organizationId}');
      final res = await http.get(url);
      final jsonResp = json.decode(res.body);
      if (jsonResp['ok'] == true && jsonResp['data'] != null) {
        setState(() {
          quotes = jsonResp['data'] as List<dynamic>;
        });
      } else {
        setState(() {
          error = jsonResp['message'] ?? 'Failed to load quotes';
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  Future<Map<String, dynamic>?> _fetchSingleQuote(String quoteId) async {
    setState(() => actionLoading = true);
    try {
      final url = Uri.parse('${widget.baseUrl}/api/quote/quotegenerate/getquotesingle/${widget.organizationId}/$quoteId');
      final res = await http.get(url);
      final jsonResp = json.decode(res.body);
      if (jsonResp['ok'] == true && jsonResp['data'] != null) {
        return jsonResp['data'] as Map<String, dynamic>;
      } else {
        _showSnack(jsonResp['message'] ?? 'Failed to load quote');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => actionLoading = false);
    }
    return null;
  }

  Future<void> _generatePdf(String quoteId, Map<String, dynamic> payload) async {
    setState(() => actionLoading = true);
    try {
      final url = Uri.parse('${widget.baseUrl}/api/quote/quotegenerate/generatepdf/$quoteId/create');
      final res = await http.post(url, body: json.encode(payload), headers: {'Content-Type': 'application/json'});
      final jsonResp = json.decode(res.body);
      if (jsonResp['ok'] == true) {
        final data = jsonResp['data'];
        if (data != null && data['url'] != null) {
          _showSnack('PDF created. Open link from server (not opened automatically).');
        } else {
          _showSnack('PDF generated successfully');
        }
      } else {
        _showSnack(jsonResp['message'] ?? 'Generate failed');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => actionLoading = false);
    }
  }

  Future<void> _deleteQuote(String quoteId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete quote?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => actionLoading = true);
    try {
      final url = Uri.parse('${widget.baseUrl}/api/quote/quotegenerate/deletequote/$quoteId');
      final res = await http.delete(url);
      final jsonResp = json.decode(res.body);
      if (jsonResp['ok'] == true) {
        _showSnack('Quote deleted');
        await _fetchAllQuotes();
      } else {
        _showSnack(jsonResp['message'] ?? 'Delete failed');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => actionLoading = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  List<dynamic> get filteredQuotes {
    return quotes.where((q) {
      final projectName = ((q['projectId'] ?? {})['projectName'] ?? '') as String;
      final quoteNo = (q['quoteNo'] ?? '') as String;
      if (search.isNotEmpty) {
        final s = search.toLowerCase();
        if (!projectName.toLowerCase().contains(s) && !quoteNo.toLowerCase().contains(s)) return false;
      }
      if (selectedProject.isNotEmpty && selectedProject != projectName) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quote Variant Generator'),
          actions: [
            IconButton(onPressed: _fetchAllQuotes, icon: const Icon(Icons.refresh)),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
          child: Column(
            children: [
              Card(
                elevation: 2,
                child: ExpansionTile(
                  initiallyExpanded: filtersOpen,
                  onExpansionChanged: (v) => setState(() => filtersOpen = v),
                  title: const Row(
                    children: [Icon(Icons.filter_alt_outlined, size: 20), SizedBox(width: 8), Text('Filters')],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          TextField(
                            decoration: const InputDecoration(labelText: 'Search by project or quote no', border: OutlineInputBorder()),
                            onChanged: (v) => setState(() => search = v),
                          ),
                          const SizedBox(height: 10),
                          FutureBuilder(
                            future: Future.value(quotes),
                            builder: (ctx, snap) {
                              final projects = <String>{};
                              for (final q in quotes) {
                                final p = ((q['projectId'] ?? {})['projectName'] ?? '') as String;
                                if (p.isNotEmpty) projects.add(p);
                              }
                              final list = projects.toList()..sort();
                              return DropdownButtonFormField<String>(
                                value: selectedProject.isEmpty ? null : selectedProject,
                                items: [
                                  const DropdownMenuItem(value: '', child: Text('All Projects')),
                                  ...list.map((p) => DropdownMenuItem(value: p, child: Text(p))),
                                ],
                                onChanged: (v) => setState(() => selectedProject = (v ?? '')),
                                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Select Project (optional)'),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              ElevatedButton(onPressed: () => setState(() { search = ''; selectedProject = ''; }), child: const Text('Clear')),
                              const SizedBox(width: 8),
                              ElevatedButton(onPressed: _fetchAllQuotes, child: const Text('Apply')),
                            ],
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                        ? Center(child: Text(error!, style: const TextStyle(color: Colors.red)))
                        : filteredQuotes.isEmpty
                            ? const Center(child: Text('No quotes found'))
                            : RefreshIndicator(
                                onRefresh: _fetchAllQuotes,
                                child: ListView.separated(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemBuilder: (ctx, idx) {
                                    final q = filteredQuotes[idx] as Map<String, dynamic>;
                                    final projectName = ((q['projectId'] ?? {})['projectName'] ?? '—') as String;
                                    final quoteNo = (q['quoteNo'] ?? 'N/A') as String;
                                    final grand = q['grandTotal'] ?? 0;
                                    final createdAt = q['createdAt'] ?? '';
                                    final furnCount = (q['furnitures'] as List<dynamic>?)?.length ?? 0;

                                    return Card(
                                      elevation: 2,
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text('Project: $projectName', style: const TextStyle(fontWeight: FontWeight.w600)),
                                                      const SizedBox(height: 4),
                                                      Text('Quote No: $quoteNo', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                                      const SizedBox(height: 4),
                                                      Text('Created: $createdAt', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                                      const SizedBox(height: 6),
                                                      Text('Furnitures: $furnCount', style: const TextStyle(fontSize: 13)),
                                                    ],
                                                  ),
                                                ),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: [
                                                    Text('₹${grand.toString()}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                                    const SizedBox(height: 8),
                                                    Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        TextButton(
                                                          onPressed: () async {
                                                            final data = await _fetchSingleQuote(q['_id'] as String);
                                                            if (data != null && mounted) {
                                                              Navigator.of(context).push(MaterialPageRoute(builder: (_) => QuoteDetailPage(
                                                                quoteData: data,
                                                                onGeneratePdf: (payload) => _generatePdf(data['_id'] as String, payload),
                                                              )));
                                                            }
                                                          },
                                                          child: const Text('View'),
                                                        ),
                                                        const SizedBox(width: 6),
                                                        TextButton(
                                                          onPressed: () => _deleteQuote(q['_id'] as String),
                                                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                )
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  separatorBuilder: (c, i) => const SizedBox(height: 8),
                                  itemCount: filteredQuotes.length,
                                ),
                              ),
              ),
              if (actionLoading)
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.black12,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [CircularProgressIndicator(), SizedBox(width: 10), Text('Working...')],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuoteDetailPage extends StatelessWidget {
  final Map<String, dynamic> quoteData;
  final Future<void> Function(Map<String, dynamic> payload) onGeneratePdf;

  const QuoteDetailPage({
    Key? key,
    required this.quoteData,
    required this.onGeneratePdf,
  }) : super(key: key);

  Widget _infoBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(border: Border.all(color: Colors.black12), borderRadius: BorderRadius.circular(6)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)), const SizedBox(height: 6), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final furnitures = (quoteData['furnitures'] as List<dynamic>?) ?? [];
    final projectName = ((quoteData['projectId'] ?? {})['projectName'] ?? '—') as String;
    final grand = quoteData['grandTotal'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(projectName),
        actions: [
          TextButton(
            onPressed: () async {
              final payload = {
                'brandName': quoteData['brandName'] ?? '',
                'organizationId': quoteData['organizationId'] ?? '',
                'projectId': (quoteData['projectId'] is Map) ? quoteData['projectId']['_id'] : quoteData['projectId'],
                'furnitures': quoteData['furnitures'] ?? [],
                'grandTotal': quoteData['grandTotal'] ?? 0,
                'notes': quoteData['notes'] ?? '',
                'templateType': 'mobile-template',
              };
              await onGeneratePdf(payload);
            },
            child: const Text('Generate', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _infoBox('Project Cost (without profit)', '—')),
                  const SizedBox(width: 8),
                  Expanded(child: _infoBox('Client Quote Amount', '₹$grand')),
                ],
              ),
              const SizedBox(height: 12),
              ...furnitures.map((f) {
                final m = f as Map<String, dynamic>;
                final furnitureName = m['furnitureName'] ?? '—';
                final coreTotal = m['coreMaterialsTotal'] ?? 0;
                final fittingsTotal = m['fittingsAndAccessoriesTotal'] ?? 0;
                final gluesTotal = m['gluesTotal'] ?? 0;
                final nonBrandTotal = m['nonBrandMaterialsTotal'] ?? 0;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(furnitureName, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text('Product Total: ₹${(m['furnitureTotal'] ?? coreTotal).toString()}'),
                        ]),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(child: _infoBox('Plywood Brand', quoteData['brandName'] ?? '—')),
                            const SizedBox(width: 8),
                            Expanded(child: _infoBox('Laminate Brand', quoteData['laminateBrand'] ?? '—')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text('Core Materials', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Column(
                          children: (m['coreMaterials'] as List<dynamic>?)
                                  ?.map((cm) {
                                    final cmMap = cm as Map<String, dynamic>;
                                    final itemName = cmMap['itemName'] ?? '—';
                                    final plywood = cmMap['plywoodNos'] ?? {};
                                    final laminate = cmMap['laminateNos'] ?? {};
                                    final carp = cmMap['carpenters'] ?? 0;
                                    final days = cmMap['days'] ?? 0;
                                    final rowTotal = cmMap['rowTotal'] ?? 0;
                                    final imageUrl = cmMap['imageUrl'];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 64,
                                            height: 48,
                                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: Colors.grey.shade100),
                                            child: imageUrl != null
                                                ? Image.network(imageUrl.toString(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_not_supported)))
                                                : const Center(child: Text('No Image', style: TextStyle(fontSize: 10))),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                              Text(itemName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                              const SizedBox(height: 4),
                                              Text('Plywood: ${(plywood['quantity'] ?? 0).toString()} pcs (thk: ${(plywood['thickness'] ?? '')})', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                              Text('Laminate: ${(laminate['quantity'] ?? 0).toString()} pcs (thk: ${(laminate['thickness'] ?? '')})', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                              Text('Carpenters: $carp | Days: $days', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            ]),
                                          ),
                                          const SizedBox(width: 8),
                                          Text('₹$rowTotal', style: const TextStyle(fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    );
                                  })
                                  .toList() ??
                              [],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: _infoBox('Core Materials Total', '₹$coreTotal')),
                            const SizedBox(width: 8),
                            Expanded(child: _infoBox('Fittings Total', '₹$fittingsTotal')),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(children: [Expanded(child: _infoBox('Glues', '₹$gluesTotal')), const SizedBox(width: 8), Expanded(child: _infoBox('Non-Branded', '₹$nonBrandTotal'))]),
                      ],
                    ),
                  ),
                );
              }).toList(),
              Card(
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Total Estimate', style: TextStyle(color: Colors.grey)), Text('₹$grand', style: const TextStyle(fontSize: 20, color: Colors.green, fontWeight: FontWeight.bold))]),
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('Generate Quote (PDF)'),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}