import 'package:flutter/material.dart';
import 'package:nabtatcompany/models/payment_reminder.dart';
import 'package:nabtatcompany/providers/screens/AddReminderScreen.dart';
import 'package:nabtatcompany/services/payment_reminder_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class RemindersListScreen extends StatefulWidget {
  const RemindersListScreen({super.key});

  @override
  State<RemindersListScreen> createState() => _RemindersListScreenState();
}

class _RemindersListScreenState extends State<RemindersListScreen> {
  // Variables
  late PaymentReminderService _service;
  List<PaymentReminder> _reminders = [];
  List<PaymentReminder> _filteredReminders = [];
  bool _isLoading = true;
  String _errorMessage = '';
  
  // Filters and search
  String _selectedFilter = 'all';
  String _selectedStatus = 'all';
  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;
  
  // Sorting
  String _sortBy = 'due_date';
  bool _ascending = true;

  @override
  void initState() {
    super.initState();
    _service = PaymentReminderService();
    _loadReminders();
    
    // Add listener for search
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Load reminders
  Future<void> _loadReminders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    
    try {
      final reminders = await _service.getReminders();
      setState(() {
        _reminders = reminders;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading reminders: $e';
      });
    }
  }

  // Delete reminder
  Future<void> _deleteReminder(int id) async {
    final s = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.confirmDelete),
        content: Text(s.confirmDeleteReminder),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _service.deleteReminder(id);
        setState(() {
          _reminders.removeWhere((reminder) => reminder.id == id);
          _applyFilters();
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.reminderDeletedSuccess),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${s.errorDeleting}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Mark as paid
  Future<void> _markAsPaid(PaymentReminder reminder) async {
    final s = S.of(context);
    try {
      await _service.markAsPaid(reminder.id!);
      setState(() {
        final index = _reminders.indexWhere((r) => r.id == reminder.id);
        if (index != -1) {
          _reminders[index] = reminder.copyWith(
            paymentStatus: true,
            paidAt: DateTime.now(),
          );
        }
        _applyFilters();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.markedAsPaid),
          backgroundColor: Colors.green,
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

  // Mark as unpaid
  Future<void> _markAsUnpaid(PaymentReminder reminder) async {
    final s = S.of(context);
    try {
      await _service.markAsUnpaid(reminder.id!);
      setState(() {
        final index = _reminders.indexWhere((r) => r.id == reminder.id);
        if (index != -1) {
          _reminders[index] = reminder.copyWith(
            paymentStatus: false,
            paidAt: null,
          );
        }
        _applyFilters();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.markedAsUnpaid),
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

  // Apply filters
  void _applyFilters() {
    List<PaymentReminder> filtered = List.from(_reminders);

    // Filter by type
    if (_selectedFilter != 'all') {
      filtered = filtered.where((r) => r.paymentType == _selectedFilter).toList();
    }

    // Filter by status
    if (_selectedStatus != 'all') {
      if (_selectedStatus == 'paid') {
        filtered = filtered.where((r) => r.paymentStatus).toList();
      } else if (_selectedStatus == 'unpaid') {
        filtered = filtered.where((r) => !r.paymentStatus).toList();
      }
    }

    // Filter by date
    if (_selectedDate != null) {
      filtered = filtered.where((r) {
        return r.dueDate.year == _selectedDate!.year &&
               r.dueDate.month == _selectedDate!.month &&
               r.dueDate.day == _selectedDate!.day;
      }).toList();
    }

    // Filter by search
    final searchQuery = _searchController.text.trim().toLowerCase();
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((reminder) {
        final typeName = _getPaymentTypeName(reminder.paymentType, S.of(context));
        return reminder.paymentType.contains(searchQuery) ||
               typeName.toLowerCase().contains(searchQuery) ||
               (reminder.notes ?? '').toLowerCase().contains(searchQuery) ||
               reminder.housingId.toString().contains(searchQuery) ||
               (reminder.buildingId?.toString() ?? '').contains(searchQuery) ||
               reminder.amount.toString().contains(searchQuery);
      }).toList();
    }

    // Sorting
    filtered.sort((a, b) {
      int result = 0;
      switch (_sortBy) {
        case 'due_date':
          result = a.dueDate.compareTo(b.dueDate);
          break;
        case 'amount':
          result = a.amount.compareTo(b.amount);
          break;
        case 'created_date':
          result = (a.createdAt ?? DateTime.now()).compareTo(b.createdAt ?? DateTime.now());
          break;
      }
      return _ascending ? result : -result;
    });

    setState(() {
      _filteredReminders = filtered;
    });
  }

  void _onSearchChanged() {
    _applyFilters();
  }

  // Select date
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('en', 'US'),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _applyFilters();
      });
    }
  }

  // Clear date filter
  void _clearDateFilter() {
    setState(() {
      _selectedDate = null;
      _applyFilters();
    });
  }

  // Statistics
  Map<String, dynamic> _calculateStatistics() {
    final total = _reminders.length;
    final paid = _reminders.where((r) => r.paymentStatus).length;
    final pending = total - paid;
    final totalAmount = _reminders.fold(0.0, (sum, r) => sum + r.amount);
    final paidAmount = _reminders.where((r) => r.paymentStatus).fold(0.0, (sum, r) => sum + r.amount);
    
    return {
      'total': total,
      'paid': paid,
      'pending': pending,
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'unpaid_amount': totalAmount - paidAmount,
    };
  }

  // Navigate to add
  void _navigateToAdd() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddReminderScreen(),
      ),
    );
    
