
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prayer_message/chat/model/chat_model.dart';

Widget buildUserCard(
  DocumentSnapshot doc,
  Future<void> Function(String, String) updateUserRole,
  Future<void> Function(String, String) deleteUser,
  BuildContext context,
) {
  final data = doc.data() as Map<String, dynamic>;
  final email = data['email'] ?? '';
  final role = data['role'] ?? 'user';
  final userId = data['uid'] ?? '';
  final userName = email.split('@')[0];
  final createdAt = data['createdAt'] as Timestamp?;
  final lastActive = data['lastActive'] as Timestamp?;

  return Container(
    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: role == 'admin' ? Colors.orange : Colors.blue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  role == 'admin' ? Icons.admin_panel_settings_rounded : Icons.person_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(userName, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text(email, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: role == 'admin' ? Colors.orange : Colors.blue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  role.toUpperCase(),
                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Joined', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                      Text(
                        createdAt != null ? createdAt.toDate().toString().split(' ')[0] : 'Unknown',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 30, color: Colors.grey.shade300),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                      Text(
                        lastActive != null && DateTime.now().difference(lastActive.toDate()).inDays < 7 ? 'Active' : 'Inactive',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Message',
                  color: Colors.green,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    '/chat',
                    arguments: ChatScreenModel(userId: userId, email: email, userName: userName),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: role == 'admin' ? Icons.person_remove_rounded : Icons.admin_panel_settings_rounded,
                  label: role == 'admin' ? 'Make User' : 'Make Admin',
                  color: Colors.orange,
                  onPressed: () => updateUserRole(userId, role),
                ),
              ),
              SizedBox(width: 12),
              _buildActionButton(
                icon: Icons.delete_outline_rounded,
                label: '',
                color: Colors.red,
                isIconOnly: true,
                onPressed: () => deleteUser(userId, email),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _buildActionButton({
  required IconData icon,
  required String label,
  required Color color,
  required VoidCallback onPressed,
  bool isIconOnly = false,
}) {
  return SizedBox(
    height: 44,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsets.symmetric(horizontal: isIconOnly ? 0 : 16),
      ),
      child: isIconOnly
          ? Icon(icon, size: 20)
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18),
                if (label.isNotEmpty) ...[
                  SizedBox(width: 6),
                  Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ],
            ),
    ),
  );
}