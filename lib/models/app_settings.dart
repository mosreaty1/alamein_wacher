class AppSettings {
  final double deliveryFee;
  final double expressFee;
  final List<String> timeSlots;

  /// Admin-triggered full-screen takeover (maintenance notice, announcement,
  /// forced update, etc.) that blocks the whole app until turned off.
  final bool popupEnabled;
  final String popupText;
  final String popupButtonText;
  final String popupButtonLink;

  const AppSettings({
    required this.deliveryFee,
    required this.expressFee,
    required this.timeSlots,
    this.popupEnabled = false,
    this.popupText = '',
    this.popupButtonText = '',
    this.popupButtonLink = '',
  });

  Map<String, dynamic> toJson() => {
        'deliveryFee': deliveryFee,
        'expressFee': expressFee,
        'timeSlots': timeSlots,
        'popupEnabled': popupEnabled,
        'popupText': popupText,
        'popupButtonText': popupButtonText,
        'popupButtonLink': popupButtonLink,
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
      popupEnabled: json['popupEnabled'] as bool? ?? false,
      popupText: json['popupText'] as String? ?? '',
      popupButtonText: json['popupButtonText'] as String? ?? '',
      popupButtonLink: json['popupButtonLink'] as String? ?? '',
    );
  }
}
