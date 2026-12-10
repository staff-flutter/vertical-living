// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/models/project_stage_state.dart';

// import 'package:vertical_living/bloc/project/project_bloc.dart';
// import 'package:vertical_living/bloc/project/project_state.dart';
// import 'package:vertical_living/bloc/project/project_event.dart'
//     as project_event;

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart'
//     as stage_event;

// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'client_requirments.dart';

// class ProjectPrerequisitesPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final ProjectStageState? stageState;

//   const ProjectPrerequisitesPage({
//     super.key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     this.stageState,
//   });

//   @override
//   State<ProjectPrerequisitesPage> createState() =>
//       _ProjectPrerequisitesPageState();
// }

// class _ProjectPrerequisitesPageState extends State<ProjectPrerequisitesPage> {
//   /// 🎨 THEME
//   static const bgMain = Color(0xFFF8FAFC);
//   static const bgSurface = Colors.white;
//   static const bgAsh = Color(0xFFF1F5FF);

//   static const borderLight = Color(0xFFF5F5F5);
//   static const borderMedium = Color(0xFFE5E7EB);

//   static const textMain = Color(0xFF343D49);
//   static const textMuted = Color(0xFF64748B);
//   static const textAsh = Color(0xFF94A3B8);

//   static const actionPrimary = Color(0xFF4A6CF7);
//   static const actionSuccess = Color(0xFF10B981);
//   static const actionDanger = Color(0xFFEF4444);

//   late Map<String, bool> _selectedItems;
//   String selectedModule = "Modular Work";

//   Map<String, TextEditingController> _notesControllers = {};
//   Map<String, Timer?> _debounceTimers = {};

//   Map<String, dynamic> _prerequisitesData = {};
//   String? _prerequisitesId;

//   final Map<String, IconData> moduleIcons = {
//     'Modular Work': Icons.grid_view,
//     'Electrical Work': Icons.flash_on,
//     'Plumbing Work': Icons.plumbing,
//     'Civil Work': Icons.home,
//     'Decoration Work': Icons.brush,
//     'Carpentry Work': Icons.handyman,
//   };

//   @override
//   void initState() {
//     super.initState();

//     _selectedItems = {
//       'Modular Work': false,
//       'Electrical Work': false,
//       'Plumbing Work': false,
//       'Civil Work': false,
//       'Decoration Work': false,
//       'Carpentry Work': false,
//     };

//     _selectedItems.keys.forEach((key) {
//       _notesControllers[key] = TextEditingController();
//     });

//     context.read<ProjectBloc>().add(
//       project_event.GetPrerequisitesDetails(widget.project.id),
//     );
//   }

//   String _getSectionKey(String displayName) {
//     switch (displayName) {
//       case 'Modular Work':
//         return 'modularWork';
//       case 'Electrical Work':
//         return 'electricalWork';
//       case 'Plumbing Work':
//         return 'plumbingWork';
//       case 'Civil Work':
//         return 'civilWork';
//       case 'Decoration Work':
//         return 'decorationWork';
//       case 'Carpentry Work':
//         return 'carpentryWork';
//       default:
//         return displayName.toLowerCase().replaceAll(' ', '');
//     }
//   }

