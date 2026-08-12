import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../models/movement_record.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'verification_confirm_screen.dart';
import 'incident_report_screen.dart';

class VerificationScreen extends StatefulWidget {
  final Asset asset;
  final StorageService storageService;

  const VerificationScreen({
    super.key,
    required this.asset,
    required this.storageService,
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _ownerIdMatches = false;
  bool _brandMatches = false;
  bool _modelMatches = false;
  bool _serialMatches = false;
  bool _productMatches = false;
  bool _appearanceMatches = false;

  bool get _isChecklistComplete =>
      _ownerIdMatches && _brandMatches && _modelMatches &&
      _serialMatches && _productMatches && _appearanceMatches;

  int get _checkCount => [_ownerIdMatches, _brandMatches, _modelMatches,
      _serialMatches, _productMatches, _appearanceMatches].where((b) => b).length;

  void _recordVerification(MovementType type) async {
    final now = DateTime.now();
    final timeStr = "${now.day} Aug 2026 · ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";
    final currentGuard = widget.storageService.getCurrentUser()?.name ?? 'Officer T. Moyo';
    final currentGate = widget.storageService.getCurrentGate();

    final record = MovementRecord(
      id: 'M-${now.millisecondsSinceEpoch}',
      assetId: widget.asset.id,
      assetName: '${widget.asset.brand} ${widget.asset.model}',
      ownerName: widget.asset.ownerName,
      gate: currentGate,
      type: type,
      guardName: currentGuard,
      timestamp: timeStr,
      status: VerificationStatus.verified,
      details: 'Verification checklist fully matched.',
    );

    await widget.storageService.saveMovement(record);

    if (mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (context) => VerificationConfirmScreen(
          record: record,
          storageService: widget.storageService,
        ),
      ));
    }
  }

