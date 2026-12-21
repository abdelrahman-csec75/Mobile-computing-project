class Equipment {
  static const int staticRentalDurationDays = 7;
  static const String staticRentalDurationLabel = '1 week';

  final String id;
  final String name;
  final String categoryId;

  /// Static rental cost for the fixed 1-week rental duration.
  final double price;

  /// Full retail / replacement price of the equipment.
  final double fullPrice;

  /// Fixed rental duration in days (always 7 / 1 week).
  final int rentalDurationDays;

  final int availableQty;
  final String barcode;
  final String description;

  /// Asset path (e.g. 'assets/images/products/e1.png'), network URL,
  /// or base64 data URI ('data:image/jpeg;base64,...').
  /// Falls back to the category icon when empty or missing.
  final String image;

  const Equipment({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    required this.fullPrice,
    this.rentalDurationDays = staticRentalDurationDays,
    required this.availableQty,
    required this.barcode,
    required this.description,
    required this.image,
  });

  String get rentalDurationLabel =>
      rentalDurationDays == staticRentalDurationDays
      ? staticRentalDurationLabel
      : '$rentalDurationDays days';

  Equipment copyWith({
    String? id,
    String? name,
    String? categoryId,
    double? price,
    double? fullPrice,
    int? rentalDurationDays,
    int? availableQty,
    String? barcode,
    String? description,
    String? image,
  }) {
    return Equipment(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      price: price ?? this.price,
      fullPrice: fullPrice ?? this.fullPrice,
      rentalDurationDays: rentalDurationDays ?? this.rentalDurationDays,
      availableQty: availableQty ?? this.availableQty,
      barcode: barcode ?? this.barcode,
      description: description ?? this.description,
      image: image ?? this.image,
    );
  }

  factory Equipment.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final rawName = (data['name'] as String? ?? '').trim();
    final rentalPrice =
        ((data['price'] ?? data['rentalPrice']) as num?)?.toDouble() ?? 0.0;
    final parsedFullPrice = (data['fullPrice'] as num?)?.toDouble();

    return Equipment(
      id: id,
      name: rawName.isEmpty ? 'Unnamed Equipment' : rawName,
      categoryId: (data['categoryId'] as String? ?? 'c1').trim(),
      price: rentalPrice,
      fullPrice: parsedFullPrice ?? rentalPrice * 5,
      rentalDurationDays:
          (data['rentalDurationDays'] as num?)?.toInt() ??
          staticRentalDurationDays,
      availableQty: (data['availableQty'] as num?)?.toInt() ?? 0,
      barcode: (data['barcode'] as String? ?? '').trim(),
      description: (data['description'] as String? ?? '').trim(),
      image: (data['image'] as String? ?? '').trim(),
    );
  }

  Map<String, dynamic> toFirestore({
    String? createdBy,
    String? updatedBy,
  }) {
    return {
      'name': name.trim(),
      'categoryId': categoryId.trim(),
      'price': price,
      'fullPrice': fullPrice,
      'rentalDurationDays': staticRentalDurationDays,
      'rentalDuration': staticRentalDurationLabel,
      'availableQty': availableQty,
      'barcode': barcode.trim(),
      'description': description.trim(),
      'image': image.trim(),
      'createdBy': ?createdBy,
      'updatedBy': ?updatedBy,
    };
  }
}
