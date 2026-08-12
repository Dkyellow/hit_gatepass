enum AssetType {
  laptop,
  desktop,
  tablet,
  phone,
  camera,
  monitor,
  other,
}

enum AssetStatus {
  active,
  flagged,
}

class Asset {
  final String id;
  final String ownerName;
  final String institutionalId;
  final String phoneNumber;
  final AssetType type;
  final String brand;
  final String model;
  final String serialNumber;
  final String productNumber;
  final String colour;
  final String description;
  final String registrationDate;
  final AssetStatus status;
  final String? flaggedReason;

  Asset({
    required this.id,
    required this.ownerName,
    required this.institutionalId,
    required this.phoneNumber,
    required this.type,
    required this.brand,
    required this.model,
    required this.serialNumber,
    required this.productNumber,
    required this.colour,
    required this.description,
    required this.registrationDate,
    required this.status,
    this.flaggedReason,
  });

  Asset copyWith({
    String? id,
    String? ownerName,
    String? institutionalId,
    String? phoneNumber,
    AssetType? type,
    String? brand,
    String? model,
    String? serialNumber,
    String? productNumber,
    String? colour,
    String? description,
    String? registrationDate,
    AssetStatus? status,
    String? flaggedReason,
  }) {
    return Asset(
      id: id ?? this.id,
      ownerName: ownerName ?? this.ownerName,
      institutionalId: institutionalId ?? this.institutionalId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      type: type ?? this.type,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      serialNumber: serialNumber ?? this.serialNumber,
      productNumber: productNumber ?? this.productNumber,
      colour: colour ?? this.colour,
      description: description ?? this.description,
      registrationDate: registrationDate ?? this.registrationDate,
      status: status ?? this.status,
      flaggedReason: flaggedReason ?? this.flaggedReason,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ownerName': ownerName,
        'institutionalId': institutionalId,
        'phoneNumber': phoneNumber,
        'type': type.name,
        'brand': brand,
        'model': model,
        'serialNumber': serialNumber,
        'productNumber': productNumber,
        'colour': colour,
        'description': description,
        'registrationDate': registrationDate,
        'status': status.name,
        'flaggedReason': flaggedReason,
      };

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json['id'],
        ownerName: json['ownerName'],
        institutionalId: json['institutionalId'],
        phoneNumber: json['phoneNumber'],
        type: AssetType.values.byName(json['type']),
        brand: json['brand'],
        model: json['model'],
        serialNumber: json['serialNumber'],
        productNumber: json['productNumber'],
        colour: json['colour'],
        description: json['description'],
        registrationDate: json['registrationDate'],
        status: AssetStatus.values.byName(json['status']),
        flaggedReason: json['flaggedReason'],
      );
}
