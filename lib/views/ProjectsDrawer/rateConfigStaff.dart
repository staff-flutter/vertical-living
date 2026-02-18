import 'package:flutter/material.dart';
import 'package:vertical_living/utils/toast_helper.dart';

import '../../services/staff/Staff_rate_Config_Apis.dart';

const allowedRoles = {'owner', 'staff', 'CTO'};

class LabourRateConfigPage extends StatefulWidget {
  final String organizationId;
  final String userRole;
  const LabourRateConfigPage({Key? key, required this.organizationId, required this.userRole}) : super(key: key);

  @override
  State<LabourRateConfigPage> createState() => _LabourRateConfigPageState();
}

class _LabourRateConfigPageState extends State<LabourRateConfigPage> {
  int? editIndex;
  Map<String, TextEditingController>? editControllers;
  List<dynamic> items = [];
  bool loading = true;
  bool showTable = false;
  List<Map<String, TextEditingController>> newRows = [];

  @override
  void initState() {
    super.initState();
    if (_canAccess) _getItems();
  }

  bool get _canAccess => allowedRoles.contains(widget.userRole);

  Future<void> _getItems() async {
    setState(() => loading = true);
    final result = await LabourRateConfigService.getItems(widget.organizationId);
    setState(() {
      items = result;
      loading = false;
      showTable = result.isNotEmpty;
    });
  }

  void _addNewRow() {
    setState(() {
      newRows.add({
        "Category": TextEditingController(),
        "Rs": TextEditingController(),
        "notes": TextEditingController(),
      });
    });
  }

  void _removeNewRow(int index) {
    setState(() {
      newRows.removeAt(index);
    });
  }

  Future<void> _handleDelete(String id) async {
    await LabourRateConfigService.deleteItem(id);
    await _getItems();
  }

  Future<void> _saveItems() async {
    if (newRows.isEmpty) return;
    final List<Map<String, dynamic>> postData = newRows.map((row) {
      return {
        "Category": row["Category"]?.text,
        "Rs": int.tryParse(row["Rs"]?.text ?? '') ?? 0,
        "notes": row["notes"]?.text,
      };
    }).toList();
    await LabourRateConfigService.createItems(
      organizationId: widget.organizationId,
      items: postData,
    );
    setState(() => newRows.clear());
    await _getItems();
  }

