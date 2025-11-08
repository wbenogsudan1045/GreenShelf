class DeviceItem {
  final int id;
  final String name;
  final String status;
  final String category;
  final String? userId;
  final DateTime? createdAt;
  final String? displayImageUrl;
  final DateTime? dateBought;

  DeviceItem({
    required this.id,
    required this.name,
    required this.status,
    required this.category,
    this.userId,
    this.displayImageUrl,
    this.createdAt,
    this.dateBought,
  });

  // Computed getter that dynamically calculates age in years
  int get ageInYears {
    if (dateBought == null) return 0;
    final now = DateTime.now();
    int age = now.year - dateBought!.year;
    if (now.month < dateBought!.month ||
        (now.month == dateBought!.month && now.day < dateBought!.day)) {
      age--;
    }
    return age;
  }

  factory DeviceItem.fromJson(Map<String, dynamic> json) {
    return DeviceItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: (json['name'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      userId: json['user_id']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      dateBought: json['date_bought'] != null
          ? DateTime.tryParse(json['date_bought'].toString())
          : null,
      displayImageUrl: json['display_image_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'status': status,
      'category': category,
      'user_id': userId,
      'date_bought': dateBought?.toIso8601String(),
      'display_image_url': displayImageUrl,
    };
  }
}
