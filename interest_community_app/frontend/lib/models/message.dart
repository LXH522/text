class Message {
  final int id;
  final int senderId;
  final int receiverId;
  final String content;
  final String? senderUsername;
  final String? receiverUsername;
  final DateTime? createdAt;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.senderUsername,
    this.receiverUsername,
    this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      content: json['content'],
      senderUsername: json['sender_username'],
      receiverUsername: json['receiver_username'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'content': content,
      'sender_username': senderUsername,
      'receiver_username': receiverUsername,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
