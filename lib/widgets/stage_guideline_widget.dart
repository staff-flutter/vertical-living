// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/guideline_model.dart';
// import 'package:vertical_living/services/guideline_service.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// // class StageGuidelineWidget extends StatefulWidget {
// //   final String organizationId;
// //   final String stageName;
// //   final VoidCallback onGuidelinesUpdated;

// //   const StageGuidelineWidget(
// //       {super.key,
// //       required this.organizationId,
// //       required this.stageName,
// //       required this.onGuidelinesUpdated});

// //   @override
// //   State<StageGuidelineWidget> createState() => _StageGuidelineWidgetState();
// // }

// // class _StageGuidelineWidgetState extends State<StageGuidelineWidget> {
// //   List<Guideline> _guidelines = [];
// //   bool _isLoading = true;
// //   bool _showAutomatically = true;
// //   final _textController = TextEditingController();
// //   String? _editingTipId;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadGuidelines();
// //   }

// //   Future<void> _loadGuidelines() async {
// //     setState(() => _isLoading = true);
// //     try {
// //       final response = await GuidelineService.getGuidelines(
// //           widget.organizationId, widget.stageName);
// //       if (response.success && response.data != null) {
// //         // Handle both possible response structures
// //         final guidelinesData = response.data['data']?['guidelines'] ?? response.data['guidelines'];
// //         if (guidelinesData != null) {
// //           final guidelines = (guidelinesData as List)
// //               .map((g) => Guideline.fromJson(g))
// //               .toList();
// //           setState(() {
// //             _guidelines = guidelines;
// //           });
// //         } else {
// //           setState(() => _guidelines = []);
// //         }
// //       } else {
// //         setState(() => _guidelines = []);
// //       }
// //     } catch (e) {
// //       ToastHelper.showError("Failed to load guidelines");
// //     } finally {
// //       setState(() => _isLoading = false);
// //       }
// //   }

// //   void _showAddGuidelineDialog({String? tipId, String? initialText}) {
// //     _editingTipId = tipId;
// //     _textController.text = initialText ?? '';
// //     showDialog(
// //       context: context,
// //       builder: (context) => AlertDialog(
// //         title: Text(tipId == null ? 'Add New Guideline' : 'Edit Guideline'),
// //         content: TextField(
// //           controller: _textController,
// //           decoration: const InputDecoration(hintText: 'Enter guideline'),
// //           maxLines: 3,
// //         ),
// //         actions: [
// //           TextButton(
// //               onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
// //           ElevatedButton(
// //             onPressed: () async {
// //               final response = await GuidelineService.createOrUpdateGuideline({
// //                 'organizationId': widget.organizationId,
// //                 'stageName': widget.stageName,
// //                 'tipText': _textController.text,
// //                 if (_editingTipId != null) 'tipId': _editingTipId,
// //               });
// //               if (response.success) {
// //                 Navigator.pop(context);
// //                 ToastHelper.showSuccess('Guideline saved');
// //                 await _loadGuidelines(); // Reload guidelines first
// //                 widget.onGuidelinesUpdated(); // Then trigger parent refresh
// //               } else {
// //                 ToastHelper.showError("Failed To Save GuideLine");
// //               }
// //             },
// //             child: const Text('Save'),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return ExpansionTile(
// //       title: const Text('Stage Guidelines'),
// //       initiallyExpanded: true,
// //       children: [
// //         _isLoading
// //             ? const Center(child: CircularProgressIndicator())
// //             : Column(
// //                 children: [
// //                   if (_guidelines.isEmpty)
// //                     const Text('No tips added for this stage yet.')
// //                   else
// //                     ..._guidelines.map(
// //                       (g) => ListTile(
// //                         title: Text(g.tips),
// //                         trailing: Row(
// //                           mainAxisSize: MainAxisSize.min,
// //                           children: [
// //                             IconButton(
// //                               icon: const Icon(Icons.edit),
// //                               onPressed: () => _showAddGuidelineDialog(
// //                                   tipId: g.id, initialText: g.tips),
// //                             ),
// //                             IconButton(
// //                               icon: const Icon(Icons.delete, color: Colors.red),
// //                               onPressed: () async {
// //                                 final response =
// //                                     await GuidelineService.deleteGuideline({
// //                                   'organizationId': widget.organizationId,
// //                                   'stageName': widget.stageName,
// //                                   'tipId': g.id,
// //                                 });
// //                                 if (response.success) {
// //                                   await _loadGuidelines(); // Reload guidelines first
// //                                   widget.onGuidelinesUpdated(); // Then trigger parent refresh
// //                                   ToastHelper.showSuccess('Guideline deleted');
// //                                 } else {
// //                                   ToastHelper.showError(
// //                                       "Failed To Delete GuideLine");
// //                                 }
// //                               },
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     ),
// //                   const SizedBox(height: 16),
// //                   TextButton.icon(
// //                     onPressed: () => _showAddGuidelineDialog(),
// //                     icon: const Icon(Icons.add),
// //                     label: const Text('Add New Guideline'),
// //                   ),
// //                   const Divider(),
// //                   SwitchListTile(
// //                     title: const Text('Don\'t show automatically'),
// //                     value: !_showAutomatically,
// //                     onChanged: (val) async {
// //                       final response = await GuidelineService.toggleGuidelinePreference(
// //                           widget.organizationId, !val);
// //                       if (response.success) {
// //                         setState(() => _showAutomatically = !val);
// //                       } else {
// //                         ToastHelper.showError(
// //                             "Failed To Toggle GudieLine");
// //                       }
// //                     },
// //                   ),
// //                 ],
// //               ),
// //       ],
// //     );
// //   }
// // }
// class StageGuidelineWidget extends StatefulWidget {
//   final String organizationId;
//   final String stageName;
//   final VoidCallback onGuidelinesUpdated;

