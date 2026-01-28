import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:nabtatcompany/models/generator.dart';
import 'package:nabtatcompany/services/generator_service.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class AddGeneratorScreen extends StatefulWidget {
  final Generator? generator;

  const AddGeneratorScreen({super.key, this.generator});

  @override
  State<AddGeneratorScreen> createState() => _AddGeneratorScreenState();
}

class _AddGeneratorScreenState extends State<AddGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  late GeneratorService _service;
  
  final TextEditingController _supplierNameController = TextEditingController();
  final TextEditingController _generatorNameController = TextEditingController();
  final TextEditingController _powerCapacityController = TextEditingController();
  final TextEditingController _monthlyRentController = TextEditingController();
  final TextEditingController _yearlyTotalController = TextEditingController();
  final TextEditingController _dieselConsumptionController = TextEditingController();
  final TextEditingController _monthlyDieselCostController = TextEditingController();
  final TextEditingController _buildingIdController = TextEditingController();
  final TextEditingController _housingIdController = TextEditingController();
  final TextEditingController _maintenanceIntervalController = TextEditingController();
  final TextEditingController _operatingHoursController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  String _selectedStatus = 'Working';
  DateTime? _installationDate;
  DateTime? _nextMaintenanceDate;
  
  List<String> _selectedFiles = [];
  List<String> _existingFiles = [];
  List<String> _filesToDelete = [];
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _service = GeneratorService();
    
    if (widget.generator != null) {
      final generator = widget.generator!;
      _supplierNameController.text = generator.supplierName;
      _generatorNameController.text = generator.generatorName;
      _powerCapacityController.text = generator.powerCapacity;
      _monthlyRentController.text = generator.monthlyRent.toString();
      _yearlyTotalController.text = generator.yearlyTotal?.toString() ?? '';
      _selectedStatus = generator.status;
      _dieselConsumptionController.text = generator.dieselConsumptionLitersPerHour?.toString() ?? '';
      _monthlyDieselCostController.text = generator.monthlyDieselCost?.toString() ?? '';
      _buildingIdController.text = generator.buildingId?.toString() ?? '';
      _housingIdController.text = generator.housingId?.toString() ?? '';
      _installationDate = generator.installationDate;
      _nextMaintenanceDate = generator.nextMaintenanceDate;
      _maintenanceIntervalController.text = generator.maintenanceIntervalDays?.toString() ?? '90';
      _operatingHoursController.text = generator.operatingHours.toString();
      _notesController.text = generator.notes ?? '';
      
      if (generator.attachments != null) {
        _existingFiles = List.from(generator.attachments!);
      }
    }
  }

  Future<void> _pickFiles() async {
    final s = S.of(context);
    try {
      final List<XFile>? files = await _imagePicker.pickMultiImage(
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      
      if (files != null) {
        for (var file in files) {
          _selectedFiles.add(file.path);
        }
        setState(() {});
      }
    } catch (e) {
      _showErrorSnackBar('${s.errorSelectingFiles}: $e');
    }
  }

  void _removeFile(int index, bool isExisting) {
    if (isExisting) {
      final fileName = _existingFiles[index];
      _filesToDelete.add(fileName);
      _existingFiles.removeAt(index);
    } else {
      _selectedFiles.removeAt(index);
    }
    setState(() {});
  }

  Future<void> _selectDate(BuildContext context, bool isInstallation) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isInstallation ? 
          (_installationDate ?? DateTime.now()) : 
          (_nextMaintenanceDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('en', 'US'),
    );
    
    if (picked != null) {
      setState(() {
        if (isInstallation) {
          _installationDate = picked;
        } else {
          _nextMaintenanceDate = picked;
        }
      });
    }
  }

  String _getTranslatedStatus(String status) {
    final s = S.of(context);
    switch (status) {
      case 'Working':
        return s.workingStatus;
      case 'Broken':
        return s.brokenStatus;
      case 'Under Maintenance':
        return s.underMaintenanceStatus;
      case 'Stopped':
        return s.stoppedStatus;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Working':
        return const Color(0xFF9AA368);
      case 'Broken':
        return Colors.red;
      case 'Under Maintenance':
        return Colors.orange;
      case 'Stopped':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Future<void> _submitForm() async {
    final s = S.of(context);
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      try {
        final monthlyRent = double.tryParse(_monthlyRentController.text);
        final yearlyTotal = _yearlyTotalController.text.isNotEmpty ? 
            double.tryParse(_yearlyTotalController.text) : null;
        final dieselConsumption = _dieselConsumptionController.text.isNotEmpty ? 
            int.tryParse(_dieselConsumptionController.text) : null;
        final monthlyDieselCost = _monthlyDieselCostController.text.isNotEmpty ? 
            double.tryParse(_monthlyDieselCostController.text) : null;
        
        final int? buildingId = _buildingIdController.text.isNotEmpty 
            ? int.tryParse(_buildingIdController.text)
            : null;
        
        final int? housingId = _housingIdController.text.isNotEmpty 
            ? int.tryParse(_housingIdController.text)
            : null;
        
        final maintenanceInterval = _maintenanceIntervalController.text.isNotEmpty ? 
            int.tryParse(_maintenanceIntervalController.text) : null;
        final operatingHours = int.tryParse(_operatingHoursController.text) ?? 0;
        
        if (monthlyRent == null) {
          throw Exception(s.invalidMonthlyRent);
        }
        
        final generator = Generator(
          id: widget.generator?.id,
          supplierName: _supplierNameController.text,
          generatorName: _generatorNameController.text,
          powerCapacity: _powerCapacityController.text,
          monthlyRent: monthlyRent,
          yearlyTotal: yearlyTotal,
          status: _selectedStatus,
          dieselConsumptionLitersPerHour: dieselConsumption,
          monthlyDieselCost: monthlyDieselCost,
          buildingId: buildingId,
          housingId: housingId,
          installationDate: _installationDate,
          nextMaintenanceDate: _nextMaintenanceDate,
          maintenanceIntervalDays: maintenanceInterval,
          operatingHours: operatingHours,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
          attachments: _existingFiles,
        );

        if (widget.generator == null || widget.generator!.id == null) {
          await _service.createGenerator(
            generator,
            filePaths: _selectedFiles,
          );
          _showSuccessSnackBar(s.generatorCreatedSuccess);
        } else {
          await _service.updateGenerator(
            widget.generator!.id!,
            generator,
            newFilePaths: _selectedFiles,
            filesToDelete: _filesToDelete.isNotEmpty ? _filesToDelete : null,
          );
          _showSuccessSnackBar(s.generatorUpdatedSuccess);
        }
        
        Navigator.pop(context, true);
      } catch (e) {
        _showErrorSnackBar('${s.error}: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF9AA368),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return S.current.selectDate;
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isEdit = widget.generator != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? s.editGenerator : s.addNewGenerator,
          style: const TextStyle(color: Color.fromARGB(255, 12, 12, 12)),
        ),
        backgroundColor: const Color(0xFF9AA368),
        iconTheme: const IconThemeData(color: Color.fromARGB(255, 22, 22, 22)),
        elevation: 2,
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF9AA368)),
                  const SizedBox(height: 16),
                  Text(
                    isEdit ? s.updatingGenerator : s.creatingGenerator,
                    style: const TextStyle(color: Colors.black),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Supplier Name
                    Text(
                      '${s.supplierName} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _supplierNameController,
                      decoration: InputDecoration(
                        hintText: s.enterSupplierName,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF9AA368)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return s.pleaseEnter + s.supplierName.toLowerCase();
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Generator Name
                    Text(
                      '${s.generatorName} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _generatorNameController,
                      decoration: InputDecoration(
                        hintText: s.enterGeneratorName,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF9AA368)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return s.pleaseEnter + s.generatorName.toLowerCase();
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Power Capacity
                    Text(
                      '${s.powerCapacity} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _powerCapacityController,
                      decoration: InputDecoration(
                        hintText: s.enterPowerCapacityExample,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF9AA368)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return s.pleaseEnter + s.powerCapacity.toLowerCase();
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Monthly Rent
                    Text(
                      '${s.monthlyRent} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _monthlyRentController,
                      decoration: InputDecoration(
                        hintText: s.enterMonthlyRent,
                        hintStyle: const TextStyle(color: Colors.black54),
                        prefixText: '\$',
                        suffixText: s.sar,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF9AA368)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return s.pleaseEnter + s.monthlyRent.toLowerCase();
                        }
                        final rent = double.tryParse(value);
                        if (rent == null || rent <= 0) {
                          return s.enterValidAmount;
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Status
                    Text(
                      '${s.status} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF9AA368)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      dropdownColor: const Color(0xFFF5F5DC),
                      items: [
                        'Working',
                        'Broken',
                        'Under Maintenance',
                        'Stopped',
                      ].map((status) {
                        final statusColor = _getStatusColor(status);
                        final statusText = _getTranslatedStatus(status);
                        
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                statusText,
                                style: const TextStyle(color: Colors.black),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedStatus = value);
                        }
                      },
                      style: const TextStyle(color: Colors.black),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return s.pleaseSelect + s.status.toLowerCase();
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Dates Row
                    Text(
                      s.dates,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5DC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _installationDate != null 
                                      ? const Color(0xFF9AA368) 
                                      : Colors.grey,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _installationDate != null
                                        ? _formatDate(_installationDate)
                                        : s.selectDate,
                                    style: TextStyle(
                                      color: _installationDate != null 
                                          ? Colors.black 
                                          : Colors.black54,
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_today,
                                    color: _installationDate != null 
                                        ? const Color(0xFF9AA368) 
                                        : Colors.grey,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5DC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _nextMaintenanceDate != null 
                                      ? const Color(0xFF9AA368) 
                                      : Colors.grey,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _nextMaintenanceDate != null
                                        ? _formatDate(_nextMaintenanceDate)
                                        : s.selectDate,
                                    style: TextStyle(
                                      color: _nextMaintenanceDate != null 
                                          ? Colors.black 
                                          : Colors.black54,
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_today,
                                    color: _nextMaintenanceDate != null 
                                        ? const Color(0xFF9AA368) 
                                        : Colors.grey,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Diesel Consumption and Cost
                    Text(
                      s.dieselInformation,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dieselConsumptionController,
                            decoration: InputDecoration(
                              hintText: s.enterDieselConsumption,
                              hintStyle: const TextStyle(color: Colors.black54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF9AA368)),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F5DC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            style: const TextStyle(color: Colors.black),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _monthlyDieselCostController,
                            decoration: InputDecoration(
                              hintText: s.enterMonthlyDieselCost,
                              hintStyle: const TextStyle(color: Colors.black54),
                              prefixText: '\$',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF9AA368)),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F5DC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            style: const TextStyle(color: Colors.black),
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Building and Housing IDs
                    Text(
                      s.locationInformation,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _buildingIdController,
                            decoration: InputDecoration(
                              hintText: s.enterBuildingIdOptional,
                              hintStyle: const TextStyle(color: Colors.black54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF9AA368)),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F5DC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            style: const TextStyle(color: Colors.black),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _housingIdController,
                            decoration: InputDecoration(
                              hintText: s.enterHousingIdOptional,
                              hintStyle: const TextStyle(color: Colors.black54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF9AA368)),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F5DC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            style: const TextStyle(color: Colors.black),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Maintenance Interval and Operating Hours
                    Text(
                      s.maintenanceInformation,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _maintenanceIntervalController,
                            decoration: InputDecoration(
                              hintText: s.enterMaintenanceInterval,
                              hintStyle: const TextStyle(color: Colors.black54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF9AA368)),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F5DC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            style: const TextStyle(color: Colors.black),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _operatingHoursController,
                            decoration: InputDecoration(
                              hintText: s.enterOperatingHours,
                              hintStyle: const TextStyle(color: Colors.black54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF9AA368)),
                              ),
                              filled: true,
                              fillColor: const Color(0xFFF5F5DC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                            ),
                            style: const TextStyle(color: Colors.black),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Files section
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5DC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.attachedFiles,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.filesUploadHint,
                              style: const TextStyle(color: Colors.black54, fontSize: 12),
                            ),
                            const SizedBox(height: 12),
                            
                            // Show existing files
                            if (_existingFiles.isNotEmpty) ...[
                              Text(
                                s.currentFiles,
                                style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
                              ),
                              const SizedBox(height: 6),
                              ..._existingFiles.asMap().entries.map((entry) {
                                final index = entry.key;
                                final fileName = entry.value;
                                
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  elevation: 1,
                                  child: ListTile(
                                    leading: _getFileIcon(fileName),
                                    title: Text(
                                      fileName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.black),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                      onPressed: () => _removeFile(index, true),
                                      tooltip: s.deleteFile,
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(height: 8),
                            ],
                            
                            // Show new files
                            if (_selectedFiles.isNotEmpty) ...[
                              Text(
                                s.newFiles,
                                style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
                              ),
                              const SizedBox(height: 6),
                              ..._selectedFiles.asMap().entries.map((entry) {
                                final index = entry.key;
                                final filePath = entry.value;
                                final fileName = path.basename(filePath);
                                
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  elevation: 1,
                                  child: ListTile(
                                    leading: _getFileIcon(fileName),
                                    title: Text(
                                      fileName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.black),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                      onPressed: () => _removeFile(index, false),
                                      tooltip: s.deleteFile,
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(height: 8),
                            ],
                            
                            // Add file buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickFiles,
                                    icon: const Icon(Icons.photo, color: Colors.black),
                                    label: Text(s.uploadImages, style: const TextStyle(color: Colors.black)),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFF9AA368)),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickFiles,
                                    icon: const Icon(Icons.attach_file, color: Colors.black),
                                    label: Text(s.uploadFiles, style: const TextStyle(color: Colors.black)),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFF9AA368)),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 8),
                            Text(
                              '${s.numberOfFiles}: ${_existingFiles.length + _selectedFiles.length} ${s.file}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Notes
                    Text(
                      s.notes,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        hintText: s.enterNotesOptional,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: Color(0xFF9AA368)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _submitForm,
                            icon: Icon(
                              isEdit ? Icons.save : Icons.add_circle,
                              color: Colors.white,
                            ),
                            label: Text(
                              isEdit ? s.updateGenerator : s.createGenerator,
                              style: const TextStyle(fontSize: 16, color: Color.fromARGB(255, 8, 8, 8)),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: const Color(0xFF9AA368),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : () => Navigator.pop(context),
                            icon: const Icon(Icons.cancel, color: Colors.black54),
                            label: Text(s.cancel, style: const TextStyle(fontSize: 16, color: Colors.black54)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              side: const BorderSide(color: Colors.grey),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5DC),
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, size: 14, color: Color(0xFF9AA368)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                isEdit ? s.maxFileSizeInfoEdit : s.maxFileSizeInfoCreate,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getFileIcon(String fileName) {
    final ext = path.extension(fileName).toLowerCase();
    
    if (['.jpg', '.jpeg', '.png', '.gif', '.bmp'].contains(ext)) {
      return const Icon(Icons.image, color: Colors.blue, size: 20);
    } else if (['.pdf'].contains(ext)) {
      return const Icon(Icons.picture_as_pdf, color: Colors.red, size: 20);
    } else if (['.doc', '.docx'].contains(ext)) {
      return const Icon(Icons.description, color: Colors.blue, size: 20);
    } else if (['.xls', '.xlsx'].contains(ext)) {
      return const Icon(Icons.table_chart, color: Colors.green, size: 20);
    } else {
      return const Icon(Icons.insert_drive_file, color: Colors.grey, size: 20);
    }
  }

  @override
  void dispose() {
    _supplierNameController.dispose();
    _generatorNameController.dispose();
    _powerCapacityController.dispose();
    _monthlyRentController.dispose();
    _yearlyTotalController.dispose();
    _dieselConsumptionController.dispose();
    _monthlyDieselCostController.dispose();
    _buildingIdController.dispose();
    _housingIdController.dispose();
    _maintenanceIntervalController.dispose();
    _operatingHoursController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}