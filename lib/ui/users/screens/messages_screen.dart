import 'package:flutter/material.dart';
import '../../../models/chat.dart';
import '../../../services/chat_service.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/toast_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/messages_widgets.dart';
import '../widgets/umplace_app_bar.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatService = ChatService();

    return Scaffold(
      appBar: const UMPlaceAppBar(title: 'Messages'),
      body: StreamBuilder<List<ChatRoom>>(
        stream: chatService.getChatRooms(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const EmptyStateWidget(
              icon: Icons.cloud_off_rounded,
              title: 'Could not load messages',
              subtitle: 'Please check your connection and try again.',
            );
          }

          final rooms = snapshot.data ?? [];

          if (rooms.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'No conversations yet',
              subtitle:
                  'Tap "Chat" on any campus listing to ask questions or arrange a meetup.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: rooms.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, indent: 84, color: AppColors.border),
            itemBuilder: (context, index) {
              final room = rooms[index];

              final otherUserId = room.participants.firstWhere(
                (uid) => uid != chatService.currentUserId,
                orElse: () => '',
              );

              final otherUserName =
                  room.participantNames[otherUserId] ?? 'UM Student';

              return Container(
                color: Colors.white,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          chatRoomId: room.id,
                          receiverId: otherUserId,
                          receiverName: otherUserName,
                          listingInfo: room.listingInfo,
                        ),
                      ),
                    );
                  },
                  child: MessageTile(
                    senderName: otherUserName,
                    itemTitle: room.listingInfo?['title'] ?? 'Listing',
                    itemImageUrl: room.listingInfo?['imageUrl'],
                    message: room.lastMessage.isNotEmpty
                        ? room.lastMessage
                        : 'Tap to send a message...',
                    time: _formatTime(room.lastMessageTime),
                    unreadCount: 0,
                    onDelete: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Remove Conversation?'),
                          content: const Text(
                            'All messages in this conversation will be permanently deleted.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error,
                              ),
                              child: const Text('Remove'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await chatService.deleteChatRoom(room.id);
                        if (context.mounted) {
                          ToastUtils.showTopRightToast(
                            context,
                            'Conversation removed',
                          );
                        }
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      final hour = date.hour > 12
          ? date.hour - 12
          : (date.hour == 0 ? 12 : date.hour);
      final period = date.hour >= 12 ? 'PM' : 'AM';
      final minute = date.minute.toString().padLeft(2, '0');
      return '$hour:$minute $period';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[date.weekday - 1];
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