//   const StageGuidelineWidget({
//     super.key,
//     required this.organizationId,
//     required this.stageName,
//     required this.onGuidelinesUpdated,
//   });

//   @override
//   State<StageGuidelineWidget> createState() => _StageGuidelineWidgetState();
// }

// class _StageGuidelineWidgetState extends State<StageGuidelineWidget> {
//   List<Guideline> _guidelines = [];
//   bool _isLoading = true;
//   bool _showAutomatically = true;
//   final _textController = TextEditingController();
//   String? _editingTipId;

//   @override
//   void initState() {
//     super.initState();
//     _loadGuidelines();
//   }

//   Future<void> _loadGuidelines() async {
//     setState(() => _isLoading = true);

//     try {
//       final response = await GuidelineService.getGuidelines(
//         widget.organizationId,
//         widget.stageName,
//       );

//       if (response.success && response.data != null) {
//         final guidelinesData =
//             response.data['data']?['guidelines'] ?? response.data['guidelines'];

//         if (guidelinesData != null) {
//           final guidelines = (guidelinesData as List)
//               .map((g) => Guideline.fromJson(g))
//               .toList();

//           setState(() => _guidelines = guidelines);
//         } else {
//           setState(() => _guidelines = []);
//         }
//       } else {
//         setState(() => _guidelines = []);
//       }
//     } catch (e) {
//       ToastHelper.showError("Failed to load guidelines");
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _showAddGuidelineDialog({String? tipId, String? initialText}) {
//     _editingTipId = tipId;
//     _textController.text = initialText ?? '';

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: const Color(0xFFF8FAFF),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Text(tipId == null ? 'Add Guideline' : 'Edit Guideline'),
//         content: TextField(
//           controller: _textController,
//           maxLines: 3,
//           decoration: InputDecoration(
//             hintText: 'Enter guideline',
//             filled: true,
//             fillColor: const Color(0xFFF1F5FF),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               final response = await GuidelineService.createOrUpdateGuideline({
//                 'organizationId': widget.organizationId,
//                 'stageName': widget.stageName,
//                 'tipText': _textController.text,
//                 if (_editingTipId != null) 'tipId': _editingTipId,
//               });

//               if (response.success) {
//                 Navigator.pop(context);
//                 await _loadGuidelines();
//                 widget.onGuidelinesUpdated();
//                 ToastHelper.showSuccess('Saved');
//               } else {
//                 ToastHelper.showError("Failed");
//               }
//             },
//             child: const Text('Save'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         if (_isLoading)
//           const Center(child: CircularProgressIndicator())
//         else ...[
//           if (_guidelines.isEmpty)
//             const Padding(
//               padding: EdgeInsets.all(12),
//               child: Text("No guidelines yet"),
//             )
//           else
//             ..._guidelines.map(
//               (g) => Container(
//                 margin: const EdgeInsets.only(bottom: 12),
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   /// 🔥 subtle gradient instead of plain white
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),

//                   borderRadius: BorderRadius.circular(18),

//                   /// 🔥 soft shadow (depth)
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.06),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         g.tips,
//                         style: const TextStyle(
//                           fontSize: 14,
//                           color: Color(0xFF343D49),
//                         ),
//                       ),
//                     ),

