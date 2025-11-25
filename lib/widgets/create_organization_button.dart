import 'package:flutter/material.dart';

class CreateOrganizationButton extends StatefulWidget {
  final Function(BuildContext) onPressed;
  final dynamic responsive;

  const CreateOrganizationButton({
    Key? key,
    required this.onPressed,
    required this.responsive,
  }) : super(key: key);

  @override
  State<CreateOrganizationButton> createState() => _CreateOrganizationButtonState();
}

class _CreateOrganizationButtonState extends State<CreateOrganizationButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final responsive = widget.responsive;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: ElevatedButton(
          onPressed: () => widget.onPressed(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add,
                size: responsive.getIconSize(15),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _isHovering
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                          'Create Organization',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(14),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
