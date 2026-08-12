import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'qr_sticker_screen.dart';

class RegisterAssetScreen extends StatefulWidget {
  final StorageService storageService;

  const RegisterAssetScreen({super.key, required this.storageService});

  @override
  State<RegisterAssetScreen> createState() => _RegisterAssetScreenState();
}

class _RegisterAssetScreenState extends State<RegisterAssetScreen> {
  final _formKey = GlobalKey<FormState>();

  final _ownerNameCtrl = TextEditingController();
  final _institutionalIdCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();
  final _productCtrl = TextEditingController();
  final _colourCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  AssetType _selectedType = AssetType.laptop;
  bool _isSaving = false;

  final List<Map<String, dynamic>> _assetTypes = [
    {'type': AssetType.laptop, 'icon': Icons.laptop_outlined, 'label': 'Laptop'},
    {'type': AssetType.tablet, 'icon': Icons.tablet_android_outlined, 'label': 'Tablet'},
    {'type': AssetType.phone, 'icon': Icons.smartphone_outlined, 'label': 'Phone'},
    {'type': AssetType.camera, 'icon': Icons.camera_alt_outlined, 'label': 'Camera'},
    {'type': AssetType.monitor, 'icon': Icons.monitor_outlined, 'label': 'Monitor'},
    {'type': AssetType.other, 'icon': Icons.devices_other_outlined, 'label': 'Other'},
  ];

  @override
  void dispose() {
    for (final ctrl in [_ownerNameCtrl, _institutionalIdCtrl, _phoneCtrl, _brandCtrl, _modelCtrl, _serialCtrl, _productCtrl, _colourCtrl, _descriptionCtrl]) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final dateStr = "${now.day} ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][now.month - 1]} ${now.year}";
    final typePrefix = _selectedType == AssetType.laptop ? 'LAP'
        : _selectedType == AssetType.tablet ? 'TAB'
        : _selectedType == AssetType.phone ? 'PHN'
        : _selectedType == AssetType.camera ? 'CAM'
        : _selectedType == AssetType.monitor ? 'MON'
        : 'OTH';

    final id = 'HIT-$typePrefix-${now.year}-${now.millisecondsSinceEpoch.toString().substring(8)}';

    final asset = Asset(
      id: id,
      ownerName: _ownerNameCtrl.text.trim(),
      institutionalId: _institutionalIdCtrl.text.trim().toUpperCase(),
      phoneNumber: _phoneCtrl.text.trim(),
      type: _selectedType,
      brand: _brandCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      serialNumber: _serialCtrl.text.trim().toUpperCase(),
      productNumber: _productCtrl.text.trim().toUpperCase(),
      colour: _colourCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      registrationDate: dateStr,
      status: AssetStatus.active,
    );

    await widget.storageService.saveAsset(asset);

    setState(() => _isSaving = false);

    if (mounted) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => QrStickerScreen(asset: asset, storageService: widget.storageService),
      ));
    }
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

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
                    Navigator.canPop(context)
                        ? IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textDark, size: 20),
                            onPressed: () => Navigator.pop(context),
                          )
                        : const SizedBox(width: 12),
                    const Text('Register Asset',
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
                        // Device type selector
                        _sectionTitle('DEVICE TYPE'),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 80,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: _assetTypes.map((item) {
                              final isSelected = _selectedType == item['type'];
                              return GestureDetector(
                                onTap: () => setState(() => _selectedType = item['type'] as AssetType),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 10),
                                  width: 72,
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppTheme.primaryIndigo : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected ? AppTheme.primaryIndigo : AppTheme.borderLight,
                                      width: isSelected ? 2 : 1,
                                    ),
                                    boxShadow: isSelected ? [BoxShadow(
                                      color: AppTheme.primaryIndigo.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    )] : [],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(item['icon'] as IconData, size: 26,
                                        color: isSelected ? Colors.white : AppTheme.textMuted),
                                      const SizedBox(height: 6),
                                      Text(item['label'] as String,
                                        style: TextStyle(
                                          fontSize: 11, fontWeight: FontWeight.w800,
                                          color: isSelected ? Colors.white : AppTheme.textMuted,
                                        )),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 20),

                        _sectionTitle('OWNER DETAILS'),
                        const SizedBox(height: 12),
                        _fieldCard(children: [
                          _textField(_ownerNameCtrl, 'Full Name', 'e.g. Takudzwa Moyo', _required, Icons.person_outline),
                          _fieldDivider(),
                          _textField(_institutionalIdCtrl, 'Institutional ID', 'e.g. H210147X', _required, Icons.badge_outlined),
                          _fieldDivider(),
                          _textField(_phoneCtrl, 'Phone Number', 'e.g. +263 77 100 2000', _required, Icons.phone_outlined,
                            keyboardType: TextInputType.phone),
                        ]),
                        const SizedBox(height: 16),

                        _sectionTitle('ASSET DETAILS'),
                        const SizedBox(height: 12),
                        _fieldCard(children: [
                          _textField(_brandCtrl, 'Brand', 'e.g. Dell, Lenovo, HP', _required, Icons.business_outlined),
                          _fieldDivider(),
                          _textField(_modelCtrl, 'Model', 'e.g. Inspiron 15 3000', _required, Icons.devices_outlined),
                          _fieldDivider(),
                          _textField(_serialCtrl, 'Serial Number', 'Check underside of device', _required, Icons.numbers_outlined),
                          _fieldDivider(),
                          _textField(_productCtrl, 'Product Number', 'Check underside label', _required, Icons.qr_code_outlined),
                          _fieldDivider(),
                          _textField(_colourCtrl, 'Colour', 'e.g. Space Grey', _required, Icons.palette_outlined),
                          _fieldDivider(),
                          _textField(_descriptionCtrl, 'Additional Notes', 'Stickers, scratches, unique marks...', null, Icons.notes_outlined, maxLines: 3),
                        ]),
                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: _isSaving ? null : _save,
                          child: _isSaving
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('REGISTER & GENERATE QR STICKER'),
                        ),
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

  Widget _sectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.textMuted, letterSpacing: 0.6));
  }

  Widget _fieldCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(children: children),
    );
  }

  Widget _fieldDivider() {
    return const Divider(color: AppTheme.borderLight, height: 1, indent: 16);
  }

  Widget _textField(
    TextEditingController ctrl,
    String label,
    String hint,
    FormFieldValidator<String>? validator,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppTheme.primaryIndigo.withOpacity(0.5), size: 20),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
        ),
      ),
    );
  }
}