//                     /// EDIT
//                     IconButton(
//                       icon: const Icon(Icons.edit, color: Color(0xFF4A6CF7)),
//                       onPressed: () => _showAddGuidelineDialog(
//                         tipId: g.id,
//                         initialText: g.tips,
//                       ),
//                     ),

//                     /// DELETE
//                     IconButton(
//                       icon: const Icon(Icons.delete, color: Color(0xFFEF4444)),
//                       onPressed: () async {
//                         final response =
//                             await GuidelineService.deleteGuideline({
//                               'organizationId': widget.organizationId,
//                               'stageName': widget.stageName,
//                               'tipId': g.id,
//                             });

//                         if (response.success) {
//                           await _loadGuidelines();
//                           widget.onGuidelinesUpdated();
//                           ToastHelper.showSuccess('Deleted');
//                         } else {
//                           ToastHelper.showError("Failed");
//                         }
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//           const SizedBox(height: 10),

//           /// ADD BUTTON (improved visibility)
//           InkWell(
//             onTap: () => _showAddGuidelineDialog(),
//             borderRadius: BorderRadius.circular(12),
//             child: Container(
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF1F5FF),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.add, color: Color(0xFF4A6CF7)),
//                   SizedBox(width: 6),
//                   Text(
//                     "Add Guideline",
//                     style: TextStyle(
//                       color: Color(0xFF4A6CF7),
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 12),

//           /// SWITCH
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text("Don't show automatically"),
//               Switch(
//                 value: !_showAutomatically,
//                 activeColor: const Color(0xFF4A6CF7),
//                 onChanged: (val) async {
//                   final response =
//                       await GuidelineService.toggleGuidelinePreference(
//                         widget.organizationId,
//                         !val,
//                       );

//                   if (response.success) {
//                     setState(() => _showAutomatically = !val);
//                   } else {
//                     ToastHelper.showError("Failed");
//                   }
//                 },
//               ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/guideline_model.dart';
// import 'package:vertical_living/services/guideline_service.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// class StageGuidelineWidget extends StatefulWidget {
//   final String organizationId;
//   final String stageName;
//   final VoidCallback onGuidelinesUpdated;

//   const StageGuidelineWidget({
//     super.key,
//     required this.organizationId,
//     required this.stageName,
//     required this.onGuidelinesUpdated,
//   });

//   @override
//   State<StageGuidelineWidget> createState() => _StageGuidelineWidgetState();
// }

// class _StageGuidelineWidgetState extends State<StageGuidelineWidget> {
//   List<Guideline> _guidelines = [];
//   bool _isLoading = true;
//   bool _showAutomatically = true;
//   final _textController = TextEditingController();
//   String? _editingTipId;

//   @override
//   void initState() {
//     super.initState();
//     _loadGuidelines();
//   }

//   Future<void> _loadGuidelines() async {
//     setState(() => _isLoading = true);

//     try {
//       final response = await GuidelineService.getGuidelines(
//         widget.organizationId,
//         widget.stageName,
//       );

//       if (response.success && response.data != null) {
//         final guidelinesData =
//             response.data['data']?['guidelines'] ?? response.data['guidelines'];

//         if (guidelinesData != null) {
//           final guidelines = (guidelinesData as List)
//               .map((g) => Guideline.fromJson(g))
//               .toList();

