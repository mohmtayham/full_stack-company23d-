import 'package:flutter/material.dart';
import 'package:nabtatcompany/providers/screens/RemindersListScreen.dart';
import 'package:nabtatcompany/providers/screens/employee_filter_screen.dart';
import 'package:nabtatcompany/providers/screens/meters_screen.dart';
import 'package:nabtatcompany/providers/screens/GeneratorsListScreen.dart';
import 'package:provider/provider.dart';
import 'package:nabtatcompany/providers/screens/employees/employee_list_screen.dart';
import 'package:nabtatcompany/providers/employee_filter_provider.dart';
import 'package:nabtatcompany/providers/auth_provider.dart';
import 'package:nabtatcompany/core/guarded_screen.dart';
import 'package:nabtatcompany/generated/l10n.dart';
import 'package:nabtatcompany/services/auth_service.dart';

import 'login_screen.dart';
import 'users_screen.dart';
import 'housings_screen.dart';
import 'buildings_screen.dart';
import 'rooms_screen.dart';
import 'projects_screen.dart';

// تعريف فئة مساعدة لتخزين معلومات القائمة
class MenuItem {
  final String title;
  final IconData icon;
  final Widget screen;
  final Color color;
  final String? permission;
  final bool isProviderWrapped;

  MenuItem({
    required this.title,
    required this.icon,
    required this.screen,
    this.color = Colors.white,
    this.permission,
    this.isProviderWrapped = false,
  });
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _userName = 'Admin';

  late final List<MenuItem> _menuItems;

  String _currentScreenTitle = 'employees';
  late Widget _currentScreen;

  @override
  void initState() {
    super.initState();
    _initializeMenuItems();

    _currentScreen = _menuItems.first.screen; // أول شاشة مسموحة فقط
  }

  void _initializeMenuItems() {
    _menuItems = [
      // الصفحات الأساسية العاملة
      MenuItem(
        title: 'users',
        icon: Icons.people,
        screen: const UsersScreen(),
        color: const Color(0xFF4A90E2),
      ),
      MenuItem(
        title: 'housing',
        icon: Icons.home,
        screen: const HousingsScreen(),
        color: Colors.green,
      ),
      MenuItem(
        title: 'buildings',
        icon: Icons.business,
        screen: const BuildingsScreen(),
        color: Colors.orange,
      ),
      MenuItem(
        title: 'rooms',
        icon: Icons.meeting_room,
        screen: const RoomsScreen(),
        color: Colors.purple,
      ),
      // عنصر الموظفين مع GuardedScreen
      MenuItem(
        title: 'employees',
        icon: Icons.person,
        screen: const GuardedScreen(
          module: 'employees',
          action: 'view',
          child: EmployeeListScreen(),
        ),
        permission: 'view_employees',
        color: Colors.teal,
      ),
      MenuItem(
        title: 'employee_filter',
        icon: Icons.filter_alt,
        color: Colors.deepPurple,
        permission: 'view_employees',
        screen: ChangeNotifierProvider(
          create: (_) => EmployeeFilterProvider(),
          child: const EmployeeFilterScreen(),
        ),
        isProviderWrapped: true,
      ),
      MenuItem(
        title: 'projects',
        icon: Icons.work,
        screen: const ProjectsScreen(),
        color: Colors.brown,
      ),
      MenuItem(
        title: 'meters',
        icon: Icons.speed,
        permission: 'view_meters',
        screen: const MetersScreen(),
        color: Colors.blueGrey,
      ),
      MenuItem(
        title: 'payment_reminders',
        icon: Icons.notifications,
        screen: const RemindersListScreen(),
        color: Colors.pink,
      ),
      MenuItem(
        title: 'generators',
        icon: Icons.electrical_services,
        permission: 'view_generators',
        screen: const GeneratorsListScreen(),
        color: Colors.amber,
      ),
    ];

    // تعيين الشاشة الافتراضية
    _currentScreen = _menuItems
        .firstWhere(
          (item) => item.title == _currentScreenTitle,
          orElse: () => _menuItems.first,
        )
        .screen;
  }

  Future<void> _loadUserData() async {
    final name = await AuthService.getUserName();
    setState(() => _userName = name.toLowerCase());
  }

