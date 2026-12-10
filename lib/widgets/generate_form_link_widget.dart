import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

class GenerateFormLinkWidget extends StatefulWidget {
  final String projectId;
  final VoidCallback? onLinkGenerated;

  const GenerateFormLinkWidget({
    Key? key,
    required this.projectId,
    this.onLinkGenerated,
  }) : super(key: key);

  @override
  State<GenerateFormLinkWidget> createState() => _GenerateFormLinkWidgetState();
}

class _GenerateFormLinkWidgetState extends State<GenerateFormLinkWidget> {
  bool _isGenerating = false;
  String? _generatedLink;

  Future<void> _generateFormLink() async {
    setState(() => _isGenerating = true);

    try {
      final response = await ApiService.generateClientRequirementFormLink(
        projectId: widget.projectId,
      );

      if (response.success && response.data != null) {
        setState(() {
          _generatedLink = response.data!;
          _isGenerating = false;
        });

        ToastHelper.showSuccess('Form link generated successfully!');
        widget.onLinkGenerated?.call();
      } else {
        setState(() => _isGenerating = false);
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      setState(() => _isGenerating = false);
      ToastHelper.showError('Error generating form link');
    }
  }

  void _copyToClipboard() {
    if (_generatedLink != null) {
      Clipboard.setData(ClipboardData(text: _generatedLink!));
      ToastHelper.showSuccess('Link copied to clipboard!');
    }
  }

  void _shareLink() {
    if (_generatedLink != null) {
      Share.share(
        'Please fill the client requirement form: $_generatedLink',
        subject: 'Client Requirement Form',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Container(
      margin: EdgeInsets.all(r.getSpacing(16)),
      padding: EdgeInsets.all(r.getSpacing(20)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 HEADER
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.link, color: Colors.white),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Generate Form Link',
                      style: TextStyle(
                        fontSize: r.getFontSize(16),
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: r.getSpacing(4)),
                    Text(
                      'Request client to fill requirements via link',
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        color: AppColors.textSecond,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: r.getSpacing(20)),

          /// 🔹 GENERATED LINK UI
          if (_generatedLink != null) ...[
            Container(
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _generatedLink!,
                      style: TextStyle(
                        fontSize: r.getFontSize(11),
                        color: AppColors.accentBlue,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  SizedBox(width: r.getSpacing(8)),
                  GestureDetector(
                    onTap: _copyToClipboard,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.copy,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: r.getSpacing(12)),

            /// 🔹 SHARE BUTTON
            GestureDetector(
              onTap: _shareLink,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.accentBlue.withOpacity(0.3),
                  ),
                  color: AppColors.accentBlue.withOpacity(0.1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share, color: AppColors.accentBlue),
                    SizedBox(width: r.getSpacing(8)),
                    Text(
                      'Share Link',
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          /// 🔥 GRADIENT BUTTON
          if (_generatedLink == null)
            GestureDetector(
              onTap: _isGenerating ? null : _generateFormLink,
              child: Container(
                width: double.infinity,
                height: r.getButtonHeight(),
                decoration: BoxDecoration(
                  gradient: _isGenerating ? null : AppColors.gradient,
                  color: _isGenerating ? AppColors.bgItem : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _isGenerating
                      ? []
                      : [
                          BoxShadow(
                            color: AppColors.accentBlue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _isGenerating
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accentBlue,
                            ),
                          )
                        : const Icon(Icons.link, color: Colors.white, size: 18),
                    SizedBox(width: r.getSpacing(8)),
                    Text(
                      _isGenerating ? 'Generating...' : 'Generate Form Link',
                      style: TextStyle(
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: _isGenerating
                            ? AppColors.textSecond
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
