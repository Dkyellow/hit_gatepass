import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/asset.dart';
import '../models/movement_record.dart';
import '../models/user.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'asset_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final StorageService storageService;
  final Function(int) onNavigateToTab;

  const DashboardScreen({
    super.key,
    required this.storageService,
    required this.onNavigateToTab,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late User _currentUser;
  late String _currentGate;
  late List<Asset> _assets;
  late List<MovementRecord> _movements;
  late String _currentTimeString;
  late String _currentDateString;

  @override
  void initState() {
    super.initState();
    _loadData();
    _updateDateTime();
  }

  void _loadData() {
    if (!mounted) return;

    setState(() {
      _currentUser =
          widget.storageService.getCurrentUser() ??
          User(
            id: 'G-007',
            name: 'Officer T. Moyo',
            role: UserRole.guard,
            institutionalId: 'HIT-STF-G007',
            phoneNumber: '+263 77 111 2222',
          );
      _currentGate = widget.storageService.getCurrentGate();
      _assets = widget.storageService.getAssets();
      _movements = widget.storageService.getMovements();
    });
  }

  void _updateDateTime() {
    final now = DateTime.now();
    final displayTime = DateTime(2026, 8, 10, now.hour, now.minute, now.second);
    _currentTimeString = DateFormat('h:mm a').format(displayTime);
    _currentDateString = DateFormat('EEEE, d MMMM yyyy').format(displayTime);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuard = _currentUser.role == UserRole.guard;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.appGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom Header Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryIndigo.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            color: AppTheme.primaryIndigo,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isGuard ? 'HIT GatePass' : 'Admin Console',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textDark,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    // Offline Indicator Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderLight),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.circle,
                            size: 8,
                            color: AppTheme.successGreen,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Offline Mode',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Main body scroll area
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _loadData();
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      12,
                      16,
                      96,
                    ), // Extra bottom padding for floating nav
                    child: isGuard
                        ? _buildGuardDashboard()
                        : _buildAdminDashboard(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- SECURITY GUARD VIEW ---
  Widget _buildGuardDashboard() {
    final todayStr = "10 Aug 2026";
    final todayMovements = _movements
        .where((m) => m.timestamp.contains(todayStr))
        .toList();

    final verifiedCount = todayMovements
        .where((m) => m.status == VerificationStatus.verified)
        .length;
    final failedCount = todayMovements
        .where((m) => m.status == VerificationStatus.failed)
        .length;
    final totalCount = verifiedCount + failedCount;

    final exitingCount = todayMovements
        .where(
          (m) =>
              m.type == MovementType.exit &&
              m.status == VerificationStatus.verified,
        )
        .length;
    final enteringCount = todayMovements
        .where(
          (m) =>
              m.type == MovementType.entry &&
              m.status == VerificationStatus.verified,
        )
        .length;

    // Calculate progress ratio
    final progress = totalCount > 0 ? (verifiedCount / totalCount) : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Welcome and time details
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_getGreeting()}, ${_currentUser.name.split(' ').last}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Gate: $_currentGate  ·  $_currentDateString  ·  $_currentTimeString',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // QUIZLET-STYLE "JUMP BACK IN" CARD FOR SCANNING
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppTheme.borderLight, width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Jump back in',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.more_horiz,
                        color: AppTheme.textMuted,
                      ),
                      onPressed: () {},
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Card Title
                const Text(
                  'HIT Campus Asset Verify\nGate Card Scanner',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                    height: 1.25,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 20),

                // Custom Rounded Progress Bar (Green verified / Orange failed)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 8,
                    width: double.infinity,
                    color: AppTheme.warningOrange.withOpacity(
                      0.8,
                    ), // Failed/amber backing
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: Container(
                        color: AppTheme.successGreen, // Verified/green bar
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Stats caption
                Text(
                  totalCount > 0
                      ? '$verifiedCount/$totalCount verification cards sorted'
                      : 'No verifications sorted today',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 20),

                // Primary Scan Pill Button
                ElevatedButton(
                  onPressed: () => widget.onNavigateToTab(1),
                  child: const Text('Scan QR Code'),
                ),
              ],
            ),
          ),
        ),

        // Slide Dots indicators representation
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppTheme.primaryIndigo,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppTheme.textMuted.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: AppTheme.textMuted.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        // Statistics title
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            'TODAY\'S METRICS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Stats grid
        // Row(
        //   children: [
        //     Expanded(
        //       child: _buildMetricCard(
        //         'Verified Today',
        //         verifiedCount.toString(),
        //         Icons.check_circle_outline,
        //         AppTheme.successGreen,
        //       ),
        //     ),
        //     const SizedBox(width: 12),
        //     Expanded(
        //       child: _buildMetricCard(
        //         'Failed Logs',
        //         failedCount.toString(),
        //         Icons.gpp_bad_outlined,
        //         AppTheme.errorRed,
        //       ),
        //     ),
        //   ],
        // ),
        // const SizedBox(height: 12),
        // Row(
        //   children: [
        //     Expanded(
        //       child: _buildMetricCard(
        //         'Assets Exit',
        //         exitingCount.toString(),
        //         Icons.logout,
        //         AppTheme.infoBlue,
        //       ),
        //     ),
        //     const SizedBox(width: 12),
        //     Expanded(
        //       child: _buildMetricCard(
        //         'Assets Entry',
        //         enteringCount.toString(),
        //         Icons.login,
        //         AppTheme.accentGold,
        //       ),
        //     ),
        //   ],
        // ),
        const SizedBox(height: 28),

        // Recent Verifications
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.0),
              child: Text(
                'RECENTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            TextButton(
              onPressed: () => widget.onNavigateToTab(4), // History
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
              ),
              child: const Row(
                children: [
                  Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryIndigo,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: AppTheme.primaryIndigo,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (_movements.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                'No gate checks logged.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          )
        else
          ..._movements
              .take(4)
              .map((movement) => _buildRecentItemTile(movement)),
      ],
    );
  }

  // --- SECURITY ADMINISTRATOR VIEW ---
  Widget _buildAdminDashboard() {
    final totalAssets = _assets.length;
    final flaggedCount = _assets
        .where((a) => a.status == AssetStatus.flagged)
        .length;

    int onCampus = 0;
    int offCampus = 0;

    for (var asset in _assets) {
      final assetMovements = _movements
          .where(
            (m) =>
                m.assetId == asset.id &&
                m.status == VerificationStatus.verified,
          )
          .toList();
      if (assetMovements.isEmpty) {
        if (asset.status == AssetStatus.active) {
          onCampus++;
        } else {
          offCampus++;
        }
      } else {
        final latest = assetMovements.first;
        if (latest.type == MovementType.entry) {
          onCampus++;
        } else {
          offCampus++;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Admin header details
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${_currentUser.name.split(' ').last}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const Text(
                'University asset protection analytics control.',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Statistics Summary
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            'SYSTEM METRICS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // GridView.count(
        //   crossAxisCount: 2,
        //   shrinkWrap: true,
        //   physics: const NeverScrollableScrollPhysics(),
        //   crossAxisSpacing: 12,
        //   mainAxisSpacing: 12,
        //   childAspectRatio: 1.8,
        //   children: [
        //     _buildMetricCard(
        //       'Total Registered',
        //       totalAssets.toString(),
        //       Icons.inventory_2_outlined,
        //       AppTheme.primaryIndigo,
        //     ),
        //     _buildMetricCard(
        //       'On Campus',
        //       onCampus.toString(),
        //       Icons.domain,
        //       AppTheme.successGreen,
        //     ),
        //     _buildMetricCard(
        //       'Off Campus',
        //       offCampus.toString(),
        //       Icons.directions_walk,
        //       AppTheme.infoBlue,
        //     ),
        //     _buildMetricCard(
        //       'Flagged Alerts',
        //       flaggedCount.toString(),
        //       Icons.warning_amber_outlined,
        //       AppTheme.errorRed,
        //     ),
        //   ],
        // ),
        const SizedBox(height: 16),

        // Quick Actions Grid
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            'QUICK ACTIONS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _buildActionShortcut(
                'Register',
                Icons.add_box_outlined,
                AppTheme.accentGold,
                () => widget.onNavigateToTab(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionShortcut(
                'Scan QR',
                Icons.qr_code_scanner_outlined,
                AppTheme.primaryIndigo,
                () => widget.onNavigateToTab(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionShortcut(
                'Assets',
                Icons.list_alt_outlined,
                AppTheme.infoBlue,
                () => widget.onNavigateToTab(3),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionShortcut(
                'History',
                Icons.history_outlined,
                AppTheme.textMuted,
                () => widget.onNavigateToTab(4),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Activity trend
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Text(
            'GATE VERIFICATION TRENDS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppTheme.borderLight),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Success vs Failed Scans',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildGraphBar('08:00', 0.8, 0.0),
                    _buildGraphBar('10:00', 0.95, 0.15),
                    _buildGraphBar('12:00', 0.65, 0.0),
                    _buildGraphBar('14:00', 0.5, 0.08),
                    _buildGraphBar('16:00', 0.7, 0.0),
                    _buildGraphBar('18:00', 0.4, 0.0),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- SUB WIDGET REDESIGNS ---

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color themeColor,
  ) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppTheme.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: themeColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: themeColor, size: 16),
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: themeColor,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionShortcut(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderLight),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGraphBar(String label, double successPct, double failPct) {
    const double barHeight = 88.0;
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: 12,
              height: barHeight,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            Column(
              children: [
                if (failPct > 0)
                  Container(
                    width: 12,
                    height: barHeight * failPct,
                    decoration: const BoxDecoration(
                      color: AppTheme.errorRed,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ),
                Container(
                  width: 12,
                  height: barHeight * successPct,
                  decoration: BoxDecoration(
                    color: AppTheme.successGreen,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: AppTheme.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // QUIZLET-STYLE "RECENTS" ROW TILE
  Widget _buildRecentItemTile(MovementRecord record) {
    final isVerified = record.status == VerificationStatus.verified;
    final isExit = record.type == MovementType.exit;

    // Color coordination
    Color activeColor = AppTheme.primaryIndigo;
    IconData iconOutline = Icons.shield_outlined;
    if (isVerified) {
      if (isExit) {
        activeColor = AppTheme.infoBlue;
        iconOutline = Icons.logout_rounded;
      } else {
        activeColor = AppTheme.successGreen;
        iconOutline = Icons.login_rounded;
      }
    } else {
      activeColor = AppTheme.errorRed;
      iconOutline = Icons.gpp_bad_outlined;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderLight),
      ),
      child: InkWell(
        onTap: () {
          final assets = widget.storageService.getAssets();
          final index = assets.indexWhere((a) => a.id == record.assetId);
          if (index >= 0) {
            Navigator.of(context)
                .push(
                  MaterialPageRoute(
                    builder: (context) => AssetDetailScreen(
                      asset: assets[index],
                      storageService: widget.storageService,
                    ),
                  ),
                )
                .then((_) => _loadData());
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              // Pastel background square for modern thin outline icon
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: activeColor.withOpacity(0.08), // Pastel backdrop
                  borderRadius: BorderRadius.circular(16), // Rounded square
                ),
                child: Icon(iconOutline, color: activeColor, size: 22),
              ),
              const SizedBox(width: 14),

              // Device details (Recents styling)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.assetName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppTheme.textDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${record.ownerName}  ·  ${isExit ? "EXIT" : "ENTRY"} · ${record.timestamp.split('·').last.trim()}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Small check badge or chevron
              Icon(
                isVerified ? Icons.check_circle_outline : Icons.error_outline,
                color: isVerified ? AppTheme.successGreen : AppTheme.errorRed,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
