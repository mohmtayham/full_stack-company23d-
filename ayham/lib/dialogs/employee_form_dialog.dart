import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nabtatcompany/providers/employee_provider.dart';
import 'package:nabtatcompany/services/api_service.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class EmployeeFormDialog extends StatefulWidget {
  final Map? employee;
  final VoidCallback onSaved;
  final bool isReadOnly;

  const EmployeeFormDialog({
    this.employee,
    required this.onSaved,
    this.isReadOnly = false,
    super.key,
  });

  @override
  State<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, TextEditingController> _controllers;
  late String _selectedGender;
  bool _isSaving = false;
  late Map<String, dynamic> _employeeData;

  final List<String> contractOptions = [
    'Original', 'Rental', 'External'
  ];

  String? _getEmpValue(List<String> candidates) {
    if (_employeeData.isEmpty) return null;
    for (var key in candidates) {
      if (key.contains('.')) {
        final parts = key.split('.');
        dynamic cur = _employeeData;
        for (var p in parts) {
          if (cur is Map && cur.containsKey(p)) {
            cur = cur[p];
          } else {
            cur = null;
            break;
          }
        }
        if (cur != null && cur.toString().isNotEmpty && cur.toString() != "يحتاج لتعبئة") {
          return cur.toString();
        }
      } else {
        final v = _employeeData[key];
        if (v != null && v.toString().isNotEmpty && v.toString() != "يحتاج لتعبئة") {
          return v.toString();
        }
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _employeeData =
        widget.employee != null ? Map<String, dynamic>.from(widget.employee!) : <String, dynamic>{};
    _initializeControllers();

    if (_employeeData.isNotEmpty && _employeeData.keys.length < 8) {
      _fetchFullEmployee();
    }
  }

  Future<void> _fetchFullEmployee() async {
    try {
      final id = _employeeData['id'];
      if (id == null) return;
      final api = ApiService();
      final res = await api.getEmployee(id);

      Map<String, dynamic> full = {};

      if (res.containsKey('employee') && res['employee'] != null) {
        full = Map<String, dynamic>.from(res['employee']);
      } else if (res.containsKey('data') && res['data'] != null) {
        full = Map<String, dynamic>.from(res['data']);
      } else if (res.containsKey('id') || res.containsKey('id_name')) {
        full = Map<String, dynamic>.from(res);
      }

      if (full.isNotEmpty) {
        setState(() {
          _employeeData = full;
          _controllers.values.forEach((c) => c.dispose());
          _initializeControllers();
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch full employee: $e');
    }
  }

  void _initializeControllers() {
    final apiGender = _getEmpValue(['gender', 'sex', 'g']);
    if (apiGender != null) {
      final g = apiGender.toLowerCase();
      if (g == 'ذكر' || g == 'male' || g == 'm') {
        _selectedGender = 'Male';
      } else if (g == 'أنثى' || g == 'female' || g == 'f') {
        _selectedGender = 'Female';
      } else {
        _selectedGender = 'Male';
      }
    } else {
      _selectedGender = 'Male';
    }

    // الحصول على قيمة العقد مع معالجة الحالة الخاصة
    final contractValue = _getEmpValue(['contract_id', 'contract']);
    final safeContractValue = contractOptions.contains(contractValue) 
        ? contractValue 
        : null;

    _controllers = {
      'sn': TextEditingController(text: _getEmpValue(['sn', 'serial_number', 'serial']) ?? ''),
      'id_name': TextEditingController(text: _getEmpValue(['id_name', 'name', 'full_name']) ?? ''),
      'iqamah_number':
          TextEditingController(text: _getEmpValue(['iqamah_number', 'iqama', 'iqama_number']) ?? ''),
      'id_number': TextEditingController(text: _getEmpValue(['id_number', 'national_id', 'nid']) ?? ''),
      'nationality': TextEditingController(text: _getEmpValue(['nationality', 'country']) ?? ''),
      'passport_number': TextEditingController(text: _getEmpValue(['passport_number', 'passport']) ?? ''),
      'job_title': TextEditingController(text: _getEmpValue(['job_title', 'position', 'job']) ?? ''),
      'housing_name': TextEditingController(text: _getEmpValue(['housing.name', 'housing_name', 'housing']) ?? ''),
      'building_id': TextEditingController(text: _getEmpValue(['building_id', 'building']) ?? ''),
      'floor_id': TextEditingController(text: _getEmpValue(['floor_id', 'floor']) ?? ''),
      'room_id': TextEditingController(text: _getEmpValue(['room_id', 'room']) ?? ''),
      'project_name': TextEditingController(text: _getEmpValue(['project_name', 'project']) ?? ''),
      'project_code': TextEditingController(text: _getEmpValue(['project_code']) ?? ''),
      'contract_id': TextEditingController(text: safeContractValue ?? ''),
      'phone_number': TextEditingController(text: _getEmpValue(['phone_number', 'phone', 'mobile']) ?? ''),
      'email': TextEditingController(text: _getEmpValue(['email']) ?? ''),
      'joining_date': TextEditingController(
          text: (_getEmpValue(['joining_date', 'joined_at']) != null)
              ? _getEmpValue(['joining_date', 'joined_at'])!.split(' ')[0]
              : ''),
      'left_date': TextEditingController(
          text: (_getEmpValue(['left_date', 'left_at']) != null)
              ? _getEmpValue(['left_date', 'left_at'])!.split(' ')[0]
              : ''),
      'cases_issues': TextEditingController(text: _getEmpValue(['cases_issues', 'cases', 'issues']) ?? ''),
      'note': TextEditingController(text: _getEmpValue(['note', 'notes']) ?? ''),
    };
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool required = false,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        enabled: !widget.isReadOnly,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: required ? '${label} *' : label,
          labelStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          filled: widget.isReadOnly,
          fillColor: widget.isReadOnly ? Colors.grey[100] : null,
        ),
        validator: required ? (v) => v!.isEmpty ? S.of(context).fieldRequired : null : null,
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownButtonFormField<String>(
        value: _selectedGender,
        onChanged: widget.isReadOnly ? null : (value) => setState(() => _selectedGender = value ?? 'Male'),
        items: [
          DropdownMenuItem(value: 'Male', child: Text(S.of(context).male, style: const TextStyle(color: Colors.black))),
          DropdownMenuItem(value: 'Female', child: Text(S.of(context).female, style: const TextStyle(color: Colors.black))),
        ],
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: S.of(context).gender,
          labelStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          filled: widget.isReadOnly,
          fillColor: widget.isReadOnly ? Colors.grey[100] : null,
        ),
      ),
    );
  }

  Widget _buildDateField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        enabled: !widget.isReadOnly,
        style: const TextStyle(color: Colors.black),
        onTap: widget.isReadOnly ? null : () => _selectDate(controller),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          suffixIcon: widget.isReadOnly ? null : const Icon(Icons.calendar_today, color: Colors.black),
          filled: widget.isReadOnly,
          fillColor: widget.isReadOnly ? Colors.grey[100] : null,
        ),
      ),
    );
  }

  Widget _buildContractDropdown() {
    String? currentValue = _controllers['contract_id']!.text.isNotEmpty 
        ? _controllers['contract_id']!.text 
        : null;
    
    // التأكد من أن القيمة موجودة في الخيارات
    if (currentValue != null && !contractOptions.contains(currentValue)) {
      currentValue = null;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownButtonFormField<String>(
        value: currentValue,
        onChanged: widget.isReadOnly
            ? null
            : (value) => setState(() => _controllers['contract_id']!.text = value ?? ''),
        items: [
          // إضافة عنصر فارغ
          DropdownMenuItem(
            value: null,
            child: Text('Select Contract Type', 
                style: const TextStyle(color: Colors.grey)),
          ),
          ...contractOptions
              .map((e) => DropdownMenuItem(
                    value: e, 
                    child: Text(e, style: const TextStyle(color: Colors.black))
                  ))
              .toList(),
        ],
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: S.of(context).contractId,
          labelStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          filled: widget.isReadOnly,
          fillColor: widget.isReadOnly ? Colors.grey[100] : null,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return S.of(context).fieldRequired;
          }
          return null;
        },
      ),
    );
  }

  Future<void> _selectDate(TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => controller.text = picked.toString().split(' ')[0]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Localizations.localeOf(context).languageCode == 'ar';
    String title = widget.isReadOnly
        ? S.of(context).employeeDetails
        : (widget.employee == null ? S.of(context).addNewEmployee : S.of(context).editEmployee);

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.of(context).personalInfo,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_controllers['id_name']!, S.of(context).fullName, required: true)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_controllers['iqamah_number']!, S.of(context).iqamahNumber, required: true)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildGenderDropdown()),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_controllers['nationality']!, S.of(context).nationality)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_controllers['passport_number']!, S.of(context).passportNumber)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_controllers['phone_number']!, S.of(context).phone)),
                    ],
                  ),
                  _buildTextField(_controllers['email']!, S.of(context).email),
                  const Divider(height: 30),
                  Text(S.of(context).jobDetails,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 10),
                  _buildTextField(_controllers['job_title']!, S.of(context).jobTitle),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_controllers['project_name']!, S.of(context).projectName)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_controllers['project_code']!, S.of(context).projectCode)),
                    ],
                  ),
                  _buildContractDropdown(),
                  Row(
                    children: [
                      Expanded(child: _buildDateField(_controllers['joining_date']!, S.of(context).joiningDate)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildDateField(_controllers['left_date']!, S.of(context).leftDate)),
                    ],
                  ),
                  const Divider(height: 30),
                  Text(S.of(context).housingLocation,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 10),
                  _buildTextField(_controllers['housing_name']!, S.of(context).housingName),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_controllers['building_id']!, S.of(context).buildingId)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_controllers['floor_id']!, S.of(context).floorId)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_controllers['room_id']!, S.of(context).roomId)),
                    ],
                  ),
                  const Divider(height: 30),
                  Text(S.of(context).additionalInfo,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 10),
                  _buildTextField(_controllers['cases_issues']!, S.of(context).casesIssues, maxLines: 3),
                  _buildTextField(_controllers['note']!, S.of(context).notes, maxLines: 3),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.isReadOnly ? S.of(context).close : S.of(context).cancel, style: const TextStyle(color: Colors.black)),
          ),
          if (!widget.isReadOnly)
            ElevatedButton(
              onPressed: _isSaving ? null : _saveEmployee,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, foregroundColor: Colors.black),
              child: _isSaving
                  ? const SizedBox(
                      width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                  : Text(S.of(context).saveEmployee),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controllers.values.forEach((c) => c.dispose());
    super.dispose();
  }

  Future<void> _saveEmployee() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final provider = Provider.of<EmployeeProvider>(context, listen: false);

    String genderForApi = _selectedGender == 'Male' ? 'ذكر' : 'أنثى';

    String? nullIfEmpty(String key) {
      final val = _controllers[key]!.text.trim();
      return val.isEmpty ? null : val;
    }

    // التحقق من أن قيمة العقد صالحة
    String? contractValue = nullIfEmpty('contract_id');
    if (contractValue != null && !contractOptions.contains(contractValue)) {
      contractValue = null;
    }

    final Map<String, dynamic> data = {
      'sn': nullIfEmpty('sn'),
      'id_name': _controllers['id_name']!.text.trim(),
      'iqamah_number': _controllers['iqamah_number']!.text.trim(),
      'id_number': nullIfEmpty('id_number'),
      'nationality': nullIfEmpty('nationality'),
      'passport_number': nullIfEmpty('passport_number'),
      'gender': genderForApi,
      'job_title': nullIfEmpty('job_title'),
      'housing_name': nullIfEmpty('housing_name'),
      'building_id': nullIfEmpty('building_id'),
      'floor_id': nullIfEmpty('floor_id'),
      'room_id': nullIfEmpty('room_id'),
      'project_name': nullIfEmpty('project_name'),
      'project_code': nullIfEmpty('project_code'),
      'contract_id': contractValue,
      'phone_number': nullIfEmpty('phone_number'),
      'email': nullIfEmpty('email'),
      'joining_date': nullIfEmpty('joining_date'),
      'left_date': nullIfEmpty('left_date'),
      'cases_issues': nullIfEmpty('cases_issues'),
      'note': nullIfEmpty('note'),
    };

    try {
      Map<String, dynamic> result;
      if (widget.employee == null) {
        result = await provider.createEmployee(data);
      } else {
        final int id = int.tryParse(widget.employee!['id'].toString()) ?? 0;
        result = await provider.updateEmployee(id, data);
      }

      if (result['success'] == true) {
        widget.onSaved();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? S.of(context).savedSuccessfully), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? S.of(context).failedToSave), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}