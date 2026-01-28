import 'package:flutter/material.dart';
import 'package:nabtatcompany/models/meter.dart';
import 'package:nabtatcompany/providers/meter_provider.dart';
import 'package:provider/provider.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class AddEditMeterScreen extends StatefulWidget {
  final dynamic meter; // غيرت من Meter? إلى dynamic

  const AddEditMeterScreen({Key? key, this.meter}) : super(key: key);

  @override
  _AddEditMeterScreenState createState() => _AddEditMeterScreenState();
}

class _AddEditMeterScreenState extends State<AddEditMeterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _housingIdController = TextEditingController();
  final TextEditingController _buildingIdController = TextEditingController();
  final TextEditingController _billNumberController = TextEditingController();
  final TextEditingController _billAmountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  
  String _selectedStatus = 'مسدد';
  bool _isLoading = false;

  final List<String> _paymentStatuses = ['مسدد', 'غير مسدد', 'مستحق'];

  @override
  void initState() {
    super.initState();
    if (widget.meter != null) {
      // تحقق من نوع البيانات
      if (widget.meter is Map<String, dynamic>) {
        // إذا كانت بيانات من API
        final Map<String, dynamic> data = widget.meter;
        _nameController.text = data['name'] ?? '';
        _serialController.text = data['serial_number'] ?? '';
        _housingIdController.text = (data['housing_id'] ?? '').toString();
        _buildingIdController.text = (data['building_id'] ?? '').toString();
        _billNumberController.text = data['bill_number'] ?? '';
        _billAmountController.text = (data['bill_amount'] ?? '').toString();
        _notesController.text = data['notes'] ?? '';
        _selectedStatus = data['payment_status'] ?? 'مسدد';
      } else {
        // إذا كانت كائن Meter
        _nameController.text = widget.meter.name;
        _serialController.text = widget.meter.serialNumber;
        _housingIdController.text = widget.meter.housingId.toString();
        _buildingIdController.text = widget.meter.buildingId?.toString() ?? '';
        _billNumberController.text = widget.meter.billNumber ?? '';
        _billAmountController.text = widget.meter.billAmount?.toString() ?? '';
        _notesController.text = widget.meter.notes ?? '';
        _selectedStatus = widget.meter.paymentStatus;
      }
    }
  }

  String _getTranslatedStatus(String status) {
    final s = S.current;
    switch (status) {
      case 'مسدد':
        return s.paid;
      case 'غير مسدد':
        return s.unpaid;
      case 'مستحق':
        return s.due;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'مسدد':
        return const Color(0xFF9AA368);
      case 'غير مسدد':
        return Colors.red;
      case 'مستحق':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isEdit = widget.meter != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? s.editMeter : s.addNewMeter,
          style: const TextStyle(color: Color.fromARGB(255, 15, 15, 15)),
        ),
        backgroundColor: const Color(0xFF9AA368),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 2,
      ),
      body: _isLoading 
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF9AA368),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // اسم العداد
                    Text(
                      '${s.meterName} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: s.enterMeterName,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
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
                          return s.pleaseEnter + s.meterName.toLowerCase();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // الرقم التسلسلي
                    Text(
                      '${s.serialNumber} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _serialController,
                      decoration: InputDecoration(
                        hintText: s.enterSerialNumber,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Color(0xFF556B2F)),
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
                          return s.pleaseEnter + s.serialNumber.toLowerCase();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // رقم الوحدة السكنية
                    Text(
                      '${s.housingId} *',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _housingIdController,
                      decoration: InputDecoration(
                        hintText: s.enterHousingId,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Color(0xFF556B2F)),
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
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return s.pleaseEnter + s.housingId.toLowerCase();
                        }
                        if (int.tryParse(value) == null) {
                          return s.invalidNumber;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // رقم المبنى (اختياري)
                    Text(
                      s.buildingId,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _buildingIdController,
                      decoration: InputDecoration(
                        hintText: s.enterBuildingIdOptional,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Color(0xFF556B2F)),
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
                    ),
                    const SizedBox(height: 16),
                    
                    // رقم الفاتورة (اختياري)
                    Text(
                      s.billNumber,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _billNumberController,
                      decoration: InputDecoration(
                        hintText: s.enterBillNumberOptional,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Color(0xFF556B2F)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(color: Colors.black),
                    ),
                    const SizedBox(height: 16),
                    
                    // مبلغ الفاتورة (اختياري)
                    Text(
                      s.billAmount,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _billAmountController,
                      decoration: InputDecoration(
                        hintText: s.enterBillAmountOptional,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Color(0xFF556B2F)),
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
                    ),
                    const SizedBox(height: 16),
                    
                    // حالة الدفع
                    Text(
                      '${s.paymentStatus} *',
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
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Color(0xFF556B2F)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5DC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      dropdownColor: const Color(0xFFF5F5DC),
                      items: _paymentStatuses.map((status) {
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
                          setState(() {
                            _selectedStatus = value;
                          });
                        }
                      },
                      style: const TextStyle(color: Colors.black),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return s.pleaseSelect + s.paymentStatus.toLowerCase();
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // ملاحظات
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
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(color: Color(0xFF556B2F)),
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
                    ),
                    const SizedBox(height: 32),
                    
                    // زر الحفظ
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B8E23),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          elevation: 2,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                isEdit ? s.saveChanges : s.addMeter,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color.fromARGB(255, 22, 22, 22),
                                ),
                              ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _submitForm() async {
    final s = S.of(context);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final provider = Provider.of<MeterProvider>(context, listen: false);
      
      // تحويل البيانات إلى Map
      final meterData = {
        'name': _nameController.text,
        'serial_number': _serialController.text,
        'housing_id': int.parse(_housingIdController.text),
        'building_id': _buildingIdController.text.isNotEmpty
            ? int.parse(_buildingIdController.text)
            : null,
        'bill_number': _billNumberController.text.isNotEmpty
            ? _billNumberController.text
            : null,
        'bill_amount': _billAmountController.text.isNotEmpty
            ? double.parse(_billAmountController.text)
            : null,
        'payment_status': _selectedStatus,
        'notes': _notesController.text.isNotEmpty ? _notesController.text : null,
      };

      if (widget.meter == null) {
        // إضافة جديد
        await provider.addMeter(Meter.fromJson({
          ...meterData,
          'id': 0,
          'payment_status': _selectedStatus,
        }));
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.meterAddedSuccess),
            backgroundColor: const Color(0xFF556B2F),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        );
      } else {
        // تحديث
        final id = widget.meter is Map<String, dynamic> 
            ? widget.meter['id'] ?? 0 
            : widget.meter.id;
            
        await provider.updateMeter(id, Meter.fromJson({
          ...meterData,
          'id': id,
          'payment_status': _selectedStatus,
        }));
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.meterUpdatedSuccess),
            backgroundColor: const Color(0xFF556B2F),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${s.error}: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serialController.dispose();
    _housingIdController.dispose();
    _buildingIdController.dispose();
    _billNumberController.dispose();
    _billAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}