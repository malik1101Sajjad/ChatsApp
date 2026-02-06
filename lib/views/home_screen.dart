import 'package:intl/intl.dart';
import '../exports/export.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authController = ref.read(authControllerProvider);
    final messageController = ref.read(messageControllerProvider);

    final currentUser = authController.repo.auth.currentUser;
    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text('User not logged in')));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // 🔹 LEFT PROFILE AVATAR (CURRENT USER)
        leading: StreamBuilder<UserModel?>(
          stream: authController.currentUserStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox();
            }

            final user = snapshot.data!;

            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.profile,
                  arguments: user,
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(left: 18),
                child: CircleAvatar(
                  radius: 16,
                  backgroundImage: user.profileUrl.isNotEmpty
                      ? NetworkImage(user.profileUrl)
                      : null,
                  child: user.profileUrl.isEmpty ? Text(user.name[0]) : null,
                ),
              ),
            );
          },
        ),

        title: const Text(
          'ChatsApp',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF075E54), Color(0xFF128C7E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () async {
              await authController.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
          ),
        ],
      ),

      // 🔹 CHATS LIST (UNCHANGED)
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: messageController.getUserChats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No chats yet'));
          }

          final chatDocs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: chatDocs.length,
            itemBuilder: (context, index) {
              final chatData = chatDocs[index].data();
              final List users = chatData['users'] ?? [];
              final String lastMessage = chatData['lastMessage'] ?? '';
              final Timestamp lastTime =
                  chatData['lastMessageTime'] ?? Timestamp.now();

              final otherUserId = users.firstWhere(
                (uid) => uid != currentUser.uid,
                orElse: () => null,
              );

              if (otherUserId == null) return const SizedBox();

              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(otherUserId)
                    .get(),
                builder: (context, userSnap) {
                  if (!userSnap.hasData ||
                      !userSnap.data!.exists ||
                      userSnap.data!.data() == null) {
                    return const SizedBox();
                  }

                  final user = UserModel.fromMap(userSnap.data!.data()!);

                  return Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          offset: Offset(1, 1),
                        ),
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          offset: Offset(-1, -1),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundImage: user.profileUrl.isNotEmpty
                            ? NetworkImage(user.profileUrl)
                            : null,
                        child: user.profileUrl.isEmpty
                            ? Text(user.name[0])
                            : null,
                      ),
                      title: Text(
                        user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                      trailing: Text(
                        DateFormat('hh:mm a').format(lastTime.toDate()),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.chat,
                          arguments: user,
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.contact);
        },
        tooltip: 'New Chat',
        backgroundColor: const Color(0xFF128C7E),
        child: const Icon(Icons.chat, color: Colors.white),
      ),
    );
  }
}
