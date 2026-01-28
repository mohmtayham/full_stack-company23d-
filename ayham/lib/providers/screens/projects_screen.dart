import 'package:flutter/material.dart';
import 'package:nabtatcompany/models/project_model.dart';
import 'package:nabtatcompany/services/auth_service.dart';
import 'package:nabtatcompany/services/project_service.dart';
import 'package:nabtatcompany/generated/l10n.dart';

import 'login_screen.dart';
import 'admin_dashboard.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<Project> _projects = [];
  bool _loading = true;
  String _filterText = '';

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() => _loading = true);
    try {
      final projects = await ProjectService.getProjects(search: _filterText.isNotEmpty ? _filterText : null);
      setState(() {
        _projects = projects;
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

  void _showAddProjectDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: AddProjectDialog(
            onProjectAdded: () {
              _loadProjects();
              final s = S.of(context);
              _showSuccess(s.projectAddedSuccess);
            },
          ),
        ),
      ),
    );
  }

  void _showEditProjectDialog(Project project) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: EditProjectDialog(
            project: project,
            onProjectUpdated: () {
              _loadProjects();
              final s = S.of(context);
              _showSuccess(s.projectUpdatedSuccess);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _deleteProject(int projectId) async {
    final s = S.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteProject),
        content: Text(s.confirmDeleteProject),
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
        await ProjectService.deleteProject(projectId);
        await _loadProjects();
        _showSuccess(s.projectDeletedSuccess);
      } catch (e) {
        _showError(e.toString());
      }
    }
  }

  List<Project> get _filteredProjects {
    if (_filterText.isEmpty) return _projects;
    
    final filter = _filterText.toLowerCase();
    
    return _projects.where((project) {
      final name = project.name.toLowerCase();
      final code = project.code.toLowerCase();
      final managerName = project.managerName?.toLowerCase() ?? '';
      
      return name.contains(filter) || 
             code.contains(filter) ||
             managerName.contains(filter);
    }).toList();
  }

  String _getStatusText(String status) {
    final s = S.of(context);
    switch (status) {
      case 'منتهي':
        return s.projectStatusCompleted;
      case 'قائم':
        return s.projectStatusActive;
      case 'سلم':
        return s.projectStatusHandedOver;
      case 'يتمدد':
        return s.projectStatusExtended;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'منتهي':
        return Colors.green;
      case 'قائم':
        return Colors.blue;
      case 'سلم':
        return Colors.orange;
      case 'يتمدد':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'منتهي':
        return Icons.check_circle;
      case 'قائم':
        return Icons.play_arrow;
      case 'سلم':
        return Icons.handshake;
      case 'يتمدد':
        return Icons.timeline;
      default:
        return Icons.work;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(s.projectsTitle),
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: const Color.fromARGB(255, 19, 18, 18),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBackToDashboard,
          tooltip: s.backToDashboard,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProjects,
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
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 2,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.searchProjects,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: InputDecoration(
                        hintText: s.searchProjectsHint,
                        hintStyle: const TextStyle(color: Colors.black54),
                        prefixIcon: const Icon(Icons.search, color: Colors.black),
                        border: const OutlineInputBorder(),
                        suffixIcon: _filterText.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.black),
                                onPressed: () {
                                  setState(() => _filterText = '');
                                  _loadProjects();
                                },
                              )
                            : null,
                      ),
                      style: const TextStyle(color: Colors.black),
                      onChanged: (value) {
                        setState(() => _filterText = value);
                        // بحث تلقائي بعد تأخير
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (_filterText == value) {
                            _loadProjects();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${s.numberOfProjects} ${_filteredProjects.length}',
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
                : _projects.isEmpty
                    ? _buildEmptyState()
                    : _buildProjectList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProjectDialog,
        backgroundColor: const Color(0xFF9AA368),
        foregroundColor: const Color.fromARGB(255, 14, 13, 13),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    final s = S.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.work_outline, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            s.noProjectsYet,
            style: const TextStyle(fontSize: 18, color: Colors.black),
          ),
          const SizedBox(height: 20),
          Text(
            s.pressAddToCreateProject,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _showAddProjectDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B8E23),
            ),
            child: Text(s.addFirstProject, style: const TextStyle(color: Color.fromARGB(255, 10, 10, 10))),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectList() {
    return RefreshIndicator(
      onRefresh: _loadProjects,
      color: const Color(0xFF9AA368),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredProjects.length,
        itemBuilder: (context, index) {
          final project = _filteredProjects[index];
          return _buildProjectCard(project);
        },
      ),
    );
  }

  Widget _buildProjectCard(Project project) {
    final s = S.of(context);
    final statusText = _getStatusText(project.status);
    final statusColor = _getStatusColor(project.status);
    final statusIcon = _getStatusIcon(project.status);
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      child: InkWell(
        onTap: () => _showEditProjectDialog(project),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: statusColor.withOpacity(0.2),
                radius: 25,
                child: Icon(
                  statusIcon,
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            project.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: statusColor),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    
                    _buildInfoRow('${s.projectCode}:', project.code),
                    
                    if (project.location != null && project.location!.isNotEmpty)
                      _buildInfoRow('${s.projectLocation}:', project.location!),
                    
                    if (project.managerName != null && project.managerName!.isNotEmpty)
                      _buildInfoRow('${s.projectManager}:', project.managerName!),
                    
                    if (project.notes != null && project.notes!.isNotEmpty)
                      _buildInfoRow('${s.notes}:', project.notes!),
                  ],
                ),
              ),
              
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color(0xFF9AA368)),
                    onPressed: () => _showEditProjectDialog(project),
                    tooltip: s.action_edit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteProject(project.id),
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
          style: const TextStyle(fontSize: 14, color: Colors.black),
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