  @override
  Widget build(BuildContext context) {
    if (!_canAccess) {
      return SafeArea(
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            title: Text("Labour Rate Configuration", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: Center(
            child: Text(
              "Access denied.\nOnly Owner, Staff, or CTO can view this page.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }

    final isWide = MediaQuery.of(context).size.width > 720;

    return SafeArea(
      child: Scaffold(
        backgroundColor: Color(0xFFF6F9FB),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.category, color: Color(0xFF2563EB)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Labour Rate Configuration',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        body: loading
            ? Center(child: CircularProgressIndicator())
            : (items.isEmpty && !showTable)
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_2_rounded, color: Color(0xFF8EA6F2), size: 67),
              SizedBox(height: 17),
              Text(
                "No Labour Rate Configuration Found",
                style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: isWide ? 19 : 16),
              ),
              SizedBox(height: 9),
              Text(
                "Looks like there are no Labour Rate Configuration yet for this organization.",
                style: TextStyle(color: Colors.black45, fontSize: isWide ? 16 : 13),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    showTable = true;
                  });
                  if (items.isEmpty && newRows.isEmpty) _addNewRow();
                },
                child: Text("Create New Category"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  padding: EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                  textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        )
            : Padding(
          padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 6.0),
                child: Text(
                  "Manage your labour's charges here\n* Enter the rupees per head (Every field will be added for single labour cost)",
                  style: TextStyle(color: Color(0xFF5A6985), fontSize: 13),
                ),
              ),
              SizedBox(height: isWide ? 18 : 10),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: isWide ? 18 : 4, vertical: isWide ? 19 : 8),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: Wrap(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _addNewRow,
                              icon: Icon(Icons.add, size: 18),
                              label: Text("Add Row"),
                              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            ),
                            SizedBox(width: 13),
                            ElevatedButton.icon(
                              onPressed: _saveItems,
                              icon: Icon(Icons.save, size: 19),
                              label: Text("Save Items"),
                              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: isWide ? 28 : 10,
                          headingRowColor: MaterialStateProperty.all(Color(0xFFEFF6FF)),
                          columns: [
                            DataColumn(label: Text("S.NO", style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text("CATEGORY", style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text("RS", style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text("NOTES", style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text("ACTIONS", style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          rows: [
                            ...List<DataRow>.generate(
                              items.length,
                                  (idx) {
                                final item = items[idx];
                                final isEditing = editIndex == idx;
                                if (isEditing && editControllers == null) {
                                  editControllers = {
                                    "Category": TextEditingController(text: item['data']?['Category']?.toString() ?? ""),
                                    "Rs": TextEditingController(text: item['data']?['Rs']?.toString() ?? ""),
                                    "notes": TextEditingController(text: item['data']?['notes']?.toString() ?? ""),
                                  };
                                }
                                return DataRow(
                                  color: MaterialStateProperty.resolveWith<Color?>(
                                        (Set<MaterialState> states) {
                                      return idx.isEven ? Colors.white : Color(0xFFF9FAFB);
                                    },
                                  ),
                                  cells: [
                                    DataCell(Text("${idx + 1}")),
                                    DataCell(
                                      isEditing
                                          ? TextFormField(controller: editControllers!["Category"]!)
                                          : Text(item['data']?['Category']?.toString() ?? ""),
                                    ),
                                    DataCell(
                                      isEditing
                                          ? TextFormField(
                                        controller: editControllers!["Rs"]!,
                                        keyboardType: TextInputType.number,
                                      )
                                          : Text(item['data']?['Rs']?.toString() ?? ""),
                                    ),
                                    DataCell(
                                      isEditing
                                          ? TextFormField(controller: editControllers!["notes"]!)
                                          : Text(item['data']?['notes']?.toString() ?? ""),
                                    ),
                                    DataCell(
                                      Row(
                                        children: [
                                          if (!isEditing) ...[
                                            IconButton(
                                              icon: Icon(Icons.edit, color: Color(0xFF2563EB)),
                                              tooltip: "Edit",
                                              onPressed: () {
                                                setState(() {
                                                  // editIndex = idx;
                                                  // editControllers = {
                                                  //   "Category": TextEditingController(text: item['data']?['Category']?.toString() ?? ""),
                                                  //   "Rs": TextEditingController(text: item['data']?['Rs']?.toString() ?? ""),
                                                  //   "notes": TextEditingController(text: item['data']?['notes']?.toString() ?? ""),
                                                  // };

                                                  ToastHelper.showSuccess('Will Update Soon');
                                                });
                                              },
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.delete, size: 18, color: Color(0xFFDC2626)),
                                              tooltip: "Delete",
                                              onPressed: () => _handleDelete(item['_id']),
                                            ),
                                          ] else ...[
                                            IconButton(
                                              icon: Icon(Icons.save, color: Colors.green),
                                              tooltip: "Save",
                                              onPressed: () async {
                                                // final updates = {
                                                //   "Category": editControllers!["Category"]!.text,
                                                //   "Rs": int.tryParse(editControllers!["Rs"]!.text) ?? 0,
                                                //   "notes": editControllers!["notes"]!.text,
                                                // };
                                                // await LabourRateConfigService.updateItem(item['_id'], updates);
                                                // setState(() {
                                                //   editIndex = null;
                                                //   editControllers = null;
                                                // });
                                                // await _getItems();
                                                ToastHelper.showSuccess('Will Update Soon');
                                              },
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.cancel, color: Color(0xFFDC2626)),
                                              tooltip: "Cancel Edit",
                                              onPressed: () {
                                                setState(() {
                                                  editIndex = null;
                                                  editControllers = null;

                                                });
                                              },
                                            ),
                                          ]
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            ...List<DataRow>.generate(
                              newRows.length,
                                  (nidx) => DataRow(
                                color: MaterialStateProperty.all(Color(0xFFF3FCFE)),
                                cells: [
                                  DataCell(Text("${items.length + nidx + 1}")),
                                  DataCell(
                                    TextFormField(
                                      controller: newRows[nidx]["Category"],
                                      decoration: InputDecoration(hintText: "Category", border: OutlineInputBorder(), isDense: true),
                                    ),
                                  ),
                                  DataCell(
                                    TextFormField(
                                      controller: newRows[nidx]["Rs"],
                                      decoration: InputDecoration(hintText: "Rs", border: OutlineInputBorder(), isDense: true),
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  DataCell(
                                    TextFormField(
                                      controller: newRows[nidx]["notes"],
                                      decoration: InputDecoration(hintText: "notes", border: OutlineInputBorder(), isDense: true),
                                    ),
                                  ),
                                  DataCell(
                                    IconButton(
                                      icon: Icon(Icons.close, size: 19, color: Color(0xFFDC2626)),
                                      tooltip: "Remove Row",
                                      onPressed: () => _removeNewRow(nidx),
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
            ],
          ),
        )
      )
    );
  }
}
