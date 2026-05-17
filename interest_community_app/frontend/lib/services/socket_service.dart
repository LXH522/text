import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SocketService {
  static IO.Socket? _socket;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<IO.Socket> getSocket() async {
    if (_socket != null) return _socket!;

    final token = await _storage.read(key: 'auth_token');
    
    _socket = IO.io(
      'http://localhost:3000',
      IO.OptionBuilder()
        .setTransports(['websocket'])
        .disableAutoConnect()
        .setAuth({'token': token ?? ''})
        .build(),
    );

    _socket!.onConnect((_) {
      print('Socket connected');
    });

    _socket!.onDisconnect((_) {
      print('Socket disconnected');
    });

    _socket!.onError((error) {
      print('Socket error: $error');
    });

    return _socket!;
  }

  static void connect() async {
    final socket = await getSocket();
    if (!socket.connected) {
      socket.connect();
    }
  }

  static void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  static void joinConversation(String conversationId) {
    _socket?.emit('join_conversation', conversationId);
  }

  static void leaveConversation(String conversationId) {
    _socket?.emit('leave_conversation', conversationId);
  }

  static void sendMessage(String conversationId, Map<String, dynamic> message) {
    _socket?.emit('send_message', {
      'conversationId': conversationId,
      ...message,
    });
  }

  static void onNewMessage(Function(Map<String, dynamic>) callback) {
    _socket?.on('new_message', (data) {
      callback(Map<String, dynamic>.from(data));
    });
  }

  static void onUserTyping(Function(Map<String, dynamic>) callback) {
    _socket?.on('user_typing', (data) {
      callback(Map<String, dynamic>.from(data));
    });
  }

  static void removeListener(String event) {
    _socket?.off(event);
  }
}
