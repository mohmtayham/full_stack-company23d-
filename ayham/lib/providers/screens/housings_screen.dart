import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:nabtatcompany/models/housing_model.dart';
import 'package:nabtatcompany/services/auth_service.dart';
import 'package:nabtatcompany/services/housing_service.dart';
import 'dart:io';

import 'login_screen.dart';
import 'admin_dashboard.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class HousingsScreen extends StatefulWidget {
  const HousingsScreen({super.key});

  @override
  State<HousingsScreen> createState() => _HousingsScreenState();
}

class _HousingsScreenState extends State<HousingsScreen> {
  List<Housing> _housings = [];
  bool _loading = true;
  String _userName = 'Admin';
  String _filterText = '';
  static const Color primaryColor = Color(0xFF9AA368);

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadHousings();
  }

  Future<void> _loadUserData() async {
    try {
      final name = await AuthService.getUserName();
      setState(() => _userName = name);
    } catch (e) {
      setState(() => _userName = 'Admin');
    }
  }

  Future<void> _loadHousings() async {
    setState(() => _loading = true);
    try {
      final housings = await HousingService.getHousings();
      setState(() {
        _housings = housings;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      _showError(e.toString());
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
        content: Text(message, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.black)),
        backgroundColor: primaryColor,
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

  void _showAddHousingDialog() {
    showDialog(
      context: context,
      builder: (context) => AddHousingDialog(
        onHousingAdded: () {
          _loadHousings();
          _showSuccess(S.of(context).snack_save_success);
        },
      ),
    );
  }

  void _showEditHousingDialog(Housing housing) {
    showDialog(
      context: context,
      builder: (context) => EditHousingDialog(
        housing: housing,
        onHousingUpdated: () {
          _loadHousings();
          _showSuccess(S.of(context).snack_save_success);
        },
      ),
    );
  }

  Future<void> _deleteHousing(int housingId) async {
    final s = S.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          S.of(context).deleteConfirmation,
          style: const TextStyle(color: Colors.black, fontSize: 16),
        ),
        content: Text(
          '${s.deleteConfirmationMessage} ${s.housing.toLowerCase()}؟',
          style: const TextStyle(color: Colors.black, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              s.cancel,
              style: const TextStyle(color: Colors.black),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              s.delete,
              style: const TextStyle(color: primaryColor),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await HousingService.deleteHousing(housingId);
        await _loadHousings();
        _showSuccess('${s.deleteConfirmationMessage} ${s.housing}');
      } catch (e) {
        _showError(e.toString());
      }
    }
  }

  List<Housing> get _filteredHousings {
    if (_filterText.isEmpty) return _housings;
    
    final filter = _filterText.toLowerCase();
    
    return _housings.where((housing) {
      final name = housing.name.toLowerCase();
      final housingNumber = housing.housingNumber?.toLowerCase() ?? '';
      final housingType = housing.housingType.toLowerCase();
      final address = housing.address?.toLowerCase() ?? '';
      
      return name.contains(filter) ||
             housingNumber.contains(filter) ||
             housingType.contains(filter) ||
             address.contains(filter);
    }).toList();
  }

  Color _getHousingTypeColor(String type) {
    switch (type) {
      case 'ملك':
        return Colors.green;
      case 'إيجار':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getHousingTypeIcon(String type) {
    switch (type) {
      case 'ملك':
        return Icons.home;
      case 'إيجار':
        return Icons.business;
      default:
        return Icons.house;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.housingTitle, style: const TextStyle(color: Colors.black)),
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _goBackToDashboard,
          tooltip: s.backToDashboard,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadHousings,
            tooltip: s.refreshList,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: _logout,
            tooltip: s.logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.search}:',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: InputDecoration(
                        hintText: s.searchHint,
                        prefixIcon: const Icon(Icons.search, color: Colors.black),
                        border: const OutlineInputBorder(),
                        suffixIcon: _filterText.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.black),
                                onPressed: () {
                                  setState(() => _filterText = '');
                                },
                              )
                            : null,
                      ),
                      style: const TextStyle(color: Colors.black),
                      onChanged: (value) {
                        setState(() => _filterText = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${s.numberOfHousings}: ${_filteredHousings.length}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF9AA368)))
                : _housings.isEmpty
                    ? _buildEmptyState()
                    : _buildHousingList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddHousingDialog,
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildEmptyState() {
    final s = S.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.home_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            s.noEmployees,
            style: const TextStyle(fontSize: 18, color: Colors.black),
          ),
          const SizedBox(height: 20),
          Text(
            s.pressAddToCreateUser,
            style: const TextStyle(color: Colors.black),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _showAddHousingDialog,
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            child: Text(s.addUser, style: const TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _buildHousingList() {
    return RefreshIndicator(
      onRefresh: _loadHousings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredHousings.length,
        itemBuilder: (context, index) {
          final housing = _filteredHousings[index];
          return _buildHousingCard(housing);
        },
      ),
    );
  }

  Widget _buildHousingCard(Housing housing) {
    final s = S.of(context);
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _showEditHousingDialog(housing),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: _getHousingTypeColor(housing.housingType),
                radius: 25,
                child: Icon(
                  _getHousingTypeIcon(housing.housingType),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      housing.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    
                    if (housing.housingNumber != null)
                      _buildInfoRow('${s.housingNumber}:', housing.housingNumber!),
                    
                    if (housing.address != null)
                      _buildInfoRow('${s.address}:', housing.address!),
                    
                    _buildInfoRow('${s.col_nationality}:', housing.housingType),
                    
                    if (housing.buildingsCount != null)
                      _buildInfoRow('${s.buildingsTitle}:', housing.buildingsCount.toString()),
                    
                    if (housing.roomsCount != null)
                      _buildInfoRow('${s.roomsTitle}:', housing.roomsCount.toString()),
                    
                    if (housing.hasLicense)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Text(
                          s.licensed,
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                          ),
                        ),
                      ),
                    
                    if (housing.rentDue)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Text(
                          s.rentDue,
                          style: TextStyle(
                            color: Colors.orange[700],
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showEditHousingDialog(housing),
                    tooltip: s.action_edit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteHousing(housing.id),
                    tooltip: s.delete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 14, color: Colors.black),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class AddHousingDialog extends StatefulWidget {
  final VoidCallback onHousingAdded;

  const AddHousingDialog({
    super.key,
    required this.onHousingAdded,
  });

  @override
  State<AddHousingDialog> createState() => _AddHousingDialogState();
}

class _AddHousingDialogState extends State<AddHousingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _housingNumberController = TextEditingController();
  final _addressController = TextEditingController();
  final _buildingsCountController = TextEditingController();
  final _roomsCountController = TextEditingController();
  final _housingValueController = TextEditingController();
  final _rentDueDateController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _housingType = 'ملك';
  bool _rentDue = false;
  bool _rentPaid = false;
  bool _isLoading = false;
  File? _licenseFile;
  static const Color primaryColor = Color(0xFF9AA368);

  Future<void> _pickLicenseFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (result != null) {
        setState(() {
          _licenseFile = File(result.files.single.path!);
        });
      }
    } catch (e) {
      print('Error picking license file: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context).errorPickingLicenseFile}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeLicenseFile() {
    setState(() {
      _licenseFile = null;
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await HousingService.addHousing(
          name: _nameController.text,
          housingType: _housingType,
          housingNumber: _housingNumberController.text.isNotEmpty 
              ? _housingNumberController.text 
              : null,
          address: _addressController.text.isNotEmpty 
              ? _addressController.text 
              : null,
          buildingsCount: _buildingsCountController.text.isNotEmpty
              ? int.tryParse(_buildingsCountController.text)
              : null,
          roomsCount: _roomsCountController.text.isNotEmpty
              ? int.tryParse(_roomsCountController.text)
              : null,
          housingLicense: _licenseFile,
          housingValue: _housingValueController.text.isNotEmpty
              ? double.tryParse(_housingValueController.text)
              : null,
          rentDue: _rentDue,
          rentDueDate: _rentDueDateController.text.isNotEmpty
              ? _rentDueDateController.text
              : null,
          rentPaid: _rentPaid,
          notes: _notesController.text.isNotEmpty
              ? _notesController.text
              : null,
        );

        Navigator.pop(context);
        widget.onHousingAdded();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png'].contains(extension)) {
      return const Icon(Icons.image, color: Colors.green);
    } else if (['pdf'].contains(extension)) {
      return const Icon(Icons.picture_as_pdf, color: Colors.red);
    } else {
      return const Icon(Icons.insert_drive_file);
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '${S.of(context).pleaseEnter} $fieldName';
    }
    return null;
  }

  String? _validateNumber(String? value, String fieldName) {
    if (value == null || value.isEmpty) return null;
    if (int.tryParse(value) == null) {
      return '${S.of(context).pleaseEnterValid} $fieldName';
    }
    return null;
  }

  String? _validateDouble(String? value, String fieldName) {
    if (value == null || value.isEmpty) return null;
    if (double.tryParse(value) == null) {
      return '${S.of(context).pleaseEnterValid} $fieldName';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    s.addNewHousing,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
                const SizedBox(height: 20),
                
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: '${s.housingName} *',
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                  validator: (value) => _validateRequired(value, s.housingName),
                ),
                const SizedBox(height: 15),
                
                DropdownButtonFormField<String>(
                  value: _housingType,
                  decoration: InputDecoration(
                    labelText: '${s.housingType} *',
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'ملك',
                      child: Text(s.ownership),
                    ),
                    DropdownMenuItem(
                      value: 'إيجار',
                      child: Text(s.rental),
                    ),
                  ].toList(),
                  onChanged: (value) {
                    setState(() {
                      _housingType = value!;
                    });
                  },
                  validator: (v) => _validateRequired(v, s.housingType),
                ),
                const SizedBox(height: 15),
                
                TextFormField(
                  controller: _housingNumberController,
                  decoration: InputDecoration(
                    labelText: s.housingNumber,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 15),
                
                TextFormField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    labelText: s.address,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 15),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _buildingsCountController,
                        decoration: InputDecoration(
                          labelText: s.buildingsCount,
                          labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: const TextStyle(color: Colors.black),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, s.buildingsCount),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _roomsCountController,
                        decoration: InputDecoration(
                          labelText: s.roomsCount,
                          labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: const TextStyle(color: Colors.black),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, s.roomsCount),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                
                TextFormField(
                  controller: _housingValueController,
                  decoration: InputDecoration(
                    labelText: s.housingValue,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                  keyboardType: TextInputType.number,
                  validator: (value) => _validateDouble(value, s.housingValue),
                ),
                const SizedBox(height: 15),
                
                Card(
                  child: CheckboxListTile(
                    title: Text(s.rentDue, style: const TextStyle(color: Colors.black)),
                    value: _rentDue,
                    onChanged: (value) => setState(() => _rentDue = value ?? false),
                  ),
                ),
                
                if (_rentDue) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _rentDueDateController,
                    decoration: InputDecoration(
                      labelText: s.rentDueDate,
                      labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                      hintText: 'YYYY-MM-DD',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    style: const TextStyle(color: Colors.black),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: CheckboxListTile(
                      title: Text(s.rentPaid, style: const TextStyle(color: Colors.black)),
                      value: _rentPaid,
                      onChanged: (value) => setState(() => _rentPaid = value ?? false),
                    ),
                  ),
                ],
                
                const SizedBox(height: 15),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: s.notes,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                  maxLines: 3,
                ),
                
                const SizedBox(height: 20),
                const Divider(color: Colors.grey),
                const SizedBox(height: 10),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.housingLicense,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    ElevatedButton.icon(
                      onPressed: _pickLicenseFile,
                      icon: const Icon(Icons.attach_file, color: Colors.black),
                      label: Text(s.chooseLicenseFile, style: const TextStyle(color: Colors.black)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 10),
                Text(
                  s.allowedFileTypes,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                
                if (_licenseFile != null) ...[
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      leading: _getFileIcon(_licenseFile!.path.split('/').last),
                      title: Text(
                        _licenseFile!.path.split('/').last,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                        onPressed: _removeLicenseFile,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      s.noLicenseFileChosen,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _isLoading ? null : () => Navigator.pop(context),
                        child: Text(s.cancel, style: const TextStyle(color: Colors.black)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.black),
                              )
                            : Text(s.addHousing, style: const TextStyle(color: Colors.black)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _housingNumberController.dispose();
    _addressController.dispose();
    _buildingsCountController.dispose();
    _roomsCountController.dispose();
    _housingValueController.dispose();
    _rentDueDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

class EditHousingDialog extends StatefulWidget {
  final Housing housing;
  final VoidCallback onHousingUpdated;

  const EditHousingDialog({
    super.key,
    required this.housing,
    required this.onHousingUpdated,
  });

  @override
  State<EditHousingDialog> createState() => _EditHousingDialogState();
}

class _EditHousingDialogState extends State<EditHousingDialog> {
  late final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.housing.name);
  late final _housingNumberController = TextEditingController(
      text: widget.housing.housingNumber ?? '');
  late final _addressController = TextEditingController(
      text: widget.housing.address ?? '');
  late final _buildingsCountController = TextEditingController(
      text: widget.housing.buildingsCount?.toString() ?? '');
  late final _roomsCountController = TextEditingController(
      text: widget.housing.roomsCount?.toString() ?? '');
  late final _housingValueController = TextEditingController(
      text: widget.housing.housingValue?.toString() ?? '');
  late final _rentDueDateController = TextEditingController(
      text: widget.housing.rentDueDate ?? '');
  late final _notesController = TextEditingController(
      text: widget.housing.notes ?? '');
  
  late String _housingType = widget.housing.housingType;
  late bool _rentDue = widget.housing.rentDue;
  late bool _rentPaid = widget.housing.rentPaid;
  bool _isLoading = false;
  
  File? _newLicenseFile;
  bool _deleteExistingLicense = false;
  static const Color primaryColor = Color(0xFF9AA368);

  Future<void> _pickLicenseFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (result != null) {
        setState(() {
          _newLicenseFile = File(result.files.single.path!);
          _deleteExistingLicense = false;
        });
      }
    } catch (e) {
      print('Error picking license file: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context).errorPickingLicenseFile}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeNewLicenseFile() {
    setState(() {
      _newLicenseFile = null;
    });
  }

  void _deleteLicense() {
    setState(() {
      _deleteExistingLicense = true;
      _newLicenseFile = null;
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await HousingService.updateHousing(
          id: widget.housing.id,
          name: _nameController.text,
          housingType: _housingType,
          housingNumber: _housingNumberController.text.isNotEmpty 
              ? _housingNumberController.text 
              : null,
          address: _addressController.text.isNotEmpty 
              ? _addressController.text 
              : null,
          buildingsCount: _buildingsCountController.text.isNotEmpty
              ? int.tryParse(_buildingsCountController.text)
              : null,
          roomsCount: _roomsCountController.text.isNotEmpty
              ? int.tryParse(_roomsCountController.text)
              : null,
          housingLicense: _newLicenseFile,
          housingValue: _housingValueController.text.isNotEmpty
              ? double.tryParse(_housingValueController.text)
              : null,
          rentDue: _rentDue,
          rentDueDate: _rentDueDateController.text.isNotEmpty
              ? _rentDueDateController.text
              : null,
          rentPaid: _rentPaid,
          notes: _notesController.text.isNotEmpty
              ? _notesController.text
              : null,
        );

        Navigator.pop(context);
        widget.onHousingUpdated();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    if (['jpg', 'jpeg', 'png'].contains(extension)) {
      return const Icon(Icons.image, color: Colors.green);
    } else if (['pdf'].contains(extension)) {
      return const Icon(Icons.picture_as_pdf, color: Colors.red);
    } else {
      return const Icon(Icons.insert_drive_file);
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '${S.of(context).pleaseEnter} $fieldName';
    }
    return null;
  }

  String? _validateNumber(String? value, String fieldName) {
    if (value == null || value.isEmpty) return null;
    if (int.tryParse(value) == null) {
      return '${S.of(context).pleaseEnterValid} $fieldName';
    }
    return null;
  }

  String? _validateDouble(String? value, String fieldName) {
    if (value == null || value.isEmpty) return null;
    if (double.tryParse(value) == null) {
      return '${S.of(context).pleaseEnterValid} $fieldName';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final hasExistingLicense = widget.housing.hasLicense;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 450),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    s.editHousing,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
                const SizedBox(height: 20),
                
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: '${s.housingName} *',
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                  validator: (value) => _validateRequired(value, s.housingName),
                ),
                const SizedBox(height: 15),
                
                DropdownButtonFormField<String>(
                  value: _housingType,
                  decoration: InputDecoration(
                    labelText: '${s.housingType} *',
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'ملك',
                      child: Text(s.ownership),
                    ),
                    DropdownMenuItem(
                      value: 'إيجار',
                      child: Text(s.rental),
                    ),
                  ].toList(),
                  onChanged: (value) {
                    setState(() {
                      _housingType = value!;
                    });
                  },
                  validator: (v) => _validateRequired(v, s.housingType),
                ),
                const SizedBox(height: 15),
                
                TextFormField(
                  controller: _housingNumberController,
                  decoration: InputDecoration(
                    labelText: s.housingNumber,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 15),
                
                TextFormField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    labelText: s.address,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 15),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _buildingsCountController,
                        decoration: InputDecoration(
                          labelText: s.buildingsCount,
                          labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: const TextStyle(color: Colors.black),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, s.buildingsCount),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _roomsCountController,
                        decoration: InputDecoration(
                          labelText: s.roomsCount,
                          labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: const TextStyle(color: Colors.black),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, s.roomsCount),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                
                TextFormField(
                  controller: _housingValueController,
                  decoration: InputDecoration(
                    labelText: s.housingValue,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                  keyboardType: TextInputType.number,
                  validator: (value) => _validateDouble(value, s.housingValue),
                ),
                const SizedBox(height: 15),
                
                Card(
                  child: CheckboxListTile(
                    title: Text(s.rentDue, style: const TextStyle(color: Colors.black)),
                    value: _rentDue,
                    onChanged: (value) => setState(() => _rentDue = value ?? false),
                  ),
                ),
                
                if (_rentDue) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _rentDueDateController,
                    decoration: InputDecoration(
                      labelText: s.rentDueDate,
                      labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                      hintText: 'YYYY-MM-DD',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                    style: const TextStyle(color: Colors.black),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: CheckboxListTile(
                      title: Text(s.rentPaid, style: const TextStyle(color: Colors.black)),
                      value: _rentPaid,
                      onChanged: (value) => setState(() => _rentPaid = value ?? false),
                    ),
                  ),
                ],
                
                const SizedBox(height: 15),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: s.notes,
                    labelStyle: const TextStyle(color: Colors.black, fontSize: 14),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  style: const TextStyle(color: Colors.black),
                  maxLines: 3,
                ),
                
                const SizedBox(height: 20),
                const Divider(color: Colors.grey),
                const SizedBox(height: 10),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.housingLicense,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    ElevatedButton.icon(
                      onPressed: _pickLicenseFile,
                      icon: const Icon(Icons.attach_file, color: Colors.black),
                      label: Text(s.chooseNewFile, style: const TextStyle(color: Colors.black)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 10),
                Text(
                  s.allowedFileTypes,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                
                if (hasExistingLicense && !_deleteExistingLicense) ...[
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.description, color: Colors.green),
                      title: Text(
                        s.existingLicense,
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.housing.housingLicenseUrl != null)
                            IconButton(
                              icon: const Icon(Icons.visibility, color: Colors.blue, size: 20),
                              onPressed: () {},
                            ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                            onPressed: _deleteLicense,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                
                if (_newLicenseFile != null) ...[
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      leading: _getFileIcon(_newLicenseFile!.path.split('/').last),
                      title: Text(
                        _newLicenseFile!.path.split('/').last,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                        onPressed: _removeNewLicenseFile,
                      ),
                    ),
                  ),
                ],
                
                if (!hasExistingLicense && _newLicenseFile == null) ...[
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      s.noLicenseCurrently,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _isLoading ? null : () => Navigator.pop(context),
                        child: Text(s.cancel, style: const TextStyle(color: Colors.black)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.black),
                              )
                            : Text(s.saveChanges, style: const TextStyle(color: Colors.black)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _housingNumberController.dispose();
    _addressController.dispose();
    _buildingsCountController.dispose();
    _roomsCountController.dispose();
    _housingValueController.dispose();
    _rentDueDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}