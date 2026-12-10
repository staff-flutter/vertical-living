// design_lab_form_screen.dart
// Combined Create / Edit screen for a Design Lab specification.
// Sections: Basic Details, Reference Media, Design Components,
// Logic/Pros & Cons, Sequence of Operations.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/services/designlabservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/viewmodels/designmodel.dart';

class DesignLabFormScreen extends StatefulWidget {
  final String organizationId;
  final DesignLab? existingDesignLab;

  const DesignLabFormScreen({
    super.key,
    required this.organizationId,
    this.existingDesignLab,
  });

  @override
  State<DesignLabFormScreen> createState() => _DesignLabFormScreenState();
}

class _DesignLabFormScreenState extends State<DesignLabFormScreen> {
  final DesignLabApiService _service = DesignLabApiService();
  late DesignLab _designLab;
  final ImagePicker _picker = ImagePicker();

  // Local pending uploads not yet sent to the server.
  final List<File> _pendingReferenceFiles = [];
  final Map<DesignMaterial, File> _pendingMaterialFiles = {};

  final TextEditingController _designerNameController = TextEditingController();
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _prosController = TextEditingController();
  final TextEditingController _consController = TextEditingController();
  final TextEditingController _mistakesController = TextEditingController();
  final TextEditingController _visualLogicController = TextEditingController();
  final TextEditingController _variationsController = TextEditingController();

  bool _isSaving = false;
  bool get _isEdit => widget.existingDesignLab != null;

  @override
  void initState() {
    super.initState();
    _designLab = widget.existingDesignLab != null
        ? DesignLab.fromJson(
            widget.existingDesignLab!.toJson()
              ..['_id'] = widget.existingDesignLab!.id,
          )
        : DesignLab.empty();

    _designerNameController.text = _designLab.designerName;
    _productNameController.text = _designLab.productName;
    _prosController.text = _designLab.pros;
    _consController.text = _designLab.cons;
    _mistakesController.text = _designLab.mistakes;
    _visualLogicController.text = _designLab.visualLogic;
    _variationsController.text = _designLab.variations;
  }

  @override
  void dispose() {
    _designerNameController.dispose();
    _productNameController.dispose();
    _prosController.dispose();
    _consController.dispose();
    _mistakesController.dispose();
    _visualLogicController.dispose();
    _variationsController.dispose();
    super.dispose();
  }

  // --------------------------------------------------------------------
  // Actions
  // --------------------------------------------------------------------

  Future<void> _pickReferenceImages() async {
    final picked = await _picker.pickMultiImage();
    if (picked.isEmpty) return;
    setState(() {
      _pendingReferenceFiles.addAll(picked.map((x) => File(x.path)));
    });
  }

  void _removeExistingReferenceImage(int index) {
    setState(() => _designLab.referenceImages.removeAt(index));
  }

  void _removePendingReferenceFile(int index) {
    setState(() => _pendingReferenceFiles.removeAt(index));
  }

