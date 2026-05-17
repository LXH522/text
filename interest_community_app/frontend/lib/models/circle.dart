class Circle {
  final int id;
  final String name;
  final String? description;
  final String? category;
  final int creatorId;
  final int memberCount;
  final DateTime? createdAt;

  Circle({
    required this.id,
    required this.name,
    this.description,
    this.category,
    required this.creatorId,
    this.memberCount = 0,
    this.createdAt,
  });

  factory Circle.fromJson(Map<String, dynamic> json) {
    return Circle(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: json['category'],
      creatorId: json['creator_id'],
      memberCount: json['member_count'] ?? 0,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'creator_id': creatorId,
      'member_count': memberCount,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
