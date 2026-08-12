class SecurityIncident {
  final String id;
  final String assetId;
  final String assetName;
  final String ownerName;
  final String reason;
  final String notes;
  final String guardName;
  final String timestamp;
  final String gate;

  SecurityIncident({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.ownerName,
    required this.reason,
    required this.notes,
    required this.guardName,
    required this.timestamp,
    required this.gate,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'assetId': assetId,
        'assetName': assetName,
        'ownerName': ownerName,
        'reason': reason,
        'notes': notes,
        'guardName': guardName,
        'timestamp': timestamp,
        'gate': gate,
      };

  factory SecurityIncident.fromJson(Map<String, dynamic> json) => SecurityIncident(
        id: json['id'],
        assetId: json['assetId'],
        assetName: json['assetName'],
        ownerName: json['ownerName'],
        reason: json['reason'],
        notes: json['notes'],
        guardName: json['guardName'],
        timestamp: json['timestamp'],
        gate: json['gate'],
      );
}
