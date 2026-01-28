import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:nabtatcompany/models/meter.dart';
import 'package:nabtatcompany/providers/meter_provider.dart';
import 'package:nabtatcompany/providers/screens/add_edit_meter_screen.dart';
import 'package:nabtatcompany/providers/screens/notification_screen.dart';
import 'package:nabtatcompany/providers/screens/meter_detail_screen.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class MetersScreen extends StatefulWidget {
  const MetersScreen({Key? key}) : super(key: key);

  @override
  State<MetersScreen> createState() => _MetersScreenState();
}

class _MetersScreenState extends State<MetersScreen> {
  String _selectedFilter = S.current.all;
  final TextEditingController _searchController = TextEditingController();
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMeters());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMeters() async {
    try {
      await Provider.of<MeterProvider>(context, listen: false).fetchMeters();
    } catch (e) {
      debugPrint('Error loading meters: $e');
    }
  }

  Future<void> _refreshMeters() async {
    if (!mounted) return;
    setState(() => _isRefreshing = true);
    try {
      await Provider.of<MeterProvider>(context, listen: false).fetchMeters();
    } catch (e) {
      debugPrint('Error refreshing meters: $e');
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  List<Meter> _getFilteredMeters(List<Meter> allMeters) {
    List<Meter> filtered = allMeters;

    // Search
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((meter) {
        return meter.name.toLowerCase().contains(query) ||
            meter.serialNumber.toLowerCase().contains(query) ||
            (meter.billNumber?.toLowerCase().contains(query) ?? false) ||
            (meter.housing?.name.toLowerCase().contains(query) ?? false) ||
            (meter.building?.name.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Filter by payment status
    if (_selectedFilter != S.current.all) {
      filtered = filtered
          .where((meter) => meter.paymentStatus == _selectedFilter)
          .toList();
    }

    return filtered;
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

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'مسدد':
        return Icons.check_circle;
      case 'غير مسدد':
        return Icons.cancel;
      case 'مستحق':
        return Icons.pending;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(s.metersManagement, style: const TextStyle(color: Color.fromARGB(255, 8, 8, 8))),
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: s.notifications,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshMeters,
            tooltip: s.refresh,
          ),
        ],
      ),
      body: Consumer<MeterProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && !_isRefreshing) {
            return _buildLoadingState();
          }

          if (provider.error != null) {
            return _buildErrorState(provider.error!, provider);
          }

          final filteredMeters = _getFilteredMeters(provider.meters);

          if (filteredMeters.isEmpty) {
            return _buildEmptyState();
          }

          return Column(
            children: [
              _buildSearchBar(),
              _buildFilterChips(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshMeters,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: filteredMeters.length,
                    itemBuilder: (context, index) {
                      final meter = filteredMeters[index];
                      return _buildMeterCard(meter, context);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF9AA368),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditMeterScreen()),
          ).then((_) => _refreshMeters());
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildLoadingState() {
    final s = S.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF9AA368)),
          const SizedBox(height: 16),
          Text(
            'جاري تحميل العدادات...',
            style: const TextStyle(color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, MeterProvider provider) {
    final s = S.of(context);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9AA368),
              ),
              onPressed: () {
                provider.clearError();
                _refreshMeters();
              },
              child: Text(
                s.retry,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final s = S.of(context);
    
    return Column(
      children: [
        _buildSearchBar(),
        _buildFilterChips(),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.electric_meter_outlined, size: 80, color: Color(0xFF9AA368)),
                  const SizedBox(height: 16),
                  Text(
                    s.noMeters,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_searchController.text.isNotEmpty || _selectedFilter != S.current.all) ...[
                    Text(
                      s.noMatchingMeters,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9AA368),
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _selectedFilter = S.current.all);
                      },
                      child: Text(
                        s.showAllMeters,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ] else
                    Text(
                      s.addMeterInstruction,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    final s = S.of(context);
    
    return Container(
      padding: const EdgeInsets.all(12.0),
      color: const Color(0xFFF5F5DC),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: s.searchMetersHint,
          hintStyle: const TextStyle(color: Colors.black54),
          prefixIcon: const Icon(Icons.search, color: Colors.black),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0.0),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.black),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
        ),
        style: const TextStyle(color: Colors.black),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildFilterChips() {
    final s = S.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      color: const Color(0xFFF5F5DC),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _FilterChip(
              label: s.all,
              icon: Icons.all_inclusive,
              isSelected: _selectedFilter == s.all,
              onSelected: (selected) {
                setState(() => _selectedFilter = selected ? s.all : s.all);
              },
            ),
            _FilterChip(
              label: s.paid,
              icon: Icons.check_circle,
              isSelected: _selectedFilter == s.paid,
              onSelected: (selected) {
                setState(() => _selectedFilter = selected ? s.paid : s.all);
              },
            ),
            _FilterChip(
              label: s.unpaid,
              icon: Icons.cancel,
              isSelected: _selectedFilter == s.unpaid,
              onSelected: (selected) {
                setState(() => _selectedFilter = selected ? s.unpaid : s.all);
              },
            ),
            _FilterChip(
              label: s.due,
              icon: Icons.pending,
              isSelected: _selectedFilter == s.due,
              onSelected: (selected) {
                setState(() => _selectedFilter = selected ? s.due : s.all);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeterCard(Meter meter, BuildContext context) {
    final s = S.of(context);
    final statusColor = _getStatusColor(meter.paymentStatus);
    final statusIcon = _getStatusIcon(meter.paymentStatus);
    final statusText = _getTranslatedStatus(meter.paymentStatus);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.0),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MeterDetailScreen(meterId: meter.id)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.electric_meter, color: statusColor, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            meter.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 15, color: statusColor),
                              const SizedBox(width: 6),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${s.serialNumber}: ${meter.serialNumber}',
                      style: const TextStyle(fontSize: 14, color: Colors.black),
                    ),
                    if (meter.housing != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.home, size: 15, color: Colors.black),
                            const SizedBox(width: 6),
                            Text(
                              meter.housing!.name,
                              style: const TextStyle(fontSize: 14, color: Colors.black),
                            ),
                          ],
                        ),
                      ),
                    if (meter.billAmount != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.attach_money, size: 15, color: Colors.green),
                            const SizedBox(width: 6),
                            Text(
                              '${meter.billAmount!.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            if (meter.billNumber != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Text(
                                  '(${meter.billNumber!})',
                                  style: const TextStyle(fontSize: 13, color: Colors.black),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (meter.notes != null && meter.notes!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.notes, size: 15, color: Colors.black),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                meter.notes!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.black),
                onSelected: (value) => _handleMenuAction(value, meter, context),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: _MenuRow(
                      icon: Icons.edit,
                      color: const Color(0xFF9AA368),
                      text: s.action_edit,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'view',
                    child: _MenuRow(
                      icon: Icons.visibility,
                      color: const Color(0xFF9AA368),
                      text: s.viewDetails,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: _MenuRow(
                      icon: Icons.delete,
                      color: Colors.red,
                      text: s.action_delete,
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

  void _handleMenuAction(String action, Meter meter, BuildContext context) {
    switch (action) {
      case 'edit':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddEditMeterScreen(meter: meter)),
        ).then((_) => _refreshMeters());
        break;
      case 'view':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MeterDetailScreen(meterId: meter.id)),
        );
        break;
      case 'delete':
        _showDeleteDialog(context, meter);
        break;
    }
  }

  Future<void> _showDeleteDialog(BuildContext context, Meter meter) async {
    final s = S.of(context);
    
    return showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 8),
            Text(s.confirmDelete, style: const TextStyle(color: Colors.black)),
          ],
        ),
        content: Text(
          '${s.confirmDeleteMeter} "${meter.name}"؟\n${s.serialNumber}: ${meter.serialNumber}',
          style: const TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel, style: const TextStyle(color: Colors.black)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await Provider.of<MeterProvider>(context, listen: false).deleteMeter(meter.id);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${s.meterDeletedSuccess} "${meter.name}"'),
                    backgroundColor: const Color(0xFF9AA368),
                  ),
                );
                _refreshMeters();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${s.deleteError}: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(s.delete, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Function(bool) onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ChoiceChip(
        selected: isSelected,
        onSelected: onSelected,
        selectedColor: const Color(0xFF9AA368),
        backgroundColor: const Color.fromARGB(255, 10, 10, 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isSelected ? const Color(0xFF9AA368) : Colors.grey.shade300),
        ),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : const Color.fromARGB(255, 240, 236, 236)),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Color.fromARGB(255, 241, 237, 237))),
          ],
        ),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color.fromARGB(255, 252, 247, 247),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(color: Colors.black)),
      ],
    );
  }
}