//   @override
//   void dispose() {
//     _notesControllers.values.forEach((c) => c.dispose());
//     _debounceTimers.values.forEach((t) => t?.cancel());
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<ProjectBloc, ProjectState>(
//       listener: (context, state) {
//         if (state is PrerequisitesLoaded) {
//           _prerequisitesData = state.prerequisites;
//           _prerequisitesId = state.prerequisites['_id'];

//           _selectedItems.keys.forEach((key) {
//             final sectionKey = _getSectionKey(key);

//             if (_prerequisitesData[sectionKey] != null) {
//               _selectedItems[key] =
//                   _prerequisitesData[sectionKey]['isRequired'] ?? false;

//               _notesControllers[key]?.text =
//                   _prerequisitesData[sectionKey]['notes'] ?? '';
//             }
//           });

//           setState(() {});
//         }
//       },
//       child: Scaffold(
//         backgroundColor: bgMain,
//         drawer: ProjectDetailPageDrawer(
//           project: widget.project,
//           organization: widget.organization,
//           userRole: widget.userRole,
//         ),

//         /// APPBAR
//         appBar: AppBar(
//           backgroundColor: bgSurface,
//           elevation: 0,
//           iconTheme: const IconThemeData(color: textMain),
//           title: const Text(
//             "Project Prerequisites",
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: textMain,
//             ),
//           ),
//         ),

//         body: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               /// TABS
//               SizedBox(
//                 height: 46,
//                 child: ListView(
//                   scrollDirection: Axis.horizontal,
//                   children: _selectedItems.keys.map((key) {
//                     final isSelected = selectedModule == key;

//                     return GestureDetector(
//                       onTap: () => setState(() => selectedModule = key),
//                       child: Container(
//                         margin: const EdgeInsets.only(right: 10),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 14,
//                           vertical: 8,
//                         ),

//                         decoration: BoxDecoration(
//                           gradient: isSelected
//                               ? const LinearGradient(
//                                   begin: Alignment.topCenter,
//                                   end: Alignment.bottomCenter,
//                                   colors: [
//                                     Color(0xFF5B89FF),
//                                     Color(0xFFA4B9FF),
//                                   ],
//                                 )
//                               : null,
//                           color: isSelected ? null : bgAsh,
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: borderMedium),
//                         ),
//                         child: Row(
//                           children: [
//                             Icon(
//                               moduleIcons[key],
//                               size: 16,
//                               color: isSelected ? Colors.white : textMuted,
//                             ),
//                             const SizedBox(width: 6),
//                             Text(
//                               key.split(" ")[0],
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w500,
//                                 color: isSelected ? Colors.white : textMain,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ),
//               ),

//               const SizedBox(height: 20),

//               /// CARD
//               Expanded(
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: bgSurface,
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(color: borderLight),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "$selectedModule Description",
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 15,
//                               fontWeight: FontWeight.w600,
//                               color: textMain,
//                             ),
//                           ),
//                           const SizedBox(height: 12),

