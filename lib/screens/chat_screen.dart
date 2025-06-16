import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:legal_dost/services/auth_service.dart';
import '../generated/l10n/app_localizations.dart';
import 'dart:developer' as developer;
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_widgets.dart';

class ChatScreen extends StatefulWidget {
  final String recipientUid;
  final String recipientName;

  const ChatScreen({super.key, required this.recipientUid, required this.recipientName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final ScrollController _scrollController = ScrollController();
  bool _isFirstMessageSent = false;

  String get _currentUserUid => _authService.getCurrentUserUid() ?? '';

  @override
  void initState() {
    super.initState();
    _checkChatExists();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _getChatId() {
    List<String> ids = [_currentUserUid, widget.recipientUid];
    ids.sort();
    return ids.join('_');
  }

  Future<void> _checkChatExists() async {
    try {
      final chatId = _getChatId();
      final chatDoc = await _firestore.collection('chats').doc(chatId).get();
      setState(() {
        _isFirstMessageSent = chatDoc.exists;
      });
    } catch (e) {
      developer.log('Error checking if chat exists: $e');
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) return;

    final message = _messageController.text;
    final chatId = _getChatId();

    try {
      if (!_isFirstMessageSent) {
        await _firestore.collection('chats').doc(chatId).set({
          'participants': [_currentUserUid, widget.recipientUid],
          'lastMessage': message,
          'timestamp': FieldValue.serverTimestamp(),
        });
        setState(() {
          _isFirstMessageSent = true;
        });
        developer.log('Chat document created for first time, chatId: $chatId');
      } else {
        await _firestore.collection('chats').doc(chatId).update({
          'lastMessage': message,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }

      await _firestore.collection('chats').doc(chatId).collection('messages').add({
        'senderId': _currentUserUid,
        'receiverId': widget.recipientUid,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });

      _messageController.clear();
      developer.log('Message added successfully for chatId: $chatId');
    } catch (e) {
      developer.log('Error sending message: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending message: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final chatId = _getChatId();

    return Scaffold(
      appBar: CustomAppBar(
        title: '${localizations.chatWith} ${widget.recipientName}',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              AppTheme.primaryColor.withOpacity(0.1),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: _isFirstMessageSent
                  ? StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('chats')
                    .doc(chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: false)
                    .snapshots(),
                builder: (context, messageSnapshot) {
                  if (messageSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: LoadingIndicator());
                  }
                  if (messageSnapshot.hasError) {
                    developer.log('Stream error: ${messageSnapshot.error}');
                    return EmptyStateWidget(
                      icon: Icons.error_outline,
                      message: 'Error: ${messageSnapshot.error}',
                    );
                  }

                  final messages = messageSnapshot.data?.docs ?? [];
                  developer.log('Received ${messages.length} messages for chatId: $chatId');

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                    }
                  });

                  return messages.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.chat_bubble_outline,
                          message: localizations.noMessages ?? 'No messages yet',
                        )
                      : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final messageData = messages[index].data() as Map<String, dynamic>;
                      final isSentByMe = messageData['senderId'] == _currentUserUid;
                      final timestamp = messageData['timestamp'] as Timestamp?;
                      final timeString = timestamp != null
                          ? DateFormat.jm().format(timestamp.toDate())
                          : '';
                      
                      return Align(
                        alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSentByMe 
                                ? AppTheme.primaryColor.withOpacity(0.1) 
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16).copyWith(
                              bottomRight: isSentByMe ? const Radius.circular(0) : null,
                              bottomLeft: !isSentByMe ? const Radius.circular(0) : null,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                messageData['message'] ?? '',
                                style: TextStyle(
                                  color: isSentByMe 
                                      ? AppTheme.primaryColor.withOpacity(0.8) 
                                      : Colors.black87,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                timeString,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              )
                  : EmptyStateWidget(
                      icon: Icons.chat_bubble_outline,
                      message: localizations.startConversation ?? 'Send a message to start the conversation',
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _messageController,
                      label: '',
                      hint: localizations.typeMessage,
                      prefixIcon: Icons.chat_bubble_outline,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}