// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/orders/common_order_apis.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/orders/common_order_details_page.dart';

// class CommonOrdersPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const CommonOrdersPage(
//       {Key? key, required this.organization, required this.userRole})
//       : super(key: key);

//   @override
//   _CommonOrdersPageState createState() => _CommonOrdersPageState();
// }

// class _CommonOrdersPageState extends State<CommonOrdersPage> {
//   bool _isLoading = true;
//   List<dynamic> _orders = [];

//   @override
//   void initState() {
//     super.initState();
//     _fetchOrders();
//   }

//   Future<void> _fetchOrders() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await CommonOrderService.getAllDetails(widget.organization.id);
//       if (response['ok']) {
//         setState(() => _orders = response['data']);
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to load orders.');
//       }
//     } catch (e) {
//       ToastHelper.showError('An error occurred while fetching orders.');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 2,
//         shadowColor: Colors.black.withOpacity(0.1),
//         title: Text(
//           'Common Projects',
//           style: TextStyle(
//             color: const Color(0xFF111827),
//             fontWeight: FontWeight.w700,
//             fontSize: r.getFontSize(20),
//           ),
//         ),
//         iconTheme: const IconThemeData(color: Color(0xFF374151)),
//         actions: [

//           Container(
//             margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
//             child: ElevatedButton.icon(
//               onPressed: () => _showCreateProjectDialog(),
//               icon: const Icon(Icons.add, size: 18),
//               label: const Text('New Project'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF3B82F6),
//                 foregroundColor: Colors.white,
//                 elevation: 0,
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(
//               child: CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
//               ),
//             )
//           : SafeArea(
//               child: RefreshIndicator(
//                 onRefresh: _fetchOrders,
//                 color: const Color(0xFF3B82F6),
//                 child: _orders.isEmpty
//                     ? Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.folder_open,
//                               size: 64,
//                               color: Colors.grey[400],
//                             ),
//                             const SizedBox(height: 16),
//                             Text(
//                               'No common projects found',
//                               style: TextStyle(
//                                 fontSize: r.getFontSize(16),
//                                 color: Colors.grey[600],
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               'Create your first project to get started',
//                               style: TextStyle(
//                                 fontSize: r.getFontSize(14),
//                                 color: Colors.grey[500],
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     : ListView.builder(
//                         padding: EdgeInsets.all(r.getSpacing(16)),
//                         itemCount: _orders.length,
//                         itemBuilder: (context, index) {
//                           return _buildProjectCard(r, _orders[index]);
//                         },
//                       ),
//               ),
//             ),
//     );
//   }

//   Widget _buildProjectCard(ResponsiveHelper r, Map<String, dynamic> project) {
//     return Container(
//       margin: EdgeInsets.only(bottom: r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(r.getSpacing(20)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF3B82F6).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(
//                     Icons.folder,
//                     color: Color(0xFF3B82F6),
//                     size: 20,
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(12)),
//                 Expanded(
//                   child: Text(
//                     project['projectName'] ?? 'N/A',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(18),
//                       fontWeight: FontWeight.w600,
//                       color: const Color(0xFF111827),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(12)),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF3F4F6),
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(
//                     Icons.inventory_2,
//                     size: 16,
//                     color: Color(0xFF6B7280),
//                   ),
//                   const SizedBox(width: 6),
//                   Text(
//                     '${project['selectedUnits']?.length ?? 0} Units',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(14),
//                       color: const Color(0xFF6B7280),
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: r.getSpacing(16)),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 TextButton.icon(
//                   onPressed: () => _showEditProjectDialog(project),
//                   icon: const Icon(Icons.edit, size: 16),
//                   label: const Text('Edit'),
//                   style: TextButton.styleFrom(
//                     foregroundColor: const Color(0xFF6B7280),
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(8)),
//                 TextButton.icon(
//                   onPressed: () => _confirmDeleteProject(project['_id']),
//                   icon: const Icon(Icons.delete, size: 16),
//                   label: const Text('Delete'),
//                   style: TextButton.styleFrom(
//                     foregroundColor: const Color(0xFFEF4444),
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(8)),
//                 ElevatedButton.icon(
//                   onPressed: () {
//                     Navigator.of(context).push(MaterialPageRoute(
//                       builder: (context) => CommonOrderDetailsPage(
//                         organization: widget.organization,
//                         userRole: widget.userRole,
//                         projectId: project['_id'],
//                       ),
//                     ));
//                   },
//                   icon: const Icon(Icons.visibility, size: 16),
//                   label: const Text('View'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF3B82F6),
//                     foregroundColor: Colors.white,
//                     elevation: 0,
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showCreateProjectDialog() {
//     final _projectNameController = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Create New Project'),
//         content: TextField(
//           controller: _projectNameController,
//           decoration: const InputDecoration(hintText: 'Enter project name'),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               if (_projectNameController.text.isNotEmpty) {
//                 Navigator.of(context).pop();
//                 await _createProject(_projectNameController.text);
//               }
//             },
//             child: const Text('Create'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _createProject(String projectName) async {
//     try {
//       final response = await CommonOrderService.createCommonProject(
//           widget.organization.id, projectName);
//       if (response['ok']) {
//         ToastHelper.showSuccess('Project created successfully.');
//         _fetchOrders();
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to create project.');
//       }
//     } catch (e) {
//       ToastHelper.showError('An error occurred.');
//     }
//   }

//   void _showEditProjectDialog(Map<String, dynamic> project) {
//     final _projectNameController = TextEditingController(text: project['projectName']);
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Edit Project Name'),
//         content: TextField(
//           controller: _projectNameController,
//           decoration: const InputDecoration(hintText: 'Enter new project name'),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               if (_projectNameController.text.isNotEmpty) {
//                 Navigator.of(context).pop();
//                 await _editProject(project['_id'], _projectNameController.text);
//               }
//             },
//             child: const Text('Save'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _editProject(String projectId, String newName) async {
//     try {
//       final response = await CommonOrderService.editCommonProject(projectId, newName);
//       if (response['ok']) {
//         ToastHelper.showSuccess('Project updated successfully.');
//         _fetchOrders();
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to update project.');
//       }
//     } catch (e) {
//       ToastHelper.showError('An error occurred.');
//     }
//   }

//   void _confirmDeleteProject(String projectId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Confirm Deletion'),
//         content: const Text('Are you sure you want to delete this project?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.of(context).pop();
//               await _deleteProject(projectId);
//             },
//             child: const Text('Delete'),
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _deleteProject(String projectId) async {
//     try {
//       final response = await CommonOrderService.deleteCommonProject(projectId);
//       if (response['ok']) {
//         ToastHelper.showSuccess('Project deleted successfully.');
//         _fetchOrders();
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to delete project.');
//       }
//     } catch (e) {
//       ToastHelper.showError('An error occurred.');
//     }
//   }

// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/orders/common_order_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/orders/common_order_details_page.dart';

class CommonOrdersPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const CommonOrdersPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  _CommonOrdersPageState createState() => _CommonOrdersPageState();
}

class _CommonOrdersPageState extends State<CommonOrdersPage> {
  bool _isLoading = true;
  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    try {
      final response = await CommonOrderService.getAllDetails(
        widget.organization.id,
      );
      if (response['ok']) {
        setState(() => _orders = response['data']);
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to load orders.');
      }
    } catch (e) {
      ToastHelper.showError('An error occurred while fetching orders.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ─── Dialogs ──────────────────────────────────────────────────────────────

  void _showCreateProjectDialog() {
    final controller = TextEditingController();
    _showNameDialog(
      title: 'Create New Project',
      subtitle: 'Enter a name for the new project',
      controller: controller,
      confirmLabel: 'Create',
      icon: Icons.create_new_folder_outlined,
      iconColor: AppColors.accentBlue,
      onConfirm: () async {
        if (controller.text.trim().isNotEmpty) {
          Navigator.of(context).pop();
          await _createProject(controller.text.trim());
        }
      },
    );
  }

  void _showEditProjectDialog(Map<String, dynamic> project) {
    final controller = TextEditingController(
      text: project['projectName'] ?? '',
    );
    _showNameDialog(
      title: 'Edit Project',
      subtitle: 'Update the project name',
      controller: controller,
      confirmLabel: 'Save',
      icon: Icons.edit_outlined,
      iconColor: AppColors.accentBlue,
      onConfirm: () async {
        if (controller.text.trim().isNotEmpty) {
          Navigator.of(context).pop();
          await _editProject(project['_id'], controller.text.trim());
        }
      },
    );
  }

  void _showNameDialog({
    required String title,
    required String subtitle,
    required TextEditingController controller,
    required String confirmLabel,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.2),
                  ),
                ),
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Project name...',
                    hintStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: onConfirm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentBlue.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            confirmLabel,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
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

  void _confirmDeleteProject(String projectId) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Delete Project?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this project? This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textSecond,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textSecond,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await _deleteProject(projectId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          fontFamily: 'Poppins',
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

  // ─── API calls ────────────────────────────────────────────────────────────

  Future<void> _createProject(String name) async {
    try {
      final response = await CommonOrderService.createCommonProject(
        widget.organization.id,
        name,
      );
      if (response['ok']) {
        ToastHelper.showSuccess('Project created successfully.');
        _fetchOrders();
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to create project.',
        );
      }
    } catch (_) {
      ToastHelper.showError('An error occurred.');
    }
  }

  Future<void> _editProject(String projectId, String newName) async {
    try {
      final response = await CommonOrderService.editCommonProject(
        projectId,
        newName,
      );
      if (response['ok']) {
        ToastHelper.showSuccess('Project updated successfully.');
        _fetchOrders();
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to update project.',
        );
      }
    } catch (_) {
      ToastHelper.showError('An error occurred.');
    }
  }

  Future<void> _deleteProject(String projectId) async {
    try {
      final response = await CommonOrderService.deleteCommonProject(projectId);
      if (response['ok']) {
        ToastHelper.showSuccess('Project deleted successfully.');
        _fetchOrders();
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to delete project.',
        );
      }
    } catch (_) {
      ToastHelper.showError('An error occurred.');
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : SafeArea(
              child: RefreshIndicator(
                color: AppColors.accentBlue,
                onRefresh: _fetchOrders,
                child: _orders.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: _orders.length,
                        itemBuilder: (context, index) =>
                            _buildProjectCard(_orders[index]),
                      ),
              ),
            ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.bgItem,
      elevation: 0,
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Common Projects',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Text(
                  'Manage shared order projects',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: _showCreateProjectDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: Colors.white, size: 15),
                  SizedBox(width: 4),
                  Text(
                    'New',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: const Icon(
              Icons.folder_open_outlined,
              size: 52,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No common projects found',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap New to create your first project',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project) {
    final unitCount = project['selectedUnits']?.length ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CommonOrderDetailsPage(
                organization: widget.organization,
                userRole: widget.userRole,
                projectId: project['_id'],
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.folder_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        project['projectName'] ?? 'Unnamed Project',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 11,
                            color: AppColors.accentBlue,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$unitCount Unit${unitCount != 1 ? 's' : ''}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 10),

                // Actions row
                Row(
                  children: [
                    // View details
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CommonOrderDetailsPage(
                            organization: widget.organization,
                            userRole: widget.userRole,
                            projectId: project['_id'],
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Icon(
                              Icons.visibility_outlined,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 5),
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Text(
                              'View Details',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Edit
                    GestureDetector(
                      onTap: () => _showEditProjectDialog(project),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Delete
                    GestureDetector(
                      onTap: () => _confirmDeleteProject(project['_id']),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          size: 14,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
