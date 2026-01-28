import 'package:flutter/material.dart';
import 'package:nabtatcompany/dialogs/attachments_dialog.dart';
import 'package:nabtatcompany/dialogs/employee_form_dialog.dart';
import 'package:provider/provider.dart';
import 'package:nabtatcompany/providers/employee_provider.dart';
import 'package:nabtatcompany/providers/employee_case_provider.dart';
import 'package:nabtatcompany/providers/screens/employees/employee_cases.dart';
import 'package:open_filex/open_filex.dart';
import 'package:nabtatcompany/providers/auth_provider.dart';
import 'package:nabtatcompany/services/api_service.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final _searchController = TextEditingController();
  bool _showSearchBar = false;

  // متغيرات الاختيار المتعدد
  Set<int> _selectedEmployeeIds = <int>{}; // مجموعة لتخزين IDs الموظفين المختارين
  bool _isSelectionMode = false; // هل نحن في وضع الاختيار المتعدد؟

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<EmployeeProvider>(context, listen: false);
      provider.fetchEmployees();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _requirePermission(BuildContext context, String permissionKey, String message) {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.can(permissionKey)) return true;
    } catch (e) {
      // ignore
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );

    return false;
  }

  // تبديل وضع الاختيار المتعدد
  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedEmployeeIds.clear();
      }
    });
  }

  // اختيار/إلغاء اختيار موظف واحد
  void _toggleEmployeeSelection(int id) {
    setState(() {
      if (_selectedEmployeeIds.contains(id)) {
        _selectedEmployeeIds.remove(id);
      } else {
        _selectedEmployeeIds.add(id);
      }

      // إذا ما بقي موظف مختار → نخرج من وضع الاختيار
      if (_selectedEmployeeIds.isEmpty) {
        _isSelectionMode = false;
      }
    });
  }

  // اختيار الكل في الصفحة الحالية
  void _selectAllOnPage(List<Map<String, dynamic>> employees) {
    setState(() {
      _selectedEmployeeIds.clear();
      for (var e in employees) {
        _selectedEmployeeIds.add(e['id']);
      }
    });
  }

  // إلغاء الاختيار للكل
  void _clearSelection() {
    setState(() {
      _selectedEmployeeIds.clear();
      _isSelectionMode = false;
    });
  }

  // حذف الموظفين المختارين (batch delete)
  Future<void> _batchDeleteEmployees() async {
    if (_selectedEmployeeIds.isEmpty) return;
    final s = S.of(context);
    
    if (!_requirePermission(context, 'destroy_employees', s.forbidden_delete)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.deleteConfirmation),
        content: Text('${s.deleteConfirmationMessage} ${_selectedEmployeeIds.length} ${s.employee}؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!_requirePermission(context, 'destroy_employees', s.forbidden_delete)) return;
      final provider = Provider.of<EmployeeProvider>(context, listen: false);
      await provider.batchDeleteEmployees(_selectedEmployeeIds.toList());

      _clearSelection();
    }
  }

  // تحديث السكن للموظفين المختارين (batch update housing)
  Future<void> _batchUpdateHousing() async {
    if (_selectedEmployeeIds.isEmpty) return;
    final s = S.of(context);

    String? newHousing;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.updateHousingDialog),
        content: TextField(
          decoration: InputDecoration(
            labelText: s.newHousing,
            hintText: s.newHousingHint,
          ),
          onChanged: (value) => newHousing = value,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.updateBtn),
          ),
        ],
      ),
    );

    if (newHousing != null && newHousing!.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(s.confirmHousingUpdate),
          content: Text('${s.updateHousingDialog} لـ ${_selectedEmployeeIds.length} ${s.employee} ${s.to} "$newHousing"؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(s.updateBtn)),
          ],
        ),
      );

      if (confirmed == true) {
        final provider = Provider.of<EmployeeProvider>(context, listen: false);
        await provider.batchUpdateHousing(_selectedEmployeeIds.toList(), newHousing!);

        _clearSelection();
      }
    }
  }

  void _showEmployeeForm({Map? employee}) async {
    final provider = Provider.of<EmployeeProvider>(context, listen: false);
    await showDialog(
      context: context,
      builder: (_) => EmployeeFormDialog(
        employee: employee,
        onSaved: () => provider.fetchEmployees(),
      ),
    );
  }

  void _deleteEmployee(int id, String name) async {
    final s = S.of(context);
    final provider = Provider.of<EmployeeProvider>(context, listen: false);
    
    if (!_requirePermission(context, 'destroy_employees', s.forbidden_delete)) return;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s.deleteConfirmation),
        content: Text('${s.deleteConfirmationMessage} ${s.employee} "$name"؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deleteEmployee(id, name);
    }
  }

  void _showAttachments(int employeeId, String employeeName) async {
    await showDialog(
      context: context,
      builder: (_) => AttachmentsDialog(
        employeeId: employeeId,
        employeeName: employeeName,
      ),
    );
  }

  void _showEmployeeDetails(Map employee) async {
    final s = S.of(context);
    
    if (!_requirePermission(context, 'show_employees', s.forbidden_view)) return;
    
    await showDialog(
      context: context,
      builder: (_) => EmployeeFormDialog(
        employee: employee,
        isReadOnly: true,
        onSaved: () {},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EmployeeProvider>(context);
    final s = S.of(context);
    final primaryColor = const Color(0xFF9AA368);
    final textColor = Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSelectionMode
              ? '${s.selected}: ${_selectedEmployeeIds.length}'
              : s.employeesTitle,
          style: TextStyle(color: textColor),
        ),
        backgroundColor: primaryColor,
        iconTheme: IconThemeData(color: textColor),
        actionsIconTheme: IconThemeData(color: textColor),
        actions: [
          if (provider.exporting || provider.importing)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: textColor),
                ),
              ),
            ),

          // زر الطباعة
          _buildAppBarButton(
            icon: Icons.print,
            tooltip: s.printEmployees,
            permission: 'print_employees',
            message: s.forbidden_print,
            onPressed: () async {
              try {
                final file = await ApiService().printEmployeesZip();
                await OpenFilex.open(file.path);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${s.printError} $e')),
                );
              }
            },
            textColor: textColor,
          ),

          // زر حذف الكل
          _buildAppBarButton(
            icon: Icons.delete_forever,
            tooltip: s.deleteAll,
            permission: 'destroy_employees',
            message: s.forbidden_delete,
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(s.confirmDeleteAll),
                  content: Text(s.confirmDeleteAllMessage),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(s.delete),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                try {
                  final res = await ApiService().deleteAllEmployees();
                  if (res['success'] == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(res['message'] ?? s.allEmployeesDeleted),
                        backgroundColor: Colors.green,
                      ),
                    );
                    final provider = Provider.of<EmployeeProvider>(context, listen: false);
                    provider.fetchEmployees();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(res['message'] ?? s.deleteEmployeesFailed),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${s.deleteAllError} $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            textColor: textColor,
          ),

          // زر استيراد Excel
          _buildAppBarButton(
            icon: Icons.file_upload,
            tooltip: s.importExcel,
            permission: 'import_employees',
            message: s.forbidden_import,
            onPressed: provider.importing
                ? null
                : () {
                    provider.importExcel();
                  },
            disabled: provider.importing,
            textColor: textColor,
          ),

          // زر تصدير Excel
          _buildAppBarButton(
            icon: Icons.file_download,
            tooltip: s.exportExcel,
            permission: 'export_employees',
            message: s.forbidden_export,
            onPressed: provider.exporting
                ? null
                : () {
                    provider.exportExcel();
                  },
            disabled: provider.exporting,
            textColor: textColor,
          ),

          // زر إضافة موظف
          _buildAppBarButton(
            icon: Icons.add,
            tooltip: s.addEmployee,
            permission: 'add_employees',
            message: s.forbidden_add,
            onPressed: () {
              _showEmployeeForm();
            },
            highlight: true,
            textColor: textColor,
          ),

          // زر البحث
          IconButton(
            onPressed: () {
              setState(() => _showSearchBar = !_showSearchBar);
              if (!_showSearchBar) {
                _searchController.clear();
                provider.clearSearch();
              }
            },
            icon: Icon(_showSearchBar ? Icons.close : Icons.search, color: textColor),
            tooltip: _showSearchBar ? s.closeSearch : s.search,
          ),

          // زر الاختيار المتعدد
          IconButton(
            onPressed: _toggleSelectionMode,
            icon: Icon(_isSelectionMode ? Icons.close : Icons.check_box_outlined, color: _isSelectionMode ? Colors.amber : textColor),
            tooltip: _isSelectionMode ? s.cancelSelection : s.selectMultiple,
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط البحث
          if (_showSearchBar)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: s.searchHintDetailed,
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (value) => provider.searchEmployees(value),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => provider.searchEmployees(_searchController.text),
                    style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                    child: Text(s.searchBtn, style: const TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),

          // أزرار الإجراءات الجماعية (تظهر فقط في وضع الاختيار)
          if (_isSelectionMode)
            Container(
              width: double.infinity,
              color: primaryColor.withOpacity(0.1),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Row(
                children: [
                  Text(
                    '${s.selected}: ${_selectedEmployeeIds.length} ${s.employee}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const Spacer(),
                  
                  if (_selectedEmployeeIds.length == provider.employees.length)
                    ElevatedButton(
                      onPressed: _clearSelection,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.1),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.red.withOpacity(0.3)),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.clear_all, size: 16),
                          const SizedBox(width: 6),
                          Text(s.deselectAll),
                        ],
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: () => _selectAllOnPage(provider.employees),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor.withOpacity(0.1),
                        foregroundColor: textColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: primaryColor.withOpacity(0.3)),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.select_all, size: 16),
                          const SizedBox(width: 6),
                          Text(s.selectAll),
                        ],
                      ),
                    ),
                  
                  const SizedBox(width: 12),
                  
                  ElevatedButton.icon(
                    onPressed: _batchUpdateHousing,
                    icon: const Icon(Icons.home, size: 18),
                    label: Text(s.updateHousing),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: textColor,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  ElevatedButton.icon(
                    onPressed: _batchDeleteEmployees,
                    icon: const Icon(Icons.delete, size: 18),
                    label: Text(s.deleteSelected),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: textColor,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),

          // جدول الموظفين
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : provider.employees.isEmpty
                    ? Center(
                        child: Text(
                          s.noEmployees,
                          style: const TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: MaterialStateProperty.all(primaryColor.withOpacity(0.1)),
                            columns: [
                              if (_isSelectionMode)
                                DataColumn(
                                  label: Checkbox(
                                    value: _selectedEmployeeIds.length == provider.employees.length,
                                    onChanged: (val) {
                                      if (val == true) {
                                        _selectAllOnPage(provider.employees);
                                      } else {
                                        _clearSelection();
                                      }
                                    },
                                  ),
                                ),
                              DataColumn(
                                label: Text(s.col_id, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                              ),
                              DataColumn(
                                label: Text(s.col_name, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                              ),
                              DataColumn(
                                label: Text(s.col_iqamah, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                              ),
                              DataColumn(
                                label: Text(s.col_id_number, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                              ),
                              DataColumn(
                                label: Text(s.col_phone, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                              ),
                              DataColumn(
                                label: Text(s.col_actions, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                              ),
                            ],
                            rows: provider.employees.map<DataRow>((e) {
                              final isSelected = _selectedEmployeeIds.contains(e['id']);

                              return DataRow(
                                selected: isSelected,
                                color: MaterialStateProperty.resolveWith<Color?>(
                                  (Set<MaterialState> states) {
                                    if (states.contains(MaterialState.selected)) {
                                      return primaryColor.withOpacity(0.3);
                                    }
                                    if (e['id'] % 2 == 0) {
                                      return Colors.grey[50];
                                    }
                                    return null;
                                  },
                                ),
                                onSelectChanged: _isSelectionMode
                                    ? (selected) {
                                        if (selected == true) {
                                          _toggleEmployeeSelection(e['id']);
                                        }
                                      }
                                    : null,
                                cells: [
                                  if (_isSelectionMode)
                                    DataCell(
                                      Checkbox(
                                        value: isSelected,
                                        onChanged: (val) => _toggleEmployeeSelection(e['id']),
                                      ),
                                    ),
                                  DataCell(Text(e['id'].toString(), style: TextStyle(color: textColor))),
                                  DataCell(Text(e['id_name'] ?? s.unknown, style: TextStyle(color: textColor))),
                                  DataCell(Text(e['iqamah_number'] ?? '', style: TextStyle(color: textColor))),
                                  DataCell(Text(e['id_number'] ?? '', style: TextStyle(color: textColor))),
                                  DataCell(Text(e['phone_number'] ?? '', style: TextStyle(color: textColor))),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildActionButton(
                                          icon: Icons.edit,
                                          color: Colors.blue,
                                          tooltip: s.action_edit,
                                          permission: 'update_employees',
                                          message: s.forbidden_edit,
                                          onPressed: () {
                                            _showEmployeeForm(employee: e);
                                          },
                                        ),
                                        const SizedBox(width: 4),

                                        _buildActionButton(
                                          icon: Icons.delete,
                                          color: Colors.red,
                                          tooltip: s.action_delete,
                                          permission: 'destroy_employees',
                                          message: s.forbidden_delete,
                                          onPressed: () => _deleteEmployee(e['id'], e['id_name'] ?? s.unknown),
                                        ),
                                        const SizedBox(width: 4),

                                        _buildActionButton(
                                          icon: Icons.attach_file,
                                          color: Colors.green,
                                          tooltip: s.action_attachments,
                                          permission: 'view_attachments',
                                          message: s.forbidden_view,
                                          onPressed: () => _showAttachments(e['id'], e['id_name'] ?? s.unknown),
                                        ),
                                        const SizedBox(width: 4),

                                        _buildActionButton(
                                          icon: Icons.folder_open,
                                          color: Colors.purple,
                                          tooltip: s.employeeCases,
                                          permission: 'view_cases',
                                          message: s.forbidden_view,
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => ChangeNotifierProvider(
                                                  create: (_) => EmployeeCaseProvider(),
                                                  child: EmployeeCasesScreen(
                                                    employeeId: e['id'],
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 4),

                                        _buildActionButton(
                                          icon: Icons.visibility,
                                          color: Colors.orange,
                                          tooltip: s.action_view_details,
                                          permission: 'view_employees',
                                          message: s.forbidden_view,
                                          onPressed: () {
                                            _showEmployeeDetails(e);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
          ),

          if (provider.employees.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.people, size: 18, color: textColor),
                        const SizedBox(width: 8),
                        Text(
                          '${s.totalEmployees(':')[0]}: ${provider.totalItems}',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, size: 16),
                          onPressed: provider.currentPage > 1
                              ? () => provider.fetchEmployees(page: provider.currentPage - 1)
                              : null,
                          color: provider.currentPage > 1 ? textColor : Colors.grey[400],
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Text(
                          '${s.page('{')[0]} ${provider.currentPage}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_forward_ios, size: 16),
                          onPressed: provider.currentPage < provider.lastPage
                              ? () => provider.fetchEmployees(page: provider.currentPage + 1)
                              : null,
                          color: provider.currentPage < provider.lastPage ? textColor : Colors.grey[400],
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ),

                      const SizedBox(width: 16),

                      ElevatedButton.icon(
                        onPressed: () => provider.fetchEmployees(),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(s.refresh),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: textColor,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 80, right: 16),
        child: FloatingActionButton(
          onPressed: () {
            if (!_requirePermission(context, 'add_employees', s.forbidden_add)) return;
            _showEmployeeForm();
          },
          backgroundColor: primaryColor,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add, color: Colors.black, size: 28),
        ),
      ),
    );
  }

  Widget _buildAppBarButton({
    required IconData icon,
    required String tooltip,
    required String permission,
    required String message,
    required VoidCallback? onPressed,
    bool disabled = false,
    bool highlight = false,
    required Color textColor,
  }) {
    return IconButton(
      onPressed: disabled
          ? null
          : () {
              if (!_requirePermission(context, permission, message)) return;
              onPressed?.call();
            },
      icon: Icon(icon),
      tooltip: tooltip,
      color: disabled ? Colors.grey[400] : (highlight ? Colors.amber : textColor),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required String permission,
    required String message,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: IconButton(
        onPressed: () {
          if (!_requirePermission(context, permission, message)) return;
          onPressed();
        },
        icon: Icon(icon, size: 18),
        color: color,
        padding: const EdgeInsets.all(4),
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        tooltip: tooltip,
      ),
    );
  }
}