class AddProjectDialog extends StatefulWidget {
  final VoidCallback onProjectAdded;

  const AddProjectDialog({
    super.key,
    required this.onProjectAdded,
  });

  @override
  State<AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends State<AddProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _locationController = TextEditingController();
  final _managerNameController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedStatus = 'قائم';
  bool _isLoading = false;

  final List<String> _statusOptions = [
    'منتهي',
    'قائم',
    'سلم',
    'يتمدد'
  ];

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await ProjectService.addProject(
          name: _nameController.text,
          code: _codeController.text,
          location: _locationController.text.isNotEmpty ? _locationController.text : null,
          managerName: _managerNameController.text.isNotEmpty ? _managerNameController.text : null,
          status: _selectedStatus,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        );

        Navigator.pop(context);
        widget.onProjectAdded();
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

  String _getStatusText(String status) {
    final s = S.of(context);
    switch (status) {
      case 'منتهي':
        return s.projectStatusCompleted;
      case 'قائم':
        return s.projectStatusActive;
      case 'سلم':
        return s.projectStatusHandedOver;
      case 'يتمدد':
        return s.projectStatusExtended;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'منتهي':
        return Colors.green;
      case 'قائم':
        return Colors.blue;
      case 'سلم':
        return Colors.orange;
      case 'يتمدد':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  s.addNewProject,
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
                  labelText: '${s.projectName} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => _validateRequired(value, s.projectName.toLowerCase()),
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: '${s.projectCode} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => _validateRequired(value, s.projectCode.toLowerCase()),
              ),
              const SizedBox(height: 12),
              
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: InputDecoration(
                  labelText: '${s.projectStatus} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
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
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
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
              
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: s.projectLocation,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _managerNameController,
                decoration: InputDecoration(
                  labelText: s.projectManager,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: s.notes,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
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
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white),
                            )
                          : Text(
                              s.addProject,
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
    _codeController.dispose();
    _locationController.dispose();
    _managerNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

class EditProjectDialog extends StatefulWidget {
  final Project project;
  final VoidCallback onProjectUpdated;

  const EditProjectDialog({
    super.key,
    required this.project,
    required this.onProjectUpdated,
  });

  @override
  State<EditProjectDialog> createState() => _EditProjectDialogState();
}

class _EditProjectDialogState extends State<EditProjectDialog> {
  late final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.project.name);
  late final _codeController = TextEditingController(text: widget.project.code);
  late final _locationController = TextEditingController(text: widget.project.location ?? '');
  late final _managerNameController = TextEditingController(text: widget.project.managerName ?? '');
  late final _notesController = TextEditingController(text: widget.project.notes ?? '');
  late String _selectedStatus = widget.project.status;
  bool _isLoading = false;

  final List<String> _statusOptions = [
    'منتهي',
    'قائم',
    'سلم',
    'يتمدد'
  ];

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await ProjectService.updateProject(
          id: widget.project.id,
          name: _nameController.text,
          code: _codeController.text,
          location: _locationController.text.isNotEmpty ? _locationController.text : null,
          managerName: _managerNameController.text.isNotEmpty ? _managerNameController.text : null,
          status: _selectedStatus,
          notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        );

        Navigator.pop(context);
        widget.onProjectUpdated();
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

  String _getStatusText(String status) {
    final s = S.of(context);
    switch (status) {
      case 'منتهي':
        return s.projectStatusCompleted;
      case 'قائم':
        return s.projectStatusActive;
      case 'سلم':
        return s.projectStatusHandedOver;
      case 'يتمدد':
        return s.projectStatusExtended;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'منتهي':
        return Colors.green;
      case 'قائم':
        return Colors.blue;
      case 'سلم':
        return Colors.orange;
      case 'يتمدد':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  s.editProject,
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
                  labelText: '${s.projectName} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => _validateRequired(value, s.projectName.toLowerCase()),
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: '${s.projectCode} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
                validator: (value) => _validateRequired(value, s.projectCode.toLowerCase()),
              ),
              const SizedBox(height: 12),
              
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: InputDecoration(
                  labelText: '${s.projectStatus} *',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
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
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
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
              
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: s.projectLocation,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _managerNameController,
                decoration: InputDecoration(
                  labelText: s.projectManager,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(height: 12),
              
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: s.notes,
                  labelStyle: const TextStyle(color: Colors.black),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.all(12),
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
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white),
                            )
                          : Text(
                              s.saveChanges,
                              style: const TextStyle(color: Color.fromARGB(255, 8, 8, 8)),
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
    _codeController.dispose();
    _locationController.dispose();
    _managerNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}