    if (result == true) {
      await _loadReminders();
    }
  }

  // Navigate to edit
  void _navigateToEdit(PaymentReminder reminder) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddReminderScreen(reminder: reminder),
      ),
    );
    
    if (result == true) {
      await _loadReminders();
    }
  }

  // Download file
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

  // Format date
  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Get payment type name
  String _getPaymentTypeName(String type, S s) {
    switch (type) {
      case 'electricity':
        return s.electricity;
      case 'water':
        return s.water;
      case 'other':
        return s.other;
      default:
        return type;
    }
  }

  // Get status name
  String _getStatusName(String status, S s) {
    switch (status) {
      case 'paid':
        return s.paid;
      case 'unpaid':
        return s.unpaid;
      default:
        return s.all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final stats = _calculateStatistics();
    final format = NumberFormat.decimalPattern();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.paymentReminders,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: _loadReminders,
            icon: const Icon(Icons.refresh, color: Colors.black),
            tooltip: s.refresh,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort, color: Colors.black),
            onSelected: (value) {
              setState(() {
                _sortBy = value;
                _applyFilters();
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'due_date',
                child: Text(s.dueDate),
              ),
              PopupMenuItem(
                value: 'amount',
                child: Text(s.amount),
              ),
              PopupMenuItem(
                value: 'created_date',
                child: Text(s.createdDate),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: const Color(0xFF9AA368).withOpacity(0.2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard(s.total, stats['total'].toString(), Colors.blue),
                _buildStatCard(s.pending, stats['pending'].toString(), Colors.orange),
                _buildStatCard(s.paid, stats['paid'].toString(), Colors.green),
                _buildStatCard(s.totalAmount, '${format.format(stats['total_amount'])} ', Colors.purple),
              ],
            ),
          ),
          
          // Filters and search
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey[50],
            child: Column(
              children: [
                // Search field
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: s.searchReminders,
                    hintStyle: const TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                  ),
                ),
                
                const SizedBox(height: 10),
                
                // Filters row
                Row(
                  children: [
                    // Type filter
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedFilter,
                            isExpanded: true,
                            items: [
                              DropdownMenuItem<String>(
                                value: 'all',
                                child: Text(
                                  s.all,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              DropdownMenuItem<String>(
                                value: 'electricity',
                                child: Text(
                                  s.electricity,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              DropdownMenuItem<String>(
                                value: 'water',
                                child: Text(
                                  s.water,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              DropdownMenuItem<String>(
                                value: 'other',
                                child: Text(
                                  s.other,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedFilter = value!;
                                _applyFilters();
                              });
                            },
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 10),
                    
                    // Status filter
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedStatus,
                            isExpanded: true,
                            items: [
                              DropdownMenuItem<String>(
                                value: 'all',
                                child: Text(
                                  s.all,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              DropdownMenuItem<String>(
                                value: 'paid',
                                child: Text(
                                  s.paid,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              DropdownMenuItem<String>(
                                value: 'unpaid',
                                child: Text(
                                  s.unpaid,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedStatus = value!;
                                _applyFilters();
                              });
                            },
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 10),
                
                // Date filter
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectDate,
                        icon: const Icon(Icons.calendar_today, size: 18, color: Colors.black),
                        label: Text(
                          _selectedDate != null
                              ? _formatDate(_selectedDate!)
                              : s.filterByDate,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _selectedDate != null 
                              ? const Color(0xFF9AA368).withOpacity(0.2) 
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                    ),
                    
                    if (_selectedDate != null) ...[
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: _clearDateFilter,
                        icon: const Icon(Icons.clear, color: Colors.red, size: 20),
                        tooltip: s.clearDateFilter,
                      ),
                    ],
                  ],
                ),
                
                // Sorting
                Row(
                  children: [
                    Text(
                      '${s.sortBy}: ',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _sortBy == 'due_date' ? s.dueDate : 
                      _sortBy == 'amount' ? s.amount : s.createdDate,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _ascending ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 18,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          _ascending = !_ascending;
                          _applyFilters();
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Reminders list
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: const Color(0xFF9AA368),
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
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _loadReminders,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF9AA368),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                ),
                                child: Text(s.retry),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _filteredReminders.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.receipt_long,
                                    size: 80,
                                    color: const Color(0xFF9AA368).withOpacity(0.5),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    s.noRemindersFound,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (_selectedFilter != 'all' || 
                                      _selectedStatus != 'all' || 
                                      _selectedDate != null ||
                                      _searchController.text.isNotEmpty)
                                    ...[
                                      Text(
                                        '${s.thereAre} ${_reminders.length} ${s.remindersInTotal}',
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      OutlinedButton(
                                        onPressed: () {
                                          setState(() {
                                            _selectedFilter = 'all';
                                            _selectedStatus = 'all';
                                            _selectedDate = null;
                                            _searchController.clear();
                                            _applyFilters();
                                          });
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(0xFF9AA368),
                                          side: BorderSide(color: const Color(0xFF9AA368)),
                                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                        ),
                                        child: Text(s.showAll),
                                      ),
                                    ]
                                  else
                                    Text(
                                      s.addYourFirstReminder,
                                      style: const TextStyle(
                                        color: Colors.black54,
                                        fontSize: 14,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadReminders,
                            color: const Color(0xFF9AA368),
                            child: ListView.builder(
                              itemCount: _filteredReminders.length,
                              itemBuilder: (context, index) {
                                final reminder = _filteredReminders[index];
                                return _buildReminderCard(reminder);
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 20),
        label: Text(
          s.addReminder,
          style: const TextStyle(fontSize: 14),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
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
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildReminderCard(PaymentReminder reminder) {
    final s = S.of(context);
    final isOverdue = reminder.dueDate.isBefore(DateTime.now()) && !reminder.paymentStatus;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () => _showReminderDetails(reminder),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Payment status
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: reminder.paymentStatus 
                      ? Colors.green.withOpacity(0.1)
                      : isOverdue 
                          ? Colors.red.withOpacity(0.1)
                          : Colors.orange.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: reminder.paymentStatus 
                        ? Colors.green
                        : isOverdue 
                            ? Colors.red
                            : Colors.orange,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  reminder.paymentStatus 
                      ? Icons.check_circle 
                      : isOverdue 
                          ? Icons.warning 
                          : Icons.schedule,
                  color: reminder.paymentStatus 
                      ? Colors.green 
                      : isOverdue 
                          ? Colors.red 
                          : Colors.orange,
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
                            _getPaymentTypeName(reminder.paymentType, s),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: reminder.paymentStatus 
                                  ? Colors.green[700] 
                                  : Colors.black,
                            ),
                          ),
                        ),
                        Text(
                          '${reminder.amount.toStringAsFixed(2)} ',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        Icon(Icons.home, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${s.housing}: ${reminder.housingId}',
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        
                        if (reminder.buildingId != null) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.apartment, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            '${s.building}: ${reminder.buildingId}',
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${s.due}: ${_formatDate(reminder.dueDate)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isOverdue ? Colors.red : Colors.black54,
                            fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        
                        if (reminder.paymentStatus && reminder.paidAt != null) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.payment, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            '${s.paid}: ${_formatDate(reminder.paidAt!)}',
                            style: const TextStyle(fontSize: 12, color: Colors.green),
                          ),
                        ],
                      ],
                    ),
                    
                    if (reminder.attachments != null && reminder.attachments!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(Icons.attach_file, size: 14, color: const Color(0xFF9AA368)),
                            const SizedBox(width: 4),
                            Text(
                              '${reminder.attachments!.length} ${s.files}',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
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
                    icon: Icon(Icons.edit, color: const Color(0xFF9AA368), size: 22),
                    onPressed: () => _navigateToEdit(reminder),
                    tooltip: s.action_edit,
                  ),
                  if (!reminder.paymentStatus)
                    IconButton(
                      icon: Icon(Icons.check, color: Colors.green, size: 22),
                      onPressed: () => _markAsPaid(reminder),
                      tooltip: s.markAsPaid,
                    )
                  else
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.orange, size: 22),
                      onPressed: () => _markAsUnpaid(reminder),
                      tooltip: s.markAsUnpaid,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReminderDetails(PaymentReminder reminder) {
    final s = S.of(context);
    final isOverdue = reminder.dueDate.isBefore(DateTime.now()) && !reminder.paymentStatus;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Title and status
            Row(
              children: [
                Expanded(
                  child: Text(
                    _getPaymentTypeName(reminder.paymentType, s),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Chip(
                  label: Text(
                    reminder.paymentStatus ? s.paid : 
                    isOverdue ? s.overdue : s.pending,
                    style: TextStyle(
                      color: reminder.paymentStatus 
                          ? Colors.white 
                          : isOverdue 
                              ? Colors.white 
                              : Colors.black,
                      fontSize: 12,
                    ),
                  ),
                  backgroundColor: reminder.paymentStatus 
                      ? Colors.green 
                      : isOverdue 
                          ? Colors.red 
                          : Colors.orange[200],
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
              ],
            ),
            
            const Divider(height: 30, color: Colors.grey),
            
            // Details
            _buildDetailRow(s.housingID, reminder.housingId.toString()),
            
            if (reminder.buildingId != null)
              _buildDetailRow(s.buildingID, reminder.buildingId.toString()),
            
            _buildDetailRow(s.paymentType, _getPaymentTypeName(reminder.paymentType, s)),
            
            _buildDetailRow(
              s.dueDate, 
              _formatDate(reminder.dueDate),
              isImportant: isOverdue,
            ),
            
            if (isOverdue)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  '⚠️ ${s.reminderOverdue}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            
            _buildDetailRow(s.amount, '${reminder.amount.toStringAsFixed(2)} '),
            
            if (reminder.paymentStatus && reminder.paidAt != null)
              _buildDetailRow(
                s.paymentDate, 
                _formatDate(reminder.paidAt!),
                isImportant: true,
              ),
            
            if (reminder.notes != null && reminder.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                s.notes,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  reminder.notes!,
                  style: const TextStyle(color: Colors.black, fontSize: 14),
                ),
              ),
            ],
            
            // Show attached files
            if (reminder.attachments != null && reminder.attachments!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                s.attachedFiles,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: ListView.builder(
                  itemCount: reminder.attachments!.length,
                  itemBuilder: (context, index) {
                    final fileName = reminder.attachments![index];
                    final url = reminder.attachmentUrls != null && 
                                reminder.attachmentUrls!.length > index
                        ? reminder.attachmentUrls![index]
                        : 'http://127.0.0.1:8000/storage/attachments/$fileName';
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      elevation: 1,
                      child: ListTile(
                        leading: Icon(Icons.attach_file, color: const Color(0xFF9AA368)),
                        title: Text(
                          fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.black, fontSize: 14),
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.download, color: const Color(0xFF9AA368)),
                          onPressed: () => _downloadFile(url, fileName),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            
            // Additional info
            if (reminder.createdAt != null || reminder.updatedAt != null) ...[
              const SizedBox(height: 16),
              Text(
                s.systemInformation,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 8),
              if (reminder.createdAt != null)
                _buildDetailRow(s.createdAt, _formatDate(reminder.createdAt!)),
              if (reminder.updatedAt != null)
                _buildDetailRow(s.lastUpdated, _formatDate(reminder.updatedAt!)),
            ],
            
            const SizedBox(height: 30),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _navigateToEdit(reminder);
                    },
                    icon: const Icon(Icons.edit, size: 20, color: Colors.black),
                    label: Text(
                      s.action_edit,
                      style: const TextStyle(color: Colors.black),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: const Color(0xFF9AA368)),
                      backgroundColor: const Color(0xFF9AA368).withOpacity(0.1),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      if (!reminder.paymentStatus) {
                        _markAsPaid(reminder);
                      } else {
                        _markAsUnpaid(reminder);
                      }
                    },
                    icon: Icon(
                      !reminder.paymentStatus ? Icons.check : Icons.close,
                      size: 20,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !reminder.paymentStatus 
                          ? const Color(0xFF9AA368) 
                          : Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    label: Text(!reminder.paymentStatus ? s.pay : s.unpay),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _deleteReminder(reminder.id!);
                    },
                    icon: const Icon(Icons.delete, size: 20),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    label: Text(s.action_delete),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, {bool isImportant = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$title:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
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
                color: isImportant ? const Color(0xFF9AA368) : Colors.black,
                fontWeight: isImportant ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}