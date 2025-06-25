import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Create a chat ID from two user IDs
  String createChatId(String userId1, String userId2) {
    // Sort the IDs to ensure consistent chat ID regardless of who initiates
    List<String> sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }

  // Send a message
  Future<void> sendMessage(String recipientId, String message) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    final chatId = createChatId(currentUserId!, recipientId);
    final timestamp = Timestamp.now();
    
    // Create message document
    await _firestore.collection('chats').doc(chatId).collection('messages').add({
      'senderId': currentUserId,
      'recipientId': recipientId,
      'message': message,
      'timestamp': timestamp,
      'isRead': false,
    });
    
    // Update chat metadata
    await _firestore.collection('chats').doc(chatId).set({
      'participants': [currentUserId, recipientId],
      'lastMessage': message,
      'timestamp': timestamp,
      'lastSenderId': currentUserId,
    }, SetOptions(merge: true));
  }

  // Get messages for a specific chat
  Stream<QuerySnapshot> getMessages(String otherUserId) {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    final chatId = createChatId(currentUserId!, otherUserId);
    
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // Get all chats for current user
  Stream<QuerySnapshot> getChats() {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: currentUserId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String otherUserId) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    final chatId = createChatId(currentUserId!, otherUserId);
    
    final messages = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('senderId', isEqualTo: otherUserId)
        .where('isRead', isEqualTo: false)
        .get();
    
    final batch = _firestore.batch();
    
    for (var doc in messages.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    
    await batch.commit();
  }

  // Delete a chat
  Future<void> deleteChat(String otherUserId) async {
    if (currentUserId == null) throw Exception('User not authenticated');
    
    final chatId = createChatId(currentUserId!, otherUserId);
    
    // Get all messages in the chat
    final messages = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .get();
    
    // Delete all messages
    final batch = _firestore.batch();
    for (var doc in messages.docs) {
      batch.delete(doc.reference);
    }
    
    // Delete the chat document
    batch.delete(_firestore.collection('chats').doc(chatId));
    
    await batch.commit();
  }
}