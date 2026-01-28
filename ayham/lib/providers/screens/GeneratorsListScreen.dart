import 'package:flutter/material.dart';
import 'package:nabtatcompany/models/generator.dart';
import 'package:nabtatcompany/providers/screens/AddGeneratorScreen.dart';
import 'package:nabtatcompany/services/generator_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class GeneratorsListScreen extends StatefulWidget {
  const GeneratorsListScreen({super.key});

  @override
  State<GeneratorsListScreen> createState() => _GeneratorsListScreenState();
}

class _GeneratorsListScreenState extends State<GeneratorsListScreen> {
  late GeneratorService _service;
  List<Generator> _generators = [];
  List<Generator> _filteredGenerators = [];
  bool _isLoading = true;
  String _errorMessage = '';
  
  // استخدام قيم ثابتة للفلترة
  String _selectedStatusFilter = 'all'; // قيم: all, working, broken, under_maintenance, stopped
  String _selectedAdditionalFilter = 'all'; // قيم: all, needs_maintenance, active, with_building, with_housing, no_connection
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _service = GeneratorService();
    _loadGenerators();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // إعادة تطبيق الفلاتر عندما يتغير السياق أو اللغة
    _applyFilters();
  }

  Future<void> _loadGenerators() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    
    try {
      final generators = await _service.getGenerators();
      setState(() {
        _generators = generators;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = '${S.current.errorLoadingGenerators}: $e';
      });
    }
  }

  Future<void> _deleteGenerator(int id) async {
    final s = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.confirmDeleteGenerator),
        content: Text(s.confirmDeleteGeneratorMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel, style: const TextStyle(color: Colors.black)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(s.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _service.deleteGenerator(id);
        setState(() {
          _generators.removeWhere((generator) => generator.id == id);
          _filteredGenerators.removeWhere((generator) => generator.id == id);
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.generatorDeletedSuccess),
            backgroundColor: const Color(0xFF9AA368),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${s.deleteError}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _markForMaintenance(int id) async {
    final s = S.of(context);
    try {
      await _service.markForMaintenance(id);
      await _loadGenerators();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.markedForMaintenance),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${s.error}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _completeMaintenance(int id) async {
    final s = S.of(context);
    try {
      await _service.completeMaintenance(id);
      await _loadGenerators();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.maintenanceCompleted),
          backgroundColor: const Color(0xFF9AA368),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${s.error}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _applyFilters() {
    final s = S.of(context);
    List<Generator> filtered = List.from(_generators);

    // فلترة حسب حالة الجينر
    if (_selectedStatusFilter != 'all') {
      switch (_selectedStatusFilter) {
        case 'working':
          filtered = filtered.where((g) => g.status == 'Working').toList();
          break;
        case 'broken':
          filtered = filtered.where((g) => g.status == 'Broken').toList();
          break;
        case 'under_maintenance':
          filtered = filtered.where((g) => g.status == 'Under Maintenance').toList();
          break;
        case 'stopped':
          filtered = filtered.where((g) => g.status == 'Stopped').toList();
          break;
      }
    }

    // فلترة حسب حالة الصيانة
    if (_selectedAdditionalFilter != 'all') {
      switch (_selectedAdditionalFilter) {
        case 'needs_maintenance':
          filtered = filtered.where((g) => 
              g.nextMaintenanceDate != null && 
              g.nextMaintenanceDate!.isBefore(DateTime.now())).toList();
          break;
        case 'active':
          filtered = filtered.where((g) => 
              g.status == 'Working' || g.status == 'Under Maintenance').toList();
          break;
        case 'with_building':
          filtered = filtered.where((g) => g.buildingId != null).toList();
          break;
        case 'with_housing':
          filtered = filtered.where((g) => g.housingId != null).toList();
          break;
        case 'no_connection':
          filtered = filtered.where((g) => g.buildingId == null && g.housingId == null).toList();
          break;
      }
    }

    // فلترة حسب البحث
    final searchQuery = _searchController.text.trim();
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((generator) {
        return generator.generatorName.toLowerCase().contains(searchQuery.toLowerCase()) ||
               generator.supplierName.toLowerCase().contains(searchQuery.toLowerCase()) ||
               generator.powerCapacity.toLowerCase().contains(searchQuery.toLowerCase()) ||
               (generator.notes ?? '').toLowerCase().contains(searchQuery.toLowerCase()) ||
               (generator.buildingId?.toString() ?? '').contains(searchQuery) ||
               (generator.housingId?.toString() ?? '').contains(searchQuery);
      }).toList();
    }

    setState(() {
      _filteredGenerators = filtered;
    });
  }

  Map<String, dynamic> _calculateStatistics() {
    final total = _generators.length;
    final working = _generators.where((g) => g.status == 'Working').length;
    final broken = _generators.where((g) => g.status == 'Broken').length;
    final underMaintenance = _generators.where((g) => g.status == 'Under Maintenance').length;
    final totalMonthlyCost = _generators.fold(0.0, (sum, g) => sum + (g.totalMonthlyCost ?? g.monthlyRent));
    final needsMaintenance = _generators.where((g) => 
        g.nextMaintenanceDate != null && g.nextMaintenanceDate!.isBefore(DateTime.now())).length;
    
    return {
      'total': total,
      'working': working,
      'broken': broken,
      'under_maintenance': underMaintenance,
      'needs_maintenance': needsMaintenance,
      'total_monthly_cost': totalMonthlyCost,
    };
  }

  void _navigateToAdd() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddGeneratorScreen(),
      ),
    );
    
    if (result == true) {
      await _loadGenerators();
    }
  }

  void _navigateToEdit(Generator generator) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddGeneratorScreen(generator: generator),
      ),
    );
    
    if (result == true) {
      await _loadGenerators();
    }
  }

  Future<void> _downloadFile(String url, String fileName) async {
    final s = S.of(context);
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        throw Exception(s.cannotOpenFile);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${s.errorDownloadingFile}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return S.current.notSet;
    return DateFormat('yyyy-MM-dd').format(date);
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

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Working':
        return Icons.power;
      case 'Broken':
        return Icons.error;
      case 'Under Maintenance':
        return Icons.build;
      case 'Stopped':
        return Icons.power_off;
      default:
        return Icons.question_mark;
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

  // دالة لإنشاء قائمة عناصر Dropdown للفلترة حسب الحالة
  List<DropdownMenuItem<String>> _buildStatusFilterItems() {
    final s = S.of(context);
    return [
      DropdownMenuItem<String>(
        value: 'all',
        child: Text(s.all, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'working',
        child: Text(s.workingStatus, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'broken',
        child: Text(s.brokenStatus, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'under_maintenance',
        child: Text(s.underMaintenanceStatus, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'stopped',
        child: Text(s.stoppedStatus, style: const TextStyle(color: Colors.black)),
      ),
    ];
  }

  // دالة لإنشاء قائمة عناصر Dropdown للفلترة الإضافية
  List<DropdownMenuItem<String>> _buildAdditionalFilterItems() {
    final s = S.of(context);
    return [
      DropdownMenuItem<String>(
        value: 'all',
        child: Text(s.all, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'needs_maintenance',
        child: Text(s.needsMaintenanceFilter, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'active',
        child: Text(s.activeFilter, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'with_building',
        child: Text(s.withBuildingFilter, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'with_housing',
        child: Text(s.withHousingFilter, style: const TextStyle(color: Colors.black)),
      ),
      DropdownMenuItem<String>(
        value: 'no_connection',
        child: Text(s.noBuildingHousingFilter, style: const TextStyle(color: Colors.black)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final stats = _calculateStatistics();
    final format = NumberFormat.decimalPattern();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(s.generatorsTitle, style: const TextStyle(color: Colors.black)),
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: _loadGenerators,
            icon: const Icon(Icons.refresh),
            tooltip: s.refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: const Color(0xFFF5F5DC),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard(s.total, stats['total'].toString(), const Color(0xFF9AA368)),
                _buildStatCard(s.working, stats['working'].toString(), Colors.green),
                _buildStatCard(s.needsMaintenance, stats['needs_maintenance'].toString(), Colors.orange),
                _buildStatCard(s.monthlyCost, '\$${format.format(stats['total_monthly_cost'])}', Colors.purple),
              ],
            ),
          ),
          
          // Filters
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFF5F5DC),
            child: Column(
              children: [
                // Search field
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: s.searchGeneratorsHint,
                    hintStyle: const TextStyle(color: Colors.black54),
                    prefixIcon: const Icon(Icons.search, color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  style: const TextStyle(color: Colors.black),
                  onChanged: (value) => _applyFilters(),
                ),
                
                const SizedBox(height: 10),
                
                // Filter dropdowns
                Row(
                  children: [
                    // Status filter
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedStatusFilter,
                            isExpanded: true,
                            items: _buildStatusFilterItems(),
                            onChanged: (value) {
                              setState(() {
                                _selectedStatusFilter = value!;
                                _applyFilters();
                              });
                            },
                            style: const TextStyle(color: Colors.black),
                            dropdownColor: Colors.white,
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 10),
                    
                    // Additional filter
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedAdditionalFilter,
                            isExpanded: true,
                            items: _buildAdditionalFilterItems(),
                            onChanged: (value) {
                              setState(() {
                                _selectedAdditionalFilter = value!;
                                _applyFilters();
                              });
                            },
                            style: const TextStyle(color: Colors.black),
                            dropdownColor: Colors.white,
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Generators list
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(color: Color(0xFF9AA368)),
                        const SizedBox(height: 16),
                        Text(
                          s.loadingGenerators,
                          style: const TextStyle(color: Colors.black),
                        ),
                      ],
                    ),
                  )
                : _errorMessage.isNotEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error, color: Colors.red, size: 50),
                              const SizedBox(height: 20),
                              Text(
                                _errorMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.black),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _loadGenerators,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF9AA368),
                                ),
                                child: Text(s.retry, style: const TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _filteredGenerators.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.electrical_services, size: 80, color: Color(0xFF9AA368)),
                                const SizedBox(height: 20),
                                Text(
                                  s.noGeneratorsFound,
                                  style: const TextStyle(fontSize: 18, color: Colors.black),
                                ),
                                if (_generators.isNotEmpty)
                                  ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      '${_generators.length} ${s.generatorsHiddenByFilters}',
                                      style: const TextStyle(color: Colors.black54),
                                    ),
                                    const SizedBox(height: 10),
                                    OutlinedButton(
                                      onPressed: () {
                                        setState(() {
                                          _selectedStatusFilter = 'all';
                                          _selectedAdditionalFilter = 'all';
                                          _searchController.clear();
                                          _applyFilters();
                                        });
                                      },
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: Color(0xFF9AA368)),
                                      ),
                                      child: Text(s.showAll, style: const TextStyle(color: Color(0xFF9AA368))),
                                    ),
                                  ]
                                else
                                  ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      s.addYourFirstGenerator,
                                      style: const TextStyle(color: Colors.black54),
                                    ),
                                  ],
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _filteredGenerators.length,
                            itemBuilder: (context, index) {
                              final generator = _filteredGenerators[index];
                              return _buildGeneratorCard(generator);
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        backgroundColor: const Color(0xFF9AA368),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(s.addGenerator, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 11, color: Colors.black),
        ),
      ],
    );
  }

  Widget _buildGeneratorCard(Generator generator) {
    final s = S.of(context);
    final needsMaintenance = generator.nextMaintenanceDate != null && 
        generator.nextMaintenanceDate!.isBefore(DateTime.now());
    final hasBuilding = generator.buildingId != null;
    final hasHousing = generator.housingId != null;
    final translatedStatus = _getTranslatedStatus(generator.status);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () => _showGeneratorDetails(generator),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Generator status
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getStatusColor(generator.status).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getStatusIcon(generator.status),
                  color: _getStatusColor(generator.status),
                  size: 24,
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            generator.generatorName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: needsMaintenance ? Colors.red : Colors.black,
                            ),
                          ),
                        ),
                        Text(
                          '\$${generator.monthlyRent.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        const Icon(Icons.business, size: 14, color: Colors.black),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${s.supplier}: ${generator.supplierName}',
                            style: const TextStyle(fontSize: 12, color: Colors.black),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        const Icon(Icons.flash_on, size: 14, color: Colors.black),
                        const SizedBox(width: 4),
                        Text(
                          generator.powerCapacity,
                          style: const TextStyle(fontSize: 12, color: Colors.black),
                        ),
                        
                        if (hasBuilding) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.apartment, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            '${s.building} #${generator.buildingId}',
                            style: const TextStyle(fontSize: 12, color: Colors.blue),
                          ),
                        ],
                        
                        if (hasHousing) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.home, size: 14, color: Colors.green),
                          const SizedBox(width: 4),
                          Text(
                            '${s.housing} #${generator.housingId}',
                            style: const TextStyle(fontSize: 12, color: Colors.green),
                          ),
                        ],
                      ],
                    ),
                    
                    if (needsMaintenance)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.warning, size: 14, color: Colors.red),
                            const SizedBox(width: 4),
                            Text(
                              s.maintenanceOverdue,
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              
              // Action buttons
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color(0xFF9AA368), size: 22),
                    onPressed: () => _navigateToEdit(generator),
                    tooltip: s.action_edit,
                  ),
                  if (generator.status == 'Working' || generator.status == 'Stopped')
                    IconButton(
                      icon: const Icon(Icons.build, color: Colors.orange, size: 22),
                      onPressed: () => _markForMaintenance(generator.id!),
                      tooltip: s.markForMaintenance,
                    ),
                  if (generator.status == 'Under Maintenance')
                    IconButton(
                      icon: const Icon(Icons.check, color: Color(0xFF9AA368), size: 22),
                      onPressed: () => _completeMaintenance(generator.id!),
                      tooltip: s.completeMaintenance,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGeneratorDetails(Generator generator) {
    final s = S.of(context);
    final needsMaintenance = generator.nextMaintenanceDate != null && 
        generator.nextMaintenanceDate!.isBefore(DateTime.now());
    final hasBuilding = generator.buildingId != null;
    final hasHousing = generator.housingId != null;
    final translatedStatus = _getTranslatedStatus(generator.status);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              
              // Title and status
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _getStatusColor(generator.status).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getStatusIcon(generator.status),
                      color: _getStatusColor(generator.status),
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          generator.generatorName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          generator.supplierName,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(
                      translatedStatus,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: _getStatusColor(generator.status),
                  ),
                ],
              ),
              
              const Divider(height: 20),
              
              // Basic information
              Text(
                s.basicInformation,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              
              _buildDetailRow(s.powerCapacity, generator.powerCapacity),
              _buildDetailRow(s.monthlyRent, '\$${generator.monthlyRent.toStringAsFixed(2)}'),
              
              if (generator.yearlyTotal != null)
                _buildDetailRow(s.yearlyTotal, '\$${generator.yearlyTotal!.toStringAsFixed(2)}'),
              
              if (generator.dieselConsumptionLitersPerHour != null)
                _buildDetailRow(s.dieselConsumption, '${generator.dieselConsumptionLitersPerHour} ${s.litersPerHour}'),
              
              if (generator.monthlyDieselCost != null)
                _buildDetailRow(s.monthlyDieselCost, '\$${generator.monthlyDieselCost!.toStringAsFixed(2)}'),
              
              if (generator.totalMonthlyCost != null)
                _buildDetailRow(
                  s.totalMonthlyCost, 
                  '\$${generator.totalMonthlyCost!.toStringAsFixed(2)}',
                  isImportant: true,
                ),
              
              // Location information
              if (hasBuilding || hasHousing) ...[
                const SizedBox(height: 12),
                Text(
                  s.locationInformation,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              
              if (hasBuilding)
                _buildDetailRow(
                  s.building, 
                  generator.building?['name'] != null 
                      ? '${generator.building!['name']} (#${generator.buildingId})' 
                      : '${s.building} #${generator.buildingId}',
                ),
              
              if (hasHousing)
                _buildDetailRow(
                  s.housing, 
                  generator.housing?['name'] != null 
                      ? '${generator.housing!['name']} (#${generator.housingId})' 
                      : '${s.housing} #${generator.housingId}',
                ),
              
              // Maintenance information
              const SizedBox(height: 12),
              Text(
                s.maintenanceInformation,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              
              if (generator.installationDate != null)
                _buildDetailRow(s.installationDate, _formatDate(generator.installationDate!)),
              
              if (generator.nextMaintenanceDate != null)
                _buildDetailRow(
                  s.nextMaintenance, 
                  _formatDate(generator.nextMaintenanceDate!),
                  isImportant: needsMaintenance,
                ),
              
              if (needsMaintenance)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Text(
                    s.maintenanceOverdueWarning,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                ),
              
              if (generator.maintenanceIntervalDays != null)
                _buildDetailRow(s.maintenanceInterval, '${generator.maintenanceIntervalDays} ${s.days}'),
              
              if (generator.operatingHours > 0)
                _buildDetailRow(s.operatingHours, '${generator.operatingHours} ${s.hours}'),
              
              // Attached files
              if (generator.attachments != null && generator.attachments!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  s.attachedFiles,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: generator.attachments!.length,
                    itemBuilder: (context, index) {
                      final fileName = generator.attachments![index];
                      final url = generator.attachmentUrls != null && 
                                  generator.attachmentUrls!.length > index
                          ? generator.attachmentUrls![index]
                          : 'http://127.0.0.1:8000/storage/generators/$fileName';
                      
                      return InkWell(
                        onTap: () => _downloadFile(url, fileName),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.attach_file, color: Colors.blue),
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: 80,
                                    child: Text(
                                      fileName.length > 15 
                                          ? '${fileName.substring(0, 15)}...' 
                                          : fileName,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 10, color: Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              
              // Notes
              if (generator.notes != null && generator.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  s.notes,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5DC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Text(generator.notes!, style: const TextStyle(color: Colors.black)),
                ),
              ],
              
              // System information
              if (generator.createdAt != null || generator.updatedAt != null) ...[
                const SizedBox(height: 12),
                Text(
                  s.systemInformation,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black,
                ),
                ),
                const SizedBox(height: 8),
                if (generator.createdAt != null)
                  _buildDetailRow(s.createdAt, _formatDate(generator.createdAt!)),
                if (generator.updatedAt != null)
                  _buildDetailRow(s.lastUpdated, _formatDate(generator.updatedAt!)),
              ],
              
              const SizedBox(height: 20),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _navigateToEdit(generator);
                      },
                      icon: const Icon(Icons.edit, size: 20, color: Color(0xFF9AA368)),
                      label: Text(s.action_edit, style: const TextStyle(color: Color(0xFF9AA368))),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF9AA368)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (generator.status == 'Working' || generator.status == 'Stopped')
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _markForMaintenance(generator.id!);
                        },
                        icon: const Icon(Icons.build, size: 20),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        label: Text(s.maintenance),
                      ),
                    )
                  else if (generator.status == 'Under Maintenance')
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _completeMaintenance(generator.id!);
                        },
                        icon: const Icon(Icons.check, size: 20),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9AA368),
                        ),
                        label: Text(s.complete),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _deleteGenerator(generator.id!);
                      },
                      icon: const Icon(Icons.delete, size: 20),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      label: Text(s.action_delete),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, {bool isImportant = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$title:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: isImportant ? Colors.red : Colors.black,
                fontWeight: isImportant ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}