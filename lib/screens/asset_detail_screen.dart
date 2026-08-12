import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../models/movement_record.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'incident_report_screen.dart';
import 'qr_sticker_screen.dart';

class AssetDetailScreen extends StatefulWidget {
  final Asset asset;
  final StorageService storageService;

  const AssetDetailScreen({super.key, required this.asset, required this.storageService});

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  late Asset _asset;
  late List<MovementRecord> _assetMovements;

  @override
  void initState() {
    super.initState();
    _asset = widget.asset;
    _loadMovements();
  }

  void _loadMovements() {
    final all = widget.storageService.getMovements();
    _assetMovements = all.where((m) => m.assetId == _asset.id).toList();
  }

  void _unflagAsset() async {
    final updated = _asset.copyWith(status: AssetStatus.active, flaggedReason: null);
    await widget.storageService.saveAsset(updated);
    setState(() {
      _asset = updated;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Asset cleared — flag removed.'), backgroundColor: AppTheme.successGreen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFlagged = _asset.status == AssetStatus.flagged;

    final iconData = _asset.type == AssetType.laptop ? Icons.laptop_chromebook_outlined
        : _asset.type == AssetType.camera ? Icons.camera_alt_outlined
        : _asset.type == AssetType.tablet ? Icons.tablet_android_outlined
        : _asset.type == AssetType.phone ? Icons.smartphone_outlined
        : Icons.devices_other_outlined;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.appGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textDark, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text('Asset Profile',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.5)),
                    const Spacer(),
                    if (!isFlagged)
                      IconButton(
                        icon: const Icon(Icons.qr_code_outlined, color: AppTheme.primaryIndigo),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => QrStickerScreen(asset: _asset, storageService: widget.storageService),
                        )),
                      ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Status banner
                      if (isFlagged)
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.errorRed.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.errorRed, width: 1.5),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_rounded, color: AppTheme.errorRed, size: 26),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('FLAGGED DEVICE', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppTheme.errorRed)),
                                    Text(_asset.flaggedReason ?? 'Reported missing or compromised',
                                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Hero device card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Column(
                          children: [
                            // Device avatar
                            Container(
                              width: 80, height: 80,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryIndigo.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(iconData, size: 40, color: AppTheme.primaryIndigo.withOpacity(0.5)),
                            ),
                            const SizedBox(height: 16),
                            Text('${_asset.brand} ${_asset.model}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppTheme.textDark, letterSpacing: -0.4)),
                            const SizedBox(height: 4),
                            Text(_asset.colour, style: const TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryIndigo.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(_asset.id,
                                style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryIndigo, fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Owner
                      _sectionCard('OWNER DETAILS', [
                        _row('Full Name', _asset.ownerName),
                        _row('Institutional ID', _asset.institutionalId),
                        _row('Phone Number', _asset.phoneNumber),
                      ]),
                      const SizedBox(height: 12),

                      // Device specs
                      _sectionCard('DEVICE SPECIFICATIONS', [
                        _row('Type', _asset.type.name.toUpperCase()),
                        _row('Brand', _asset.brand),
                        _row('Model', _asset.model),
                        _row('Serial Number', _asset.serialNumber),
                        _row('Product Number', _asset.productNumber),
                        _row('Colour', _asset.colour),
                        if (_asset.description.isNotEmpty) _row('Notes', _asset.description),
                        _row('Registered', _asset.registrationDate),
                      ]),
                      const SizedBox(height: 12),

                      // Movement history for this asset
                      if (_assetMovements.isNotEmpty) ...[
                        _sectionTitle('GATE HISTORY'),
                        const SizedBox(height: 8),
                        ..._assetMovements.take(5).map((m) => _movementTile(m)),
                        const SizedBox(height: 12),
                      ],

                      // Admin actions
                      if (isFlagged) ...[
                        ElevatedButton(
                          onPressed: _unflagAsset,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                          child: const Text('CLEAR FLAG — ASSET RECOVERED'),
                        ),
                        const SizedBox(height: 12),
                      ],
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => IncidentReportScreen(asset: _asset, storageService: widget.storageService),
                        )),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.errorRed,
                          side: const BorderSide(color: AppTheme.errorRed, width: 1.5),
                        ),
                        child: const Text('REPORT INCIDENT'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6)),
    );
  }

  Widget _sectionCard(String title, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6)),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 118, child: Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textDark))),
        ],
      ),
    );
  }

  Widget _movementTile(MovementRecord m) {
    final isVerified = m.status == VerificationStatus.verified;
    final isExit = m.type == MovementType.exit;
    final color = isVerified ? (isExit ? AppTheme.infoBlue : AppTheme.successGreen) : AppTheme.errorRed;
    final icon = isVerified ? (isExit ? Icons.logout_rounded : Icons.login_rounded) : Icons.gpp_bad_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isExit ? 'Exit' : 'Entry', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppTheme.textDark)),
                Text('${m.gate}  ·  ${m.timestamp}', style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Icon(isVerified ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 16, color: isVerified ? AppTheme.successGreen : AppTheme.errorRed),
        ],
      ),
    );
  }
}
