import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prayer_message/controllers/prayer_controller.dart';
import 'package:prayer_message/firebase/service/prayer_history.dart';

class PrayerTracker extends StatelessWidget {
  final dynamic prayerTimes;
  final Function(String, bool) onPrayerStatusChanged;

  const PrayerTracker({
    super.key,
    required this.prayerTimes,
    required this.onPrayerStatusChanged,
  });

  String _getCurrentPrayer(dynamic timings) {
    final now = DateTime.now();
    final prayers = [
      {'name': 'Fajr', 'time': timings.fajr},
      {'name': 'Dhuhr', 'time': timings.dhuhr},
      {'name': 'Asr', 'time': timings.asr},
      {'name': 'Maghrib', 'time': timings.maghrib},
      {'name': 'Isha', 'time': timings.isha},
    ];

    for (var prayer in prayers) {
      final prayerTime = _convertToDateTime(prayer['time'] as String);
      if (now.isBefore(prayerTime)) {
        return prayer['name'] as String;
      }
    }
    return 'Isha'; // Default to last prayer if all have passed
  }

  DateTime _convertToDateTime(String timeStr) {
    final now = DateTime.now();
    final parts = timeStr.split(':');
    if (parts.length != 2) return now;
    int hour = int.tryParse(parts[0]) ?? 0;
    int minute = int.tryParse(parts[1]) ?? 0;
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PrayerController>();
    final currentPrayer = _getCurrentPrayer(prayerTimes);

    return Column(
      children: [
        _buildPrayerCard(
          'Fajr',
          prayerTimes.fajr,
          Icons.nightlight_round,
          currentPrayer,
          controller,
        ),
        _buildPrayerCard(
          'Dhuhr',
          prayerTimes.dhuhr,
          Icons.wb_sunny,
          currentPrayer,
          controller,
        ),
        _buildPrayerCard(
          'Asr',
          prayerTimes.asr,
          Icons.wb_twilight,
          currentPrayer,
          controller,
        ),
        _buildPrayerCard(
          'Maghrib',
          prayerTimes.maghrib,
          Icons.nights_stay_outlined,
          currentPrayer,
          controller,
        ),
        _buildPrayerCard(
          'Isha',
          prayerTimes.isha,
          Icons.nightlight,
          currentPrayer,
          controller,
        ),
      ],
    );
  }

  Widget _buildPrayerCard(
    String name,
    String time,
    IconData icon,
    String currentPrayer,
    PrayerController controller,
  ) {
    final isCurrent = name == currentPrayer;
    final now = DateTime.now();
    final prayerTime = _convertToDateTime(time);
    final isUpcoming = now.isBefore(prayerTime);
    final isPassed = !isCurrent && now.isAfter(prayerTime);

    // Initialize the checkbox state if it doesn't exist
    controller.initPrayerState(name);
    final isChecked = controller.prayerCheckStates[name] ?? false.obs;

    // For passed prayers, check if they're recorded already
    if (isPassed) {
      Future.microtask(() async {
        bool completed = await PrayerHistoryService.isPrayerCompletedToday(name);
        if (!completed) {
          await PrayerHistoryService.savePrayerRecord(
            prayerName: name,
            prayerTime: prayerTime,
            completed: false,
          );
          controller.updatePrayerState(name, false);
        }
      });
    }

    Widget statusWidget;
    if (isUpcoming) {
      statusWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Upcoming',
          style: TextStyle(
            color: Colors.blue,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else if (isCurrent) {
      statusWidget = Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF4CAF50), width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4CAF50).withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Transform.scale(
          scale: 1.3,
          child: Obx(() => Checkbox(
            value: isChecked.value,
            onChanged: (bool? value) async {
              if (value != null) {
                controller.updatePrayerState(name, value);
                onPrayerStatusChanged(name, value);
              }
            },
            activeColor: const Color(0xFF4CAF50),
            checkColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )),
        ),
      );
    } else {
      statusWidget = FutureBuilder<bool>(
        future: PrayerHistoryService.isPrayerCompletedToday(name),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            );
          }
          
          final isCompleted = snapshot.data ?? false;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isCompleted ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isCompleted ? 'Completed' : 'Missed',
              style: TextStyle(
                color: isCompleted ? const Color(0xFF4CAF50) : Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrent ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCurrent ? const Color(0xFF4CAF50) : Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 20,
              color: isCurrent ? Colors.white : Colors.grey.shade600,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                    color: isCurrent ? const Color(0xFF2E7D32) : Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 14,
                    color: isCurrent ? const Color(0xFF2E7D32) : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          statusWidget,
        ],
      ),
    );
  }
} 