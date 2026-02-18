import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class ImageUploadArea extends StatefulWidget {
  final String title;
  final String hint;
  final bool isPlanned;
  final Function(List<PlatformFile>)? onFilesSelected;

  const ImageUploadArea({
    Key? key,
    required this.title,
    required this.hint,
    this.isPlanned = false,
    this.onFilesSelected,
  }) : super(key: key);

  @override
  State<ImageUploadArea> createState() => _ImageUploadAreaState();
}

class _ImageUploadAreaState extends State<ImageUploadArea> {
  List<PlatformFile> _selectedFiles = [];
  bool _isDragging = false;

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      allowMultiple: true,
    );
    if (result != null) {
      setState(() => _selectedFiles = result.files);
      widget.onFilesSelected?.call(_selectedFiles);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final borderColor = _isDragging ? const Color(0xFF2563EB) : Colors.grey.shade300;
    final height = responsive.getHeight(20);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.bold, color: const Color(0xFF1F2937)),
        ),
        const SizedBox(height: 12),
        DragTarget<PlatformFile>(
          builder: (context, _, __) {
            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: GestureDetector(
                onTap: _pickFiles,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: height,
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(color: borderColor, style: BorderStyle.solid, width: 2),
                    borderRadius: BorderRadius.circular(12),

                    color: Colors.white,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload, size: 48, color: borderColor),
                      const SizedBox(height: 12),
                      Text(widget.hint, style: TextStyle(color: borderColor, fontSize: responsive.getFontSize(14)), textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _pickFiles,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('Browse'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      if (widget.isPlanned) ...[
                        const SizedBox(height: 8),
                        Text('Accepted: JPG, PNG', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
          onWillAccept: (data) => data != null && ['jpg', 'jpeg', 'png'].contains(data.extension?.toLowerCase()),
          onAccept: (data) {
            setState(() {
              _isDragging = false;
              _selectedFiles.add(data);
            });
            widget.onFilesSelected?.call([data]);
          },
          onMove: (_) => setState(() => _isDragging = true),
          onLeave: (_) => setState(() => _isDragging = false),
        ),
        if (_selectedFiles.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Selected Files (${_selectedFiles.length}):', style: const TextStyle(fontWeight: FontWeight.w600)),
          Wrap(
            spacing: 8,
            children: _selectedFiles.map((file) => Chip(
              label: Text(file.name.length > 20 ? '${file.name.substring(0, 20)}...' : file.name),
              backgroundColor: Colors.grey.shade100,
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                setState(() => _selectedFiles.remove(file));
                widget.onFilesSelected?.call(_selectedFiles);
              },
            )).toList(),
          ),
        ],
      ],
    );
  }
}
