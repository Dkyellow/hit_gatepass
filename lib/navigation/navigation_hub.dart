import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../screens/dashboard_screen.dart';
import '../screens/scan_screen.dart';
import '../screens/register_asset_screen.dart';
import '../screens/assets_list_screen.dart';
import '../screens/movement_history_screen.dart';
import '../screens/settings_screen.dart';

class NavigationHub extends StatefulWidget {
  final StorageService storageService;
  final int initialIndex;

  const NavigationHub({
    super.key,
    required this.storageService,
    this.initialIndex = 0,
  });

  @override
  State<NavigationHub> createState() => _NavigationHubState();
}

class _NavigationHubState extends State<NavigationHub> {
  late int _currentIndex;
  late User _currentUser;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _currentUser =
        widget.storageService.getCurrentUser() ??
        User(
          id: 'G-007',
          name: 'Officer T. Moyo',
          role: UserRole.guard,
          institutionalId: 'HIT-STF-G007',
          phoneNumber: '+263 77 111 2222',
        );
  }

  void reloadUser() {
    setState(() {
      _currentUser = widget.storageService.getCurrentUser() ?? _currentUser;
    });
  }

  void jumpToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _currentUser.role == UserRole.admin;

    final List<Widget> screens = [];
    final List<CustomNavBarItem> navItems = [];

    if (!isAdmin) {
      screens.addAll([
        DashboardScreen(
          storageService: widget.storageService,
          onNavigateToTab: jumpToTab,
        ),
        ScanScreen(
          storageService: widget.storageService,
          isActive: _currentIndex == 1,
        ),
        SettingsScreen(
          storageService: widget.storageService,
          onProfileChanged: reloadUser,
        ),
      ]);

      navItems.addAll([
        CustomNavBarItem(
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard_rounded,
          label: 'Home',
        ),
        CustomNavBarItem(
          icon: Icons.qr_code_scanner_outlined,
          activeIcon: Icons.qr_code_scanner_rounded,
          label: 'Scan',
        ),
        CustomNavBarItem(
          icon: Icons.settings_outlined,
          activeIcon: Icons.settings_rounded,
          label: 'Settings',
        ),
      ]);
    } else {
      screens.addAll([
        DashboardScreen(
          storageService: widget.storageService,
          onNavigateToTab: jumpToTab,
        ),
        RegisterAssetScreen(storageService: widget.storageService),
        ScanScreen(
          storageService: widget.storageService,
          isActive: _currentIndex == 2,
        ),
        AssetsListScreen(
          storageService: widget.storageService,
          onNavigateToTab: jumpToTab,
        ),
        MovementHistoryScreen(storageService: widget.storageService),
        SettingsScreen(
          storageService: widget.storageService,
          onProfileChanged: reloadUser,
        ),
      ]);

      navItems.addAll([
        CustomNavBarItem(
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard_rounded,
          label: 'Home',
        ),
        CustomNavBarItem(
          icon: Icons.add_box_outlined,
          activeIcon: Icons.add_box_rounded,
          label: 'Register',
        ),
        CustomNavBarItem(
          icon: Icons.qr_code_scanner_outlined,
          activeIcon: Icons.qr_code_scanner_rounded,
          label: 'Scan',
        ),
        CustomNavBarItem(
          icon: Icons.inventory_2_outlined,
          activeIcon: Icons.inventory_2_rounded,
          label: 'Assets',
        ),
        CustomNavBarItem(
          icon: Icons.history_outlined,
          activeIcon: Icons.history_rounded,
          label: 'History',
        ),
        CustomNavBarItem(
          icon: Icons.settings_outlined,
          activeIcon: Icons.settings_rounded,
          label: 'Settings',
        ),
      ]);
    }

    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      // Allow content to flow behind floating bar
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(navItems.length, (index) {
                final item = navItems[index];
                final isSelected = index == _currentIndex;

                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _currentIndex = index),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryIndigo.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSelected ? item.activeIcon : item.icon,
                            color: isSelected
                                ? AppTheme.primaryIndigo
                                : AppTheme.textMuted,
                            size: 22,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppTheme.primaryIndigo
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomNavBarItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  CustomNavBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
