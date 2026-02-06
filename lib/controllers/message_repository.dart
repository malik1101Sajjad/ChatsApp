import '../exports/export.dart';

final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  return MessageRepository(ref);
});

class MessageRepository {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final Ref ref;

  MessageRepository(this.ref);

  // 🔹 Generate unique chatId for two users
  String getChatId(String uid1, String uid2) {
    return uid1.hashCode <= uid2.hashCode ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  // 🔹 Send a message
  Future<void> sendMessage(String receiverId, String text) async {
    final currentUser = ref.read(authControllerProvider).repo.auth.currentUser;
    if (currentUser == null) return;

    final chatId = getChatId(currentUser.uid, receiverId);
    final chatRef = firestore.collection('chats').doc(chatId);

    final msg = MessageModel(
      senderId: currentUser.uid,
      receiverId: receiverId,
      text: text,
      timestamp: Timestamp.now(),
      isRead: false, // 🔹 default unread
    );

    // 🔹 Add message
    await chatRef.collection('messages').add(msg.toMap());

    // 🔹 Update chat summary
    await chatRef.set({
      'users': [currentUser.uid, receiverId],
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'senderId': currentUser.uid,
      'receiverId': receiverId,
    }, SetOptions(merge: true));
  }

  // 🔹 Stream messages for ChatScreen
  Stream<List<MessageModel>> getMessages(String receiverId) {
    final senderId = ref
        .read(authControllerProvider)
        .repo
        .auth
        .currentUser
        ?.uid;
    if (senderId == null) return const Stream.empty();

    final chatId = getChatId(senderId, receiverId);
    return firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((d) => MessageModel.fromMap(d.data())).toList(),
        );
  }

  // 🔹 Stream chats for HomeScreen
  Stream<QuerySnapshot<Map<String, dynamic>>> getUserChats() {
    final currentUser = ref.read(authControllerProvider).repo.auth.currentUser;
    if (currentUser == null) return const Stream.empty();

    return firestore
        .collection('chats')
        .where('users', arrayContains: currentUser.uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  // 🔹 Mark messages as read (receiver's unread messages)
  Future<void> markMessagesAsRead(String receiverId) async {
    final senderId = ref
        .read(authControllerProvider)
        .repo
        .auth
        .currentUser
        ?.uid;
    if (senderId == null) return;

    final chatId = getChatId(senderId, receiverId);
    final messagesRef = firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages');

    final unreadMsgs = await messagesRef
        .where('receiverId', isEqualTo: senderId)
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in unreadMsgs.docs) {
      await doc.reference.update({'isRead': true});
    }
  }
}
