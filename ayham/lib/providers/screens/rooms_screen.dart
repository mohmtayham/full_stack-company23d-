import 'package:flutter/material.dart';
import 'package:nabtatcompany/models/building_model.dart';
import 'package:nabtatcompany/models/room_model.dart';
import 'package:nabtatcompany/services/auth_service.dart';
import 'package:nabtatcompany/services/building_service.dart';
import 'package:nabtatcompany/services/room_service.dart';
import 'package:nabtatcompany/generated/l10n.dart';

import 'login_screen.dart';
import 'admin_dashboard.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  List<Room> _rooms = [];
  List<Building> _buildings = [];
  bool _loading = true;
  String _filterText = '';
  int? _selectedBuildingId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        RoomService.getRooms(buildingId: _selectedBuildingId),
        BuildingService.getBuildings(),
      ]);
      
      setState(() {
        _rooms = results[0] as List<Room>;
        _buildings = results[1] as List<Building>;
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
    final s = S.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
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

  void _showAddRoomDialog() {
    final s = S.of(context);
    if (_buildings.isEmpty) {
      _showError(s.noBuildingsAvailable);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: AddRoomDialog(
            buildings: _buildings,
            onRoomAdded: () {
              _loadData();
              final s = S.of(context);
              _showSuccess(s.roomAddedSuccess);
            },
          ),
        ),
      ),
    );
  }

  void _showEditRoomDialog(Room room) {
    final s = S.of(context);
    if (_buildings.isEmpty) {
      _showError(s.noBuildingsAvailable);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: EditRoomDialog(
            room: room,
            buildings: _buildings,
            onRoomUpdated: () {
              _loadData();
              final s = S.of(context);
              _showSuccess(s.roomUpdatedSuccess);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _deleteRoom(int roomId) async {
    final s = S.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteRoom),
        content: Text(s.confirmDeleteRoom),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              s.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await RoomService.deleteRoom(roomId);
        await _loadData();
        _showSuccess(s.roomDeletedSuccess);
      } catch (e) {
        _showError(e.toString());
      }
    }
  }

  List<Room> get _filteredRooms {
    if (_filterText.isEmpty && _selectedBuildingId == null) return _rooms;
    
    final filter = _filterText.toLowerCase();
    
    return _rooms.where((room) {
      final name = room.name.toLowerCase();
      final buildingName = room.buildingName.toLowerCase();
      final status = room.status.toLowerCase();
      
      if (_selectedBuildingId != null && room.buildingId != _selectedBuildingId) {
        return false;
      }
      
      if (_filterText.isNotEmpty) {
        return name.contains(filter) || 
               buildingName.contains(filter) ||
               status.contains(filter);
      }
      
      return true;
    }).toList();
  }

  String _getStatusText(String status) {
    final s = S.of(context);
    switch (status) {
      case 'مشغولة':
        return s.roomStatusOccupied;
      case 'فارغة':
        return s.roomStatusEmpty;
      case 'تحت الصيانة':
        return s.roomStatusMaintenance;
      case 'مغلقة':
        return s.roomStatusClosed;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'مشغولة':
        return Colors.red;
      case 'فارغة':
        return Colors.green;
      case 'تحت الصيانة':
        return Colors.orange;
      case 'مغلقة':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'مشغولة':
        return Icons.bed;
      case 'فارغة':
        return Icons.bed_outlined;
      case 'تحت الصيانة':
        return Icons.build;
      case 'مغلقة':
        return Icons.lock;
      default:
        return Icons.meeting_room;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(s.roomsTitle),
backgroundColor: const Color(0xFF9AA368),

        foregroundColor: const Color.fromARGB(255, 0, 0, 0),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBackToDashboard,
          tooltip: s.backToDashboard,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: s.refresh,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: s.logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.filterRooms,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    DropdownButtonFormField<int?>(
                      value: _selectedBuildingId,
                      decoration: InputDecoration(
                        labelText: s.filterByBuilding,
                        labelStyle: const TextStyle(color: Colors.black),
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(10),
                      ),
                      style: const TextStyle(color: Colors.black),
                      dropdownColor: const Color(0xFF9AA368),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(s.allBuildings, style: const TextStyle(color: Colors.black)),
                        ),
                        ..._buildings.map((building) {
                          return DropdownMenuItem<int?>(
                            value: building.id,
                            child: Text(building.name, style: const TextStyle(color: Colors.black)),
                          );
                        }).toList(),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedBuildingId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    
                    TextField(
                      decoration: InputDecoration(
                        hintText: s.searchRoomsHint,
                        hintStyle: const TextStyle(color: Colors.black54),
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
                    const SizedBox(height: 8),
                    Text(
                      '${s.numberOfRooms} ${_filteredRooms.length}',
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
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF556B2F)))
                : _rooms.isEmpty
                    ? _buildEmptyState()
                    : _buildRoomList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddRoomDialog,
        backgroundColor: const Color(0xFF6B8E23),
        foregroundColor: const Color.fromARGB(255, 15, 15, 15),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    final s = S.of(context);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.meeting_room_outlined, size: 70, color: Color(0xFF9AA368)),
            const SizedBox(height: 16),
            Text(
              s.noRoomsYet,
              style: const TextStyle(fontSize: 16, color: Colors.black),
            ),
            const SizedBox(height: 12),
            Text(
              s.pressAddToCreateRoom,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            if (_buildings.isEmpty)
              Column(
                children: [
                  const SizedBox(height: 16),
                  Text(
                    s.addBuildingFirst,
                    style: const TextStyle(fontSize: 14, color: Colors.red),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const AdminDashboard()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B8E23),
                    ),
                    child: Text(s.goToBuildings, style: const TextStyle(color: Color.fromARGB(255, 10, 10, 10))),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomList() {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF556B2F),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _filteredRooms.length,
        itemBuilder: (context, index) {
          final room = _filteredRooms[index];
          return _buildRoomCard(room);
        },
      ),
    );
  }

  Widget _buildRoomCard(Room room) {
    final s = S.of(context);
    final statusText = _getStatusText(room.status);
    final statusColor = _getStatusColor(room.status);
    final statusIcon = _getStatusIcon(room.status);
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      child: InkWell(
        onTap: () => _showEditRoomDialog(room),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: statusColor.withOpacity(0.2),
                radius: 20,
                child: Icon(
                  statusIcon,
                  color: statusColor,
                  size: 20,
                ),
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
                            room.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: statusColor),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    
                    if (room.buildingName.isNotEmpty)
                      _buildInfoRow('${s.building}:', room.buildingName),
                    
                    Row(
                      children: [
                        if (room.bedsCount != null)
                          Expanded(
                            child: _buildInfoRow('${s.bedsCount}:', '${room.bedsCount}'),
                          ),
                        if (room.residentsCount != null)
                          Expanded(
                            child: _buildInfoRow('${s.residentsCount}:', '${room.residentsCount}'),
                          ),
                      ],
                    ),
                    
                    if (room.notes != null && room.notes!.isNotEmpty)
                      _buildInfoRow('${s.notes}:', room.notes!),
                  ],
                ),
              ),
              
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20, color: Color(0xFF556B2F)),
                    onPressed: () => _showEditRoomDialog(room),
                    tooltip: s.action_edit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                    onPressed: () => _deleteRoom(room.id),
                    tooltip: s.action_delete,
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
          style: const TextStyle(fontSize: 12, color: Colors.black),
          children: [
            TextSpan(
              text: label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class AddRoomDialog extends StatefulWidget {
  final List<Building> buildings;
  final VoidCallback onRoomAdded;

  const AddRoomDialog({
    super.key,
    required this.buildings,
    required this.onRoomAdded,
  });

  @override
  State<AddRoomDialog> createState() => _AddRoomDialogState();
}

class _AddRoomDialogState extends State<AddRoomDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bedsCountController = TextEditingController();
  final _residentsCountController = TextEditingController();
  final _notesController = TextEditingController();
  int? _selectedBuildingId;
  String _selectedStatus = 'فارغة';
  bool _isLoading = false;

  final List<String> _statusOptions = [
    'مشغولة',
    'فارغة',
    'تحت الصيانة',
    'مغلقة'
  ];

  Future<void> _submit() async {
    final s = S.of(context);
    if (_formKey.currentState!.validate()) {
      if (_selectedBuildingId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.pleaseSelectBuilding),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        await RoomService.addRoom(
          name: _nameController.text,
          buildingId: _selectedBuildingId!,
          bedsCount: _bedsCountController.text.isNotEmpty
              ? int.tryParse(_bedsCountController.text)
              : null,
          residentsCount: _residentsCountController.text.isNotEmpty
              ? int.tryParse(_residentsCountController.text)
              : null,
          status: _selectedStatus,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        );

        Navigator.pop(context);
        widget.onRoomAdded();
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

  String? _validateRequired(String? value, String fieldName) {
    final s = S.of(context);
    if (value == null || value.isEmpty) {
      return '${s.pleaseEnter} $fieldName';
    }
    return null;
  }

  String? _validateNumber(String? value, String fieldName) {
    final s = S.of(context);
    if (value == null || value.isEmpty) return null;
    if (int.tryParse(value) == null) {
      return s.invalidNumber;
    }
    return null;
  }

  String _getStatusText(String status) {
    final s = S.of(context);
    switch (status) {
      case 'مشغولة':
        return s.roomStatusOccupied;
      case 'فارغة':
        return s.roomStatusEmpty;
      case 'تحت الصيانة':
        return s.roomStatusMaintenance;
      case 'مغلقة':
        return s.roomStatusClosed;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'مشغولة':
        return Colors.red;
      case 'فارغة':
        return Colors.green;
      case 'تحت الصيانة':
        return Colors.orange;
      case 'مغلقة':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  s.addNewRoom,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: '${s.roomName} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => _validateRequired(value, s.roomName.toLowerCase()),
              ),
              const SizedBox(height: 12),
              
              DropdownButtonFormField<int>(
                value: _selectedBuildingId,
                decoration: InputDecoration(
                  labelText: '${s.building} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                dropdownColor: const Color(0xFFF5F5DC),
                items: widget.buildings.map((building) {
                  return DropdownMenuItem<int>(
                    value: building.id,
                    child: Text(building.name, style: const TextStyle(color: Colors.black)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedBuildingId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return s.pleaseSelectBuilding;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: InputDecoration(
                  labelText: '${s.roomStatus} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                dropdownColor: const Color(0xFFF5F5DC),
                items: _statusOptions.map((status) {
                  final statusColor = _getStatusColor(status);
                  final statusText = _getStatusText(status);
                  
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(statusText, style: const TextStyle(color: Colors.black)),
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
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bedsCountController,
                      decoration: InputDecoration(
                        labelText: s.bedsCount,
                        labelStyle: const TextStyle(color: Colors.black),
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(10),
                      ),
                      style: const TextStyle(color: Colors.black),
                      keyboardType: TextInputType.number,
                      validator: (value) => _validateNumber(value, s.bedsCount),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _residentsCountController,
                      decoration: InputDecoration(
                        labelText: s.residentsCount,
                        labelStyle: const TextStyle(color: Colors.black),
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(10),
                      ),
                      style: const TextStyle(color: Colors.black),
                      keyboardType: TextInputType.number,
                      validator: (value) => _validateNumber(value, s.residentsCount),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: s.notes,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                maxLines: 3,
              ),
              
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      child: Text(
                        s.cancel,
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B8E23),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white),
                            )
                          : Text(
                              s.addRoom,
                              style: const TextStyle(color: Colors.white),
                            ),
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

  @override
  void dispose() {
    _nameController.dispose();
    _bedsCountController.dispose();
    _residentsCountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

class EditRoomDialog extends StatefulWidget {
  final Room room;
  final List<Building> buildings;
  final VoidCallback onRoomUpdated;

  const EditRoomDialog({
    super.key,
    required this.room,
    required this.buildings,
    required this.onRoomUpdated,
  });

  @override
  State<EditRoomDialog> createState() => _EditRoomDialogState();
}

class _EditRoomDialogState extends State<EditRoomDialog> {
  late final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.room.name);
  late final _bedsCountController = TextEditingController(
      text: widget.room.bedsCount?.toString() ?? '');
  late final _residentsCountController = TextEditingController(
      text: widget.room.residentsCount?.toString() ?? '');
  late final _notesController = TextEditingController(text: widget.room.notes ?? '');
  late int? _selectedBuildingId = widget.room.buildingId;
  late String _selectedStatus = widget.room.status;
  bool _isLoading = false;

  final List<String> _statusOptions = [
    'مشغولة',
    'فارغة',
    'تحت الصيانة',
    'مغلقة'
  ];

  Future<void> _submit() async {
    final s = S.of(context);
    if (_formKey.currentState!.validate()) {
      if (_selectedBuildingId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.pleaseSelectBuilding),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        await RoomService.updateRoom(
          id: widget.room.id,
          name: _nameController.text,
          buildingId: _selectedBuildingId!,
          bedsCount: _bedsCountController.text.isNotEmpty
              ? int.tryParse(_bedsCountController.text)
              : null,
          residentsCount: _residentsCountController.text.isNotEmpty
              ? int.tryParse(_residentsCountController.text)
              : null,
          status: _selectedStatus,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        );

        Navigator.pop(context);
        widget.onRoomUpdated();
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

  String? _validateRequired(String? value, String fieldName) {
    final s = S.of(context);
    if (value == null || value.isEmpty) {
      return '${s.pleaseEnter} $fieldName';
    }
    return null;
  }

  String? _validateNumber(String? value, String fieldName) {
    final s = S.of(context);
    if (value == null || value.isEmpty) return null;
    if (int.tryParse(value) == null) {
      return s.invalidNumber;
    }
    return null;
  }

  String _getStatusText(String status) {
    final s = S.of(context);
    switch (status) {
      case 'مشغولة':
        return s.roomStatusOccupied;
      case 'فارغة':
        return s.roomStatusEmpty;
      case 'تحت الصيانة':
        return s.roomStatusMaintenance;
      case 'مغلقة':
        return s.roomStatusClosed;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'مشغولة':
        return Colors.red;
      case 'فارغة':
        return Colors.green;
      case 'تحت الصيانة':
        return Colors.orange;
      case 'مغلقة':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  s.editRoom,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: '${s.roomName} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => _validateRequired(value, s.roomName.toLowerCase()),
              ),
              const SizedBox(height: 12),
              
              DropdownButtonFormField<int>(
                value: _selectedBuildingId,
                decoration: InputDecoration(
                  labelText: '${s.building} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                dropdownColor: const Color(0xFFF5F5DC),
                items: widget.buildings.map((building) {
                  return DropdownMenuItem<int>(
                    value: building.id,
                    child: Text(building.name, style: const TextStyle(color: Colors.black)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedBuildingId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return s.pleaseSelectBuilding;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: InputDecoration(
                  labelText: '${s.roomStatus} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                dropdownColor: const Color(0xFFF5F5DC),
                items: _statusOptions.map((status) {
                  final statusColor = _getStatusColor(status);
                  final statusText = _getStatusText(status);
                  
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(statusText, style: const TextStyle(color: Colors.black)),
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
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bedsCountController,
                      decoration: InputDecoration(
                        labelText: s.bedsCount,
                        labelStyle: const TextStyle(color: Colors.black),
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(10),
                      ),
                      style: const TextStyle(color: Colors.black),
                      keyboardType: TextInputType.number,
                      validator: (value) => _validateNumber(value, s.bedsCount),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _residentsCountController,
                      decoration: InputDecoration(
                        labelText: s.residentsCount,
                        labelStyle: const TextStyle(color: Colors.black),
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(10),
                      ),
                      style: const TextStyle(color: Colors.black),
                      keyboardType: TextInputType.number,
                      validator: (value) => _validateNumber(value, s.residentsCount),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: s.notes,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(10),
                ),
                style: const TextStyle(color: Colors.black),
                maxLines: 3,
              ),
              
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      child: Text(
                        s.cancel,
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B8E23),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white),
                            )
                          : Text(
                              s.saveChanges,
                              style: const TextStyle(color: Color.fromARGB(255, 12, 12, 12)),
                            ),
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

  @override
  void dispose() {
    _nameController.dispose();
    _bedsCountController.dispose();
    _residentsCountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}