//           setState(() => _guidelines = guidelines);
//         } else {
//           setState(() => _guidelines = []);
//         }
//       } else {
//         setState(() => _guidelines = []);
//       }
//     } catch (e) {
//       ToastHelper.showError("Failed to load guidelines");
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _showAddGuidelineDialog({String? tipId, String? initialText}) {
//     _editingTipId = tipId;
//     _textController.text = initialText ?? '';

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: const Color(0xFFF8FAFF),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

//         /// TITLE
//         title: Text(
//           tipId == null ? 'Add Guideline' : 'Edit Guideline',
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w600,
//             color: Color(0xFF343D49),
//           ),
//         ),

//         /// CONTENT
//         content: TextField(
//           controller: _textController,
//           maxLines: 3,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: Color(0xFF343D49),
//           ),
//           decoration: InputDecoration(
//             hintText: 'Enter guideline',
//             hintStyle: const TextStyle(
//               fontFamily: 'Poppins',
//               color: Color(0xFF94A3B8),
//             ),
//             filled: true,
//             fillColor: const Color(0xFFF1F5FF),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//         ),

//         /// ACTIONS
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(fontFamily: 'Poppins', color: Color(0xFF64748B)),
//             ),
//           ),

//           /// GRADIENT SAVE BUTTON
//           GestureDetector(
//             onTap: () async {
//               final response = await GuidelineService.createOrUpdateGuideline({
//                 'organizationId': widget.organizationId,
//                 'stageName': widget.stageName,
//                 'tipText': _textController.text,
//                 if (_editingTipId != null) 'tipId': _editingTipId,
//               });

//               if (response.success) {
//                 Navigator.pop(context);
//                 await _loadGuidelines();
//                 widget.onGuidelinesUpdated();
//                 ToastHelper.showSuccess('Saved');
//               } else {
//                 ToastHelper.showError("Failed");
//               }
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                 ),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 "Save",
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         if (_isLoading)
//           const Center(child: CircularProgressIndicator())
//         else ...[
//           if (_guidelines.isEmpty)
//             const Padding(
//               padding: EdgeInsets.all(12),
//               child: Text(
//                 "No guidelines yet",
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Color(0xFF64748B),
//                 ),
//               ),
//             )
//           else
//             ..._guidelines.map(
//               (g) => Container(
//                 margin: const EdgeInsets.only(bottom: 12),
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
//                   ),
//                   borderRadius: BorderRadius.circular(18),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.06),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         g.tips,
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 14,
//                           fontWeight: FontWeight.w500,
//                           color: Color(0xFF343D49),
//                         ),
//                       ),
//                     ),

//                     IconButton(
//                       icon: const Icon(Icons.edit, color: Color(0xFF4A6CF7)),
//                       onPressed: () => _showAddGuidelineDialog(
//                         tipId: g.id,
//                         initialText: g.tips,
//                       ),
//                     ),

//                     IconButton(
//                       icon: const Icon(Icons.delete, color: Color(0xFFEF4444)),
//                       onPressed: () async {
//                         final response =
//                             await GuidelineService.deleteGuideline({
//                               'organizationId': widget.organizationId,
//                               'stageName': widget.stageName,
//                               'tipId': g.id,
//                             });

//                         if (response.success) {
//                           await _loadGuidelines();
//                           widget.onGuidelinesUpdated();
//                           ToastHelper.showSuccess('Deleted');
//                         } else {
//                           ToastHelper.showError("Failed");
//                         }
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//           const SizedBox(height: 10),

//           /// GRADIENT ADD BUTTON
//           InkWell(
//             onTap: () => _showAddGuidelineDialog(),
//             borderRadius: BorderRadius.circular(12),
//             child: Container(
//               padding: const EdgeInsets.symmetric(vertical: 12),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                 ),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.add, color: Colors.white),
//                   SizedBox(width: 6),
//                   Text(
//                     "Add Guideline",
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const SizedBox(height: 12),

//           /// SWITCH
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 "Don't show automatically",
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: Color(0xFF64748B),
//                 ),
//               ),
//               Switch(
//                 value: !_showAutomatically,
//                 activeColor: const Color(0xFF4A6CF7),
//                 onChanged: (val) async {
//                   final response =
//                       await GuidelineService.toggleGuidelinePreference(
//                         widget.organizationId,
//                         !val,
//                       );

//                   if (response.success) {
//                     setState(() => _showAutomatically = !val);
//                   } else {
//                     ToastHelper.showError("Failed");
//                   }
//                 },
//               ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/guideline_model.dart';
import 'package:vertical_living/services/guideline_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class StageGuidelineWidget extends StatefulWidget {
  final String organizationId;
  final String stageName;
  final VoidCallback onGuidelinesUpdated;

  const StageGuidelineWidget({
    super.key,
    required this.organizationId,
    required this.stageName,
    required this.onGuidelinesUpdated,
  });

  @override
  State<StageGuidelineWidget> createState() => _StageGuidelineWidgetState();
}

