class Post {
  final int id;
  final String content;
  final int userId;
  final int? circleId;
  final String? username;
  final String? avatarUrl;
  final int likeCount;
  final int commentCount;
  final DateTime? createdAt;

  Post({
    required this.id,
    required this.content,
    required this.userId,
    this.circleId,
    this.username,
    this.avatarUrl,
    this.likeCount = 0,
    this.commentCount = 0,
    this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      content: json['content'],
      userId: json['user_id'],
      circleId: json['circle_id'],
      username: json['username'],
      avatarUrl: json['avatar_url'],
      likeCount: int.tryParse(json['like_count']?.toString() ?? '0') ?? 0,
      commentCount: int.tryParse(json['comment_count']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'user_id': userId,
      'circle_id': circleId,
      'username': username,
      'avatar_url': avatarUrl,
      'like_count': likeCount,
      'comment_count': commentCount,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
