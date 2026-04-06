class SavedAddress {
  final String id;
  final String label;
  final String address;

  SavedAddress({
    required this.id,
    required this.label,
    required this.address,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'address': address,
    };
  }

  factory SavedAddress.fromMap(Map<String, dynamic> map) {
    return SavedAddress(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      address: map['address'] ?? '',
    );
  }

  SavedAddress copyWith({String? id, String? label, String? address}) {
    return SavedAddress(
      id: id ?? this.id,
      label: label ?? this.label,
      address: address ?? this.address,
    );
  }
}
