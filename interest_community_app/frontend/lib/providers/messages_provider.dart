import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/message.dart';
import '../services/api_service.dart';

final messagesProvider = StateNotifierProvider<MessagesNotifier, AsyncValue<List<Message>>>((ref) {
  return MessagesNotifier();
});

class MessagesNotifier extends StateNotifier<AsyncValue<List<Message>>> {
  MessagesNotifier() : super(const AsyncValue.data([]));

  Future<void> loadMessages(int userId) async {
    try {
      final response = await ApiService.get('/messages/$userId');
      final messages = (response as List).map((m) => Message.fromJson(m)).toList();
      state = AsyncValue.data(messages);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> sendMessage(int receiverId, String content) async {
    try {
      final response = await ApiService.post('/messages', {
        'receiver_id': receiverId,
        'content': content,
      });
      final newMessage = Message.fromJson(response);
      final currentMessages = state.value ?? [];
      state = AsyncValue.data([...currentMessages, newMessage]);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<List<Map<String, dynamic>>> getConversations() async {
    try {
      final response = await ApiService.get('/messages/conversations');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }
}
