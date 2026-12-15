
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import 'chat_screen.dart';

class InboxScreen extends StatefulWidget {
  final bool isArabic;

  const InboxScreen({
    super.key,
    required this.isArabic,
  });

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late Future<List<Map<String, dynamic>>> conversationsFuture;

  @override
  void initState() {
    super.initState();
    loadConversations();
  }

  void loadConversations() {
    conversationsFuture = SupabaseService.getMyConversations();
  }

  Future<void> refreshInbox() async {
    setState(() {
      loadConversations();
    });

    await conversationsFuture;
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Directionality(
      textDirection:
          widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isArabic ? 'رسائلي' : 'My Inbox'),
        ),
        body: user == null
            ? Center(
                child: Text(
                  widget.isArabic
                      ? 'يرجى تسجيل الدخول.'
                      : 'Please log in.',
                ),
              )
            : FutureBuilder<List<Map<String, dynamic>>>(
                future: conversationsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        widget.isArabic
                            ? 'تعذر تحميل المحادثات: ${snapshot.error}'
                            : 'Could not load conversations: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final conversations = snapshot.data ?? [];

                  if (conversations.isEmpty) {
                    return Center(
                      child: Text(
                        widget.isArabic
                            ? 'لا توجد محادثات حتى الآن.'
                            : 'No conversations yet.',
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: refreshInbox,
                    child: ListView.builder(
                      itemCount: conversations.length,
                      itemBuilder: (context, index) {
                        final conversation = conversations[index];

                        final isRequester =
                            conversation['requester_uid'] == user.id;

                        final plate =
                            conversation['vehicle_plate'] as String? ?? '';

                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.chat),
                            ),
                            title: Text(
                              widget.isArabic
                                  ? 'لوحة السيارة: $plate'
                                  : 'Vehicle plate: $plate',
                            ),
                            subtitle: Text(
                              isRequester
                                  ? (widget.isArabic
                                      ? 'محادثة بدأت بواسطتك'
                                      : 'Started by you')
                                  : (widget.isArabic
                                      ? 'شخص تواصل مع سيارتك'
                                      : 'Someone contacted your vehicle'),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    ownerName: plate,
                                    isArabic: widget.isArabic,
                                    conversationId:
                                        conversation['id'].toString(),
                                    isRequester: isRequester,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
