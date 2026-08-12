enum MovementType {
  entry,
  exit,
}

enum VerificationStatus {
  verified,
  failed,
}

class MovementRecord {
  final String id;
  final String assetId;
  final String assetName;
  final String ownerName;
  final String gate;
  final MovementType type;
  final String guardName;
  final String timestamp;
  final VerificationStatus status;
  final String? details;

  MovementRecord({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.ownerName,
    required this.gate,
    required this.type,
    required this.guardName,
    required this.timestamp,
    required this.status,
    this.details,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'assetId': assetId,
        'assetName': assetName,
        'ownerName': ownerName,
        'gate': gate,
        'type': type.name,
        'guardName': guardName,
        'timestamp': timestamp,
        'status': status.name,
        'details': details,
      };

  factory MovementRecord.fromJson(Map<String, dynamic> json) => MovementRecord(
        id: json['id'],
        assetId: json['assetId'],
        assetName: json['assetName'],
        ownerName: json['ownerName'],
        gate: json['gate'],
        type: MovementType.values.byName(json['type']),
        guardName: json['guardName'],
        timestamp: json['timestamp'],
        status: VerificationStatus.values.byName(json['status']),
        details: json['details'],
      );
}
