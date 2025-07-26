import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'bottom_nav_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class CommunityScreen extends StatefulWidget {
  final String role;
  final Function(String) onLanguageChange;

  const CommunityScreen({
    super.key,
    required this.role,
    required this.onLanguageChange,
  });

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _currentIndex = 0;
  final TextEditingController _postController = TextEditingController();
  final AuthService _authService = AuthService();
  String? _replyingToPostId;
  final Map<String, TextEditingController> _replyControllers = {};
  final FocusNode _postFocusNode = FocusNode();
  bool _isPostModalOpen = false;
  final Map<String, FocusNode> _replyFocusNodes = {};

  @override
  void dispose() {
    _postController.dispose();
    _replyControllers.forEach((_, c) => c.dispose());
    _postFocusNode.dispose();
    _replyFocusNodes.forEach((_, f) => f.dispose());
    super.dispose();
  }

  Future<Map<String, dynamic>?> _getUserData(String uid) async {
    // Always check users collection first for the name and role
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final lawyerDoc = await FirebaseFirestore.instance.collection('lawyers').doc(uid).get();
    
    // Get name - prefer from users collection, fallback to lawyers collection
    String? name = (userDoc.exists && userDoc.data() != null && (userDoc.data()!['name'] ?? '').toString().trim().isNotEmpty)
        ? userDoc.data()!['name']
        : (lawyerDoc.exists && lawyerDoc.data() != null && (lawyerDoc.data()!['name'] ?? '').toString().trim().isNotEmpty)
        ? lawyerDoc.data()!['name']
        : null;
    
    // Get role - prefer from users collection, fallback to lawyers collection
    String? role = (userDoc.exists && userDoc.data() != null && (userDoc.data()!['role'] ?? '').toString().trim().isNotEmpty)
        ? userDoc.data()!['role']
        : (lawyerDoc.exists && lawyerDoc.data() != null && (lawyerDoc.data()!['role'] ?? '').toString().trim().isNotEmpty)
        ? lawyerDoc.data()!['role']
        : 'user'; // Default to 'user' if no role found
    
    // Determine if user is a lawyer based on their actual role, not just document existence
    final isLawyer = role == 'lawyer';
    
    return {
      'name': (name ?? '').toString().trim(),
      'role': role.toString().trim(),
      'isLawyer': isLawyer,
    };
  }

  Widget _buildPostItem(DocumentSnapshot postDoc) {
    final post = postDoc.data() as Map<String, dynamic>;
    final authorId = post['authorId'] as String? ?? '';
    final content = post['content'] as String? ?? '';
    final timestamp = post['timestamp'] as Timestamp?;
    final timeString = timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp.millisecondsSinceEpoch).toLocal().toString().substring(0, 16) : '';
    final postId = postDoc.id;
    _replyControllers.putIfAbsent(postId, () => TextEditingController());
    _replyFocusNodes.putIfAbsent(postId, () => FocusNode());

    return FutureBuilder<Map<String, dynamic>?>(
      future: _getUserData(authorId),
      builder: (context, snapshot) {
        final userData = snapshot.data;
        final userName = (userData?['name'] ?? '').toString().trim().isNotEmpty ? userData!['name'] : 'User';
        final userRole = userData?['role'] ?? '';
        final isLawyer = userData?['isLawyer'] == true || userData?['role'] == 'lawyer';
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        userName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isLawyer)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.teal[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Lawyer', style: TextStyle(fontSize: 12, color: Colors.teal)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(content, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(timeString, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                    IconButton(
                      icon: const Icon(Icons.reply, color: Colors.blueAccent),
                      tooltip: 'Reply',
                      onPressed: () {
                        final wasOpen = _replyingToPostId == postId;
                        setState(() {
                          _replyingToPostId = wasOpen ? null : postId;
                        });
                        if (!wasOpen) {
                          // Use a longer delay to ensure the widget is built
                          Future.delayed(const Duration(milliseconds: 300), () {
                            if (_replyFocusNodes[postId] != null && mounted) {
                              _replyFocusNodes[postId]!.requestFocus();
                            }
                          });
                        }
                      },
                    ),
                  ],
                ),
                if (_replyingToPostId == postId)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _replyControllers[postId],
                            focusNode: _replyFocusNodes[postId],
                            autofocus: true, // This ensures keyboard opens
                            maxLines: null,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (value) async {
                              final replyText = value.trim();
                              if (replyText.isNotEmpty) {
                                final user = _authService.currentUser;
                                await FirebaseFirestore.instance.collection('community_posts').doc(postId).collection('replies').add({
                                  'authorId': user?.uid,
                                  'content': replyText,
                                  'timestamp': FieldValue.serverTimestamp(),
                                });
                                _replyControllers[postId]?.clear();
                                setState(() {
                                  _replyingToPostId = null;
                                });
                              }
                            },
                            decoration: const InputDecoration(
                              hintText: 'Write a reply...',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.send, color: Colors.blueAccent),
                          onPressed: () async {
                            final replyText = _replyControllers[postId]?.text.trim();
                            if (replyText != null && replyText.isNotEmpty) {
                              final user = _authService.currentUser;
                              await FirebaseFirestore.instance.collection('community_posts').doc(postId).collection('replies').add({
                                'authorId': user?.uid,
                                'content': replyText,
                                'timestamp': FieldValue.serverTimestamp(),
                              });
                              _replyControllers[postId]?.clear();
                              setState(() {
                                _replyingToPostId = null;
                              });
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey),
                          onPressed: () {
                            setState(() {
                              _replyingToPostId = null;
                            });
                            _replyControllers[postId]?.clear();
                          },
                        ),
                      ],
                    ),
                  ),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('community_posts').doc(postId).collection('replies').orderBy('timestamp').snapshots(),
                  builder: (context, replySnapshot) {
                    if (!replySnapshot.hasData || replySnapshot.data!.docs.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0, left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: replySnapshot.data!.docs.map((replyDoc) {
                          final reply = replyDoc.data() as Map<String, dynamic>;
                          final replyAuthorId = reply['authorId'] as String? ?? '';
                          final replyContent = reply['content'] as String? ?? '';
                          final replyTimestamp = reply['timestamp'] as Timestamp?;
                          final replyTimeString = replyTimestamp != null ? DateTime.fromMillisecondsSinceEpoch(replyTimestamp.millisecondsSinceEpoch).toLocal().toString().substring(0, 16) : '';
                          return FutureBuilder<Map<String, dynamic>?>(
                            future: _getUserData(replyAuthorId),
                            builder: (context, replyUserSnapshot) {
                              final replyUserData = replyUserSnapshot.data;
                              final replyUserName = (replyUserData?['name'] ?? '').toString().trim().isNotEmpty ? replyUserData!['name'] : 'User';
                              final replyUserRole = replyUserData?['role'] ?? '';
                              final isReplyLawyer = replyUserData?['isLawyer'] == true || replyUserData?['role'] == 'lawyer';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  replyUserName,
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              if (isReplyLawyer)
                                                Container(
                                                  margin: const EdgeInsets.only(left: 6),
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.teal[50],
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: const Text('Lawyer', style: TextStyle(fontSize: 11, color: Colors.teal)),
                                                ),
                                            ],
                                          ),
                                          Text(replyContent, style: const TextStyle(fontSize: 14)),
                                          Text(replyTimeString, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addPost() async {
    final user = _authService.currentUser;
    final content = _postController.text.trim();
    if (user != null && content.isNotEmpty) {
      await FirebaseFirestore.instance.collection('community_posts').add({
        'authorId': user.uid,
        'content': content,
        'timestamp': FieldValue.serverTimestamp(),
      });
      _postController.clear();
    }
  }

  void _showPostModal() {
    setState(() => _isPostModalOpen = true);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.08),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postController,
                    autofocus: true,
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        _addPost();
                        Navigator.pop(context);
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: 'Write something...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blueAccent),
                  onPressed: () {
                    if (_postController.text.trim().isNotEmpty) {
                      _addPost();
                      Navigator.pop(context);
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      setState(() => _isPostModalOpen = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.community),
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('community_posts').orderBy('timestamp', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final posts = snapshot.data?.docs ?? [];
                  if (posts.isEmpty) {
                    return const Center(child: Text('No posts yet. Be the first to write!'));
                  }
                  return ListView.builder(
                    itemCount: posts.length,
                    itemBuilder: (context, index) => _buildPostItem(posts[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isPostModalOpen)
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, -1),
                  ),
                ],
              ),
              child: GestureDetector(
                onTap: _showPostModal,
                child: AbsorbPointer(
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _postController,
                          focusNode: _postFocusNode,
                          decoration: const InputDecoration(
                            hintText: 'Write something...',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          enabled: false,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send, color: Colors.grey),
                        onPressed: null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        role: widget.role,
        onLanguageChange: widget.onLanguageChange,
          ),
        ],
      ),
    );
  }
}