import 'package:flutter/material.dart';
import '../models/movement_record.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'asset_detail_screen.dart';
import '../navigation/navigation_hub.dart';

class VerificationConfirmScreen extends StatelessWidget {
  final MovementRecord record;
  final StorageService storageService;

  const VerificationConfirmScreen({
    super.key,
    required this.record,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    final isExit = record.type == MovementType.exit;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.appGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),

                // Success icon circle
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: AppTheme.successGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 52),
                  ),
                ),
                const SizedBox(height: 28),

                const Text(
                  'ASSET VERIFIED',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.successGreen,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  record.assetName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800,
                    color: AppTheme.textDark, letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${isExit ? "Exit" : "Entry"} recorded successfully.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: AppTheme.textMuted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 32),

                // Summary card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      _row('Owner', record.ownerName),
                      const Divider(color: AppTheme.borderLight, height: 20),
                      _row('Asset ID', record.assetId),
                      const Divider(color: AppTheme.borderLight, height: 20),
                      _row('Gate', record.gate),
                      const Divider(color: AppTheme.borderLight, height: 20),
                      _row('Verified By', record.guardName),
                      const Divider(color: AppTheme.borderLight, height: 20),
                      _row('Time', record.timestamp),
                    ],
                  ),
                ),

                const Spacer(),

                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => NavigationHub(storageService: storageService, initialIndex: 0)),
                      (route) => false,
                    );
                  },
                  child: const Text('DONE'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    final assets = storageService.getAssets();
                    final index = assets.indexWhere((a) => a.id == record.assetId);
                    if (index >= 0) {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => AssetDetailScreen(asset: assets[index], storageService: storageService),
                      ));
                    }
                  },
                  child: const Text('VIEW RECORD'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w600, fontSize: 13)),
        Text(value, style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w800, fontSize: 13)),
      ],
    );
  }
}