  void _contactAdmin() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Contacting Admin'),
        content: const Text('Routing dispatch call to Security HQ...\n\nDialing: +263 77 999 0000'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Dismiss')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFlagged = widget.asset.status == AssetStatus.flagged;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.appGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Custom AppBar
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textDark, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      'Verify Asset',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.5),
                    ),
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Banner
                      if (isFlagged) _buildFlaggedBanner() else _buildVerifiedBanner(),
                      const SizedBox(height: 16),

                      // Owner card
                      _buildSection('REGISTERED OWNER', _buildOwnerContent()),
                      const SizedBox(height: 12),

                      // Specs card
                      _buildSection('ASSET SPECIFICATIONS', _buildSpecsContent()),
                      const SizedBox(height: 12),

                      // Photo card
                      _buildSection('REGISTERED PHOTO', _buildPhotoContent()),
                      const SizedBox(height: 16),

                      // Actions
                      if (isFlagged) ...[
                        ElevatedButton.icon(
                          onPressed: _contactAdmin,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
                          icon: const Icon(Icons.phone_outlined),
                          label: const Text('CONTACT SECURITY ADMINISTRATOR'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => IncidentReportScreen(
                              asset: widget.asset,
                              storageService: widget.storageService,
                              prefilledReason: 'Asset reported lost',
                            ),
                          )),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.errorRed,
                            side: const BorderSide(color: AppTheme.errorRed, width: 1.5),
                          ),
                          icon: const Icon(Icons.report_gmailerrorred_outlined),
                          label: const Text('RECORD SECURITY INCIDENT'),
                        ),
                      ] else ...[
                        // Checklist card
                        _buildChecklistCard(),
                        const SizedBox(height: 20),

                        // Entry / Exit buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _isChecklistComplete ? () => _recordVerification(MovementType.entry) : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.successGreen,
                                  disabledBackgroundColor: AppTheme.successGreen.withOpacity(0.3),
                                ),
                                child: const Text('ALLOW ENTRY'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _isChecklistComplete ? () => _recordVerification(MovementType.exit) : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.infoBlue,
                                  disabledBackgroundColor: AppTheme.infoBlue.withOpacity(0.3),
                                ),
                                child: const Text('ALLOW EXIT'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => IncidentReportScreen(
                              asset: widget.asset,
                              storageService: widget.storageService,
                            ),
                          )),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.errorRed,
                            side: const BorderSide(color: AppTheme.errorRed, width: 1.5),
                          ),
                          child: const Text('REPORT MISMATCH / FAIL'),
                        ),
                      ],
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

  Widget _buildSection(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildVerifiedBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.successGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.successGreen.withOpacity(0.3), width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_outline, color: AppTheme.successGreen, size: 26),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('VERIFIED ASSET', style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.w800, fontSize: 15)),
                Text('Asset is registered with HIT AssetGuard', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlaggedBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.errorRed.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.errorRed, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_rounded, color: AppTheme.errorRed, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SECURITY ALERT', style: TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.w800, fontSize: 15)),
                Text('THIS ASSET HAS BEEN FLAGGED: "${widget.asset.flaggedReason ?? 'Unknown'}"',
                  style: const TextStyle(color: AppTheme.textDark, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnerContent() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.primaryIndigo.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              widget.asset.ownerName.split(' ').map((e) => e[0]).take(2).join(),
              style: const TextStyle(color: AppTheme.primaryIndigo, fontWeight: FontWeight.w900, fontSize: 16),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.asset.ownerName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.textDark)),
              const SizedBox(height: 2),
              Text('ID: ${widget.asset.institutionalId}  ·  ${widget.asset.phoneNumber}',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecsContent() {
    return Column(
      children: [
        _detailRow('Asset ID', widget.asset.id, highlight: true),
        _detailRow('Type', widget.asset.type.name.toUpperCase()),
        _detailRow('Brand', widget.asset.brand),
        _detailRow('Model', widget.asset.model),
        _detailRow('Serial Number', widget.asset.serialNumber),
        _detailRow('Product Number', widget.asset.productNumber),
        _detailRow('Colour', widget.asset.colour),
        _detailRow('Registered', widget.asset.registrationDate),
      ],
    );
  }

  Widget _detailRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w800,
              color: highlight ? AppTheme.primaryIndigo : AppTheme.textDark,
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoContent() {
    final iconData = widget.asset.type == AssetType.laptop ? Icons.laptop_chromebook_outlined
        : widget.asset.type == AssetType.camera ? Icons.camera_alt_outlined
        : widget.asset.type == AssetType.tablet ? Icons.tablet_android_outlined
        : Icons.devices_other_outlined;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: AppTheme.primaryIndigo.withOpacity(0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData, size: 56, color: AppTheme.primaryIndigo.withOpacity(0.25)),
              const SizedBox(height: 8),
              Text('${widget.asset.colour} ${widget.asset.brand} ${widget.asset.model}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textMuted)),
              Text('SN: ${widget.asset.serialNumber}',
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.warningOrange.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 14, color: AppTheme.warningOrange),
              SizedBox(width: 8),
              Expanded(
                child: Text('Compare the physical device with this information before allowing entry/exit.',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChecklistCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('PHYSICAL CHECKLIST',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _isChecklistComplete ? AppTheme.successGreen.withOpacity(0.1) : AppTheme.primaryIndigo.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('$_checkCount/6',
                  style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w900,
                    color: _isChecklistComplete ? AppTheme.successGreen : AppTheme.primaryIndigo,
                  )),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Manually verify each item against the physical device.',
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w500)),
          const SizedBox(height: 14),
          _checkItem('Owner/Student ID matches', _ownerIdMatches, (v) => setState(() => _ownerIdMatches = v!)),
          _checkItem('Brand matches', _brandMatches, (v) => setState(() => _brandMatches = v!)),
          _checkItem('Model matches', _modelMatches, (v) => setState(() => _modelMatches = v!)),
          _checkItem('Serial number matches', _serialMatches, (v) => setState(() => _serialMatches = v!)),
          _checkItem('Product number matches', _productMatches, (v) => setState(() => _productMatches = v!)),
          _checkItem('Physical appearance matches', _appearanceMatches, (v) => setState(() => _appearanceMatches = v!)),
        ],
      ),
    );
  }

  Widget _checkItem(String label, bool value, ValueChanged<bool?> onChanged) {
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      title: Text(label, style: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w700,
        color: value ? AppTheme.primaryIndigo : AppTheme.textDark,
      )),
      contentPadding: EdgeInsets.zero,
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppTheme.primaryIndigo,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    );
  }
}
