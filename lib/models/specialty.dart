class Specialty {
  final String id;
  final String name;
  final String iconEmoji;

  const Specialty({
    required this.id,
    required this.name,
    required this.iconEmoji,
  });

  factory Specialty.fromJson(Map<String, dynamic> json) {
    return Specialty(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      iconEmoji: (json['icon_emoji'] ?? '🩺').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon_emoji': iconEmoji,
    };
  }
}
