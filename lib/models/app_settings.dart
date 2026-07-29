class AppSettings {
  final double deliveryFee;
  final double expressFee;
  final List<String> timeSlots;

  const AppSettings({
    required this.deliveryFee,
    required this.expressFee,
    required this.timeSlots,
  });

  Map<String, dynamic> toJson() => {
        'deliveryFee': deliveryFee,
        'expressFee': expressFee,
        'timeSlots': timeSlots,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
      expressFee: (json['expressFee'] as num?)?.toDouble() ?? 0,
      timeSlots: (json['timeSlots'] as List?)
              ?.map((e) => e.toString())
              .where((e) => e.trim().isNotEmpty)
              .toList() ??
          const [],
    );
  }
}
