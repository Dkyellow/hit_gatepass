import 'package:flutter/material.dart';
import '../models/movement_record.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'asset_detail_screen.dart';

class MovementHistoryScreen extends StatefulWidget {
  final StorageService storageService;

  const MovementHistoryScreen({super.key, required this.storageService});

  @override
  State<MovementHistoryScreen> createState() => _MovementHistoryScreenState();
}

class _MovementHistoryScreenState extends State<MovementHistoryScreen> {
  String _filter = 'All'; // All, Entry, Exit, Failed
  String _searchQuery = '';

  late List<MovementRecord> _movements;

  @override
  void initState() {
    super.initState();
    _movements = widget.storageService.getMovements();
  }

  void _reload() {
    setState(() {
      _movements = widget.storageService.getMovements();
    });
  }

  List<MovementRecord> get _filtered {
    return _movements.where((m) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          m.assetName.toLowerCase().contains(q) ||
          m.ownerName.toLowerCase().contains(q) ||
          m.assetId.toLowerCase().contains(q) ||
          m.guardName.toLowerCase().contains(q);

      final matchesFilter = _filter == 'All'
          || (_filter == 'Entry' && m.type == MovementType.entry && m.status == VerificationStatus.verified)
          || (_filter == 'Exit' && m.type == MovementType.exit && m.status == VerificationStatus.verified)
          || (_filter == 'Failed' && m.status == VerificationStatus.failed);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.appGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Text('Gate History',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.8)),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search asset, owner, guard...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textMuted),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppTheme.borderLight)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppTheme.primaryIndigo, width: 2)),
                  ),
                ),
              ),

              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: ['All', 'Entry', 'Exit', 'Failed'].map((f) {
                    final isSelected = _filter == f;
                    Color chipColor = AppTheme.primaryIndigo;
                    if (f == 'Entry') chipColor = AppTheme.successGreen;
                    if (f == 'Exit') chipColor = AppTheme.infoBlue;
                    if (f == 'Failed') chipColor = AppTheme.errorRed;

                    return GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? chipColor : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSelected ? chipColor : AppTheme.borderLight),
                        ),
                        child: Text(f, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isSelected ? Colors.white : AppTheme.textMuted)),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Text('${filtered.length} record${filtered.length == 1 ? '' : 's'}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textMuted)),
              ),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _reload(),
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.history_outlined, size: 56, color: AppTheme.textMuted.withOpacity(0.3)),
                              const SizedBox(height: 16),
                              const Text('No records found', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.textMuted)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) => _buildMovementTile(filtered[index]),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMovementTile(MovementRecord m) {
    final isVerified = m.status == VerificationStatus.verified;
    final isExit = m.type == MovementType.exit;

    Color tileColor = AppTheme.primaryIndigo;
    IconData icon = Icons.shield_outlined;
    String typeLabel = 'VERIFIED';

    if (isVerified) {
      if (isExit) {
        tileColor = AppTheme.infoBlue;
        icon = Icons.logout_rounded;
        typeLabel = 'EXIT';
      } else {
        tileColor = AppTheme.successGreen;
        icon = Icons.login_rounded;
        typeLabel = 'ENTRY';
      }
    } else {
      tileColor = AppTheme.errorRed;
      icon = Icons.gpp_bad_outlined;
      typeLabel = 'FAILED';
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isVerified ? AppTheme.borderLight : AppTheme.errorRed.withOpacity(0.3)),
      ),
      child: InkWell(
        onTap: () {
          final assets = widget.storageService.getAssets();
          final index = assets.indexWhere((a) => a.id == m.assetId);
          if (index >= 0) {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (context) => AssetDetailScreen(asset: assets[index], storageService: widget.storageService),
            )).then((_) => _reload());
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 46, height: 46,
                decoration: BoxDecoration(color: tileColor.withOpacity(0.08), borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: tileColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(m.assetName,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.textDark, letterSpacing: -0.2)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: tileColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(typeLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: tileColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text('${m.ownerName}  ·  ${m.gate}  ·  ${m.timestamp}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (m.status == VerificationStatus.failed && (m.details?.isNotEmpty ?? false))
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(m.details!, style: const TextStyle(fontSize: 11, color: AppTheme.errorRed, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
