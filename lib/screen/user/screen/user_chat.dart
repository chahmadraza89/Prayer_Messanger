// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:prayer_message/controllers/user_controller.dart';

class UserChat extends StatefulWidget {
  const UserChat({super.key});

  @override
  State<UserChat> createState() => _UserChatState();
}

class _UserChatState extends State<UserChat> {
  final TextEditingController _messageController = TextEditingController();
  final userController = Get.find<UserController>();

  String _getConversationId(String userId1, String userId2) {
    if (userId1.isEmpty || userId2.isEmpty) {
      throw Exception('User IDs cannot be empty');
    }
    if (userId1 == userId2) {
      throw Exception('Cannot create conversation with the same user ID');
    }
    return userId1.compareTo(userId2) < 0
        ? '$userId1$userId2'
        : '$userId2$userId1';
  }

  void _sendMessage(String adminId) {
    if (_messageController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a message',
        backgroundColor: Colors.red.shade400,
        colorText: Colors.black, // here is the black
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 10,
      );
      return;
    }

    try {
      FirebaseFirestore.instance
          .collection('admin')
          .doc(userController.currentAdminId)
          .collection('conversations')
          .doc(_getConversationId(userController.currentUser!.uid, adminId))
          .collection('messages')
          .add({
            'text': _messageController.text.trim(),
            'senderId': userController.currentUser!.uid,
            'timestamp': FieldValue.serverTimestamp(),
          });
      _messageController.clear();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to send message: $e',
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 10,
      );
    }
  }

  Future<Map<String, String>> _getAdminInfo(String adminId) async {
    try {
      final adminDoc =
          await FirebaseFirestore.instance
              .collection('admin')
              .doc(adminId)
              .get();
      if (!adminDoc.exists) {
        return {'email': 'Unknown Admin', 'uid': adminId};
      }
      final data = adminDoc.data() ?? {};
      return {
        'email': data['email'] ?? 'Unknown Admin',
        'uid': data['uid'] ?? adminId,
      };
    } catch (e) {
      log('Error fetching admin info: $e');
      return {'email': 'Unknown Admin', 'uid': adminId};
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (userController.isLoading || userController.currentAdminId == null) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: CircularProgressIndicator(
              color: Colors.green.shade600,
              strokeWidth: 3,
            ),
          ),
        );
      }

      if (userController.currentUserRole != 'user') {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Container(
              padding: EdgeInsets.all(24),
              margin: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.block, color: Colors.red.shade400, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Access Denied',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Users Only',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.red.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return Scaffold(
        backgroundColor: Colors.white,
        body: FutureBuilder<Map<String, String>>(
          future: _getAdminInfo(userController.currentAdminId!),
          builder: (context, adminSnapshot) {
            if (!adminSnapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(
                  color: Colors.green.shade600,
                  strokeWidth: 3,
                ),
              );
            }

            if (adminSnapshot.hasError) {
              return Center(
                child: Container(
                  padding: EdgeInsets.all(20),
                  margin: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    'Error loading admin info',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
              );
            }

            final adminInfo = adminSnapshot.data!;
            final adminEmail = adminInfo['email']!;
            final adminUid = adminInfo['uid']!;
            final adminUserName = adminEmail.split('@')[0];

            return Column(
              children: [
                // Header Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  margin: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green.shade50, Colors.green.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade200, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.shade100.withOpacity(0.5),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade600,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.admin_panel_settings,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin Chat',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              adminUserName,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Obx(
                              () => Text(
                                userController.isAdminOnline
                                    ? "Online"
                                    : "Offline",
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color:
                                      userController.isAdminOnline
                                          ? Colors.green.shade400
                                          : Colors.red.shade400,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Messages List
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream:
                        FirebaseFirestore.instance
                            .collection('admin')
                            .doc(userController.currentAdminId)
                            .collection('conversations')
                            .doc(
                              _getConversationId(
                                userController.currentUser!.uid,
                                adminUid,
                              ),
                            )
                            .collection('messages')
                            .orderBy('timestamp', descending: true)
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Error loading messages',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.red.shade700,
                            ),
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: Colors.green.shade600,
                            strokeWidth: 3,
                          ),
                        );
                      }

                      final messages = snapshot.data!.docs;

                      if (messages.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No messages yet',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Start a conversation with your admin',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        reverse: true,
                        padding: EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message =
                              messages[index].data() as Map<String, dynamic>;
                          final isMe =
                              message['senderId'] ==
                              userController.currentUser!.uid;

                          return Align(
                            alignment:
                                isMe
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                            child: Container(
                              margin: EdgeInsets.only(bottom: 8),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    isMe
                                        ? Colors.green.shade600
                                        : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                message['text'],
                                style: GoogleFonts.poppins(
                                  color: isMe ? Colors.white : Colors.black87,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                // Message Input
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 10,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          style: GoogleFonts.poppins( // Added style for the input text
                            color: Colors.black,
                            fontSize: 14, // You can adjust font size if needed
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: GoogleFonts.poppins(
                              color: Colors.black, // Changed hint text color to black
                              fontSize: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.green.shade600,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(Icons.send, color: Colors.white),
                          onPressed: () => _sendMessage(adminUid),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
    });
  }
}
