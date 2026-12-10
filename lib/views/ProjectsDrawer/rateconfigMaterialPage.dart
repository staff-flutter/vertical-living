import 'package:flutter/material.dart';

import '../../services/material/material_rate_config.dart';

const allowedRoles = {'owner', 'staff', 'CTO'};
final materialService = MaterialRateConfigService();

class RateConfigMaterialsPage extends StatefulWidget {
  final String organizationId;
  final String userRole;
  const RateConfigMaterialsPage({
    super.key,
    required this.organizationId,
    required this.userRole,
  });

  @override
  State<RateConfigMaterialsPage> createState() =>
      _RateConfigMaterialsPageState();
}

class _RateConfigMaterialsPageState extends State<RateConfigMaterialsPage> {
  List<dynamic> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (_canAccess) _fetchCategories();
  }

  bool get _canAccess => allowedRoles.contains(widget.userRole);

  Future<void> _fetchCategories() async {
    setState(() => _loading = true);
    _categories = await materialService.getCategories(widget.organizationId);
    setState(() => _loading = false);
  }

  Future<void> _onCreateCategory() async {
    List<Map<String, dynamic>> fields = [];
    final fieldNameController = TextEditingController();
    String selectedType = "text";
    final nameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 40,
          ),
          content: StatefulBuilder(
            builder: (ctx, setDialog) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "Create New Material Category",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    SizedBox(height: 17),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: "Category name (e.g. Plywood)",
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Color(0xFFF6F8FB),
                      ),
                    ),
                    SizedBox(height: 18),
                    Text(
                      "Define Fields",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 6),
                    ...fields.map(
                      (field) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3.5),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text("${field['key']} (${field['type']})"),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: Colors.red,
                              ),
                              tooltip: "Remove this field",
                              onPressed: () {
                                setDialog(() => fields.remove(field));
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: fieldNameController,
                            decoration: InputDecoration(
                              hintText: "Field key (e.g: brand, sqft/rate)",
                              border: OutlineInputBorder(),
                              filled: true,
                              fillColor: Color(0xFFF6F8FB),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        DropdownButton<String>(
                          value: selectedType,
                          items: ['text', 'number']
                              .map(
                                (s) =>
                                    DropdownMenuItem(value: s, child: Text(s)),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setDialog(() => selectedType = v);
                          },
                        ),
                        SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            if (fieldNameController.text.trim().isNotEmpty) {
                              setDialog(() {
                                fields.add({
                                  "key": fieldNameController.text.trim(),
                                  "type": selectedType == "text"
                                      ? "string"
                                      : "number",
                                  "required": false,
                                });
                                fieldNameController.clear();
                              });
                            }
                          },
                          icon: Icon(
                            Icons.add_circle_rounded,
                            color: Color(0xFF2563EB),
                          ),
                          tooltip: "Add Field",
                        ),
                      ],
                    ),
                    SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text("Cancel"),
                        ),
                        SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () async {
                            if (nameController.text.trim().isEmpty ||
                                fields.isEmpty)
                              return;
                            await materialService.createCategory(
                              widget.organizationId,
                              nameController.text.trim(),
                              fields,
                            );
                            Navigator.pop(ctx);
                          },
                          child: Text("Create Category"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF2563EB),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
    _fetchCategories();
  }

  Future<void> _deleteCategory(String categoryId) async {
    await materialService.deleteCategory(categoryId);
    _fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    if (!_canAccess) {
      return SafeArea(
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            title: Text(
              "Rate Configuration Materials",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: Center(
            child: Text(
              "Access denied.\nOnly Owner, Staff, or CTO can view this page.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }
    final isWide = MediaQuery.of(context).size.width > 600;
    return SafeArea(
      child: Scaffold(
        backgroundColor: Color(0xFFF6F8FB),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.category, color: Color(0xFF2563EB)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Rate Configuration Materials',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        body: _loading
            ? Center(child: CircularProgressIndicator())
            : _categories.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.dashboard_customize,
                      size: 64,
                      color: Color(0xFFCBD5E1),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "No categories found",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Click below to get started.",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: _onCreateCategory,
                      icon: Icon(Icons.add_circle_outline),
                      label: Text('Create New Category'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF2563EB),
                        padding: EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                        textStyle: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 48 : 8,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Manage your organization's material categories and configurable fields",
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 34),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Categories",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _onCreateCategory,
                            icon: Icon(
                              Icons.add_circle_outline,
                              color: Colors.white,
                            ),
                            label: Text(
                              'Create New Category',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF2563EB),
                              padding: EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                              textStyle: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      if (isWide) SizedBox(height: 18) else SizedBox(height: 8),

                      Wrap(
                        spacing: 18,
                        runSpacing: 18,
                        children: _categories
                            .map(
                              (cat) => MaterialCategoryCard(
                                category: cat,
                                onDelete: () => _deleteCategory(cat['_id']),
                                onView: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MaterialCategoryItemsPage(
                                      organizationId: widget.organizationId,
                                      category: cat,
                                      materialService: materialService,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class MaterialCategoryCard extends StatelessWidget {
  final dynamic category;
  final VoidCallback onDelete;
  final VoidCallback onView;
  const MaterialCategoryCard({
    super.key,
    required this.category,
    required this.onDelete,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final fields = (category['fields'] as List?) ?? [];
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      child: Container(
        width: 272,
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category['name'] ?? '-',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2563EB),
                fontSize: 18,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Fields: ${fields.isNotEmpty ? fields.map((f) => f['key']).join(', ') : 'None'}",
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.remove_red_eye_rounded,
                    color: Color(0xFF2563EB),
                  ),
                  tooltip: "View",
                  onPressed: onView,
                  splashRadius: 22,
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Color(0xFFDC2626)),
                  tooltip: "Delete",
                  onPressed: onDelete,
                  splashRadius: 22,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MaterialCategoryItemsPage extends StatefulWidget {
  final String organizationId;
  final dynamic category;
  final MaterialRateConfigService materialService;

  const MaterialCategoryItemsPage({
    super.key,
    required this.organizationId,
    required this.category,
    required this.materialService,
  });

  @override
  State<MaterialCategoryItemsPage> createState() =>
      _MaterialCategoryItemsPageState();
}

class _MaterialCategoryItemsPageState extends State<MaterialCategoryItemsPage> {
  List<dynamic> items = [];
  List<Map<String, TextEditingController>> newRows = [];

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    items = await widget.materialService.getCategoryItems(
      widget.category['_id'],
    );
    setState(() {});
  }

  Future<void> _addRowsToCategory() async {
    if (newRows.isEmpty) return;
    final List<Map<String, dynamic>> body = newRows
        .map(
          (map) => {for (var entry in map.entries) entry.key: entry.value.text},
        )
        .toList();
    await widget.materialService.createCategoryItems(
      widget.organizationId,
      widget.category['_id'],
      body,
    );
    setState(() {
      newRows.clear();
    });
    await _fetchItems();
  }

  Future<void> _deleteItem(String itemId) async {
    await widget.materialService.deleteItem(itemId);
    await _fetchItems();
  }

  void _addNewRow() {
    final fields = widget.category['fields'] as List;
    final row = <String, TextEditingController>{};
    for (final f in fields) {
      row[f['key']] = TextEditingController();
    }
    setState(() {
      newRows.add(row);
    });
  }

  void _removeNewRow(int index) {
    setState(() {
      newRows.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fields = widget.category['fields'] as List;
    final isWide = MediaQuery.of(context).size.width > 650;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.category['name'] ?? '',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          leading: BackButton(),
          actions: [
            IconButton(
              icon: Icon(Icons.add, size: 22, color: Color(0xFF2563EB)),
              tooltip: "+ Add Row",
              onPressed: _addNewRow,
            ),
            IconButton(
              icon: Icon(Icons.save, size: 21, color: Color(0xFF2563EB)),
              tooltip: "Save Items",
              onPressed: _addRowsToCategory,
            ),
            SizedBox(width: 13),
          ],
        ),
        body: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 14),
            constraints: BoxConstraints(minWidth: 520, maxWidth: 1100),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 3,
              child: Padding(
                padding: EdgeInsets.all(isWide ? 17 : 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DataTable(
                      headingRowColor: MaterialStateProperty.all(
                        Color(0xFFEFF6FF),
                      ),
                      columns: [
                        DataColumn(
                          label: Text(
                            "S.NO",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...fields.map(
                          (f) => DataColumn(
                            label: Text(
                              f['key'],
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        DataColumn(
                          label: Text(
                            "ACTIONS",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                      rows: [
                        // Existing data
                        ...List<DataRow>.generate(
                          items.length,
                          (i) => DataRow(
                            cells: [
                              DataCell(Text("${i + 1}")),
                              ...fields.map(
                                (f) => DataCell(
                                  Text(
                                    (items[i]['data'][f['key']] ?? '')
                                        .toString(),
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_forever,
                                        color: Color(0xFFDC2626),
                                      ),
                                      tooltip: "Delete",
                                      onPressed: () =>
                                          _deleteItem(items[i]['_id']),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Row entries to add
                        ...List<DataRow>.generate(
                          newRows.length,
                          (nidx) => DataRow(
                            color: MaterialStateProperty.all(Color(0xFFF5FEF7)),
                            cells: [
                              DataCell(Text("")),
                              ...fields.map(
                                (f) => DataCell(
                                  TextFormField(
                                    controller: newRows[nidx][f['key']],
                                    decoration: InputDecoration(
                                      hintText: f['key'],
                                      border: OutlineInputBorder(),
                                      isDense: true,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => _removeNewRow(nidx),
                                      icon: Icon(
                                        Icons.clear,
                                        color: Color(0xFFDC2626),
                                      ),
                                      tooltip: "Remove Row",
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
