// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prayer_message/firebase/model/prayer_history.dart';
  const Color primaryGreen = Color(0xFF2E7D32);
  const Color lightGreen = Color(0xFF4CAF50);
  const Color softGreen = Color(0xFF81C784);
  const Color paleGreen = Color(0xFFE8F5E8);
  const Color mintGreen = Color(0xFFF1F8E9);
  const Color pureWhite = Color(0xFFFFFFFF);
  const Color lightGray = Color(0xFFF5F5F5);

Widget buildEnhancedPrayerCard(
    PrayerHistoryModel prayer,   
    int index,
  ) {
    final isCompleted = prayer.completed;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              decoration: BoxDecoration(
                color: pureWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isCompleted ? primaryGreen.withOpacity(0.3) : Colors.red.withOpacity(0.3), 
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isCompleted 
                        ? primaryGreen.withOpacity(0.1) 
                        : Colors.red.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                leading: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isCompleted
                          ? [primaryGreen, lightGreen]
                          : [Colors.red.shade600, Colors.red.shade400],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isCompleted ? primaryGreen : Colors.red.shade600)
                            .withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_rounded : Icons.close_rounded,
                    color: pureWhite,
                    size: 30,
                  ),
                ),
                title: Text(
                  prayer.prayerName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isCompleted ? primaryGreen : Colors.red.shade700,
                  ),
                ),
                subtitle: Container(
                  margin: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: lightGray,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: paleGreen.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: primaryGreen,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Prayer time: ${DateFormat('hh:mm a').format(prayer.prayerTime)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isCompleted ? Icons.schedule : Icons.schedule_outlined,
                            size: 14,
                            color: isCompleted ? primaryGreen : Colors.red.shade600,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              isCompleted
                                  ? 'Completed at: ${DateFormat('hh:mm a').format(prayer.recordedTime)}'
                                  : 'Missed at: ${DateFormat('hh:mm a').format(prayer.recordedTime)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: isCompleted ? primaryGreen : Colors.red.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isCompleted
                          ? [paleGreen, mintGreen]
                          : [Colors.red.shade50, Colors.red.shade100],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isCompleted ? primaryGreen.withOpacity(0.3) : Colors.red.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    isCompleted ? 'Done' : 'Missed',
                    style: TextStyle(
                      color: isCompleted ? primaryGreen : Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }