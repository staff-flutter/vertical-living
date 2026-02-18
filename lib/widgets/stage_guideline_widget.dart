import 'package:flutter/material.dart';
import 'package:vertical_living/models/guideline_model.dart';
import 'package:vertical_living/services/guideline_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class StageGuidelineWidget extends StatefulWidget {
  final String organizationId;
  final String stageName;
  final VoidCallback onGuidelinesUpdated;

  const StageGuidelineWidget(
      {super.key,
      required this.organizationId,
      required this.stageName,
      required this.onGuidelinesUpdated});

  @override
  State<StageGuidelineWidget> createState() => _StageGuidelineWidgetState();
}

class _StageGuidelineWidgetState extends State<StageGuidelineWidget> {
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

  Future<void> _loadGuidelines() async {
    setState(() => _isLoading = true);
    try {
      final response = await GuidelineService.getGuidelines(
          widget.organizationId, widget.stageName);
      if (response.success && response.data != null) {
        // Handle both possible response structures
        final guidelinesData = response.data['data']?['guidelines'] ?? response.data['guidelines'];
        if (guidelinesData != null) {
          final guidelines = (guidelinesData as List)
              .map((g) => Guideline.fromJson(g))
              .toList();
          setState(() {
            _guidelines = guidelines;
          });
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

  void _showAddGuidelineDialog({String? tipId, String? initialText}) {
    _editingTipId = tipId;
    _textController.text = initialText ?? '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tipId == null ? 'Add New Guideline' : 'Edit Guideline'),
        content: TextField(
          controller: _textController,
          decoration: const InputDecoration(hintText: 'Enter guideline'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final response = await GuidelineService.createOrUpdateGuideline({
                'organizationId': widget.organizationId,
                'stageName': widget.stageName,
                'tipText': _textController.text,
                if (_editingTipId != null) 'tipId': _editingTipId,
              });
              if (response.success) {
                Navigator.pop(context);
                ToastHelper.showSuccess('Guideline saved');
                await _loadGuidelines(); // Reload guidelines first
                widget.onGuidelinesUpdated(); // Then trigger parent refresh
              } else {
                ToastHelper.showError("Failed To Save GuideLine");
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: const Text('Stage Guidelines'),
      initiallyExpanded: true,
      children: [
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_guidelines.isEmpty)
                    const Text('No tips added for this stage yet.')
                  else
                    ..._guidelines.map(
                      (g) => ListTile(
                        title: Text(g.tips),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showAddGuidelineDialog(
                                  tipId: g.id, initialText: g.tips),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final response =
                                    await GuidelineService.deleteGuideline({
                                  'organizationId': widget.organizationId,
                                  'stageName': widget.stageName,
                                  'tipId': g.id,
                                });
                                if (response.success) {
                                  await _loadGuidelines(); // Reload guidelines first
                                  widget.onGuidelinesUpdated(); // Then trigger parent refresh
                                  ToastHelper.showSuccess('Guideline deleted');
                                } else {
                                  ToastHelper.showError(
                                      "Failed To Delete GuideLine");
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () => _showAddGuidelineDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add New Guideline'),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('Don\'t show automatically'),
                    value: !_showAutomatically,
                    onChanged: (val) async {
                      final response = await GuidelineService.toggleGuidelinePreference(
                          widget.organizationId, !val);
                      if (response.success) {
                        setState(() => _showAutomatically = !val);
                      } else {
                        ToastHelper.showError(
                            "Failed To Toggle GudieLine");
                      }
                    },
                  ),
                ],
              ),
      ],
    );
  }
}