  Future<void> _pickMaterialImage(DesignMaterial material) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() {
      _pendingMaterialFiles[material] = File(picked.path);
    });
  }

  void _addComponent() {
    setState(() {
      _designLab.components.add(
        DesignComponent(
          componentName: 'New Component',
          materials: [DesignMaterial()],
        ),
      );
    });
  }

  void _removeComponent(int index) {
    setState(() => _designLab.components.removeAt(index));
  }

  void _addMaterial(DesignComponent component) {
    setState(() => component.materials.add(DesignMaterial()));
  }

  void _removeMaterial(DesignComponent component, int index) {
    setState(() {
      final removed = component.materials.removeAt(index);
      _pendingMaterialFiles.remove(removed);
    });
  }

  void _addStep() {
    setState(() {
      final nextNumber = _designLab.sequenceOfOperations.length + 1;
      _designLab.sequenceOfOperations.add(SequenceStep(stepNumber: nextNumber));
    });
  }

  void _removeStep(int index) {
    setState(() {
      _designLab.sequenceOfOperations.removeAt(index);
      for (var i = 0; i < _designLab.sequenceOfOperations.length; i++) {
        _designLab.sequenceOfOperations[i].stepNumber = i + 1;
      }
    });
  }

  Future<void> _save() async {
    _designLab.designerName = _designerNameController.text.trim();
    _designLab.productName = _productNameController.text.trim();
    _designLab.pros = _prosController.text.trim();
    _designLab.cons = _consController.text.trim();
    _designLab.mistakes = _mistakesController.text.trim();
    _designLab.visualLogic = _visualLogicController.text.trim();
    _designLab.variations = _variationsController.text.trim();

    if (_designLab.productName.isEmpty) {
      _showSnack('Product / Design name is required');
      return;
    }

    setState(() => _isSaving = true);

    // Build the `data` JSON + fileMapping/files[] payload expected by
    // the API. Reference-image placeholders map to pending files by
    // list position appended after the existing (already-uploaded) ones.
    final pendingFiles = <DesignLabPendingFile>[];
    final data = _designLab.toJson();

    final referenceImagesJson = List<Map<String, dynamic>>.from(
      data['referenceImages'] as List,
    );
    for (var i = 0; i < _pendingReferenceFiles.length; i++) {
      final placeholder = 'FILE_referenceImages_$i';
      referenceImagesJson.add({'type': 'image', 'placeholder': placeholder});
      pendingFiles.add(
        DesignLabPendingFile(
          placeholder: placeholder,
          file: _pendingReferenceFiles[i],
        ),
      );
    }
    data['referenceImages'] = referenceImagesJson;

    final componentsJson = List<Map<String, dynamic>>.from(
      data['components'] as List,
    );
    for (var ci = 0; ci < _designLab.components.length; ci++) {
      final component = _designLab.components[ci];
      final materialsJson = List<Map<String, dynamic>>.from(
        componentsJson[ci]['materials'] as List,
      );
      for (var mi = 0; mi < component.materials.length; mi++) {
        final material = component.materials[mi];
        final pendingFile = _pendingMaterialFiles[material];
        if (pendingFile != null) {
          final placeholder = 'FILE_component${ci}_material$mi';
          materialsJson[mi]['image'] = {
            'type': 'image',
            'placeholder': placeholder,
          };
          pendingFiles.add(
            DesignLabPendingFile(placeholder: placeholder, file: pendingFile),
          );
        }
      }
      componentsJson[ci]['materials'] = materialsJson;
    }
    data['components'] = componentsJson;

    try {
      await _service.saveDesignLab(
        id: _isEdit ? widget.existingDesignLab!.id : null,
        organizationId: widget.organizationId,
        data: data,
        pendingFiles: pendingFiles,
      );

      if (!mounted) return;
      setState(() => _isSaving = false);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showSnack('Something went wrong. Please try again.');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: AppColors.textPrimary,
      ),
    );
  }

  // --------------------------------------------------------------------
  // Build
  // --------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(r.getHeight(64)),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.accentBlue, AppColors.accentBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _isEdit ? 'Edit Specification' : 'New Specification',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: r.sp(17),
              color: Colors.white,
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: r.getWidth(12)),
              child: Center(
                child: _isSaving
                    ? SizedBox(
                        width: r.getWidth(20),
                        height: r.getWidth(20),
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : TextButton.icon(
                        onPressed: _save,
                        icon: const Icon(
                          Icons.save,
                          color: Colors.white,
                          size: 18,
                        ),
                        label: Text(
                          _isEdit ? 'Save Changes' : 'Create Design',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.getWidth(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionCard(
              r: r,
              title: 'BASIC DETAILS',
              child: _buildBasicDetails(r),
            ),
            SizedBox(height: r.getHeight(14)),
            _sectionCard(
              r: r,
              title: 'REFERENCE MEDIA',
              trailing: _smallButton(
                r: r,
                label: 'Upload',
                icon: Icons.cloud_upload_outlined,
                onTap: _pickReferenceImages,
              ),
              child: _buildReferenceMedia(r),
            ),
            SizedBox(height: r.getHeight(14)),
            _sectionCard(
              r: r,
              title: 'DESIGN COMPONENTS',
              trailing: _smallButton(
                r: r,
                label: 'New Component',
                icon: Icons.add,
                onTap: _addComponent,
              ),
              child: _buildComponents(r),
            ),
            SizedBox(height: r.getHeight(14)),
            _sectionCard(
              r: r,
              title: 'LOGIC, PROS & CONS',
              child: _buildLogicProsCons(r),
            ),
            SizedBox(height: r.getHeight(14)),
            _sectionCard(
              r: r,
              title: 'SEQUENCE OF OPERATIONS',
              trailing: _smallButton(
                r: r,
                label: 'Add Step',
                icon: Icons.add,
                onTap: _addStep,
              ),
              child: _buildSequence(r),
            ),
            SizedBox(height: r.getHeight(24)),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required ResponsiveHelper r,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(r.getWidth(14)),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: r.getWidth(14),
              vertical: r.getHeight(12),
            ),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(r.getWidth(14)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: r.sp(12),
                      letterSpacing: 0.4,
                      color: AppColors.textSecond,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
          Padding(padding: EdgeInsets.all(r.getWidth(14)), child: child),
        ],
      ),
    );
  }

  Widget _smallButton({
    required ResponsiveHelper r,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(r.getWidth(8)),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: r.getWidth(10),
          vertical: r.getHeight(6),
        ),
        decoration: BoxDecoration(
          color: AppColors.accentBlue,
          borderRadius: BorderRadius.circular(r.getWidth(8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: r.getWidth(14), color: Colors.white),
            SizedBox(width: r.getWidth(4)),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(11),
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(ResponsiveHelper r, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.sp(13),
        color: AppColors.textMuted,
      ),
      filled: true,
      fillColor: AppColors.bgItem,
      contentPadding: EdgeInsets.symmetric(
        horizontal: r.getWidth(12),
        vertical: r.getHeight(10),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(r.getWidth(10)),
        borderSide: BorderSide(color: AppColors.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(r.getWidth(10)),
        borderSide: BorderSide(color: AppColors.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(r.getWidth(10)),
        borderSide: BorderSide(color: AppColors.accentBlue),
      ),
    );
  }

  Widget _fieldLabel(ResponsiveHelper r, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.getHeight(6)),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.sp(11),
          fontWeight: FontWeight.w500,
          color: AppColors.textSecond,
        ),
      ),
    );
  }

  // --------------------------------------------------------------------
  // Section: Basic Details
  // --------------------------------------------------------------------
  Widget _buildBasicDetails(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(r, 'Designer Name'),
        TextField(
          controller: _designerNameController,
          style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(13)),
          decoration: _fieldDecoration(r, 'Enter designer name'),
        ),
        SizedBox(height: r.getHeight(12)),
        _fieldLabel(r, 'Design Date'),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _designLab.designDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              setState(() => _designLab.designDate = picked);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: r.getWidth(12),
              vertical: r.getHeight(12),
            ),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(r.getWidth(10)),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: r.getWidth(16),
                  color: AppColors.textMuted,
                ),
                SizedBox(width: r.getWidth(8)),
                Text(
                  '${_designLab.designDate.day.toString().padLeft(2, '0')}-'
                  '${_designLab.designDate.month.toString().padLeft(2, '0')}-'
                  '${_designLab.designDate.year}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(13),
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: r.getHeight(12)),
        _fieldLabel(r, 'Product / Design Name'),
        TextField(
          controller: _productNameController,
          style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(13)),
          decoration: _fieldDecoration(r, 'Enter name...'),
        ),
        SizedBox(height: r.getHeight(12)),
        _fieldLabel(r, 'Space Type'),
        _buildDropdown(
          r: r,
          value: _designLab.spaceType.isEmpty ? null : _designLab.spaceType,
          hint: 'Select...',
          items: DesignLabOptions.spaceTypes,
          onChanged: (v) => setState(() => _designLab.spaceType = v ?? ''),
        ),
        SizedBox(height: r.getHeight(12)),
        _fieldLabel(r, 'Difficulty'),
        _buildDropdown(
          r: r,
          value: _designLab.difficultyLevel,
          hint: 'Select...',
          items: DesignLabOptions.difficultyLevels,
          onChanged: (v) =>
              setState(() => _designLab.difficultyLevel = v ?? 'Intermediate'),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required ResponsiveHelper r,
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.getWidth(12)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(r.getWidth(10)),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(
            hint,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.sp(13),
              color: AppColors.textMuted,
            ),
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    e,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.sp(13),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // --------------------------------------------------------------------
  // Section: Reference Media
  // --------------------------------------------------------------------
  Widget _buildReferenceMedia(ResponsiveHelper r) {
    final existing = _designLab.referenceImages;
    final pending = _pendingReferenceFiles;

    if (existing.isEmpty && pending.isEmpty) {
      return InkWell(
        onTap: _pickReferenceImages,
        child: Container(
          height: r.getHeight(140),
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(r.getWidth(12)),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_outlined,
                size: r.getWidth(32),
                color: AppColors.textMuted,
              ),
              SizedBox(height: r.getHeight(8)),
              Text(
                'CLICK TO ADD IMAGES',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(12),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                ),
              ),
              SizedBox(height: r.getHeight(4)),
              Text(
                'Supported: PNG, JPG, WebP',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(10),
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: r.getWidth(10),
      runSpacing: r.getHeight(10),
      children: [
        for (var i = 0; i < existing.length; i++)
          _mediaThumb(
            r: r,
            child: Image.network(existing[i].url, fit: BoxFit.cover),
            onRemove: () => _removeExistingReferenceImage(i),
          ),
        for (var i = 0; i < pending.length; i++)
          _mediaThumb(
            r: r,
            child: Image.file(pending[i], fit: BoxFit.cover),
            onRemove: () => _removePendingReferenceFile(i),
          ),
        InkWell(
          onTap: _pickReferenceImages,
          child: Container(
            width: r.getWidth(90),
            height: r.getWidth(90),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(r.getWidth(10)),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Icon(Icons.add, color: AppColors.accentBlue),
          ),
        ),
      ],
    );
  }

  Widget _mediaThumb({
    required ResponsiveHelper r,
    required Widget child,
    required VoidCallback onRemove,
  }) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(r.getWidth(10)),
          child: SizedBox(
            width: r.getWidth(90),
            height: r.getWidth(90),
            child: child,
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: InkWell(
            onTap: onRemove,
            child: Container(
              padding: EdgeInsets.all(r.getWidth(3)),
              decoration: const BoxDecoration(
                color: Colors.black87,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: r.getWidth(14),
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------------
  // Section: Design Components
  // --------------------------------------------------------------------
  Widget _buildComponents(ResponsiveHelper r) {
    return Column(
      children: [
        for (var ci = 0; ci < _designLab.components.length; ci++)
          _buildComponentCard(r, _designLab.components[ci], ci),
      ],
    );
  }

  Widget _buildComponentCard(
    ResponsiveHelper r,
    DesignComponent component,
    int ci,
  ) {
    final nameController = TextEditingController(text: component.componentName);

    return Container(
      margin: EdgeInsets.only(bottom: r.getHeight(12)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(r.getWidth(12)),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(r.getWidth(10)),
            child: Row(
              children: [
                Container(
                  width: r.getWidth(22),
                  height: r.getWidth(22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue,
                    borderRadius: BorderRadius.circular(r.getWidth(6)),
                  ),
                  child: Text(
                    '${ci + 1}',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.sp(11),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: r.getWidth(10)),
                Expanded(
                  child: TextField(
                    controller: nameController,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.sp(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    onChanged: (v) => component.componentName = v,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    size: r.getWidth(20),
                    color: AppColors.textMuted,
                  ),
                  onPressed: () => _removeComponent(ci),
                ),
              ],
            ),
          ),
          for (var mi = 0; mi < component.materials.length; mi++)
            _buildMaterialTile(r, component, component.materials[mi], mi),
          Padding(
            padding: EdgeInsets.fromLTRB(
              r.getWidth(10),
              0,
              r.getWidth(10),
              r.getHeight(10),
            ),
            child: TextButton.icon(
              onPressed: () => _addMaterial(component),
              icon: Icon(
                Icons.add,
                size: r.getWidth(16),
                color: AppColors.accentBlue,
              ),
              label: Text(
                'Add Material',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(12),
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialTile(
    ResponsiveHelper r,
    DesignComponent component,
    DesignMaterial material,
    int mi,
  ) {
    final nameController = TextEditingController(text: material.materialName);
    final vendorController = TextEditingController(text: material.vendorName);
    final rateController = TextEditingController(
      text: material.rate?.toString() ?? '',
    );
    final labourController = TextEditingController(
      text: material.labourCost?.toString() ?? '',
    );
    final specsController = TextEditingController(text: material.specsNotes);

    final pendingFile = _pendingMaterialFiles[material];

    return Container(
      margin: EdgeInsets.fromLTRB(
        r.getWidth(10),
        0,
        r.getWidth(10),
        r.getHeight(10),
      ),
      padding: EdgeInsets.all(r.getWidth(10)),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(r.getWidth(10)),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => _pickMaterialImage(material),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(r.getWidth(8)),
                  child: Container(
                    width: r.getWidth(56),
                    height: r.getWidth(56),
                    color: AppColors.bgItem,
                    child: pendingFile != null
                        ? Image.file(pendingFile, fit: BoxFit.cover)
                        : (material.image != null
                              ? Image.network(
                                  material.image!.url,
                                  fit: BoxFit.cover,
                                )
                              : Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: AppColors.textMuted,
                                  size: r.getWidth(22),
                                )),
                  ),
                ),
              ),
              SizedBox(width: r.getWidth(10)),
              Expanded(
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.sp(13),
                      ),
                      onChanged: (v) => material.materialName = v,
                      decoration: _fieldDecoration(r, 'Material name'),
                    ),
                    SizedBox(height: r.getHeight(8)),
                    TextField(
                      controller: vendorController,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.sp(13),
                      ),
                      onChanged: (v) => material.vendorName = v,
                      decoration: _fieldDecoration(r, 'Vendor'),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  size: r.getWidth(18),
                  color: AppColors.textMuted,
                ),
                onPressed: () => _removeMaterial(component, mi),
              ),
            ],
          ),
          SizedBox(height: r.getHeight(8)),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: rateController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(13)),
                  onChanged: (v) => material.rate = double.tryParse(v),
                  decoration: _fieldDecoration(r, 'Rate'),
                ),
              ),
              SizedBox(width: r.getWidth(8)),
              Expanded(
                child: _buildDropdown(
                  r: r,
                  value: material.unit,
                  hint: 'Unit',
                  items: DesignLabOptions.units,
                  onChanged: (v) => setState(() => material.unit = v ?? 'Nos'),
                ),
              ),
              SizedBox(width: r.getWidth(8)),
              Expanded(
                child: TextField(
                  controller: labourController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(13)),
                  onChanged: (v) => material.labourCost = double.tryParse(v),
                  decoration: _fieldDecoration(r, 'Labour'),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getHeight(8)),
          TextField(
            controller: specsController,
            style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(13)),
            onChanged: (v) => material.specsNotes = v,
            decoration: _fieldDecoration(r, 'Specs / Notes'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------
  // Section: Logic, Pros & Cons
  // --------------------------------------------------------------------
  Widget _buildLogicProsCons(ResponsiveHelper r) {
    Widget textArea(String label, TextEditingController controller) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(r, label),
          TextField(
            controller: controller,
            maxLines: 4,
            style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(13)),
            decoration: _fieldDecoration(r, ''),
          ),
        ],
      );
    }

    return Column(
      children: [
        textArea('Pros', _prosController),
        SizedBox(height: r.getHeight(12)),
        textArea('Mistakes to Avoid', _mistakesController),
        SizedBox(height: r.getHeight(12)),
        textArea('Cons', _consController),
        SizedBox(height: r.getHeight(12)),
        textArea('Visual Logic', _visualLogicController),
        SizedBox(height: r.getHeight(12)),
        textArea('Variations', _variationsController),
      ],
    );
  }

  // --------------------------------------------------------------------
  // Section: Sequence of Operations
  // --------------------------------------------------------------------
  Widget _buildSequence(ResponsiveHelper r) {
    return Column(
      children: [
        for (var i = 0; i < _designLab.sequenceOfOperations.length; i++)
          _buildStepTile(r, _designLab.sequenceOfOperations[i], i),
      ],
    );
  }

  Widget _buildStepTile(ResponsiveHelper r, SequenceStep step, int index) {
    final controller = TextEditingController(text: step.description);

    return Container(
      margin: EdgeInsets.only(bottom: r.getHeight(10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: r.getWidth(26),
            height: r.getWidth(26),
            margin: EdgeInsets.only(top: r.getHeight(4)),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Text(
              '${step.stepNumber}',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(12),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          SizedBox(width: r.getWidth(10)),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: 2,
              style: TextStyle(fontFamily: 'Poppins', fontSize: r.sp(13)),
              onChanged: (v) => step.description = v,
              decoration: _fieldDecoration(r, 'Describe step...'),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              size: r.getWidth(18),
              color: AppColors.textMuted,
            ),
            onPressed: () => _removeStep(index),
          ),
        ],
      ),
    );
  }
}
