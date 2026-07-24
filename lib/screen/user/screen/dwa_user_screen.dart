// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:prayer_message/controllers/user_controller.dart';

// Define your colors here if not imported from elsewhere
const Color primaryGreen = Color(0xFF2E7D32);
const Color pureWhite = Colors.white;

class DwaUserScreen extends StatefulWidget {
  const DwaUserScreen({super.key});

  @override
  State<DwaUserScreen> createState() => _DwaUserScreenState();
}

class _DwaUserScreenState extends State<DwaUserScreen> {
  bool _isDuaChecked = false;
  late DateTime selectedDay = DateTime.now();
  final userController = Get.find<UserController>();

  Future<void> _recordDua() async {
    if (userController.currentUser != null) {
      try {
        await FirebaseFirestore.instance
            .collection("Dua")
            .doc(userController.currentUser!.uid)
            .collection("dua_history")
            .doc(DateTime.now().toIso8601String().split('T').first)
            .set({'read': true, 'timestamp': FieldValue.serverTimestamp()});
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to record Dua: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primaryGreen.withOpacity(0.1), pureWhite],
                ),
              ),
              child: Center(
                child: Text(
                  'Daily Dua from Admin',
                  style: TextStyle(
                    fontSize: 16,
                    color: primaryGreen,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              height: 400,
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.green.shade200, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: primaryGreen.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade200, Colors.green.shade100],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primaryGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.calendar_today_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('EEEE, MMMM d, yyyy').format(selectedDay),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection("Dua")
                          .doc("latest")
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(primaryGreen),
                            ),
                          );
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              "Failed to Fetch Dua: ${snapshot.error}",
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          );
                        } else if (snapshot.hasData && snapshot.data!.exists) {
                          final data = snapshot.data!.data() as Map<String, dynamic>?;
                          if (data != null && data.containsKey('text')) {
                            final message = data['text'] as String;
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: SingleChildScrollView(
                                child: Text(
                                  message,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: primaryGreen,
                                  ),
                                ),
                              ),
                            );
                          } else {
                            return Center(
                              child: Text(
                                "No Dua available",
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            );
                          }
                        } else {
                          return Center(
                            child: Text(
                              "No Dua found",
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "I have read this Dua",
                        style: TextStyle(color: primaryGreen),
                      ),
                      const SizedBox(width: 8),
                      Transform.scale(
                        scale: 1.7,
                        child: CupertinoCheckbox(
                          side: BorderSide(color: primaryGreen, width: 2),
                          value: _isDuaChecked,
                          onChanged: (bool? value) async {
                            if (value != null) {
                              setState(() {
                                _isDuaChecked = value;
                              });
                              if (value) {
                                await _recordDua();
                                setState(() {});
                              }
                            }
                          },
                          activeColor: primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      title: Text(
        "Daily Dua",
        style: TextStyle(
          color: primaryGreen,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: primaryGreen),
        onPressed: () => Get.back(),
      ),
    );
  }
}
