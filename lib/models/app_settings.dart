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

  /// Support contact info, all optional and admin-managed. Empty means "not
  /// set" — the app hides that particular contact option entirely.
  final String supportWhatsapp;
  final String supportCallNumber;
  final String supportFacebookUrl;

  const AppSettings({
    required this.deliveryFee,
    required this.expressFee,
    required this.timeSlots,
    this.popupEnabled = false,
    this.popupText = '',
    this.popupButtonText = '',
    this.popupButtonLink = '',
    this.supportWhatsapp = '',
    this.supportCallNumber = '',
    this.supportFacebookUrl = '',
  });

  Map<String, dynamic> toJson() => {
        'deliveryFee': deliveryFee,
        'expressFee': expressFee,
        'timeSlots': timeSlots,
        'popupEnabled': popupEnabled,
        'popupText': popupText,
        'popupButtonText': popupButtonText,
        'popupButtonLink': popupButtonLink,
        'supportWhatsapp': supportWhatsapp,
        'supportCallNumber': supportCallNumber,
        'supportFacebookUrl': supportFacebookUrl,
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
      supportWhatsapp: json['supportWhatsapp'] as String? ?? '',
      supportCallNumber: json['supportCallNumber'] as String? ?? '',
      supportFacebookUrl: json['supportFacebookUrl'] as String? ?? '',
    );
  }
}
