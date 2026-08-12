import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  final StorageService storageService;
  final VoidCallback? onProfileChanged;

  const SettingsScreen({
    super.key,
    required this.storageService,
    this.onProfileChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late User _currentUser;
  late String _currentGate;

  final List<String> _gates = [
    'Main Gate — Block A',
    'Side Gate — Block B',
    'East Campus Entry',
    'West Campus Entry',
    'Administration Block',
    'Library Gate',
  ];

  @override
  void initState() {
    super.initState();
    _currentUser = widget.storageService.getCurrentUser() ?? User(
      id: 'G-007',
      name: 'Officer T. Moyo',
      role: UserRole.guard,
      institutionalId: 'HIT-STF-G007',
      phoneNumber: '+263 77 111 2222',
    );
    _currentGate = widget.storageService.getCurrentGate();
  }

  void _changeGate(String gate) async {
    await widget.storageService.setCurrentGate(gate);
    setState(() => _currentGate = gate);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gate changed to: $gate'), backgroundColor: AppTheme.primaryIndigo),
      );
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text('You will be returned to the login screen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => LoginScreen(storageService: widget.storageService)),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  void _resetData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.warningOrange),
            SizedBox(width: 10),
            Text('Reset All Data', style: TextStyle(fontWeight: FontWeight.w900)),
          ],
        ),
        content: const Text('This will clear all registered assets, movement records, and incidents. Demo data will be reloaded on next launch.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await widget.storageService.clearAll();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All data cleared. Restart to reload demo data.'), backgroundColor: AppTheme.warningOrange),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _currentUser.role == UserRole.admin;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.appGradient),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Text('Settings',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.8)),
                ),
                const SizedBox(height: 16),

                // Profile card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryIndigo,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: AppTheme.primaryIndigo.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56, height: 56,
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
                        child: Center(
                          child: Text(
                            _currentUser.name.split(' ').map((e) => e[0]).take(2).join(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_currentUser.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text(isAdmin ? 'Security Administrator' : 'Gate Security Officer',
                              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(_currentUser.institutionalId,
                              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(isAdmin ? 'ADMIN' : 'GUARD',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Gate Assignment
                _sectionTitle('ACTIVE GATE'),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: _gates.asMap().entries.map((entry) {
                      final i = entry.key;
                      final gate = entry.value;
                      final isSelected = _currentGate == gate;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => _changeGate(gate),
                            borderRadius: BorderRadius.circular(i == 0 ? 20 : (i == _gates.length - 1 ? 20 : 0)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36, height: 36,
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppTheme.primaryIndigo.withOpacity(0.08) : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(Icons.location_on_outlined,
                                      color: isSelected ? AppTheme.primaryIndigo : AppTheme.textMuted, size: 18),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(gate, style: TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w700,
                                      color: isSelected ? AppTheme.primaryIndigo : AppTheme.textDark,
                                    )),
                                  ),
                                  if (isSelected) const Icon(Icons.check_rounded, size: 18, color: AppTheme.primaryIndigo),
                                ],
                              ),
                            ),
                          ),
                          if (i < _gates.length - 1) const Divider(color: AppTheme.borderLight, height: 1, indent: 16),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // App info
                _sectionTitle('ABOUT'),
                const SizedBox(height: 10),
                _infoCard([
                  _infoRow(Icons.shield_outlined, 'App Name', 'HIT AssetGuard'),
                  _infoRow(Icons.tag_outlined, 'Version', '1.0.0 — MVP Demo'),
                  _infoRow(Icons.school_outlined, 'Institution', 'Harare Institute of Technology'),
                  _infoRow(Icons.wifi_off_outlined, 'Mode', 'Offline / Local Storage'),
                  _infoRow(Icons.calendar_today_outlined, 'Build Date', '10 August 2026'),
                ]),
                const SizedBox(height: 24),

                // System actions
                _sectionTitle('SYSTEM ACTIONS'),
                const SizedBox(height: 10),
                _infoCard([
                  _actionRow(Icons.delete_sweep_outlined, 'Reset All Demo Data', AppTheme.errorRed, _resetData),
                  const Divider(color: AppTheme.borderLight, height: 1, indent: 16),
                  _actionRow(Icons.logout, 'Log Out', AppTheme.textDark, _logout),
                ]),
                const SizedBox(height: 32),

                // Credits
                const Text(
                  '© 2026 HIT AssetGuard\nHarare Institute of Technology — Campus Security',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6)),
    );
  }

  Widget _infoCard(List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(children: rows),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.textMuted),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _actionRow(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
            const Spacer(),
            Icon(Icons.chevron_right, size: 18, color: color.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}