  Future<void> _logout() async {
    await AuthService.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _navigateToScreen(String title) {
    setState(() {
      _currentScreenTitle = title;
      // البحث عن الشاشة المقابلة وتحديثها
      _currentScreen = _menuItems
          .firstWhere(
            (item) => item.title == title,
            orElse: () => _menuItems.first,
          )
          .screen;
    });
  }

  // دالة مساعدة لبناء عنصر القائمة في الشريط الجانبي
  Widget _buildSidebarItem(String title, IconData icon, bool isSelected, VoidCallback onTap) {
    return Container(
      color: isSelected ? Colors.white : Colors.transparent,
      child: Material(
        color: isSelected ? Colors.white : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                // إضافة الأيقونة
                Icon(
                  icon,
                  color: isSelected ? Colors.grey[700] : Color(0xFF4B5320),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded( // استخدام Expanded لجعل النص يأخذ المساحة المتبقية
                  child: Text(
                    _menuLabel(title),
                    style: TextStyle(
                      color: isSelected ? Colors.grey[700] : Color(0xFF4B5320),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.visible, // السماح بعرض النص كاملاً
                    softWrap: true, // السماح بكسر السطور إذا لزم الأمر
                    maxLines: 2, // السماح بسطرين كحد أقصى
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE6E6E6),
        foregroundColor: Colors.black,
        minimumSize: const Size(80, 36),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      child: Text(title),
    );
  }

  String _menuLabel(String id) {
    final s = S.of(context);
    switch (id) {
      case 'users':
        return s.usersTitle;
      case 'employees':
        return s.employeesTitle;
      case 'employee_filter':
        return s.filterEmployeesTitle;
      case 'projects':
        return s.projectsTitle; // تمت الترجمة
      case 'meters':
        return s.metersTitle;
      case 'payment_reminders':
        return s.paymentRemindersTitle;
      case 'generators':
        return s.generatorsTitle;
      case 'logout':
        return s.logout;
      case 'housing':
        return s.housingTitle; // تم إضافتها للترجمة
      case 'buildings':
        return s.buildingsTitle; // تم إضافتها للترجمة
      case 'rooms':
        return s.roomsTitle; // تم إضافتها للترجمة
      default:
        return id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    final visibleMenuItems = _menuItems.where((item) {
      // No permission → always show
      if (item.permission == null) return true;

      // Not logged in → hide
      if (user == null) return false;

      // Admin → show everything
      if (user.type == 'admin') return true;

      // Normal user → check permission
      return user.can(item.permission!);
    }).toList();

    return Scaffold(
      body: Row(
        children: [
          // 1. الشريط الجانبي (Sidebar) - تم تغيير اللون إلى #9AA368
          Container(
            width: 250, // زيادة العرض ليتسع للنصوص الطويلة
            color: const Color(0xFF9AA368), // تغيير لون السايدبار بالكامل
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // رأس الشريط الجانبي (الشعار) - تم تحسين المساحة والخط هنا
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                  decoration: const BoxDecoration(
                    color: Color(0xFF9AA368),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    S.of(context).appName,
                    style: const TextStyle(
                      color: Color(0xFF4B5320),
                      fontWeight: FontWeight.bold,
                      fontSize: 20, // تكبير الخط ليظهر بوضوح كعنوان
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                // قائمة عناصر التنقل الأصلية
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    children: [
                      ...visibleMenuItems.map((item) {
                        final isSelected = item.title == _currentScreenTitle;
                        return _buildSidebarItem(
                          item.title,
                          item.icon,
                          isSelected,
                          () {
                            _navigateToScreen(item.title);
                          },
                        );
                      }).toList(),
                    ],
                  ),
                ),

                const Divider(color: Color(0xFF7D8A4E)), // تغيير لون الخط الفاصل ليتناسب

                // زر تسجيل الخروج
                _buildSidebarItem(
                  'logout',
                  Icons.logout,
                  false,
                  _logout,
                ),
              ],
            ),
          ),

          // 2. محتوى الشاشة الرئيسي (Main Content)
          Expanded(
            child: Container(
              color: Colors.grey[100],
              child: _currentScreen,
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String featureName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming Soon'),
        content: Text('$featureName is under development'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}