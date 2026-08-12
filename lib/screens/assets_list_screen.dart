import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'asset_detail_screen.dart';
import 'register_asset_screen.dart';

class AssetsListScreen extends StatefulWidget {
  final StorageService storageService;
  final Function(int) onNavigateToTab;

  const AssetsListScreen({
    super.key,
    required this.storageService,
    required this.onNavigateToTab,
  });

  @override
  State<AssetsListScreen> createState() => _AssetsListScreenState();
}

class _AssetsListScreenState extends State<AssetsListScreen> {
  String _searchQuery = '';
  AssetType? _filterType;
  AssetStatus? _filterStatus;
  late List<Asset> _assets;

  @override
  void initState() {
    super.initState();
    _assets = widget.storageService.getAssets();
  }

  void _reload() {
    setState(() {
      _assets = widget.storageService.getAssets();
    });
  }

  List<Asset> get _filtered {
    return _assets.where((asset) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          asset.ownerName.toLowerCase().contains(q) ||
          asset.brand.toLowerCase().contains(q) ||
          asset.model.toLowerCase().contains(q) ||
          asset.id.toLowerCase().contains(q) ||
          asset.institutionalId.toLowerCase().contains(q) ||
          asset.serialNumber.toLowerCase().contains(q);

      final matchesType = _filterType == null || asset.type == _filterType;
      final matchesStatus = _filterStatus == null || asset.status == _filterStatus;

      return matchesSearch && matchesType && matchesStatus;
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
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Assets',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.8)),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryIndigo,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 20),
                      ),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => RegisterAssetScreen(storageService: widget.storageService),
                      )).then((_) => _reload()),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Search owner, brand, model, ID...',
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    _filterChip('All', _filterStatus == null && _filterType == null, () => setState(() { _filterType = null; _filterStatus = null; })),
                    _filterChip('Flagged', _filterStatus == AssetStatus.flagged, () => setState(() { _filterStatus = _filterStatus == AssetStatus.flagged ? null : AssetStatus.flagged; _filterType = null; })),
                    _filterChip('Laptops', _filterType == AssetType.laptop, () => setState(() { _filterType = _filterType == AssetType.laptop ? null : AssetType.laptop; _filterStatus = null; })),
                    _filterChip('Tablets', _filterType == AssetType.tablet, () => setState(() { _filterType = _filterType == AssetType.tablet ? null : AssetType.tablet; _filterStatus = null; })),
                    _filterChip('Phones', _filterType == AssetType.phone, () => setState(() { _filterType = _filterType == AssetType.phone ? null : AssetType.phone; _filterStatus = null; })),
                    _filterChip('Cameras', _filterType == AssetType.camera, () => setState(() { _filterType = _filterType == AssetType.camera ? null : AssetType.camera; _filterStatus = null; })),
                  ],
                ),
              ),

              // Results count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Row(
                  children: [
                    Text('${filtered.length} asset${filtered.length == 1 ? '' : 's'}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textMuted)),
                  ],
                ),
              ),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _reload(),
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 56, color: AppTheme.textMuted.withOpacity(0.3)),
                              const SizedBox(height: 16),
                              const Text('No assets found', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.textMuted)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            return _buildAssetTile(filtered[index]);
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryIndigo : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.primaryIndigo : AppTheme.borderLight),
        ),
        child: Text(label,
          style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppTheme.textMuted,
          )),
      ),
    );
  }

  Widget _buildAssetTile(Asset asset) {
    final isFlagged = asset.status == AssetStatus.flagged;

    final iconData = asset.type == AssetType.laptop ? Icons.laptop_chromebook_outlined
        : asset.type == AssetType.camera ? Icons.camera_alt_outlined
        : asset.type == AssetType.tablet ? Icons.tablet_android_outlined
        : asset.type == AssetType.phone ? Icons.smartphone_outlined
        : asset.type == AssetType.monitor ? Icons.monitor_outlined
        : Icons.devices_other_outlined;

    final Color tileColor = isFlagged ? AppTheme.errorRed : AppTheme.primaryIndigo;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isFlagged ? AppTheme.errorRed.withOpacity(0.3) : AppTheme.borderLight),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => AssetDetailScreen(asset: asset, storageService: widget.storageService)),
        ).then((_) => _reload()),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 46, height: 46,
                decoration: BoxDecoration(
                  color: tileColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(iconData, color: tileColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${asset.brand} ${asset.model}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.textDark, letterSpacing: -0.2)),
                    const SizedBox(height: 3),
                    Text('${asset.ownerName}  ·  ${asset.id}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (isFlagged)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('FLAGGED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.errorRed)),
                )
              else
                const Icon(Icons.chevron_right, size: 18, color: AppTheme.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
