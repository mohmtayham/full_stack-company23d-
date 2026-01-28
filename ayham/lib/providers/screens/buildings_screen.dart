// lib/screens/buildings_screen.dart
import 'package:flutter/material.dart';
import 'package:nabtatcompany/models/building_model.dart';
import 'package:nabtatcompany/models/housing_model.dart';
import 'package:nabtatcompany/services/auth_service.dart';
import 'package:nabtatcompany/services/building_service.dart';
import 'package:nabtatcompany/services/housing_service.dart';
import 'package:nabtatcompany/generated/l10n.dart';

import 'login_screen.dart';
import 'admin_dashboard.dart';

class BuildingsScreen extends StatefulWidget {
  const BuildingsScreen({super.key});

  @override
  State<BuildingsScreen> createState() => _BuildingsScreenState();
}

class _BuildingsScreenState extends State<BuildingsScreen> {
  List<Building> _buildings = [];
  List<Housing> _housings = [];
  bool _loading = true;
  String _filterText = '';
  
  // اللون الأخضر الزيتوني المطلوب
  final Color oliveGreen = const Color(0xFF9AA368);

  @override
  void initState() {
    super.initState();
    _loadBuildings();
    _loadHousings();
  }

  Future<void> _loadBuildings() async {
    setState(() => _loading = true);
    try {
      final buildings = await BuildingService.getBuildings();
      setState(() {
        _buildings = buildings;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _showError(e.toString());
    }
  }

  Future<void> _loadHousings() async {
    try {
      final housings = await HousingService.getHousings();
      setState(() {
        _housings = housings;
      });
    } catch (e) {
      print('Failed to load housings: $e');
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: oliveGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _goBackToDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AdminDashboard()),
    );
  }

  void _showAddBuildingDialog() {
    showDialog(
      context: context,
      builder: (context) => AddBuildingDialog(
        oliveGreen: oliveGreen,
        housings: _housings,
        onBuildingAdded: () {
          _loadBuildings();
          _showSuccess(S.of(context).buildingAddedSuccess);
        },
      ),
    );
  }

  void _showEditBuildingDialog(Building building) {
    showDialog(
      context: context,
      builder: (context) => EditBuildingDialog(
        oliveGreen: oliveGreen,
        building: building,
        housings: _housings,
        onBuildingUpdated: () {
          _loadBuildings();
          _showSuccess(S.of(context).buildingUpdatedSuccess);
        },
      ),
    );
  }

  Future<void> _deleteBuilding(int buildingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(S.of(context).deleteBuilding, style: const TextStyle(color: Colors.black)),
        content: Text(S.of(context).confirmDeleteBuilding, style: const TextStyle(color: Colors.black)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.of(context).cancel, style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.of(context).delete, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await BuildingService.deleteBuilding(buildingId);
        await _loadBuildings();
        _showSuccess(S.of(context).buildingDeletedSuccess);
      } catch (e) {
        _showError(e.toString());
      }
    }
  }

  List<Building> get _filteredBuildings {
    if (_filterText.isEmpty) return _buildings;
    final filter = _filterText.toLowerCase();
    return _buildings.where((building) {
      final name = building.name.toLowerCase();
      final housingName = building.housing?.name.toLowerCase() ?? '';
      return name.contains(filter) || housingName.contains(filter);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(S.of(context).manageBuildings, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: oliveGreen,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBackToDashboard,
          tooltip: S.of(context).backToDashboard,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBuildings,
            tooltip: S.of(context).refresh,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: S.of(context).logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            color: oliveGreen,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: TextField(
                  style: const TextStyle(color: Colors.black),
                  decoration: InputDecoration(
                    hintText: S.of(context).searchBuildingsHint,
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: Icon(Icons.search, color: oliveGreen),
                    border: InputBorder.none,
                    suffixIcon: _filterText.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () => setState(() => _filterText = ''),
                          )
                        : null,
                  ),
                  onChanged: (value) => setState(() => _filterText = value),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.format_list_numbered, size: 18, color: oliveGreen),
                const SizedBox(width: 8),
                Text(
                  "${S.of(context).buildingsCountTitle}: ${_filteredBuildings.length}",
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(oliveGreen)))
                : _buildings.isEmpty
                    ? _buildEmptyState()
                    : _buildBuildingList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBuildingDialog,
        backgroundColor: oliveGreen,
        child: const Icon(Icons.add, color: Colors.black, size: 30),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.business_outlined, size: 80, color: oliveGreen.withOpacity(0.5)),
          const SizedBox(height: 20),
          Text(S.of(context).noBuildingsYet, style: const TextStyle(fontSize: 18, color: Colors.black54)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _showAddBuildingDialog,
            style: ElevatedButton.styleFrom(backgroundColor: oliveGreen, foregroundColor: Colors.black),
            child: Text(S.of(context).addFirstBuilding),
          ),
        ],
      ),
    );
  }

  Widget _buildBuildingList() {
    return RefreshIndicator(
      color: oliveGreen,
      onRefresh: _loadBuildings,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _filteredBuildings.length,
        itemBuilder: (context, index) => _buildBuildingCard(_filteredBuildings[index]),
      ),
    );
  }

  Widget _buildBuildingCard(Building building) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: oliveGreen.withOpacity(0.2))),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: oliveGreen.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.business, color: oliveGreen, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    building.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.black),
                  ),
                  const Divider(height: 12),
                  if (building.housing != null)
                    _buildInfoRow(S.of(context).housing, building.housing!.name),
                  _buildInfoRow(S.of(context).floorsCount, building.floorsCount?.toString() ?? '0'),
                  _buildInfoRow(S.of(context).roomsCount, building.roomsCount?.toString() ?? '0'),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditBuildingDialog(building),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteBuilding(building.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text("$label: ", style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
          Text(value, style: const TextStyle(fontSize: 13, color: Colors.black54)),
        ],
      ),
    );
  }
}

