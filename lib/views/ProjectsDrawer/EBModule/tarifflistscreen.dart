// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
// import 'package:vertical_living/services/Ebservices/tariffservice.dart'
//     show TariffService;
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/EBModule/tariffformsheet.dart';

// class TariffListScreen extends StatefulWidget {
//   final String organizationId;

//   const TariffListScreen({super.key, required this.organizationId});

//   @override
//   State<TariffListScreen> createState() => _TariffListScreenState();
// }

// class _TariffListScreenState extends State<TariffListScreen> {
//   final _searchCtrl = TextEditingController();

//   List<TariffModel> _all = [];
//   List<TariffModel> _filtered = [];
//   bool _loading = true;
//   String? _error;

//   @override
//   void initState() {
//     super.initState();
//     _load();
//     _searchCtrl.addListener(_applyFilter);
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     final res = await TariffService.getAllTariffs(widget.organizationId);
//     if (res.success) {
//       setState(() {
//         _all = res.data ?? [];
//         _filtered = res.data ?? [];
//         _loading = false;
//       });
//     } else {
//       setState(() {
//         _error = res.message;
//         _loading = false;
//       });
//     }
//   }

//   void _applyFilter() {
//     final q = _searchCtrl.text.trim().toLowerCase();
//     setState(() {
//       _filtered = q.isEmpty
//           ? _all
//           : _all.where((t) => t.tariffName.toLowerCase().contains(q)).toList();
//     });
//   }

//   Future<void> _openAddSheet() async {
//     final body = await showTariffFormSheet(context);
//     if (body == null) return;
//     final res = await TariffService.createTariff(
//       organizationId: widget.organizationId,
//       body: body,
//     );
//     if (res.success) {
//       if (mounted) _load();
//     } else {
//       _showError(res.message);
//     }
//   }

//   Future<void> _openEditSheet(TariffModel tariff) async {
//     final body = await showTariffFormSheet(context, existing: tariff);
//     if (body == null) return;
//     final res = await TariffService.updateTariff(
//       organizationId: widget.organizationId,
//       tariffId: tariff.id,
//       body: body,
//     );
//     if (res.success) {
//       if (mounted) _load();
//     } else {
//       _showError(res.message);
//     }
//   }

//   Future<void> _confirmDelete(TariffModel tariff) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         title: const Text('Delete Tariff'),
//         content: Text(
//           'Are you sure you want to delete "${tariff.tariffName}"? '
//           'Premises using this tariff will need to be reassigned.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(color: AppColors.textSecond),
//             ),
//           ),
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(true),
//             child: const Text(
//               'Delete',
//               style: TextStyle(color: AppColors.destructiveRed),
//             ),
//           ),
//         ],
//       ),
//     );
//     if (confirmed != true) return;
//     final res = await TariffService.deleteTariff(
//       organizationId: widget.organizationId,
//       tariffId: tariff.id,
//     );
//     if (res.success) {
//       if (mounted) _load();
//     } else {
//       _showError(res.message);
//     }
//   }

