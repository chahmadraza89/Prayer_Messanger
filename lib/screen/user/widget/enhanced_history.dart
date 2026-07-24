import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prayer_message/firebase/model/prayer_history.dart';

class EnhancedHistory extends StatelessWidget {
  final List<PrayerHistoryModel> prayers;
  final Function(PrayerHistoryModel) onPrayerTap;

  const EnhancedHistory({
    super.key,
    required this.prayers,
    required this.onPrayerTap,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (prayers.isEmpty) {
        return const Center(
          child: Text(
            'No prayer history available',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: prayers.length,
        itemBuilder: (context, index) {
          final prayer = prayers[index];
          return _buildPrayerCard(prayer, index);
        },
      );
    });
  }

  Widget _buildPrayerCard(PrayerHistoryModel prayer, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: () => onPrayerTap(prayer),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              colors: [
                prayer.completed ? const Color(0xFFE8F5E9) : Colors.white,
                prayer.completed ? const Color(0xFFC8E6C9) : Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: prayer.completed ? const Color(0xFF4CAF50) : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  prayer.completed ? Icons.check : Icons.access_time,
                  color: prayer.completed ? Colors.white : Colors.grey[600],
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prayer.prayerName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Time: ${prayer.prayerTime}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: prayer.completed ? const Color(0xFF4CAF50) : Colors.grey[300],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  prayer.completed ? 'Completed' : 'Pending',
                  style: TextStyle(
                    color: prayer.completed ? Colors.white : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
