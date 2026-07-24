// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prayer_message/chat/model/chat_model.dart';
import 'package:prayer_message/screen/admin/widget/common_widget.dart';

class UserCardWidget extends StatelessWidget {
  final DocumentSnapshot doc;
  final Function(String, String) onUpdateRole;
  final Function(String, String) onDeleteUser;

  const UserCardWidget({
    super.key,
    required this.doc,
    required this.onUpdateRole,
    required this.onDeleteUser,
  });

  // Professional color scheme
  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color lightBlue = Color(0xFF42A5F5);
  static const Color cardWhite = Colors.white;
  static const Color textDark = Color(0xFF263238);
  static const Color textLight = Color(0xFF546E7A);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color errorRed = Color(0xFFF44336);
  static const Color accentBlue = Color(0xFF2196F3);

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final email = data['email'] ?? '';
    final role = data['role'] ?? 'user';
    final userId = data['uid'] ?? '';
    final userName = email.split('@')[0];
    final createdAt = data['createdAt'] as Timestamp?;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: role == 'admin' ? warningOrange.withOpacity(0.1) : primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    role == 'admin' ? Icons.admin_panel_settings : Icons.person,
                    color: role == 'admin' ? warningOrange : primaryBlue,
                    size: 20,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName[0].toUpperCase() + userName.substring(1).toLowerCase(),
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textDark,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        email,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: textLight,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (createdAt != null) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 12, color: textLight),
                            SizedBox(width: 4),
                            Text(
                              'Joined ${createdAt.toDate().toString().split(' ')[0]}',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: textLight,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: role == 'admin' 
                          ? [warningOrange, warningOrange.withOpacity(0.8)]
                          : [primaryBlue, lightBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (role == 'admin' ? warningOrange : primaryBlue).withOpacity(0.3),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: buildActionButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      '/chat',
                      arguments: ChatScreenModel(userId: userId, email: email, userName: userName),
                    ),
                    icon: Icons.chat_bubble_outline,
                    label: 'Message',
                    color: accentBlue,
                    isSecondary: false,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: buildActionButton(
                    onPressed: () => onUpdateRole(userId, role),
                    icon: Icons.swap_horiz,
                    label: role == 'admin' ? 'Make User' : 'Make Admin',
                    color: warningOrange,
                    isSecondary: true,
                  ),
                ),
                SizedBox(width: 12),
                SizedBox(
                  width: 45,
                  height: 38,
                  child: ElevatedButton(
                    onPressed: () => onDeleteUser(userId, email),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: errorRed.withOpacity(0.1),
                      foregroundColor: errorRed,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Icon(Icons.delete_outline, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}