import 'package:flutter/material.dart';
import 'package:vertical_living/services/RateConfiguration/materialwithlabourrateconfig.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';

/// Scope & Disclaimer Config screen for a Material With Labour category.
/// Three independent editors (What's Included / What's Not Included /
/// Legal Disclaimer), each saved separately via 290-O
/// (PUT /categories/:categoryId/description  { field, content }).
///
/// ⚠️ Field name assumptions — confirm against the web app's network
/// payload and adjust the three constants below if they differ:
class ScopeDisclaimerConfigPage extends StatefulWidget {
  final Map<String, dynamic> category;
  final MaterialWithLabourRateConfigService service;

  const ScopeDisclaimerConfigPage({
    Key? key,
    required this.category,
    required this.service,
  }) : super(key: key);

  @override
  State<ScopeDisclaimerConfigPage> createState() =>
      _ScopeDisclaimerConfigPageState();
}

class _ScopeDisclaimerConfigPageState extends State<ScopeDisclaimerConfigPage> {
  // ⚠️ Confirm these three literal field names against the backend.
  static const String _fieldIncluded = 'whatsIncluded';
  static const String _fieldNotIncluded = 'whatsNotIncluded';
  static const String _fieldDisclaimer = 'disclaimer';

  late final TextEditingController _includedController;
  late final TextEditingController _notIncludedController;
  late final TextEditingController _disclaimerController;

  bool _savingIncluded = false;
  bool _savingNotIncluded = false;
  bool _savingDisclaimer = false;

  String get _categoryId => widget.category['_id']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _includedController = TextEditingController(
      text: (widget.category[_fieldIncluded] ?? '').toString(),
    );
    _notIncludedController = TextEditingController(
      text: (widget.category[_fieldNotIncluded] ?? '').toString(),
    );
    _disclaimerController = TextEditingController(
      text: (widget.category[_fieldDisclaimer] ?? '').toString(),
    );
  }

  @override
  void dispose() {
    _includedController.dispose();
    _notIncludedController.dispose();
    _disclaimerController.dispose();
    super.dispose();
  }

  void _showSnack(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.red : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        ),
      ),
    );
  }

  Future<void> _save({
    required String field,
    required String content,
    required void Function(bool) setSaving,
    required String successLabel,
  }) async {
    setSaving(true);
    try {
      await widget.service.updateCategoryDescription(
        categoryId: _categoryId,
        field: field,
        content: content,
      );
      _showSnack('$successLabel saved', isError: false);
    } catch (e) {
      _showSnack('Failed to save $successLabel: $e');
    } finally {
      if (mounted) setSaving(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(r),
            Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(r.gap(16)),
                children: [
                  _editorCard(
                    r: r,
                    title: "WHAT'S INCLUDED",
                    accent: Colors.green.shade600,
                    controller: _includedController,
                    hint: 'what is included',
                    saveLabel: 'Save Included',
                    isSaving: _savingIncluded,
                    onSave: () => _save(
                      field: _fieldIncluded,
                      content: _includedController.text.trim(),
                      setSaving: (v) => setState(() => _savingIncluded = v),
                      successLabel: "What's Included",
                    ),
                  ),
                  SizedBox(height: r.gap(14)),
                  _editorCard(
                    r: r,
                    title: "WHAT'S NOT INCLUDED",
                    accent: AppColors.accentBlue,
                    controller: _notIncludedController,
                    hint: 'what is not included',
                    saveLabel: 'Save Not Included',
                    isSaving: _savingNotIncluded,
                    onSave: () => _save(
                      field: _fieldNotIncluded,
                      content: _notIncludedController.text.trim(),
                      setSaving: (v) => setState(() => _savingNotIncluded = v),
                      successLabel: "What's Not Included",
                    ),
                  ),
                  SizedBox(height: r.gap(14)),
                  _editorCard(
                    r: r,
                    title: 'LEGAL DISCLAIMER',
                    accent: AppColors.textPrimary,
                    controller: _disclaimerController,
                    hint: 'disclaimer',
                    saveLabel: 'Save Disclaimer',
                    isSaving: _savingDisclaimer,
                    onSave: () => _save(
                      field: _fieldDisclaimer,
                      content: _disclaimerController.text.trim(),
                      setSaving: (v) => setState(() => _savingDisclaimer = v),
                      successLabel: 'Disclaimer',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(ResponsiveHelper r) {
    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(10)),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: r.sp(20),
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          SizedBox(width: r.gap(8)),
          Text(
            'SCOPE & DISCLAIMER CONFIG',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontSize: r.sp(15),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _editorCard({
    required ResponsiveHelper r,
    required String title,
    required Color accent,
    required TextEditingController controller,
    required String hint,
    required String saveLabel,
    required bool isSaving,
    required VoidCallback onSave,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.gap(14)),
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
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: r.sp(11),
                        color: accent,
                        letterSpacing: 0.4,
                      ),
                    ),
                    SizedBox(height: r.gap(2)),
                    Text(
                      'Tip: Press Ctrl + Enter to save quickly.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontStyle: FontStyle.italic,
                        fontSize: r.sp(9),
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: isSaving ? null : onSave,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.gap(14),
                    vertical: r.gap(8),
                  ),
                  decoration: BoxDecoration(
                    color: isSaving ? AppColors.textMuted : accent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: isSaving
                      ? SizedBox(
                          width: r.sp(14),
                          height: r.sp(14),
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          saveLabel,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: r.sp(11),
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.gap(10)),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withOpacity(0.35)),
            ),
            child: KeyboardListener(
              focusNode: FocusNode(skipTraversal: true, canRequestFocus: false),
              onKeyEvent: (_) {},
              child: TextField(
                controller: controller,
                minLines: 5,
                maxLines: 10,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(12),
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(11),
                    color: AppColors.textMuted,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(r.gap(12)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
