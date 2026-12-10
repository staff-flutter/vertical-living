import 'package:flutter/material.dart';
import 'package:vertical_living/models/guideline_model.dart';
import 'package:vertical_living/services/guideline_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class GuidelinePopup extends StatefulWidget {
  final String organizationId;
  final String stageName;

  const GuidelinePopup({
    super.key,
    required this.organizationId,
    required this.stageName,
  });

  @override
  State<GuidelinePopup> createState() => _GuidelinePopupState();
}

class _GuidelinePopupState extends State<GuidelinePopup> {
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
    final response = await GuidelineService.getGuidelines(
      widget.organizationId,
      widget.stageName,
    );
    if (response.success && response.data['data'] != null) {
      setState(() {
        _guidelines = (response.data['data']['guidelines'] as List)
            .map((g) => Guideline.fromJson(g))
            .toList();
      });
    }
    setState(() => _isLoading = false);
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
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final response = await GuidelineService.createOrUpdateGuideline({
                'organizationId': widget.organizationId,
                'stageName': widget.stageName,
                'tipText': _textController.text,
                if (_editingTipId != null) 'tipId': _editingTipId,
              });
              if (response.success) {
                _loadGuidelines();
                Navigator.pop(context);
                ToastHelper.showSuccess('Guideline saved');
              } else {
                ToastHelper.showError(response.message ?? 'Failed to save');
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
    return AlertDialog(
      backgroundColor: const Color(0xFFF8FAFF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

      /// TITLE
      title: const Text(
        'Stage Guidelines',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: Color(0xFF343D49),
        ),
      ),

      content: SizedBox(
        width: 400,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_guidelines.isEmpty)
                    const Text(
                      'No tips added for this stage yet.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Color(0xFF64748B),
                      ),
                    )
                  else
                    ..._guidelines.map(
                      (g) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                g.tips,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: Color(0xFF343D49),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            /// EDIT
                            GestureDetector(
                              onTap: () => _showAddGuidelineDialog(
                                tipId: g.id,
                                initialText: g.tips,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: Color(0xFF4A6CF7),
                                ),
                              ),
                            ),

                            const SizedBox(width: 6),

                            /// DELETE
                            GestureDetector(
                              onTap: () async {
                                final response =
                                    await GuidelineService.deleteGuideline({
                                      'organizationId': widget.organizationId,
                                      'stageName': widget.stageName,
                                      'tipId': g.id,
                                    });
                                if (response.success) {
                                  _loadGuidelines();
                                  ToastHelper.showSuccess('Guideline deleted');
                                } else {
                                  ToastHelper.showError(
                                    response.message ?? 'Failed to delete',
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.delete,
                                  size: 16,
                                  color: Color(0xFFEF4444),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 14),

                  /// ADD BUTTON (GRADIENT)
                  GestureDetector(
                    onTap: () => _showAddGuidelineDialog(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Add Guideline',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Divider(),

                  /// SWITCH
                  SwitchListTile(
                    title: const Text(
                      "Don't show automatically",
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    value: !_showAutomatically,
                    activeColor: const Color(0xFF4A6CF7),
                    onChanged: (val) async {
                      final response =
                          await GuidelineService.toggleGuidelinePreference(
                            widget.organizationId,
                            !val,
                          );
                      if (response.success) {
                        setState(() => _showAutomatically = !val);
                      } else {
                        ToastHelper.showError(
                          response.message ?? 'Failed to update preference',
                        );
                      }
                    },
                  ),
                ],
              ),
      ),

      /// CLOSE BUTTON
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Close',
            style: TextStyle(fontFamily: 'Poppins', color: Color(0xFF64748B)),
          ),
        ),
      ],
    );
  }
}
