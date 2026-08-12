import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../models/movement_record.dart';
import '../models/security_incident.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../navigation/navigation_hub.dart';

class IncidentReportScreen extends StatefulWidget {
  final Asset asset;
  final StorageService storageService;
  final String? prefilledReason;

  const IncidentReportScreen({
    super.key,
    required this.asset,
    required this.storageService,
    this.prefilledReason,
  });

  @override
  State<IncidentReportScreen> createState() => _IncidentReportScreenState();
}

class _IncidentReportScreenState extends State<IncidentReportScreen> {
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late String _selectedReason;

  final List<String> _reasons = [
    'Serial number mismatch',
    'Product number mismatch',
    'Owner mismatch',
    'Physical appearance mismatch',
    'Invalid QR code',
    'Asset reported lost',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _selectedReason = widget.prefilledReason ?? _reasons[0];
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _submitIncident() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final timeStr = "${now.day} Aug 2026 · ${now.hour.toString().padLeft(2,'0')}:${now.minute.toString().padLeft(2,'0')} ${now.hour >= 12 ? 'PM' : 'AM'}";
    final currentGuard = widget.storageService.getCurrentUser()?.name ?? 'Officer T. Moyo';
    final currentGate = widget.storageService.getCurrentGate();

    final incident = SecurityIncident(
      id: 'INC-${now.millisecondsSinceEpoch}',
      assetId: widget.asset.id,
      assetName: '${widget.asset.brand} ${widget.asset.model}',
      ownerName: widget.asset.ownerName,
      reason: _selectedReason,
      notes: _notesController.text.trim().isEmpty ? 'No notes provided.' : _notesController.text.trim(),
      guardName: currentGuard,
      timestamp: timeStr,
      gate: currentGate,
    );

    final movement = MovementRecord(
      id: 'M-${now.millisecondsSinceEpoch}',
      assetId: widget.asset.id,
      assetName: '${widget.asset.brand} ${widget.asset.model}',
      ownerName: widget.asset.ownerName,
      gate: currentGate,
      type: MovementType.exit,
      guardName: currentGuard,
      timestamp: timeStr,
      status: VerificationStatus.failed,
      details: 'FAILED: $_selectedReason. ${_notesController.text.trim()}',
    );

    await widget.storageService.saveIncident(incident);
    await widget.storageService.saveMovement(movement);

    if (widget.asset.status == AssetStatus.active) {
      final updatedAsset = widget.asset.copyWith(status: AssetStatus.flagged, flaggedReason: _selectedReason);
      await widget.storageService.saveAsset(updatedAsset);
    }

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: AppTheme.successGreen),
              SizedBox(width: 10),
              Text('Report Filed'),
            ],
          ),
          content: const Text('Incident recorded. Security Administrator has been alerted.'),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => NavigationHub(storageService: widget.storageService, initialIndex: 0)),
                (route) => false,
              ),
              style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    const Text('Report Mismatch',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textDark, letterSpacing: -0.5)),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Alert banner
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.errorRed.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.errorRed, width: 1.5),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.gpp_bad_outlined, color: AppTheme.errorRed, size: 26),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('VERIFICATION FAILED', style: TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.w800, fontSize: 14)),
                                    Text('One or more asset details do not match.', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Target device summary
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('TARGET ASSET', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted)),
                              const SizedBox(height: 8),
                              Text('${widget.asset.brand} ${widget.asset.model}',
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppTheme.textDark)),
                              const SizedBox(height: 2),
                              Text('ID: ${widget.asset.id}  ·  Owner: ${widget.asset.ownerName}',
                                style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Reason selector
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 8),
                          child: Text('SELECT MISMATCH REASON',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6)),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Column(
                            children: _reasons.asMap().entries.map((entry) {
                              final i = entry.key;
                              final reason = entry.value;
                              return Column(
                                children: [
                                  InkWell(
                                    onTap: () => setState(() => _selectedReason = reason),
                                    borderRadius: BorderRadius.circular(i == 0 ? 20 : (i == _reasons.length - 1 ? 20 : 0)),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      child: Row(
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            width: 20, height: 20,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: _selectedReason == reason ? AppTheme.primaryIndigo : AppTheme.borderLight,
                                                width: 2,
                                              ),
                                              color: _selectedReason == reason ? AppTheme.primaryIndigo : Colors.transparent,
                                            ),
                                            child: _selectedReason == reason
                                                ? const Icon(Icons.check, color: Colors.white, size: 12)
                                                : null,
                                          ),
                                          const SizedBox(width: 14),
                                          Text(reason, style: TextStyle(
                                            fontSize: 14, fontWeight: FontWeight.w700,
                                            color: _selectedReason == reason ? AppTheme.primaryIndigo : AppTheme.textDark,
                                          )),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (i < _reasons.length - 1)
                                    const Divider(color: AppTheme.borderLight, height: 1, indent: 50),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Notes field
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 8),
                          child: Text('ADDITIONAL NOTES',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6)),
                        ),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Describe the specific details of the mismatch...',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            if (_selectedReason == 'Other' && (value == null || value.trim().isEmpty)) {
                              return 'Please describe the issue when choosing "Other"';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: _submitIncident,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
                          child: const Text('RECORD SECURITY INCIDENT'),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
