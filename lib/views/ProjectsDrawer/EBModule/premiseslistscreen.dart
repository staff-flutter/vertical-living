// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
// import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
// import 'package:vertical_living/services/Ebservices/premiseservice.dart';
// import 'package:vertical_living/services/Ebservices/tariffservice.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/EBModule/premisesformsheet.dart';
// import 'package:vertical_living/views/ProjectsDrawer/EBModule/premisesoverviewscreen.dart';

// class PremisesListScreen extends StatefulWidget {
//   final String organizationId;

//   const PremisesListScreen({super.key, required this.organizationId});

//   @override
//   State<PremisesListScreen> createState() => _PremisesListScreenState();
// }

// class _PremisesListScreenState extends State<PremisesListScreen> {
//   final _searchCtrl = TextEditingController();

//   List<PremisesModel> _all = [];
//   List<PremisesModel> _filtered = [];
//   bool _loading = true;
//   String? _error;

//   List<TariffModel> _tariffOptions = [];

//   @override
//   void initState() {
//     super.initState();
//     _load();
//     _loadTariffOptions();
//     _searchCtrl.addListener(_applyFilter);
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadTariffOptions() async {
//     final res = await TariffService.getAllTariffs(widget.organizationId);
//     if (res.success && mounted) {
//       setState(() => _tariffOptions = res.data ?? []);
//     }
//   }

//   Future<void> _load() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     final res = await PremisesService.getAllPremises(widget.organizationId);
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
//           : _all
//                 .where(
//                   (p) =>
//                       p.premisesName.toLowerCase().contains(q) ||
//                       p.consumerNumber.toLowerCase().contains(q),
//                 )
//                 .toList();
//     });
//   }

//   Future<void> _openAddSheet() async {
//     final body = await showPremisesFormSheet(
//       context,
//       tariffOptions: _tariffOptions,
//     );
//     if (body == null) return;
//     final res = await PremisesService.createPremises(
//       organizationId: widget.organizationId,
//       body: body,
//     );
//     if (res.success) {
//       if (mounted) _load();
//     } else {
//       _showError(res.message);
//     }
//   }

//   Future<void> _openEditSheet(PremisesModel premises) async {
//     final body = await showPremisesFormSheet(
//       context,
//       existing: premises,
//       tariffOptions: _tariffOptions,
//     );
//     if (body == null) return;
//     final res = await PremisesService.updatePremises(
//       organizationId: widget.organizationId,
//       premisesId: premises.id,
//       body: body,
//     );
//     if (res.success) {
//       if (mounted) _load();
//     } else {
//       _showError(res.message);
//     }
//   }

//   Future<void> _confirmDelete(PremisesModel premises) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         title: const Text('Delete Premises'),
//         content: Text(
//           'Are you sure you want to delete "${premises.premisesName}"? '
//           'This action cannot be undone.',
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
//     final res = await PremisesService.deletePremises(
//       organizationId: widget.organizationId,
//       premisesId: premises.id,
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
//               'Premises Configuration',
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
//                       'Manage buildings, blocks, and meter details for your school.',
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
//                               hintText: 'Search name or consumer',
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
//                             tooltip: 'Add New Premises',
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
//           'No premises found',
//           style: TextStyle(color: AppColors.textMuted),
//         ),
//       );
//     }
//     return ListView.separated(
//       padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
//       itemCount: _filtered.length,
//       separatorBuilder: (_, __) => const SizedBox(height: 10),
//       itemBuilder: (context, i) => _PremisesCard(
//         index: i + 1,
//         premises: _filtered[i],
//         onView: () => _openOverview(_filtered[i]),
//         onOverview: () => _openOverview(_filtered[i]),
//         onEdit: () => _openEditSheet(_filtered[i]),
//         onDelete: () => _confirmDelete(_filtered[i]),
//       ),
//     );
//   }

//   void _openOverview(PremisesModel premises) {
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (_) => PremisesOverviewScreen(
//           premises: premises,
//           organizationId: widget.organizationId,
//         ),
//       ),
//     );
//   }
// }

// class _PremisesCard extends StatelessWidget {
//   final int index;
//   final PremisesModel premises;
//   final VoidCallback onView;
//   final VoidCallback onOverview;
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;

//   const _PremisesCard({
//     required this.index,
//     required this.premises,
//     required this.onView,
//     required this.onOverview,
//     required this.onEdit,
//     required this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(14),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(14),
//         onTap: onOverview,
//         child: Container(
//           padding: const EdgeInsets.all(14),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(14),
//             border: Border.all(color: AppColors.bgItem),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     '$index',
//                     style: const TextStyle(
//                       color: AppColors.textMuted,
//                       fontSize: 12,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Row(
//                           children: [
//                             const Icon(
//                               Icons.location_on,
//                               size: 14,
//                               color: AppColors.accentBlue,
//                             ),
//                             const SizedBox(width: 4),
//                             Expanded(
//                               child: Text(
//                                 premises.premisesName,
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 14,
//                                   color: AppColors.textPrimary,
//                                 ),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ],
//                         ),
//                         if (premises.premisesAddress.isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 2),
//                             child: Text(
//                               premises.premisesAddress,
//                               style: const TextStyle(
//                                 fontSize: 11,
//                                 color: AppColors.textMuted,
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                   _statusBadge(premises.isActive),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               Wrap(
//                 spacing: 16,
//                 runSpacing: 8,
//                 children: [
//                   _infoChip(label: 'Tariff', value: premises.tariffName ?? '—'),
//                   _infoChip(
//                     label: 'Consumer No.',
//                     value: premises.consumerNumber.isEmpty
//                         ? '—'
//                         : premises.consumerNumber,
//                   ),
//                   _infoChip(
//                     label: 'Sanctioned Load',
//                     value: premises.sanctionedLoad != null
//                         ? '${premises.sanctionedLoad!.toStringAsFixed(0)} kW'
//                         : '—',
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               const Divider(height: 1, color: AppColors.bgItem),
//               const SizedBox(height: 6),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   _actionIcon(
//                     Icons.visibility_outlined,
//                     AppColors.accentBlue,
//                     onView,
//                   ),
//                   _actionIcon(
//                     Icons.edit_outlined,
//                     AppColors.textSecond,
//                     onEdit,
//                   ),
//                   _actionIcon(
//                     Icons.delete_outline,
//                     AppColors.destructiveRed,
//                     onDelete,
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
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

//   Widget _actionIcon(IconData icon, Color color, VoidCallback onTap) {
//     return IconButton(
//       icon: Icon(icon, size: 18, color: color),
//       onPressed: onTap,
//       constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
//       padding: EdgeInsets.zero,
//       splashRadius: 20,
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
import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
import 'package:vertical_living/services/Ebservices/premiseservice.dart';
import 'package:vertical_living/services/Ebservices/tariffservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/premisesformsheet.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/premisesoverviewscreen.dart';

class PremisesListScreen extends StatefulWidget {
  final String organizationId;

  const PremisesListScreen({super.key, required this.organizationId});

  @override
  State<PremisesListScreen> createState() => _PremisesListScreenState();
}

class _PremisesListScreenState extends State<PremisesListScreen> {
  final _searchCtrl = TextEditingController();

  List<PremisesModel> _all = [];
  List<PremisesModel> _filtered = [];
  bool _loading = true;
  String? _error;

  List<TariffModel> _tariffOptions = [];

  @override
  void initState() {
    super.initState();
    _load();
    _loadTariffOptions();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTariffOptions() async {
    final res = await TariffService.getAllTariffs(widget.organizationId);
    if (res.success && mounted) {
      setState(() => _tariffOptions = res.data ?? []);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await PremisesService.getAllPremises(widget.organizationId);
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
          : _all
                .where(
                  (p) =>
                      p.premisesName.toLowerCase().contains(q) ||
                      p.consumerNumber.toLowerCase().contains(q),
                )
                .toList();
    });
  }

  Future<void> _openAddSheet() async {
    final body = await showPremisesFormSheet(
      context,
      tariffOptions: _tariffOptions,
    );
    if (body == null) return;
    final res = await PremisesService.createPremises(
      organizationId: widget.organizationId,
      body: body,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  Future<void> _openEditSheet(PremisesModel premises) async {
    final body = await showPremisesFormSheet(
      context,
      existing: premises,
      tariffOptions: _tariffOptions,
    );
    if (body == null) return;
    final res = await PremisesService.updatePremises(
      organizationId: widget.organizationId,
      premisesId: premises.id,
      body: body,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  Future<void> _confirmDelete(PremisesModel premises) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete Premises'),
        content: Text(
          'Are you sure you want to delete "${premises.premisesName}"? '
          'This action cannot be undone.',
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
    final res = await PremisesService.deletePremises(
      organizationId: widget.organizationId,
      premisesId: premises.id,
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
              'Premises Configuration',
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
                      'Manage buildings, blocks, and meter details for your school.',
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
                              hintText: 'Search name or consumer',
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
                            tooltip: 'Add New Premises',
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
          'No premises found',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _PremisesCard(
        index: i + 1,
        premises: _filtered[i],
        onView: () => _openOverview(_filtered[i]),
        onOverview: () => _openOverview(_filtered[i]),
        onEdit: () => _openEditSheet(_filtered[i]),
        onDelete: () => _confirmDelete(_filtered[i]),
      ),
    );
  }

  void _openOverview(PremisesModel premises) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PremisesOverviewScreen(
          premises: premises,
          organizationId: widget.organizationId,
        ),
      ),
    );
  }
}

class _PremisesCard extends StatelessWidget {
  final int index;
  final PremisesModel premises;
  final VoidCallback onView;
  final VoidCallback onOverview;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PremisesCard({
    required this.index,
    required this.premises,
    required this.onView,
    required this.onOverview,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onOverview,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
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
                  Text(
                    '$index',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 14,
                              color: AppColors.accentBlue,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                premises.premisesName,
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
                          ],
                        ),
                        if (premises.premisesAddress.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              premises.premisesAddress,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _statusBadge(premises.isActive),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _infoChip(label: 'Tariff', value: premises.tariffName ?? '—'),
                  _infoChip(
                    label: 'Consumer No.',
                    value: premises.consumerNumber.isEmpty
                        ? '—'
                        : premises.consumerNumber,
                  ),
                  _infoChip(
                    label: 'Sanctioned Load',
                    value: premises.sanctionedLoad != null
                        ? '${premises.sanctionedLoad!.toStringAsFixed(0)} kW'
                        : '—',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.bgItem),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _actionIcon(
                    Icons.visibility_outlined,
                    AppColors.accentBlue,
                    onView,
                  ),
                  _actionIcon(
                    Icons.edit_outlined,
                    AppColors.textSecond,
                    onEdit,
                  ),
                  _actionIcon(
                    Icons.delete_outline,
                    AppColors.destructiveRed,
                    onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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

  Widget _actionIcon(IconData icon, Color color, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, size: 18, color: color),
      onPressed: onTap,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: EdgeInsets.zero,
      splashRadius: 20,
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