class AddBuildingDialog extends StatefulWidget {
  final List<Housing> housings;
  final VoidCallback onBuildingAdded;
  final Color oliveGreen;

  const AddBuildingDialog({super.key, required this.housings, required this.onBuildingAdded, required this.oliveGreen});

  @override
  State<AddBuildingDialog> createState() => _AddBuildingDialogState();
}

class _AddBuildingDialogState extends State<AddBuildingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _floorsCountController = TextEditingController();
  final _roomsCountController = TextEditingController();
  int? _selectedHousingId;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Center(child: Text(S.of(context).addNewBuilding, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  labelText: S.of(context).buildingName,
                  labelStyle: TextStyle(color: widget.oliveGreen),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: widget.oliveGreen)),
                ),
                validator: (value) => (value == null || value.isEmpty) ? S.of(context).required : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<int>(
                value: _selectedHousingId,
                decoration: InputDecoration(
                  labelText: S.of(context).housing,
                  labelStyle: TextStyle(color: widget.oliveGreen),
                ),
                items: widget.housings.map((h) => DropdownMenuItem(value: h.id, child: Text(h.name, style: const TextStyle(color: Colors.black)))).toList(),
                onChanged: (v) => setState(() => _selectedHousingId = v),
                validator: (v) => v == null ? S.of(context).selectHousing : null,
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _floorsCountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: S.of(context).floorsCount, labelStyle: TextStyle(color: widget.oliveGreen)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _roomsCountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: S.of(context).roomsCount, labelStyle: TextStyle(color: widget.oliveGreen)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: widget.oliveGreen),
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : Text(S.of(context).addNewBuilding, style: const TextStyle(color: Colors.black)),
        ),
      ],
    );
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await BuildingService.addBuilding(
          name: _nameController.text,
          housingId: _selectedHousingId!,
          floorsCount: int.tryParse(_floorsCountController.text),
          roomsCount: int.tryParse(_roomsCountController.text),
        );
        Navigator.pop(context);
        widget.onBuildingAdded();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }
}

class EditBuildingDialog extends StatefulWidget {
  final Building building;
  final List<Housing> housings;
  final VoidCallback onBuildingUpdated;
  final Color oliveGreen;

  const EditBuildingDialog({super.key, required this.building, required this.housings, required this.onBuildingUpdated, required this.oliveGreen});

  @override
  State<EditBuildingDialog> createState() => _EditBuildingDialogState();
}

class _EditBuildingDialogState extends State<EditBuildingDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _floorsCountController;
  late TextEditingController _roomsCountController;
  late int? _selectedHousingId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.building.name);
    _floorsCountController = TextEditingController(text: widget.building.floorsCount?.toString() ?? '');
    _roomsCountController = TextEditingController(text: widget.building.roomsCount?.toString() ?? '');
    _selectedHousingId = widget.building.housingId;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Center(child: Text(S.of(context).editBuilding, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(labelText: S.of(context).buildingName, labelStyle: TextStyle(color: widget.oliveGreen)),
                validator: (value) => (value == null || value.isEmpty) ? S.of(context).required : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<int>(
                value: _selectedHousingId,
                items: widget.housings.map((h) => DropdownMenuItem(value: h.id, child: Text(h.name, style: const TextStyle(color: Colors.black)))).toList(),
                onChanged: (v) => setState(() => _selectedHousingId = v),
                decoration: InputDecoration(labelText: S.of(context).housing, labelStyle: TextStyle(color: widget.oliveGreen)),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _floorsCountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: S.of(context).floorsCount, labelStyle: TextStyle(color: widget.oliveGreen)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _roomsCountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: S.of(context).roomsCount, labelStyle: TextStyle(color: widget.oliveGreen)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: widget.oliveGreen),
          onPressed: _isLoading ? null : _submit,
          child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : Text(S.of(context).saveChanges, style: const TextStyle(color: Colors.black)),
        ),
      ],
    );
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await BuildingService.updateBuilding(
          id: widget.building.id,
          name: _nameController.text,
          housingId: _selectedHousingId!,
          floorsCount: int.tryParse(_floorsCountController.text),
          roomsCount: int.tryParse(_roomsCountController.text),
        );
        Navigator.pop(context);
        widget.onBuildingUpdated();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }
}