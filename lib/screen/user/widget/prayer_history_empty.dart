// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
const Color primaryGreen = Color(0xFF2E7D32);
const Color lightGreen = Color(0xFF4CAF50);
const Color softGreen = Color(0xFF81C784);
const Color paleGreen = Color(0xFFE8F5E8);
const Color mintGreen = Color(0xFFF1F8E9);
const Color pureWhite = Color(0xFFFFFFFF);
const Color lightGray = Color(0xFFF5F5F5);

Widget buildEmptyState() {
  return Container(
    margin: const EdgeInsets.all(16),
    padding: const EdgeInsets.all(40),
    decoration: BoxDecoration(
      color: pureWhite,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: paleGreen, width: 2),
      boxShadow: [
        BoxShadow(
          color: primaryGreen.withOpacity(0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [paleGreen, mintGreen]),
              shape: BoxShape.circle,
              border: Border.all(color: softGreen.withOpacity(0.5), width: 2),
            ),
            child: Icon(Icons.mosque_outlined, size: 50, color: primaryGreen),
          ),
          const SizedBox(height: 20),
          Text(
            "No prayer records",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "No prayers recorded for this day",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