class _StageGuidelineWidgetState extends State<StageGuidelineWidget> {
  // ── THEME ────────────────────────────────────────────────────────────────
  static const _bgPage = Color(0xFFF8FAFF);
  static const _bgField = Color(0xFFF1F5FF);
  static const _textMain = Color(0xFF343D49);
  static const _textMute = Color(0xFF64748B);
  static const _textAsh = Color(0xFF94A3B8);
  static const _accent = Color(0xFF4A6CF7);
  static const _danger = Color(0xFFEF4444);
  static const _grad = LinearGradient(
    colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
  );
  static const _cardGrad = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF1F5FF)],
  );

  // ── STATE ────────────────────────────────────────────────────────────────
  List<Guideline> _guidelines = [];
  bool _isLoading = true;
  bool _showAutomatically = true;
  final _textController = TextEditingController();
  String? _editingTipId;

  @override
  void initState() {
    super.initState();
    _loadGuidelines();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  // ── DATA ─────────────────────────────────────────────────────────────────
  Future<void> _loadGuidelines() async {
    setState(() => _isLoading = true);
    try {
      final response = await GuidelineService.getGuidelines(
        widget.organizationId,
        widget.stageName,
      );
      if (response.success && response.data != null) {
        final guidelinesData =
            response.data['data']?['guidelines'] ?? response.data['guidelines'];
        if (guidelinesData != null) {
          setState(
            () => _guidelines = (guidelinesData as List)
                .map((g) => Guideline.fromJson(g))
                .toList(),
          );
        } else {
          setState(() => _guidelines = []);
        }
      } else {
        setState(() => _guidelines = []);
      }
    } catch (e) {
      ToastHelper.showError("Failed to load guidelines");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ── ADD / EDIT DIALOG ─────────────────────────────────────────────────────
  void _showAddGuidelineDialog({String? tipId, String? initialText}) {
    _editingTipId = tipId;
    _textController.text = initialText ?? '';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: _bgPage,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tipId == null ? 'Add Guideline' : 'Edit Guideline',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _textMain,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _textController,
                maxLines: 4,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: _textMain,
                ),
                decoration: InputDecoration(
                  hintText: 'Enter guideline',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: _textAsh,
                  ),
                  filled: true,
                  fillColor: _bgField,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: _textMute,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () async {
                      final response =
                          await GuidelineService.createOrUpdateGuideline({
                            'organizationId': widget.organizationId,
                            'stageName': widget.stageName,
                            'tipText': _textController.text,
                            if (_editingTipId != null) 'tipId': _editingTipId,
                          });
                      if (response.success) {
                        Navigator.pop(ctx);
                        await _loadGuidelines();
                        widget.onGuidelinesUpdated();
                        ToastHelper.showSuccess('Saved');
                      } else {
                        ToastHelper.showError("Failed");
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: _grad,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        "Save",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // FIX: cap the list to 55% of screen height so button + switch
    // always remain visible below it regardless of item count.
    final maxListH = MediaQuery.of(context).size.height * 0.55;

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── SCROLLABLE GUIDELINE LIST ──────────────────────────────────────
        // ConstrainedBox caps height. SingleChildScrollView lets the user
        // scroll through items without the column overflowing the dialog.
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxListH),
          child: _guidelines.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Text(
                      "No guidelines yet",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: _textMute,
                      ),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _guidelines
                        .map((g) => _guidelineCard(g))
                        .toList(),
                  ),
                ),
        ),

        const SizedBox(height: 10),

        // ── ADD BUTTON ─────────────────────────────────────────────────────
        InkWell(
          onTap: () => _showAddGuidelineDialog(),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: _grad,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: Colors.white, size: 18),
                SizedBox(width: 6),
                Text(
                  "Add Guideline",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // ── SWITCH ─────────────────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                "Don't show automatically",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: _textMute,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Switch(
              value: !_showAutomatically,
              activeColor: _accent,
              onChanged: (val) async {
                final response =
                    await GuidelineService.toggleGuidelinePreference(
                      widget.organizationId,
                      !val,
                    );
                if (response.success) {
                  setState(() => _showAutomatically = !val);
                } else {
                  ToastHelper.showError("Failed");
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  // ── GUIDELINE CARD ────────────────────────────────────────────────────────
  Widget _guidelineCard(Guideline g) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: _cardGrad,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            g.tips,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _textMain,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _iconBtn(
                Icons.edit_outlined,
                _accent,
                () => _showAddGuidelineDialog(tipId: g.id, initialText: g.tips),
              ),
              const SizedBox(width: 4),
              _iconBtn(
                Icons.delete_outline,
                _danger,
                () => _deleteGuideline(g),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  Future<void> _deleteGuideline(Guideline g) async {
    final response = await GuidelineService.deleteGuideline({
      'organizationId': widget.organizationId,
      'stageName': widget.stageName,
      'tipId': g.id,
    });
    if (response.success) {
      await _loadGuidelines();
      widget.onGuidelinesUpdated();
      ToastHelper.showSuccess('Deleted');
    } else {
      ToastHelper.showError("Failed");
    }
  }
}
