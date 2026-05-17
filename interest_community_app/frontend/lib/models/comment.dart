class Comment {
  final int id;
  final String content;
  final int postId;
  final int userId;
  final String? username;
  final String? avatarUrl;
  final DateTime? createdAt;

  Comment({
    required this.id,
    required this.content,
    required this.postId,
    required this.userId,
    this.username,
    this.avatarUrl,
    this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      content: json['content'],
      postId: json['post_id'],
      userId: json['user_id'],
      username: json['username'],
      avatarUrl: json['avatar_url'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'post_id': postId,
      'user_id': userId,
      'username': username,
      'avatar_url': avatarUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