//                           /// TEXTFIELD
//                           TextField(
//                             controller: _notesControllers[selectedModule],
//                             maxLines: 4,
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 14,
//                               color: textMain,
//                             ),
//                             decoration: InputDecoration(
//                               filled: true,
//                               fillColor: bgAsh,
//                               hintText: "Enter description",
//                               hintStyle: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 13,
//                                 color: textAsh,
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(
//                                 horizontal: 14,
//                                 vertical: 12,
//                               ),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                                 borderSide: BorderSide.none,
//                               ),
//                             ),
//                             onChanged: (value) {
//                               if (_prerequisitesId == null) return;

//                               _debounceTimers[selectedModule]?.cancel();

//                               _debounceTimers[selectedModule] = Timer(
//                                 const Duration(milliseconds: 500),
//                                 () {
//                                   context.read<ProjectBloc>().add(
//                                     project_event.UpdatePrerequisitesNotes(
//                                       _prerequisitesId!,
//                                       _getSectionKey(selectedModule),
//                                       value,
//                                     ),
//                                   );
//                                 },
//                               );
//                             },
//                           ),

//                           const SizedBox(height: 12),

//                           /// SWITCH
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               const Text(
//                                 "Required for project",
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w500,
//                                   color: textMuted,
//                                 ),
//                               ),
//                               Switch(
//                                 value: _selectedItems[selectedModule] ?? false,
//                                 activeColor: actionPrimary,
//                                 onChanged: (val) {
//                                   setState(() {
//                                     _selectedItems[selectedModule] = val;
//                                   });

//                                   if (_prerequisitesId != null) {
//                                     context.read<ProjectBloc>().add(
//                                       project_event.UpdatePrerequisitesBoolean(
//                                         _prerequisitesId!,
//                                         _getSectionKey(selectedModule),
//                                         val,
//                                       ),
//                                     );
//                                   }
//                                 },
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           const Divider(
//                             color: Color(0xFFE5E7EB),
//                             thickness: 1,
//                             height: 1,
//                           ),
//                         ],
//                       ),
//                     ),

//                     const SizedBox(height: 20),

//                     /// CHIPS
//                     Wrap(
//                       spacing: 8,
//                       runSpacing: 8,
//                       children: _selectedItems.entries
//                           .where((e) => e.value)
//                           .map(
//                             (e) => Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                                 vertical: 6,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFEAF0FF),
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Text(
//                                 e.key.split(" ")[0],
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                   color: textMain,
//                                 ),
//                               ),
//                             ),
//                           )
//                           .toList(),
//                     ),

//                     const Spacer(),

//                     /// BUTTON
//                     SizedBox(
//                       width: double.infinity,
//                       child: GestureDetector(
//                         onTap: () {
//                           context.read<ProjectStageBloc>().add(
//                             stage_event.CompleteStage(widget.project.id, 0),
//                           );

//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => ClientRequirementPage(
//                                 project: widget.project,
//                                 organization: widget.organization,
//                                 userRole: widget.userRole,
//                               ),
//                             ),
//                           );
//                         },
//                         child: Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.symmetric(vertical: 14),
//                           decoration: BoxDecoration(
//                             gradient: const LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                             ),
//                             borderRadius: BorderRadius.circular(14),
//                           ),
//                           child: Center(
//                             child: Text(
//                               "Continue (${_selectedItems.values.where((e) => e).length})",
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 14,
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/models/project_stage_state.dart';

import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project/project_state.dart';
import 'package:vertical_living/bloc/project/project_event.dart'
    as project_event;

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart'
    as stage_event;

import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'client_requirments.dart';

class ProjectPrerequisitesPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final ProjectStageState? stageState;

  const ProjectPrerequisitesPage({
    super.key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.stageState,
  });

  @override
  State<ProjectPrerequisitesPage> createState() =>
      _ProjectPrerequisitesPageState();
}

class _ProjectPrerequisitesPageState extends State<ProjectPrerequisitesPage> {
  // ── THEME ──────────────────────────────────────────────────────────────────
  static const bgMain = Color(0xFFF8FAFC);
  static const bgSurface = Colors.white;
  static const bgAsh = Color(0xFFF1F5FF);

  static const borderLight = Color(0xFFF5F5F5);
  static const borderMedium = Color(0xFFE5E7EB);

  static const textMain = Color(0xFF343D49);
  static const textMuted = Color(0xFF64748B);
  static const textAsh = Color(0xFF94A3B8);

  static const actionPrimary = Color(0xFF4A6CF7);

  // ── STATE ──────────────────────────────────────────────────────────────────
  late Map<String, bool> _selectedItems;
  String selectedModule = "Modular Work";

  Map<String, TextEditingController> _notesControllers = {};
  Map<String, Timer?> _debounceTimers = {};

  Map<String, dynamic> _prerequisitesData = {};
  String? _prerequisitesId;

  final Map<String, IconData> moduleIcons = {
    'Modular Work': Icons.grid_view,
    'Electrical Work': Icons.flash_on,
    'Plumbing Work': Icons.plumbing,
    'Civil Work': Icons.home,
    'Decoration Work': Icons.brush,
    'Carpentry Work': Icons.handyman,
  };

  @override
  void initState() {
    super.initState();

    _selectedItems = {
      'Modular Work': false,
      'Electrical Work': false,
      'Plumbing Work': false,
      'Civil Work': false,
      'Decoration Work': false,
      'Carpentry Work': false,
    };

    for (final key in _selectedItems.keys) {
      _notesControllers[key] = TextEditingController();
    }

    context.read<ProjectBloc>().add(
      project_event.GetPrerequisitesDetails(widget.project.id),
    );
  }

  String _getSectionKey(String displayName) {
    switch (displayName) {
      case 'Modular Work':
        return 'modularWork';
      case 'Electrical Work':
        return 'electricalWork';
      case 'Plumbing Work':
        return 'plumbingWork';
      case 'Civil Work':
        return 'civilWork';
      case 'Decoration Work':
        return 'decorationWork';
      case 'Carpentry Work':
        return 'carpentryWork';
      default:
        return displayName.toLowerCase().replaceAll(' ', '');
    }
  }

  @override
  void dispose() {
    for (final c in _notesControllers.values) {
      c.dispose();
    }
    for (final t in _debounceTimers.values) {
      t?.cancel();
    }
    super.dispose();
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<ProjectBloc, ProjectState>(
      listener: (context, state) {
        if (state is PrerequisitesLoaded) {
          _prerequisitesData = state.prerequisites;
          _prerequisitesId = state.prerequisites['_id'];

          for (final key in _selectedItems.keys) {
            final sectionKey = _getSectionKey(key);
            if (_prerequisitesData[sectionKey] != null) {
              _selectedItems[key] =
                  _prerequisitesData[sectionKey]['isRequired'] ?? false;
              _notesControllers[key]?.text =
                  _prerequisitesData[sectionKey]['notes'] ?? '';
            }
          }

          setState(() {});
        }
      },
      child: Scaffold(
        backgroundColor: bgMain,
        // ── FIX: resizes body when keyboard appears ──
        resizeToAvoidBottomInset: true,
        drawer: ProjectDetailPageDrawer(
          project: widget.project,
          organization: widget.organization,
          userRole: widget.userRole,
        ),

        // ── APP BAR ────────────────────────────────────────────────────────
        appBar: AppBar(
          backgroundColor: bgSurface,
          elevation: 0,
          iconTheme: const IconThemeData(color: textMain),
          title: const Text(
            "Project Prerequisites",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15, // uniform: 15 across all page titles
              fontWeight: FontWeight.w600,
              color: textMain,
            ),
          ),
        ),

        // ── BODY ───────────────────────────────────────────────────────────
        // FIX: SingleChildScrollView + bottom inset padding eliminates
        // the 88px keyboard overflow entirely.
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            // ── FIX: pushes content above keyboard ──
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── TABS ────────────────────────────────────────────────────
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _selectedItems.keys.map((key) {
                    final isSelected = selectedModule == key;
                    return GestureDetector(
                      onTap: () => setState(() => selectedModule = key),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFF5B89FF),
                                    Color(0xFFA4B9FF),
                                  ],
                                )
                              : null,
                          color: isSelected ? null : bgAsh,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderMedium),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              moduleIcons[key],
                              size: 16,
                              color: isSelected ? Colors.white : textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              key.split(" ")[0],
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13, // uniform tab label
                                fontWeight: FontWeight.w500,
                                color: isSelected ? Colors.white : textMain,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // ── CARD ────────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bgSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Card title
                    Text(
                      "$selectedModule Description",
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14, // uniform card title
                        fontWeight: FontWeight.w600,
                        color: textMain,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── TEXTFIELD ──────────────────────────────────────────
                    TextField(
                      controller: _notesControllers[selectedModule],
                      maxLines: 4,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13, // uniform input text
                        color: textMain,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: bgAsh,
                        hintText: "Enter description",
                        hintStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13, // uniform hint text
                          color: textAsh,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        if (_prerequisitesId == null) return;
                        _debounceTimers[selectedModule]?.cancel();
                        _debounceTimers[selectedModule] = Timer(
                          const Duration(milliseconds: 500),
                          () {
                            context.read<ProjectBloc>().add(
                              project_event.UpdatePrerequisitesNotes(
                                _prerequisitesId!,
                                _getSectionKey(selectedModule),
                                value,
                              ),
                            );
                          },
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // ── SWITCH ROW ─────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Required for project",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13, // uniform label
                            fontWeight: FontWeight.w500,
                            color: textMuted,
                          ),
                        ),
                        Switch(
                          value: _selectedItems[selectedModule] ?? false,
                          activeColor: actionPrimary,
                          onChanged: (val) {
                            setState(() {
                              _selectedItems[selectedModule] = val;
                            });
                            if (_prerequisitesId != null) {
                              context.read<ProjectBloc>().add(
                                project_event.UpdatePrerequisitesBoolean(
                                  _prerequisitesId!,
                                  _getSectionKey(selectedModule),
                                  val,
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                    const Divider(
                      color: Color(0xFFE5E7EB),
                      thickness: 1,
                      height: 1,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── SELECTED CHIPS ───────────────────────────────────────────
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedItems.entries
                    .where((e) => e.value)
                    .map(
                      (e) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF0FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          e.key.split(" ")[0],
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12, // uniform chip label
                            fontWeight: FontWeight.w500,
                            color: textMain,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),

              const SizedBox(height: 24),

              // ── CONTINUE BUTTON ──────────────────────────────────────────
              // FIX: no longer inside Spacer — sits naturally after chips
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: () {
                    context.read<ProjectStageBloc>().add(
                      stage_event.CompleteStage(widget.project.id, 0),
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ClientRequirementPage(
                          project: widget.project,
                          organization: widget.organization,
                          userRole: widget.userRole,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        "Continue (${_selectedItems.values.where((e) => e).length})",
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14, // uniform button text
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
