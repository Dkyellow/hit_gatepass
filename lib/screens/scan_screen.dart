import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/asset.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'verification_screen.dart';

class ScanScreen extends StatefulWidget {
  final StorageService storageService;
  final bool isActive;

  const ScanScreen({super.key, required this.storageService, this.isActive = false});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late MobileScannerController _scannerController;
  final TextEditingController _manualIdController = TextEditingController();
  bool _isFlashOn = false;
  String? _lastScannedCode;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    if (widget.isActive) {
      _scannerController.start();
    }
  }

  @override
  void didUpdateWidget(ScanScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _scannerController.start();
    } else if (!widget.isActive && oldWidget.isActive) {
      _scannerController.stop();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scannerController.dispose();
    _manualIdController.dispose();
    super.dispose();
  }

  void _onScanSuccess(Asset asset) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VerificationScreen(
          asset: asset,
          storageService: widget.storageService,
        ),
      ),
    );
  }

  Future<void> _toggleFlash() async {
    await _scannerController.toggleTorch();
    if (mounted) {
      setState(() => _isFlashOn = !_isFlashOn);
    }
  }

  void _handleScannedCode(String? code) {
    if (code == null || code.trim().isEmpty) return;

    final searchId = code.trim().toUpperCase();
    if (_lastScannedCode == searchId) return;
    _lastScannedCode = searchId;

    final assets = widget.storageService.getAssets();
    final match = assets.firstWhere(
      (a) => a.id.toUpperCase() == searchId,
      orElse: () => Asset(
        id: '',
        ownerName: '',
        institutionalId: '',
        phoneNumber: '',
        type: AssetType.other,
        brand: '',
        model: '',
        serialNumber: '',
        productNumber: '',
        colour: '',
        description: '',
        registrationDate: '',
        status: AssetStatus.active,
      ),
    );

    if (match.id.isNotEmpty) {
      _onScanSuccess(match);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Text('Asset ID "$searchId" is not registered.'),
            ],
          ),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  void _handleManualSearch() {
    final searchId = _manualIdController.text.trim().toUpperCase();
    if (searchId.isEmpty) return;

    final assets = widget.storageService.getAssets();
    final match = assets.firstWhere(
      (a) => a.id.toUpperCase() == searchId,
      orElse: () => Asset(
        id: '',
        ownerName: '',
        institutionalId: '',
        phoneNumber: '',
        type: AssetType.other,
        brand: '',
        model: '',
        serialNumber: '',
        productNumber: '',
        colour: '',
        description: '',
        registrationDate: '',
        status: AssetStatus.active,
      ),
    );

    if (match.id.isNotEmpty) {
      _manualIdController.clear();
      _onScanSuccess(match);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Text('Asset ID "$searchId" is not registered.'),
            ],
          ),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  void _showDemoAssetSelector() {
    final assets = widget.storageService.getAssets();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Demo Asset to Scan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppTheme.borderLight),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: assets.length,
                  itemBuilder: (context, index) {
                    final asset = assets[index];
                    final isFlagged = asset.status == AssetStatus.flagged;

                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isFlagged
                              ? AppTheme.errorRed.withOpacity(0.08)
                              : AppTheme.primaryIndigo.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          asset.type == AssetType.laptop
                              ? Icons.laptop_outlined
                              : asset.type == AssetType.camera
                              ? Icons.camera_alt_outlined
                              : Icons.devices_other_outlined,
                          color: isFlagged
                              ? AppTheme.errorRed
                              : AppTheme.primaryIndigo,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        '${asset.brand} ${asset.model}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      subtitle: Text('${asset.ownerName}  ·  ${asset.id}'),
                      trailing: isFlagged
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.errorRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'FLAGGED',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.errorRed,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.chevron_right,
                              size: 16,
                              color: AppTheme.textMuted,
                            ),
                      onTap: () {
                        Navigator.pop(context);
                        _onScanSuccess(asset);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Scan Asset QR',
          style: TextStyle(
            color: AppTheme.textDark,
            fontWeight: FontWeight.w900,
          ),
        ),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.appGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: AppTheme.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryIndigo.withOpacity(0.08),
                    blurRadius: 24,
                    spreadRadius: 2,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Gate verification scanner',
                              style: TextStyle(
                                color: AppTheme.textDark,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Align the sticker inside the frame and continue.',
                              style: TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryIndigo.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.qr_code_2_outlined,
                          color: AppTheme.primaryIndigo,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: SizedBox(
                      width: 270,
                      height: 270,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 270,
                            height: 270,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.primaryIndigo.withOpacity(0.08),
                                  AppTheme.accentGold.withOpacity(0.08),
                                ],
                              ),
                              border: Border.all(
                                color: AppTheme.borderLight,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(32),
                            ),
                          ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: widget.isActive
                                ? MobileScanner(
                                    controller: _scannerController,
                                    onDetect: (capture) {
                                      for (final barcode in capture.barcodes) {
                                        _handleScannedCode(barcode.rawValue);
                                      }
                                    },
                                  )
                                : Container(
                                    color: AppTheme.primaryIndigo.withOpacity(0.05),
                                    child: const Center(
                                      child: Icon(
                                        Icons.qr_code_scanner_outlined,
                                        color: AppTheme.textMuted,
                                        size: 48,
                                      ),
                                    ),
                                  ),
                          ),
                          AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              return Positioned(
                                top: 20 + (_animationController.value * 230),
                                child: Container(
                                  width: 230,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryIndigo,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primaryIndigo
                                            .withOpacity(0.8),
                                        blurRadius: 10,
                                        spreadRadius: 1.5,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            child: _buildCorner(top: true, left: true),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: _buildCorner(top: true, left: false),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            child: _buildCorner(top: false, left: true),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: _buildCorner(top: false, left: false),
                          ),
                          const Positioned(
                            bottom: 12,
                            child: Text(
                              'Scanning for asset sticker',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: _toggleFlash,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryIndigo.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isFlashOn ? Icons.flash_on : Icons.flash_off,
                            color: _isFlashOn
                                ? AppTheme.accentGold
                                : AppTheme.primaryIndigo,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isFlashOn ? 'Flash on' : 'Flash off',
                            style: const TextStyle(
                              color: AppTheme.primaryIndigo,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Align the property sticker inside the frame',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'PROTOTYPE CLEARANCE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _showDemoAssetSelector,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryIndigo,
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.play_circle_outline,
                              color: Colors.white,
                            ),
                            SizedBox(width: 10),
                            Text('USE DEMO ASSET'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Row(
                        children: [
                          Expanded(child: Divider(color: AppTheme.borderLight)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'OR ENTER STICKER ID',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: AppTheme.borderLight)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _manualIdController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: 'e.g. HIT-LAP-2026-004821',
                                labelText: 'Sticker ID',
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              onSubmitted: (_) => _handleManualSearch(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryIndigo.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.arrow_forward_rounded,
                                color: AppTheme.primaryIndigo,
                              ),
                              onPressed: _handleManualSearch,
                              iconSize: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    const double size = 26;
    const double thickness = 3.5;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? const BorderSide(
                  color: AppTheme.primaryIndigo,
                  width: thickness,
                )
              : BorderSide.none,
          bottom: !top
              ? const BorderSide(
                  color: AppTheme.primaryIndigo,
                  width: thickness,
                )
              : BorderSide.none,
          left: left
              ? const BorderSide(
                  color: AppTheme.primaryIndigo,
                  width: thickness,
                )
              : BorderSide.none,
          right: !left
              ? const BorderSide(
                  color: AppTheme.primaryIndigo,
                  width: thickness,
                )
              : BorderSide.none,
        ),
      ),
    );
  }
}
