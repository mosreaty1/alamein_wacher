class CatalogItem {
  final String id;
  final String nameEn;
  final String nameAr;
  final double washPrice;
  final double ironPrice;
  final String? imageUrl;
  final bool active;
  final int sortOrder;

  const CatalogItem({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.washPrice,
    required this.ironPrice,
    this.imageUrl,
    this.active = true,
    this.sortOrder = 0,
  });

  String localizedName(String languageCode) =>
      languageCode == 'ar' && nameAr.isNotEmpty ? nameAr : nameEn;

  Map<String, dynamic> toJson() => {
        'nameEn': nameEn,
        'nameAr': nameAr,
        'washPrice': washPrice,
        'ironPrice': ironPrice,
        'imageUrl': imageUrl,
        'active': active,
        'sortOrder': sortOrder,
      };

  factory CatalogItem.fromJson(String id, Map<String, dynamic> json) {
    return CatalogItem(
      id: id,
      nameEn: json['nameEn'] as String? ?? '',
      nameAr: json['nameAr'] as String? ?? '',
      washPrice: (json['washPrice'] as num?)?.toDouble() ?? 0,
      ironPrice: (json['ironPrice'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      active: json['active'] as bool? ?? true,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
