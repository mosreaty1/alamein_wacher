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

/// Used only as an offline/first-launch fallback when the live Firestore
/// catalog (managed from the admin dashboard) hasn't loaded yet or can't be
/// reached. The admin dashboard can seed these same defaults into Firestore
/// with one click so they become editable.
const List<CatalogItem> defaultCatalogSeed = [
  CatalogItem(
    id: 'shirt',
    nameEn: 'Shirt',
    nameAr: 'قميص',
    washPrice: 15,
    ironPrice: 8,
    sortOrder: 0,
  ),
  CatalogItem(
    id: 'tshirt',
    nameEn: 'T-Shirt',
    nameAr: 'تي شيرت',
    washPrice: 12,
    ironPrice: 6,
    sortOrder: 1,
  ),
  CatalogItem(
    id: 'pants',
    nameEn: 'Pants / Trousers',
    nameAr: 'بنطلون',
    washPrice: 18,
    ironPrice: 8,
    sortOrder: 2,
  ),
  CatalogItem(
    id: 'dress',
    nameEn: 'Dress',
    nameAr: 'فستان',
    washPrice: 30,
    ironPrice: 15,
    sortOrder: 3,
  ),
  CatalogItem(
    id: 'thobeAbaya',
    nameEn: 'Thobe / Abaya',
    nameAr: 'ثوب / عباية',
    washPrice: 25,
    ironPrice: 12,
    sortOrder: 4,
  ),
  CatalogItem(
    id: 'jacket',
    nameEn: 'Jacket / Coat',
    nameAr: 'جاكيت / معطف',
    washPrice: 35,
    ironPrice: 18,
    sortOrder: 5,
  ),
  CatalogItem(
    id: 'bedsheet',
    nameEn: 'Bedsheet',
    nameAr: 'ملاءة سرير',
    washPrice: 28,
    ironPrice: 14,
    sortOrder: 6,
  ),
  CatalogItem(
    id: 'towel',
    nameEn: 'Towel',
    nameAr: 'منشفة',
    washPrice: 10,
    ironPrice: 5,
    sortOrder: 7,
  ),
  CatalogItem(
    id: 'suit',
    nameEn: 'Suit (2-piece)',
    nameAr: 'بدلة (قطعتين)',
    washPrice: 50,
    ironPrice: 25,
    sortOrder: 8,
  ),
  CatalogItem(
    id: 'blanket',
    nameEn: 'Blanket',
    nameAr: 'بطانية',
    washPrice: 40,
    ironPrice: 0,
    sortOrder: 9,
  ),
  CatalogItem(
    id: 'other',
    nameEn: 'Other Item',
    nameAr: 'صنف آخر',
    washPrice: 20,
    ironPrice: 10,
    sortOrder: 10,
  ),
];
