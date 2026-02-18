import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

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
    setState(() {
      _isGenerating = true;
    });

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
        setState(() {
          _isGenerating = false;
        });
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      setState(() {
        _isGenerating = false;
      });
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
    final responsive = ResponsiveHelper(context);

    return Container(
      margin: EdgeInsets.all(responsive.getSpacing(16)),
      padding: EdgeInsets.all(responsive.getSpacing(20)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Icon
          Row(
            children: [
              Icon(
                Icons.link,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(28),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Generate Form Link',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(18),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(4)),
                    Text(
                      'Request to fill the form by generating a link.',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(13),
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: responsive.getSpacing(20)),

          // Generated Link Display (if exists)
          if (_generatedLink != null) ...[
            Container(
              padding: EdgeInsets.all(responsive.getSpacing(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFD1D5DB),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _generatedLink!,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFF374151),
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(8)),
                  IconButton(
                    onPressed: _copyToClipboard,
                    icon: const Icon(
                      Icons.copy,
                      color: Color(0xFF2563EB),
                    ),
                    iconSize: responsive.getIconSize(20),
                    tooltip: 'Copy Link',
                  ),
                ],
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),

            // Share Button
            SizedBox(
              width: double.infinity,
              height: responsive.getButtonHeight(),
              child: OutlinedButton.icon(
                onPressed: _shareLink,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2563EB),
                  side: const BorderSide(
                    color: Color(0xFF2563EB),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: Icon(
                  Icons.share,
                  size: responsive.getIconSize(18),
                ),
                label: Text(
                  'Share Link',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(15),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],

          // Generate Button
          if (_generatedLink == null)
            SizedBox(
              width: double.infinity,
              height: responsive.getButtonHeight(),
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _generateFormLink,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  disabledBackgroundColor: const Color(0xFF93C5FD),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                icon: _isGenerating
                    ? SizedBox(
                  width: responsive.getIconSize(18),
                  height: responsive.getIconSize(18),
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                    AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Icon(
                  Icons.link,
                  size: responsive.getIconSize(18),
                ),
                label: Text(
                  _isGenerating ? 'Generating...' : 'Generate Form Link',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(15),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
