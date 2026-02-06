import '../exports/export.dart';

final messageControllerProvider = Provider<MessageController>((ref) {
  final repo = ref.read(messageRepositoryProvider);
  return MessageController(repo);
});

class MessageController {
  final MessageRepository repo;

  MessageController(this.repo);

  /// 🔹 Send a message
  Future<void> sendMessage(String receiverId, String text) {
    return repo.sendMessage(receiverId, text);
  }

  /// 🔹 Stream messages for ChatScreen
  Stream<List<MessageModel>> getMessages(String receiverId) {
    return repo.getMessages(receiverId);
  }

  /// 🔹 Stream chats for HomeScreen
  Stream<QuerySnapshot<Map<String, dynamic>>> getUserChats() {
    return repo.getUserChats();
  }

  /// 🔹 Mark messages as read when user opens the chat
  Future<void> markMessagesAsRead(String receiverId) {
    return repo.markMessagesAsRead(receiverId);
  }
}
