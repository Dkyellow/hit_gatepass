import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/asset.dart';
import '../models/movement_record.dart';
import '../models/security_incident.dart';
import '../models/user.dart';

class StorageService {
  static const String _keyAssets = 'hit_assets';
  static const String _keyMovement = 'hit_movement';
  static const String _keyIncidents = 'hit_incidents';
  static const String _keyCurrentUser = 'hit_current_user';
  static const String _keyCurrentGate = 'hit_current_gate';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final service = StorageService(prefs);
    await service._initDemoData();
    return service;
  }

  // Current session configuration
  User? getCurrentUser() {
    final data = _prefs.getString(_keyCurrentUser);
    if (data == null) return null;
    return User.fromJson(jsonDecode(data));
  }

  Future<void> setCurrentUser(User? user) async {
    if (user == null) {
      await _prefs.remove(_keyCurrentUser);
    } else {
      await _prefs.setString(_keyCurrentUser, jsonEncode(user.toJson()));
    }
  }

  String getCurrentGate() {
    return _prefs.getString(_keyCurrentGate) ?? 'Main Gate';
  }

  Future<void> setCurrentGate(String gate) async {
    await _prefs.setString(_keyCurrentGate, gate);
  }

  // Assets
  List<Asset> getAssets() {
    final data = _prefs.getString(_keyAssets);
    if (data == null) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Asset.fromJson(e)).toList();
  }

  Future<void> saveAsset(Asset asset) async {
    final assets = getAssets();
    final index = assets.indexWhere((e) => e.id == asset.id);
    if (index >= 0) {
      assets[index] = asset;
    } else {
      assets.add(asset);
    }
    await _prefs.setString(_keyAssets, jsonEncode(assets.map((e) => e.toJson()).toList()));
  }

  Future<void> deleteAsset(String id) async {
    final assets = getAssets();
    assets.removeWhere((e) => e.id == id);
    await _prefs.setString(_keyAssets, jsonEncode(assets.map((e) => e.toJson()).toList()));
  }

  // Movements
  List<MovementRecord> getMovements() {
    final data = _prefs.getString(_keyMovement);
    if (data == null) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => MovementRecord.fromJson(e)).toList();
  }

  Future<void> saveMovement(MovementRecord record) async {
    final movements = getMovements();
    movements.insert(0, record); // Keep new ones at the top
    await _prefs.setString(_keyMovement, jsonEncode(movements.map((e) => e.toJson()).toList()));
  }

  // Incidents
  List<SecurityIncident> getIncidents() {
    final data = _prefs.getString(_keyIncidents);
    if (data == null) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => SecurityIncident.fromJson(e)).toList();
  }

  Future<void> saveIncident(SecurityIncident incident) async {
    final incidents = getIncidents();
    incidents.insert(0, incident);
    await _prefs.setString(_keyIncidents, jsonEncode(incidents.map((e) => e.toJson()).toList()));
  }

  Future<void> resetDatabase() async {
    await _prefs.remove(_keyAssets);
    await _prefs.remove(_keyMovement);
    await _prefs.remove(_keyIncidents);
    await _initDemoData(force: true);
  }

  /// Alias for [resetDatabase] used by settings screen.
  Future<void> clearAll() => resetDatabase();

  Future<void> _initDemoData({bool force = false}) async {
    if (!force && _prefs.containsKey(_keyAssets)) {
      return; // Already initialized
    }

    // Default assets
    final List<Asset> demoAssets = [
      Asset(
        id: 'HIT-LAP-2026-004821',
        ownerName: 'Leslie Sarai',
        institutionalId: 'HIT2023XXXX',
        phoneNumber: '+263 77 123 4567',
        type: AssetType.laptop,
        brand: 'HP',
        model: 'EliteBook 850 G8',
        serialNumber: 'SN850G8001',
        productNumber: 'PN850G8',
        colour: 'Silver',
        description: 'Student personal learning laptop. Left hinge is slightly scratched.',
        registrationDate: '10 August 2026',
        status: AssetStatus.active,
      ),
      Asset(
        id: 'HIT-LAP-2026-001042',
        ownerName: 'Tendai Moyo',
        institutionalId: 'HIT20240012',
        phoneNumber: '+263 78 444 8899',
        type: AssetType.laptop,
        brand: 'Dell',
        model: 'Latitude 5420',
        serialNumber: 'SNDELL5420',
        productNumber: 'PNDELL54',
        colour: 'Grey',
        description: 'University issued staff laptop.',
        registrationDate: '05 August 2026',
        status: AssetStatus.active,
      ),
      Asset(
        id: 'HIT-LAP-2026-003310',
        ownerName: 'Ruvimbo Chipo',
        institutionalId: 'HITSTF089',
        phoneNumber: '+263 71 888 2211',
        type: AssetType.laptop,
        brand: 'Lenovo',
        model: 'ThinkPad T14',
        serialNumber: 'SNTINKT14',
        productNumber: 'PNTINK14',
        colour: 'Black',
        description: 'Office laptop for Administration Department.',
        registrationDate: '28 July 2026',
        status: AssetStatus.active,
      ),
      Asset(
        id: 'HIT-LAP-2026-002495',
        ownerName: 'Farai Shumba',
        institutionalId: 'HIT20250811',
        phoneNumber: '+263 73 999 5544',
        type: AssetType.laptop,
        brand: 'HP',
        model: 'ProBook 450',
        serialNumber: 'SNPRO450',
        productNumber: 'PNPRO450',
        colour: 'Silver',
        description: 'HIT library research terminal allowance device.',
        registrationDate: '01 August 2026',
        status: AssetStatus.active,
      ),
      Asset(
        id: 'HIT-LAP-2026-008871',
        ownerName: 'Tariro Dube',
        institutionalId: 'HIT20220455',
        phoneNumber: '+263 77 987 6543',
        type: AssetType.laptop,
        brand: 'Dell',
        model: 'Inspiron 15',
        serialNumber: 'SNDELL15',
        productNumber: 'PNDELL15',
        colour: 'Black',
        description: 'Student engineering workstation device.',
        registrationDate: '12 July 2026',
        status: AssetStatus.active,
      ),
      Asset(
        id: 'HIT-LAP-2026-007123',
        ownerName: 'Kuda Ncube',
        institutionalId: 'HIT20230987',
        phoneNumber: '+263 78 555 1234',
        type: AssetType.laptop,
        brand: 'Lenovo',
        model: 'IdeaPad 5',
        serialNumber: 'SNIDEA5',
        productNumber: 'PNIDEA5',
        colour: 'Grey',
        description: 'Personal study machine with carbon sticker on top lid.',
        registrationDate: '19 June 2026',
        status: AssetStatus.active,
      ),
      Asset(
        id: 'HIT-CAM-2026-009088',
        ownerName: 'Nyasha Zhou',
        institutionalId: 'HIT20240562',
        phoneNumber: '+263 71 333 7777',
        type: AssetType.camera,
        brand: 'Canon',
        model: 'EOS R5',
        serialNumber: 'SNCANONEOS',
        productNumber: 'PNCANON',
        colour: 'Black',
        description: 'HIT Media Relations Club professional camera.',
        registrationDate: '14 May 2026',
        status: AssetStatus.active,
      ),
      Asset(
        id: 'HIT-TAB-2026-000412',
        ownerName: 'Vimbai Maposa',
        institutionalId: 'HIT20251102',
        phoneNumber: '+263 77 666 0000',
        type: AssetType.tablet,
        brand: 'Samsung',
        model: 'Galaxy Tab S8',
        serialNumber: 'SNSAMTAB',
        productNumber: 'PNSAMTAB',
        colour: 'Silver',
        description: 'Drawing tablet for architecture design. Reported missing from Computer Lab 3.',
        registrationDate: '20 April 2026',
        status: AssetStatus.flagged,
        flaggedReason: 'Reported Lost',
      ),
    ];

    // Default movements
    final List<MovementRecord> demoMovements = [
      MovementRecord(
        id: 'M-1001',
        assetId: 'HIT-LAP-2026-004821',
        assetName: 'HP EliteBook 850 G8',
        ownerName: 'Leslie Sarai',
        gate: 'Main Gate',
        type: MovementType.exit,
        guardName: 'Officer T. Moyo (Guard 07)',
        timestamp: '10 Aug 2026 · 10:42 AM',
        status: VerificationStatus.verified,
        details: 'Exit allowed after full check match.',
      ),
      MovementRecord(
        id: 'M-1002',
        assetId: 'HIT-LAP-2026-004821',
        assetName: 'HP EliteBook 850 G8',
        ownerName: 'Leslie Sarai',
        gate: 'Main Gate',
        type: MovementType.entry,
        guardName: 'Officer T. Moyo (Guard 07)',
        timestamp: '09 Aug 2026 · 05:13 PM',
        status: VerificationStatus.verified,
        details: 'Entry allowed.',
      ),
      MovementRecord(
        id: 'M-1003',
        assetId: 'HIT-LAP-2026-001042',
        assetName: 'Dell Latitude 5420',
        ownerName: 'Tendai Moyo',
        gate: 'Main Gate',
        type: MovementType.entry,
        guardName: 'Officer C. Mutasa (Guard 12)',
        timestamp: '10 Aug 2026 · 08:15 AM',
        status: VerificationStatus.verified,
        details: 'Staff device entry matches.',
      ),
      MovementRecord(
        id: 'M-1004',
        assetId: 'HIT-LAP-2026-003310',
        assetName: 'Lenovo ThinkPad T14',
        ownerName: 'Ruvimbo Chipo',
        gate: 'West Gate',
        type: MovementType.exit,
        guardName: 'Officer L. Sibanda (Guard 05)',
        timestamp: '10 Aug 2026 · 12:30 PM',
        status: VerificationStatus.verified,
        details: 'Exit checked.',
      ),
      MovementRecord(
        id: 'M-1005',
        assetId: 'HIT-LAP-2026-008871',
        assetName: 'Dell Inspiron 15',
        ownerName: 'Tariro Dube',
        gate: 'Main Gate',
        type: MovementType.exit,
        guardName: 'Officer T. Moyo (Guard 07)',
        timestamp: '08 Aug 2026 · 04:45 PM',
        status: VerificationStatus.failed,
        details: 'FAILED: Serial number mismatch. Incident logged.',
      ),
    ];

    // Default incidents
    final List<SecurityIncident> demoIncidents = [
      SecurityIncident(
        id: 'INC-2026-0001',
        assetId: 'HIT-LAP-2026-008871',
        assetName: 'Dell Inspiron 15',
        ownerName: 'Tariro Dube',
        reason: 'Serial number mismatch',
        notes: 'The sticker serial number was scratched off and did not match the chassis engraving.',
        guardName: 'Officer T. Moyo (Guard 07)',
        timestamp: '08 Aug 2026 · 04:45 PM',
        gate: 'Main Gate',
      )
    ];

    await _prefs.setString(_keyAssets, jsonEncode(demoAssets.map((e) => e.toJson()).toList()));
    await _prefs.setString(_keyMovement, jsonEncode(demoMovements.map((e) => e.toJson()).toList()));
    await _prefs.setString(_keyIncidents, jsonEncode(demoIncidents.map((e) => e.toJson()).toList()));
  }
}
