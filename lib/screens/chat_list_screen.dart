import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:developer' as developer;
import '../generated/l10n/app_localizations.dart';
import 'package:legal_dost/services/auth_service.dart';
import 'package:legal_dost/services/database_service.dart';
import 'package:legal_dost/services/chat_service.dart';
import 'package:legal_dost/screens/chat_screen.dart';
import 'package:legal_dost/screens/bottom_nav_bar.dart';
import 'package:legal_dost/theme/app_theme.dart';
import 'package:legal_dost/widgets/custom_widgets.dart';
import 'package:legal_dost/widgets/custom_animation_widgets.dart';
import 'package:intl/intl.dart';

class ChatListScreen extends StatefulWidget {
  final String role;
  final Function(String) onLanguageChange;

  const ChatListScreen({
    super.key,
    required this.role,
    required this.onLanguageChange,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  int _currentIndex = 2; // Chat is the 2nd index in the navigation

  String get _currentUserUid => _authService.getCurrentUserUid() ?? '';

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations.chat,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              AppTheme.primaryColor.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('chats')
                    .where('participants', arrayContains: _currentUserUid)
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const HammerLoader(
                      message: 'Loading your conversations...',
                      size: 80.0,
                    );
                  }

                  if (snapshot.hasError) {
                    developer.log('Error fetching chats: \\${snapshot.error}');
                    return EmptyStateWidget(
                      icon: Icons.error_outline,
                      message: 'Error: \\${snapshot.error}',
                    );
                  }

                  var chats = snapshot.data?.docs ?? [];

                  if (chats.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.chat_bubble_outline,
                      message: localizations.noChats ?? 'No chats yet',
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      final chatData = chats[index].data() as Map<String, dynamic>;
                      final participants = chatData['participants'] as List<dynamic>;
                      final otherUserUid = participants.firstWhere(
                        (uid) => uid != _currentUserUid,
                        orElse: () => '',
                      );
                      final lastMessage = chatData['lastMessage'] as String? ?? '';
                      final timestamp = chatData['timestamp'] as Timestamp?;
                      final timeString = timestamp != null
                          ? DateFormat.yMMMd().add_jm().format(timestamp.toDate())
                          : '';

                      return FutureBuilder<DocumentSnapshot>(
                        future: _firestore.collection('users').doc(otherUserUid).get(),
                        builder: (context, userSnapshot) {
                          if (userSnapshot.connectionState == ConnectionState.waiting) {
                            return const ChatListItemSkeleton();
                          }

                          final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
                          final userName = userData?['name'] as String? ?? 'Unknown User';
                          final userRole = userData?['role'] as String? ?? '';
                          final userPhotoUrl = userData?['profileImageUrl'] as String? ?? '';

                          return ChatListItem(
                            name: userName,
                            lastMessage: lastMessage,
                            time: timeString,
                            photoUrl: userPhotoUrl,
                            isLawyer: userRole == 'lawyer',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    recipientUid: otherUserUid,
                                    recipientName: userName,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        role: widget.role,
        onLanguageChange: widget.onLanguageChange,
      ),
    );
  }
}

class ChatListItem extends StatelessWidget {
  final String name;
  final String lastMessage;
  final String time;
  final String photoUrl;
  final bool isLawyer;
  final VoidCallback onTap;

  const ChatListItem({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.photoUrl,
    required this.isLawyer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                backgroundImage: photoUrl.isNotEmpty
                    ? NetworkImage(photoUrl) as ImageProvider
                    : const AssetImage('assets/images/default_profile_image.png'),
                child: photoUrl.isEmpty
                    ? Icon(
                        Icons.person,
                        color: AppTheme.primaryColor,
                        size: 24,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isLawyer) ...[  
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Lawyer',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.primaryColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lastMessage,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    time,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatListItemSkeleton extends StatelessWidget {
  const ChatListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 60,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}