class PickupDetails {
  final String fullName;
  final String phone;
  final String address;
  final String city;
  final DateTime date;
  final String timeSlot;
  final String notes;

  const PickupDetails({
    required this.fullName,
    required this.phone,
    required this.address,
    required this.city,
    required this.date,
    required this.timeSlot,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'phone': phone,
        'address': address,
        'city': city,
        'date': date.toIso8601String(),
        'timeSlot': timeSlot,
        'notes': notes,
      };

  factory PickupDetails.fromJson(Map<String, dynamic> json) {
    return PickupDetails(
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      date: DateTime.parse(json['date'] as String),
      timeSlot: json['timeSlot'] as String,
      notes: json['notes'] as String? ?? '',
    );
  }
}
