import 'package:flutter/material.dart';
import 'package:vertical_living/services/work_library_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/work_library/widgets/add_work_library_dialog.dart';
import 'package:vertical_living/views/work_library/work_library_details_page.dart';

class WorkLibraryPage extends StatefulWidget {
  final String organisationId;
  final String userRole;

  const WorkLibraryPage({
    Key? key,
    required this.organisationId,
    required this.userRole,
  }) : super(key: key);

  @override
  _WorkLibraryPageState createState() => _WorkLibraryPageState();
}

class _WorkLibraryPageState extends State<WorkLibraryPage> {
  late Future<Map<String, dynamic>> _workLibrariesFuture;

  @override
  void initState() {
    super.initState();
    _workLibrariesFuture = WorkLibraryService.getAllWork(widget.organisationId);
  }

  void _refreshList() {
    setState(() {
      _workLibrariesFuture = WorkLibraryService.getAllWork(widget.organisationId);
    });
  }

  void _showAddWorkDialog() async {
    final result = await showDialog(
      context: context,
      builder: (_) => AddWorkLibraryDialog(organizationId: widget.organisationId),
    );

    if (result == true) {
      _refreshList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text(
          'Work Library SOP',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Work', style: TextStyle(fontWeight: FontWeight.w500)),
              onPressed: _showAddWorkDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: const Color(0xFF2196F3).withOpacity(0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _workLibrariesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!['ok'] == false) {
              return const Center(child: Text('No work libraries found.'));
            }

            final works =
                List<Map<String, dynamic>>.from(snapshot.data!['data']);

            if (works.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.work_outline, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No work libraries found',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create your first work library to get started',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                  ],
                ),
              );
            }

            return GridView.builder(
              padding: EdgeInsets.all(responsive.getSpacing(20)),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: responsive.isMobile ? 1 : (responsive.isTablet ? 2 : 3),
                crossAxisSpacing: responsive.getSpacing(20),
                mainAxisSpacing: responsive.getSpacing(20),
                childAspectRatio: responsive.isMobile ? 2.2 : 2.0,
              ),
              itemCount: works.length,
              itemBuilder: (context, index) {
                final work = works[index];
                return _WorkLibraryCard(
                  work: work,
                  organisationId: widget.organisationId,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkLibraryDetailsPage(
                          workId: work['_id'],
                          userRole: widget.userRole,
                          organisationId: widget.organisationId,
                        ),
                      ),
                    ).then((_) => _refreshList());
                  },
                  onDelete: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Work Library'),
                        content: Text('Are you sure you want to delete "${work['workName']}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      final result = await WorkLibraryService.deleteWork(widget.organisationId, work['_id']);
                      if (result['ok'] == true) {
                        _refreshList();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Work library deleted successfully')),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to delete: ${result['message']}')),
                        );
                      }
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _WorkLibraryCard extends StatelessWidget {
  final Map<String, dynamic> work;
  final String organisationId;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _WorkLibraryCard({
    Key? key,
    required this.work,
    required this.organisationId,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final taskCount = work['tasks']?.length ?? 0;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.grey[50]!,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.work_outline_rounded,
                        color: Color(0xFF2196F3),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        work['workName'] ?? 'Unnamed Work',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        onPressed: onDelete,
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        work['description'] ?? 'No description available',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: taskCount > 0 ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.task_alt_rounded,
                              size: 14,
                              color: taskCount > 0 ? const Color(0xFF4CAF50) : Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$taskCount Tasks',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                                color: taskCount > 0 ? const Color(0xFF4CAF50) : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
