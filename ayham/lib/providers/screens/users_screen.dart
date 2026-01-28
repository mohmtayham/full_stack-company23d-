import 'package:flutter/material.dart';
import 'package:nabtatcompany/services/auth_service.dart';
import 'package:nabtatcompany/services/user_service.dart';
import 'package:provider/provider.dart';
import 'package:nabtatcompany/providers/auth_provider.dart';

import 'login_screen.dart';
import 'admin_dashboard.dart';
import 'package:nabtatcompany/generated/l10n.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  String _userName = 'Admin';
  List<dynamic> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadUsers();
  }
  
  bool _requirePermission(BuildContext context, String permissionKey, String message) {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.can(permissionKey)) return true;
    } catch (e) {
      // ignore
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.red,
      ),
    );

    return false;
  }

  Future<void> _loadUserData() async {
    final name = await AuthService.getUserName();
    setState(() => _userName = name);
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    final result = await UserService.getUsers();
    
    if (result['success'] == true) {
      final currentUser = Provider.of<AuthProvider>(context, listen: false).user;
      final currentId = currentUser != null ? currentUser.id : null;

      List<dynamic> fetched = result['users'] ?? [];
      if (currentId != null) {
        fetched = fetched.where((u) => u['id'] != currentId).toList();
      }

      setState(() {
        _users = fetched;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      _showError(result['message']);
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
        content: Text(message, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.black)),
        backgroundColor: const Color(0xFF9AA368),
      ),
    );
  }

  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => AddUserDialog(
        onUserAdded: () {
          _loadUsers();
          _showSuccess(S.of(context).userAddedSuccess);
        },
      ),
    );
  }

  void _showEditUserDialog(dynamic user) {
    showDialog(
      context: context,
      builder: (context) => EditUserDialog(
        user: user,
        onUserUpdated: () {
          _loadUsers();
          _showSuccess(S.of(context).userUpdatedSuccess);
        },
      ),
    );
  }

  Future<void> _deleteUser(int userId) async {
      final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          S.of(context).confirmDeleteUserTitle,
          style: const TextStyle(color: Colors.black),
        ),
        content: Text(
          S.of(context).confirmDeleteUserContent,
          style: const TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              S.of(context).cancel,
              style: const TextStyle(color: Colors.black),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              S.of(context).delete,
              style: const TextStyle(color: Color(0xFF9AA368)),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await UserService.deleteUser(userId);
      if (result['success'] == true) {
        _loadUsers();
        _showSuccess(S.of(context).userDeletedSuccess);
      } else {
        _showError(result['message']);
      }
    }
  }

  void _goBackToDashboard() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AdminDashboard()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.usersManagementTitle,
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: const Color(0xFF9AA368),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _goBackToDashboard,
          tooltip: s.backToDashboard,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1, color: Colors.black),
            tooltip: s.addUser,
            onPressed: _showAddUserDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadUsers,
            tooltip: s.refreshList,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: _logout,
            tooltip: s.logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF9AA368)),
            )
          : _users.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        s.noUsersYet,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        s.pressAddToCreateUser,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: ListView.builder(
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          elevation: 1,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF9AA368),
                              child: Text(
                                user['name'][0],
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                            title: Text(
                              user['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user['email'],
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                if (user['permissions'] != null && 
                                    (user['permissions'] as List).isNotEmpty)
                                  Text(
                                    '${(user['permissions'] as List).length} ${s.actions.toLowerCase()}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.black,
                                    ),
                                  ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FutureBuilder<bool>(
                                  future: AuthService.can('users', 'update'),
                                  builder: (context, snapshot) {
                                    if (snapshot.data == true) {
                                      return IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Color(0xFF9AA368),
                                          size: 20,
                                        ),
                                        tooltip: s.action_edit,
                                        onPressed: () {
                                          if (_requirePermission(context, 'update_users', s.forbidden_edit)) {
                                            _showEditUserDialog(user);
                                          }
                                        },
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  onPressed: () => _deleteUser(user['id']),
                                  tooltip: s.delete,
                                ),
                              ],
                            ),
                            onTap: () => _showEditUserDialog(user),
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FutureBuilder<bool>(
        future: AuthService.can('users', 'create'),
        builder: (context, snapshot) {
          if (snapshot.data == true) {
            return FloatingActionButton(
              onPressed: _showAddUserDialog,
              backgroundColor: const Color(0xFF9AA368),
              child: const Icon(Icons.add, color: Colors.black),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class AddUserDialog extends StatefulWidget {
  final VoidCallback onUserAdded;

  const AddUserDialog({
    super.key,
    required this.onUserAdded,
  });

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final Map<String, String> _simplePermissions = {
    'view_all': 'view all screen', 
    'add': 'إضافة جديد',
    'update': 'تعديل',
    'destroy': 'حذف',
    'add_users': 'add user',
    'update_users': 'edit user',
    'destroy_users': 'delete user',
    'view_employees': 'عرض الموظفين',
    'store_employees': 'إضافة موظف',
    'update_employees': 'تعديل موظف',
    'destroy_employees': 'حذف موظف',
  };
  
  final Set<String> _selectedPermissions = {};
  bool _isLoading = false;
  bool _giveAllPermissions = false;

  void _togglePermission(String permission, bool? value) {
    setState(() {
      if (value == true) {
        _selectedPermissions.add(permission);
      } else {
        _selectedPermissions.remove(permission);
      }
    });
  }

  void _toggleAllPermissions(bool? value) {
    setState(() {
      _giveAllPermissions = value ?? false;
      if (_giveAllPermissions) {
        _selectedPermissions.addAll(_simplePermissions.keys);
      } else {
        _selectedPermissions.clear();
      }
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      List<String> permissions = [];
      
      if (_giveAllPermissions) {
        final List<String> allResources = [
          'users', 'employees', 'housings', 'buildings', 
          'rooms', 'projects', 'cases', 'meters', 
          'payment-reminders', 'generators'
        ];
        
        final List<String> allActions = ['index', 'store', 'show', 'update', 'destroy', 'print', 'filter'];
        
        for (var resource in allResources) {
          for (var action in allActions) {
            permissions.add('${action}_${resource}');
          }
        }
      } else {
        for (var permission in _selectedPermissions) {
          permissions.add(permission);
        }
      }

      final result = await UserService.addUser(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        permissions: permissions,
      );

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        Navigator.pop(context);
        widget.onUserAdded();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'],
              style: const TextStyle(color: Colors.black),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: const BoxDecoration(
                      color: Color(0xFF9AA368),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person_add, color: Colors.black, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          s.addUser,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: s.col_name,
                            labelStyle: const TextStyle(color: Colors.black),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            contentPadding: const EdgeInsets.all(10),
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 13, color: Colors.black),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return s.required;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: s.usernameOrEmail,
                            labelStyle: const TextStyle(color: Colors.black),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            contentPadding: const EdgeInsets.all(10),
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 13, color: Colors.black),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return s.required;
                            }
                            if (!value.contains('@')) {
                              return 'يرجى إدخال بريد إلكتروني صالح';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: s.password,
                            labelStyle: const TextStyle(color: Colors.black),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            contentPadding: const EdgeInsets.all(10),
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 13, color: Colors.black),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return s.required;
                            }
                            if (value.length < 6) {
                              return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.security, size: 16, color: Color(0xFF9AA368)),
                              const SizedBox(width: 6),
                              Text(
                                'صلاحيات المستخدم',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _giveAllPermissions,
                                onChanged: _toggleAllPermissions,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'منح كل الصلاحيات',
                                style: TextStyle(fontSize: 13, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        Container(
                          constraints: const BoxConstraints(maxHeight: 180),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Scrollbar(
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(8),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 4,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 4,
                              ),
                              itemCount: _simplePermissions.length,
                              itemBuilder: (context, index) {
                                final permissionKey = _simplePermissions.keys.elementAt(index);
                                final permissionLabel = _simplePermissions[permissionKey]!;
                                
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: _selectedPermissions.contains(permissionKey),
                                        onChanged: (value) => _togglePermission(permissionKey, value),
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      const SizedBox(width: 2),
                                      Expanded(
                                        child: Text(
                                          permissionLabel,
                                          style: const TextStyle(fontSize: 12, color: Colors.black),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(
                        top: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          ),
                          child: Text(
                            s.cancel,
                            style: const TextStyle(fontSize: 13, color: Colors.black),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9AA368),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(color: Colors.black),
                                )
                              : Text(
                                  s.addUser,
                                  style: const TextStyle(fontSize: 13, color: Colors.black),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}

class EditUserDialog extends StatefulWidget {
  final dynamic user;
  final VoidCallback onUserUpdated;

  const EditUserDialog({
    super.key,
    required this.user,
    required this.onUserUpdated,
  });

  @override
  State<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<EditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final Map<String, String> _simplePermissions = {
    'view_all': 'عرض الكل', 
    'view_employees': 'عرض الموظفين',
    'add_employees': 'إضافة موظف',
    'update_employees': 'تعديل موظف',
    'destroy_employees': 'حذف موظف',
    'print_employees': 'طباعة الموظفين',
    'add_users': 'add user',
    'update_users': 'edit user',
    'destroy_users': 'delete user',
    'view_users': 'عرض المستخدمين',
    'view_projects': 'عرض المشاريع',
    'view_meters': 'عرض العدادات',
    'view_generators': 'عرض المولدات',
  };
  
  final Set<String> _selectedPermissions = {};
  bool _isLoading = false;
  bool _giveAllPermissions = false;
  bool _changePassword = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    _nameController.text = widget.user['name'];
    _emailController.text = widget.user['email'];
    
    if (widget.user['permissions'] != null && widget.user['permissions'] is List) {
      final List<dynamic> userPermissions = widget.user['permissions'];
      
      for (var permission in userPermissions) {
        if (_simplePermissions.containsKey(permission)) {
          _selectedPermissions.add(permission);
        }
      }
      
      if (userPermissions.length > 5) {
        _giveAllPermissions = true;
      }
    }
  }

  void _togglePermission(String permission, bool? value) {
    setState(() {
      if (value == true) {
        _selectedPermissions.add(permission);
      } else {
        _selectedPermissions.remove(permission);
      }
    });
  }

  void _toggleAllPermissions(bool? value) {
    setState(() {
      _giveAllPermissions = value ?? false;
      if (_giveAllPermissions) {
        _selectedPermissions.addAll(_simplePermissions.keys);
      } else {
        _selectedPermissions.clear();
      }
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      List<String> permissions = [];
      
      if (_giveAllPermissions) {
        final List<String> allResources = [
          'users', 'employees', 'housings', 'buildings', 
          'rooms', 'projects', 'cases', 'meters', 
          'payment-reminders', 'generators'
        ];
        
        final List<String> allActions = ['index', 'store', 'show', 'update', 'destroy', 'print', 'filter'];
        
        for (var resource in allResources) {
          for (var action in allActions) {
            permissions.add('${action}_${resource}');
          }
        }
      } else {
        permissions = _selectedPermissions.toList();
      }

      final result = await UserService.updateUser(
        userId: widget.user['id'],
        name: _nameController.text,
        email: _emailController.text,
        password: _changePassword ? _passwordController.text : null,
        permissions: permissions,
      );

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        Navigator.pop(context);
        widget.onUserUpdated();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'],
              style: const TextStyle(color: Colors.black),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: const BoxDecoration(
                      color: Color(0xFF9AA368),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.edit, color: Colors.black, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          s.editEmployee,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: s.col_name,
                            labelStyle: const TextStyle(color: Colors.black),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            contentPadding: const EdgeInsets.all(10),
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 13, color: Colors.black),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return s.required;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: s.usernameOrEmail,
                            labelStyle: const TextStyle(color: Colors.black),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            contentPadding: const EdgeInsets.all(10),
                            isDense: true,
                          ),
                          style: const TextStyle(fontSize: 13, color: Colors.black),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return s.required;
                            }
                            if (!value.contains('@')) {
                              return 'يرجى إدخال بريد إلكتروني صالح';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _changePassword,
                                onChanged: (value) => setState(() => _changePassword = value ?? false),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                s.changePassword,
                                style: const TextStyle(fontSize: 13, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                        
                        if (_changePassword)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: 'كلمة المرور الجديدة',
                                labelStyle: const TextStyle(color: Colors.black),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(4),
                                  borderSide: const BorderSide(color: Colors.grey),
                                ),
                                contentPadding: const EdgeInsets.all(10),
                                isDense: true,
                              ),
                              style: const TextStyle(fontSize: 13, color: Colors.black),
                              validator: (value) {
                                if (_changePassword && (value == null || value.isEmpty)) {
                                  return s.required;
                                }
                                if (_changePassword && value != null && value.length < 6) {
                                  return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                                }
                                return null;
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.security, size: 16, color: Color(0xFF9AA368)),
                              const SizedBox(width: 6),
                              Text(
                                'صلاحيات المستخدم',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _giveAllPermissions,
                                onChanged: _toggleAllPermissions,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'منح كل الصلاحيات',
                                style: TextStyle(fontSize: 13, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        Container(
                          constraints: const BoxConstraints(maxHeight: 180),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Scrollbar(
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(8),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 4,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 4,
                              ),
                              itemCount: _simplePermissions.length,
                              itemBuilder: (context, index) {
                                final permissionKey = _simplePermissions.keys.elementAt(index);
                                final permissionLabel = _simplePermissions[permissionKey]!;
                                
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: _selectedPermissions.contains(permissionKey),
                                        onChanged: (value) => _togglePermission(permissionKey, value),
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      const SizedBox(width: 2),
                                      Expanded(
                                        child: Text(
                                          permissionLabel,
                                          style: const TextStyle(fontSize: 12, color: Colors.black),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(
                        top: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          ),
                          child: Text(
                            s.cancel,
                            style: const TextStyle(fontSize: 13, color: Colors.black),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9AA368),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(color: Colors.black),
                                )
                              : Text(
                                  s.saveEmployee,
                                  style: const TextStyle(fontSize: 13, color: Colors.black),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}