//   void _showError(String message) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: AppColors.destructiveRed,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(kToolbarHeight),
//         child: Container(
//           decoration: const BoxDecoration(gradient: AppColors.gradient),
//           child: AppBar(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             title: const Text(
//               'Tariff Settings',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ),
//       ),
//       body: SafeArea(
//         child: RefreshIndicator(
//           onRefresh: _load,
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Set electricity rates by tariff category and connect them to premises.',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: _searchCtrl,
//                             decoration: InputDecoration(
//                               isDense: true,
//                               hintText: 'Search tariff name',
//                               hintStyle: const TextStyle(
//                                 fontSize: 13,
//                                 color: AppColors.textMuted,
//                               ),
//                               prefixIcon: const Icon(
//                                 Icons.search,
//                                 size: 18,
//                                 color: AppColors.textMuted,
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(
//                                 vertical: 10,
//                               ),
//                               filled: true,
//                               fillColor: AppColors.bgSurface,
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                                 borderSide: const BorderSide(
//                                   color: AppColors.bgItem,
//                                 ),
//                               ),
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                                 borderSide: const BorderSide(
//                                   color: AppColors.bgItem,
//                                 ),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                                 borderSide: const BorderSide(
//                                   color: AppColors.accentBlue,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         DecoratedBox(
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: IconButton(
//                             onPressed: _openAddSheet,
//                             icon: const Icon(Icons.add, color: Colors.white),
//                             tooltip: 'Add New Tariff',
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               Expanded(child: _buildBody()),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildBody() {
//     if (_loading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }
//     if (_error != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 _error!,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(color: AppColors.textMuted),
//               ),
//               const SizedBox(height: 12),
//               ElevatedButton(onPressed: _load, child: const Text('Retry')),
//             ],
//           ),
//         ),
//       );
//     }
//     if (_filtered.isEmpty) {
//       return const Center(
//         child: Text(
//           'No tariffs found',
//           style: TextStyle(color: AppColors.textMuted),
//         ),
//       );
//     }
//     return ListView.separated(
//       padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
//       itemCount: _filtered.length,
//       separatorBuilder: (_, __) => const SizedBox(height: 10),
//       itemBuilder: (context, i) => _TariffCard(
//         tariff: _filtered[i],
//         onEdit: () => _openEditSheet(_filtered[i]),
//         onDelete: () => _confirmDelete(_filtered[i]),
//       ),
//     );
//   }
// }

// class _TariffCard extends StatelessWidget {
//   final TariffModel tariff;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;

//   const _TariffCard({
//     required this.tariff,
//     required this.onEdit,
//     required this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.bgItem),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Icon(Icons.bolt, size: 16, color: AppColors.accentBlue),
//               const SizedBox(width: 6),
//               Expanded(
//                 child: Text(
//                   tariff.tariffName,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14,
//                     color: AppColors.textPrimary,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               _statusBadge(tariff.isActive),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Wrap(
//             spacing: 16,
//             runSpacing: 8,
//             children: [
//               _infoChip(
//                 label: 'Fixed Charge/kW',
//                 value: '₹${tariff.fixedChargePerKw.toStringAsFixed(2)}',
//               ),
//               _infoChip(label: 'Slabs', value: '${tariff.slabs.length}'),
//               _infoChip(
//                 label: 'Calculation',
//                 value: tariff.isTelescopic ? 'Telescopic' : 'Non-telescopic',
//               ),
//             ],
//           ),
//           if (tariff.slabs.isNotEmpty) ...[
//             const SizedBox(height: 10),
//             _slabsPreview(),
//           ],
//           const SizedBox(height: 10),
//           const Divider(height: 1, color: AppColors.bgItem),
//           const SizedBox(height: 6),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               IconButton(
//                 icon: const Icon(
//                   Icons.edit_outlined,
//                   size: 18,
//                   color: AppColors.textSecond,
//                 ),
//                 onPressed: onEdit,
//                 constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
//                 padding: EdgeInsets.zero,
//                 splashRadius: 20,
//               ),
//               IconButton(
//                 icon: const Icon(
//                   Icons.delete_outline,
//                   size: 18,
//                   color: AppColors.destructiveRed,
//                 ),
//                 onPressed: onDelete,
//                 constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
//                 padding: EdgeInsets.zero,
//                 splashRadius: 20,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _slabsPreview() {
//     return Wrap(
//       spacing: 6,
//       runSpacing: 6,
//       children: tariff.slabs.map((slab) {
//         final label = slab.upto != null
//             ? 'Upto ${slab.upto!.toStringAsFixed(0)}: ₹${slab.ratePerUnit.toStringAsFixed(2)}'
//             : 'Above: ₹${slab.ratePerUnit.toStringAsFixed(2)}';
//         return Container(
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: BorderRadius.circular(6),
//           ),
//           child: Text(
//             label,
//             style: const TextStyle(fontSize: 10, color: AppColors.textPrimary),
//           ),
//         );
//       }).toList(),
//     );
//   }

//   Widget _infoChip({required String label, required String value}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           label.toUpperCase(),
//           style: const TextStyle(
//             fontSize: 9,
//             color: AppColors.textMuted,
//             letterSpacing: 0.3,
//           ),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           value,
//           style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
//         ),
//       ],
//     );
//   }

//   Widget _statusBadge(bool active) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//       decoration: BoxDecoration(
//         color: active ? AppColors.statusActiveBg : AppColors.statusInactiveBg,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         active ? 'Active' : 'Inactive',
//         style: TextStyle(
//           fontSize: 10,
//           fontWeight: FontWeight.w600,
//           color: active
//               ? AppColors.statusActiveText
//               : AppColors.statusInactiveText,
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
import 'package:vertical_living/services/Ebservices/tariffservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/tariffformsheet.dart';

class TariffListScreen extends StatefulWidget {
  final String organizationId;

  const TariffListScreen({super.key, required this.organizationId});

  @override
  State<TariffListScreen> createState() => _TariffListScreenState();
}

class _TariffListScreenState extends State<TariffListScreen> {
  final _searchCtrl = TextEditingController();

  List<TariffModel> _all = [];
  List<TariffModel> _filtered = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await TariffService.getAllTariffs(widget.organizationId);
    if (res.success) {
      setState(() {
        _all = res.data ?? [];
        _filtered = res.data ?? [];
        _loading = false;
      });
    } else {
      setState(() {
        _error = res.message;
        _loading = false;
      });
    }
  }

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? _all
          : _all.where((t) => t.tariffName.toLowerCase().contains(q)).toList();
    });
  }

  Future<void> _openAddSheet() async {
    final body = await showTariffFormSheet(context);
    if (body == null) return;
    final res = await TariffService.createTariff(
      organizationId: widget.organizationId,
      body: body,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  Future<void> _openEditSheet(TariffModel tariff) async {
    final body = await showTariffFormSheet(context, existing: tariff);
    if (body == null) return;
    final res = await TariffService.updateTariff(
      organizationId: widget.organizationId,
      tariffId: tariff.id,
      body: body,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  Future<void> _confirmDelete(TariffModel tariff) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete Tariff'),
        content: Text(
          'Are you sure you want to delete "${tariff.tariffName}"? '
          'Premises using this tariff will need to be reassigned.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.destructiveRed,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final res = await TariffService.deleteTariff(
      organizationId: widget.organizationId,
      tariffId: tariff.id,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.destructiveRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Tariff Settings',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Set electricity rates by tariff category and connect them to premises.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Search tariff name',
                              hintStyle: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                              filled: true,
                              fillColor: AppColors.bgSurface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.bgItem,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.bgItem,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            onPressed: _openAddSheet,
                            icon: const Icon(Icons.add, color: Colors.white),
                            tooltip: 'Add New Tariff',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_filtered.isEmpty) {
      return const Center(
        child: Text(
          'No tariffs found',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _TariffCard(
        tariff: _filtered[i],
        onEdit: () => _openEditSheet(_filtered[i]),
        onDelete: () => _confirmDelete(_filtered[i]),
      ),
    );
  }
}

class _TariffCard extends StatelessWidget {
  final TariffModel tariff;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TariffCard({
    required this.tariff,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.bgItem),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.bolt, size: 16, color: AppColors.accentBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tariff.tariffName,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _statusBadge(tariff.isActive),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _infoChip(
                label: 'Fixed Charge/kW',
                value: '₹${tariff.fixedChargePerKw.toStringAsFixed(2)}',
              ),
              _infoChip(label: 'Slabs', value: '${tariff.slabs.length}'),
              _infoChip(
                label: 'Calculation',
                value: tariff.isTelescopic ? 'Telescopic' : 'Non-telescopic',
              ),
            ],
          ),
          if (tariff.slabs.isNotEmpty) ...[
            const SizedBox(height: 10),
            _slabsPreview(),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.bgItem),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: AppColors.textSecond,
                ),
                onPressed: onEdit,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
                splashRadius: 20,
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.destructiveRed,
                ),
                onPressed: onDelete,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
                splashRadius: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _slabsPreview() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: tariff.slabs.map((slab) {
        final label = slab.upto != null
            ? 'Upto ${slab.upto!.toStringAsFixed(0)}: ₹${slab.ratePerUnit.toStringAsFixed(2)}'
            : 'Above: ₹${slab.ratePerUnit.toStringAsFixed(2)}';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: AppColors.textPrimary,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _infoChip({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 9,
            color: AppColors.textMuted,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: active ? AppColors.statusActiveBg : AppColors.statusInactiveBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: active
              ? AppColors.statusActiveText
              : AppColors.statusInactiveText,
        ),
      ),
    );
  }
}
