import 'package:flutter/material.dart';

enum ClothItemType {
  shirt,
  tshirt,
  pants,
  dress,
  thobeAbaya,
  jacket,
  bedsheet,
  towel,
  suit,
  blanket,
  other,
}

class ClothItem {
  final ClothItemType type;
  final IconData icon;
  final double washPrice;
  final double ironPrice;

  const ClothItem({
    required this.type,
    required this.icon,
    required this.washPrice,
    required this.ironPrice,
  });

  String get id => type.name;
}

const List<ClothItem> catalog = [
  ClothItem(
    type: ClothItemType.shirt,
    icon: Icons.checkroom,
    washPrice: 15,
    ironPrice: 8,
  ),
  ClothItem(
    type: ClothItemType.tshirt,
    icon: Icons.checkroom_outlined,
    washPrice: 12,
    ironPrice: 6,
  ),
  ClothItem(
    type: ClothItemType.pants,
    icon: Icons.dry_cleaning,
    washPrice: 18,
    ironPrice: 8,
  ),
  ClothItem(
    type: ClothItemType.dress,
    icon: Icons.woman,
    washPrice: 30,
    ironPrice: 15,
  ),
  ClothItem(
    type: ClothItemType.thobeAbaya,
    icon: Icons.accessibility_new,
    washPrice: 25,
    ironPrice: 12,
  ),
  ClothItem(
    type: ClothItemType.jacket,
    icon: Icons.checkroom,
    washPrice: 35,
    ironPrice: 18,
  ),
  ClothItem(
    type: ClothItemType.bedsheet,
    icon: Icons.bed,
    washPrice: 28,
    ironPrice: 14,
  ),
  ClothItem(
    type: ClothItemType.towel,
    icon: Icons.crop_portrait,
    washPrice: 10,
    ironPrice: 5,
  ),
  ClothItem(
    type: ClothItemType.suit,
    icon: Icons.business_center,
    washPrice: 50,
    ironPrice: 25,
  ),
  ClothItem(
    type: ClothItemType.blanket,
    icon: Icons.bedroom_parent,
    washPrice: 40,
    ironPrice: 0,
  ),
  ClothItem(
    type: ClothItemType.other,
    icon: Icons.local_laundry_service,
    washPrice: 20,
    ironPrice: 10,
  ),
];
