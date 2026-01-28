import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nabtatcompany/providers/employee_filter_provider.dart';
import 'package:nabtatcompany/services/auth_service.dart';
import 'package:nabtatcompany/providers/auth_provider.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class EmployeeFilterScreen extends StatefulWidget {
  const EmployeeFilterScreen({super.key});

  @override
  State<EmployeeFilterScreen> createState() => _EmployeeFilterScreenState();
}

class _EmployeeFilterScreenState extends State<EmployeeFilterScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedSortBy;
  final ScrollController _scrollController = ScrollController();
  bool _isAuthorized = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    // Use the same permission key as other screens ('employees','view')
    final hasAccess = await AuthService.can('employees', 'view');
    
    if (!mounted) return;

    setState(() {
      _isAuthorized = hasAccess;
      _isLoading = false;
    });

    // Initialize filters regardless of whether the user has the full
    // 'view_employees' permission so the filter screen is reachable
    // from the dashboard for all users. Keep `_isAuthorized` for
    // conditional features later if needed.
    _initializeFilters();
  }

  void _initializeFilters() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final provider = Provider.of<EmployeeFilterProvider>(context, listen: false);
      await provider.fetchAllData();

    if (mounted) {
        provider.searchWithFilters();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EmployeeFilterProvider>(context);
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.filterEmployeesTitle),
        centerTitle: true,
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: const Color.fromARGB(255, 24, 23, 23),
        actions: [
          if (provider.hasActiveFilters)
            IconButton(
              onPressed: () {
                provider.clearFilters();
                _searchController.clear();
                setState(() => _selectedSortBy = null);
              },
              icon: const Icon(Icons.filter_alt_off),
              tooltip: s.clearFilters,
            ),
          IconButton(
            onPressed: () => provider.searchWithFilters(reset: true),
            icon: const Icon(Icons.search),
            tooltip: s.search,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // شريط البحث
            _buildSearchBar(provider, s),
            
            // الفلاتر
            _buildFiltersRow(provider, s),
            
            // الفلاتر النشطة
            if (provider.activeFilters.isNotEmpty)
              _buildActiveFilters(provider),
            
            // الإحصائيات
            _buildStatistics(provider),
            
            // قائمة الموظفين
            Expanded(
              child: _buildEmployeeList(provider, s),
            ),
            
            // الباجناشن
            if (provider.filteredEmployees.isNotEmpty && provider.lastPage > 1)
              _buildPagination(provider),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => provider.searchWithFilters(reset: true),
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: const Color.fromARGB(255, 17, 17, 17),
        child: const Icon(Icons.search),
        tooltip: s.search,
      ),
    );
  }

  // ==================== مكونات الواجهة ====================

  Widget _buildSearchBar(EmployeeFilterProvider provider, S s) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          labelText: s.searchHintDetailed,
          labelStyle: const TextStyle(color: Colors.black),
          prefixIcon: const Icon(Icons.search, color: Colors.black),
          suffixIcon: IconButton(
            onPressed: () {
              _searchController.clear();
              provider.updateFilter(searchQuery: null);
              provider.searchWithFilters(reset: true);
            },
            icon: const Icon(Icons.clear, color: Colors.black),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF9AA368)),
          ),
        ),
        style: const TextStyle(color: Colors.black),
        onChanged: (value) {
          provider.updateFilter(searchQuery: value);
          Future.delayed(const Duration(milliseconds: 800), () {
            if (_searchController.text == value) {
              provider.searchWithFilters(reset: true);
            }
          });
        },
        onSubmitted: (value) => provider.searchWithFilters(reset: true),
      ),
    );
  }

  Widget _buildFiltersRow(EmployeeFilterProvider provider, S s) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: _scrollController,
        child: Row(
          children: [
            const SizedBox(width: 8),
            
            // فلتر المشروع - من البيانات الحقيقية
            if (provider.realProjects.isNotEmpty)
              _buildProjectFilter(provider, s),
            
            const SizedBox(width: 8),
            
            // فلتر المبنى - من البيانات الحقيقية
            if (provider.realBuildings.isNotEmpty)
              _buildBuildingFilter(provider, s),
            
            const SizedBox(width: 8),
            
            // فلتر السكن - من البيانات الحقيقية
            if (provider.realHousings.isNotEmpty)
              _buildHousingFilter(provider, s),
            
            const SizedBox(width: 8),
            
            // فلتر نوع العقد - من البيانات الحقيقية
            if (provider.realContractTypes.isNotEmpty)
              _buildContractTypeFilter(provider, s),
            
            const SizedBox(width: 8),

            // فلتر: هل لديه حالات
            _buildHasCasesFilter(provider, s),
            const SizedBox(width: 8),
            
            // فلتر الترتيب
            _buildSortFilter(s),
            
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFilters(EmployeeFilterProvider provider) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF9AA368)),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_alt, size: 16, color: Color(0xFF9AA368)),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                provider.activeFilters,
                style: const TextStyle(fontSize: 12, color: Color(0xFF9AA368)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(EmployeeFilterProvider provider) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5DC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD4D4A5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard('إجمالي', provider.totalEmployees.toString(), const Color(0xFF9AA368)),
          _buildStatCard('الصفحة', '${provider.currentPage}/${provider.lastPage}', const Color(0xFF8B4513)),
          if (provider.contractStats.isNotEmpty)
            ..._buildContractStatsCards(provider),
        ],
      ),
    );
  }

  List<Widget> _buildContractStatsCards(EmployeeFilterProvider provider) {
    final stats = provider.contractStats;
    final widgets = <Widget>[];
    
    if (stats['original'] != null && stats['original'] > 0) {
      widgets.add(_buildStatCard('أصلي', stats['original'].toString(), const Color(0xFF228B22)));
    }
    if (stats['rental'] != null && stats['rental'] > 0) {
      widgets.add(_buildStatCard('إيجار', stats['rental'].toString(), const Color(0xFFD2691E)));
    }
    if (stats['external'] != null && stats['external'] > 0) {
      widgets.add(_buildStatCard('خارجي', stats['external'].toString(), const Color(0xFF6A5ACD)));
    }
    
    return widgets;
  }

  Widget _buildEmployeeList(EmployeeFilterProvider provider, S s) {
    if (provider.loadingOptions || provider.loadingRealData) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF556B2F)));
    }
    
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF556B2F)));
    }
    
    if (provider.filteredEmployees.isEmpty) {
      return _buildEmptyState(s);
    }
    
    return RefreshIndicator(
      onRefresh: () async {
        await provider.searchWithFilters(reset: true);
      },
      color: const Color(0xFF556B2F),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: provider.filteredEmployees.length,
        itemBuilder: (context, index) {
          final employee = provider.filteredEmployees[index];
          return _buildEmployeeCard(employee);
        },
      ),
    );
  }

  Widget _buildEmptyState(S s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 60, color: Color(0xFF9AA368)),
            const SizedBox(height: 16),
            Text(
              s.noEmployeesFound,
              style: const TextStyle(fontSize: 18, color: Colors.black),
            ),
            const SizedBox(height: 8),
            Text(
              'جرب تغيير معايير البحث',
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination(EmployeeFilterProvider provider) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5DC),
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF556B2F)),
            onPressed: provider.currentPage > 1
                ? () => provider.changePage(provider.currentPage - 1)
                : null,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF9AA368),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${provider.currentPage} / ${provider.lastPage}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 10, 10, 10),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: Color(0xFF556B2F)),
            onPressed: provider.currentPage < provider.lastPage
                ? () => provider.changePage(provider.currentPage + 1)
                : null,
          ),
        ],
      ),
    );
  }

  // ==================== الفلاتر ====================

  Widget _buildProjectFilter(EmployeeFilterProvider provider, S s) {
    dynamic selectedValue;
    if (provider.selectedProject != null && provider.realProjects.isNotEmpty) {
      for (var project in provider.realProjects) {
        if (project['value']?.toString() == provider.selectedProject?['value']?.toString()) {
          selectedValue = project;
          break;
        }
      }
    }

    return _buildDropdownFilter(
      label: s.projectName,
      value: selectedValue,
      items: provider.realProjects,
      onChanged: (value) {
        provider.updateFilter(project: value);
        provider.searchWithFilters(reset: true);
      },
      width: 160,
    );
  }

  Widget _buildBuildingFilter(EmployeeFilterProvider provider, S s) {
    dynamic selectedValue;
    if (provider.selectedBuilding != null && provider.realBuildings.isNotEmpty) {
      for (var building in provider.realBuildings) {
        if (building['value']?.toString() == provider.selectedBuilding?['value']?.toString()) {
          selectedValue = building;
          break;
        }
      }
    }

    return _buildDropdownFilter(
      label: s.buildingsTitle,
      value: selectedValue,
      items: provider.realBuildings,
      onChanged: (value) {
        provider.updateFilter(building: value);
        provider.searchWithFilters(reset: true);
      },
      width: 160,
    );
  }

  Widget _buildHousingFilter(EmployeeFilterProvider provider, S s) {
    dynamic selectedValue;
    if (provider.selectedHousing != null && provider.realHousings.isNotEmpty) {
      for (var housing in provider.realHousings) {
        if (housing['value']?.toString() == provider.selectedHousing?['value']?.toString()) {
          selectedValue = housing;
          break;
        }
      }
    }

    return _buildDropdownFilter(
      label: s.housingTitle,
      value: selectedValue,
      items: provider.realHousings,
      onChanged: (value) {
        provider.updateFilter(housing: value);
        provider.searchWithFilters(reset: true);
      },
      width: 160,
    );
  }

  Widget _buildContractTypeFilter(EmployeeFilterProvider provider, S s) {
    dynamic selectedValue;
    if (provider.selectedContractType != null && provider.realContractTypes.isNotEmpty) {
      for (var contract in provider.realContractTypes) {
        if (contract['value']?.toString() == provider.selectedContractType?['value']?.toString()) {
          selectedValue = contract;
          break;
        }
      }
    }

    return _buildDropdownFilter(
      label: 'نوع العقد',
      value: selectedValue,
      items: provider.realContractTypes,
      onChanged: (value) {
        provider.updateFilter(contractType: value);
        provider.searchWithFilters(reset: true);
      },
      width: 160,
    );
  }

  Widget _buildSortFilter(S s) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: DropdownButtonFormField<String>(
        value: _selectedSortBy,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'ترتيب حسب',
          labelStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF556B2F)),
          ),
          filled: true,
          fillColor: const Color.fromARGB(255, 253, 250, 250),
        ),
        dropdownColor: Colors.white,
        style: const TextStyle(color: Colors.black, fontSize: 14),
        items: [
          DropdownMenuItem<String>(
            value: null,
            child: Text(
              'الترتيب',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          const DropdownMenuItem<String>(
            value: 'id_name',
            child: Text('الاسم'),
          ),
          const DropdownMenuItem<String>(
            value: 'joining_date',
            child: Text('تاريخ الالتحاق'),
          ),
          const DropdownMenuItem<String>(
            value: 'created_at',
            child: Text('تاريخ الإنشاء'),
          ),
        ],
        onChanged: (value) {
          setState(() => _selectedSortBy = value);
          final provider = Provider.of<EmployeeFilterProvider>(context, listen: false);
          provider.updateFilter(sortBy: value);
          provider.searchWithFilters(reset: true);
        },
      ),
    );
  }

  Widget _buildHasCasesFilter(EmployeeFilterProvider provider, S s) {
    final bool? current = provider.hasCases;

    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: DropdownButtonFormField<bool?>(
        value: current,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'حالات',
          labelStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF556B2F)),
          ),
          filled: true,
          fillColor: const Color.fromARGB(255, 253, 250, 250),
        ),
        dropdownColor: Colors.white,
        style: const TextStyle(color: Colors.black, fontSize: 14),
        items: [
          DropdownMenuItem<bool?>(value: null, child: Text('الكل', style: TextStyle(color: Colors.grey[600]))),
          const DropdownMenuItem<bool?>(value: true, child: Text('لديه حالات')),
          const DropdownMenuItem<bool?>(value: false, child: Text('بدون حالات')),
        ],
        onChanged: (value) {
          provider.updateFilter(hasCases: value);
          provider.searchWithFilters(reset: true);
        },
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required dynamic value,
    required List<Map<String, dynamic>> items,
    required Function(dynamic?) onChanged,
    double? width,
  }) {
    return Container(
      width: width ?? 150,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: DropdownButtonFormField<dynamic>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          border: const OutlineInputBorder(),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF556B2F)),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          filled: true,
          fillColor: const Color.fromARGB(255, 231, 228, 228),
        ),
        dropdownColor: Colors.white,
        style: const TextStyle(color: Colors.black, fontSize: 13),
        items: items.map<DropdownMenuItem<dynamic>>((item) {
          final displayName = item['display_name'] ?? item['name'] ?? '';
          
          return DropdownMenuItem<dynamic>(
            value: item,
            child: Text(
              displayName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: item['value']?.toString().isEmpty == true 
                    ? Colors.grey[600] 
                    : Colors.black,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11, 
            color: color, 
            fontWeight: FontWeight.bold
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.3)),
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
      ],
    );
  }

  // ==================== كارت الموظف ====================

  Widget _buildEmployeeCard(Map<String, dynamic> employee) {
    final s = S.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: 2,
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getContractColor(employee['contract_id']),
          child: Text(
            _getInitials(employee['id_name'] ?? ''),
            style: const TextStyle(
              color: Colors.white, 
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(
          employee['id_name']?.toString() ?? s.unknown,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 15,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_hasValidData(employee['iqamah_number']))
                _buildDetailItem(s.iqamahNumber, employee['iqamah_number']),
              if (_hasValidData(employee['job_title']))
                _buildDetailItem(s.jobTitle, employee['job_title']),
              if (_hasValidData(employee['project_name']))
                _buildDetailItem(s.projectName, employee['project_name']),
              if (_hasValidData(employee['building_id']))
                _buildDetailItem(s.buildingsTitle, employee['building_id']),
              if (_hasValidData(employee['housing_name']))
                _buildDetailItem(s.housingTitle, employee['housing_name']),
              if (_hasValidData(employee['contract_id']))
                _buildContractItem(employee['contract_id']),
            ],
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: const Color(0xFF9AA368),
        ),
        onTap: () {
          try {
            final auth = Provider.of<AuthProvider>(context, listen: false);
            if (!auth.can('view_employees')) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(s.forbidden_view),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
          } catch (_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(s.forbidden_view),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }

          _showEmployeeDetails(employee, s);
        },
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 12, color: Colors.black54),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _buildContractItem(String contractType) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        contractType,
        style: TextStyle(
          fontSize: 12,
          color: _getContractColor(contractType),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  bool _hasValidData(dynamic value) {
    if (value == null) return false;
    final strValue = value.toString();
    return strValue.isNotEmpty && strValue != 'يحتاج لتعبئة';
  }

  Color _getContractColor(String? contractType) {
    if (!_hasValidData(contractType)) return const Color(0xFF9AA368);
    
    final type = contractType!.toLowerCase();
    if (type.contains('أصلي') || type.contains('original')) return const Color(0xFF228B22);
    if (type.contains('إيجار') || type.contains('rental')) return const Color(0xFFD2691E);
    if (type.contains('خارجي') || type.contains('external')) return const Color(0xFF6A5ACD);
    return const Color(0xFF556B2F);
  }

  String _getInitials(String name) {
    if (!_hasValidData(name)) return '??';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase();
  }

  void _showEmployeeDetails(Map<String, dynamic> employee, S s) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: _getContractColor(employee['contract_id']),
              child: Text(
                _getInitials(employee['id_name'] ?? ''),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                employee['id_name']?.toString() ?? s.employeeDetails,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_hasValidData(employee['id']))
                _buildDetailDialogRow(s.serialNumber, employee['id'].toString()),
              if (_hasValidData(employee['id_name']))
                _buildDetailDialogRow(s.fullName, employee['id_name']),
              if (_hasValidData(employee['iqamah_number']))
                _buildDetailDialogRow(s.iqamahNumber, employee['iqamah_number']),
              if (_hasValidData(employee['id_number']))
                _buildDetailDialogRow(s.idNumber, employee['id_number']),
              if (_hasValidData(employee['nationality']))
                _buildDetailDialogRow(s.nationality, employee['nationality']),
              if (_hasValidData(employee['job_title']))
                _buildDetailDialogRow(s.jobTitle, employee['job_title']),
              if (_hasValidData(employee['project_name']))
                _buildDetailDialogRow(s.projectName, employee['project_name']),
              if (_hasValidData(employee['housing_name']))
                _buildDetailDialogRow(s.housingTitle, employee['housing_name']),
              if (_hasValidData(employee['building_id']))
                _buildDetailDialogRow(s.buildingsTitle, employee['building_id']),
              if (_hasValidData(employee['contract_id']))
                _buildDetailDialogRow('نوع العقد', employee['contract_id']),
              if (_hasValidData(employee['phone_number']))
                _buildDetailDialogRow(s.phone, employee['phone_number']),
              if (_hasValidData(employee['email']))
                _buildDetailDialogRow('البريد الإلكتروني', employee['email']),
              if (_hasValidData(employee['joining_date']))
                _buildDetailDialogRow(s.joiningDate, employee['joining_date']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              s.close,
              style: const TextStyle(color: Color(0xFF556B2F)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailDialogRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF556B2F),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}