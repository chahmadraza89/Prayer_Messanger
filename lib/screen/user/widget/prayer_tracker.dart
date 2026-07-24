// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:prayer_message/api/model/namaz_model.dart';
import 'package:prayer_message/firebase/service/prayer_history.dart';
import 'package:prayer_message/controllers/prayer_controller.dart';
import 'package:prayer_message/utils/time_utils.dart';

Widget buildPrayerTimeCard(
  String name,
  String time,
  IconData icon, {
  required String currentPrayer,
  required Timings timings,
  required PrayerController controller,
}) {
  final now = DateTime.now();
  final prayerTime = TimeUtils.convertToDateTime(time);
  final isSunrise = name == 'Sunrise';
  
  Widget statusWidget;
  IconData statusIcon;
  Color iconColor;
  bool isCurrent = false;
  bool isUpcoming = false;
  
  // Define green color palette
  final primaryGreen = const Color(0xFF2E7D32);
  final lightGreen = const Color(0xFF4CAF50);
  final softGreen = const Color(0xFFE8F5E8);
  final darkGreen = const Color(0xFF1B5E20);
  final accentGreen = const Color(0xFF66BB6A);
  
  if (isSunrise) {
    // Sunrise styling with green accents
    statusWidget = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade100, softGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.shade300, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wb_sunny, size: 14, color: Colors.amber.shade700),
          const SizedBox(width: 4),
          Text(
            "Sunrise",
            style: TextStyle(
              color: Colors.amber.shade800,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
    statusIcon = Icons.wb_sunny_outlined;
    iconColor = Colors.amber.shade600;
  } else {
    isCurrent = name == currentPrayer;
    isUpcoming = now.isBefore(prayerTime);
    
    // Initialize the prayer state if it doesn't exist
    if (!controller.prayerCheckStates.containsKey(name)) {
      controller.updatePrayerState(name, false);
    }

    
    final isChecked = controller.prayerCheckStates[name] ?? false.obs;
    
    if (isCurrent) {
      // Enhanced current prayer checkbox
      statusWidget = Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: lightGreen, width: 2),
          boxShadow: [
            BoxShadow(
              color: lightGreen.withOpacity(0.2),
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
                await PrayerHistoryService.savePrayerRecord(
                  prayerName: name,
                  prayerTime: prayerTime,
                  completed: value,
                );
              }
            },
            activeColor: lightGreen,
            checkColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )),
        ),
      );
    } else if (isUpcoming) {
      // Enhanced upcoming status
      statusWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [softGreen, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentGreen.withOpacity(0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule, size: 14, color: primaryGreen),
            const SizedBox(width: 4),
            Text(
              "Upcoming",
              style: TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    } else {
      // Enhanced completion status for passed prayers
      bool completed = isChecked.value;
      Color statusColor = completed ? lightGreen : Colors.red.shade400;
      Color bgColor = completed ? softGreen : Colors.red.shade50;
      String statusText = completed ? "Completed" : "Missed";
      IconData statusIconData = completed ? Icons.check_circle : Icons.cancel;
      
      statusWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgColor, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: statusColor.withOpacity(0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(statusIconData, size: 14, color: statusColor),
            const SizedBox(width: 4),
            Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }
    
    // Enhanced icon styling
    if (isUpcoming) {
      statusIcon = Icons.access_time_filled;
      iconColor = primaryGreen;
    } else if (isCurrent) {
      statusIcon = Icons.notifications_active;
      iconColor = lightGreen;
    } else {
      bool completed = isChecked.value;
      statusIcon = completed ? Icons.check_circle : Icons.cancel;
      iconColor = completed ? lightGreen : Colors.red.shade400;
    }
  }
  
  // Enhanced card design
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: isCurrent 
          ? [Colors.white, softGreen.withOpacity(0.3)]
          : [Colors.white, Colors.grey.shade50],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isCurrent ? lightGreen : Colors.grey.shade200,
        width: isCurrent ? 2 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: isCurrent 
            ? lightGreen.withOpacity(0.15) 
            : Colors.grey.withOpacity(0.1),
          blurRadius: isCurrent ? 8 : 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {}, // Add tap functionality if needed
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Enhanced prayer icon container
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isCurrent 
                      ? [lightGreen, primaryGreen]
                      : [accentGreen.withOpacity(0.1), Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCurrent ? Colors.white : accentGreen.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Icon(
                  icon,
                  color: isCurrent ? Colors.white : primaryGreen,
                  size: 28,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Prayer info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: isCurrent ? darkGreen : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Status section
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  statusWidget,
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.white, softGreen.withOpacity(0.2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: iconColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      statusIcon,
                      color: iconColor,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class PrayerTracker extends StatelessWidget {
  final Timings prayerTimes;
  final Function(String, bool) onPrayerStatusChanged;

  const PrayerTracker({
    super.key,
    required this.prayerTimes,
    required this.onPrayerStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final prayerController = Get.find<PrayerController>();
    final currentPrayer = TimeUtils.getCurrentPrayer(prayerTimes);

    return Column(
      children: [
        buildPrayerTimeCard(
          'Fajr',
          prayerTimes.fajr,
          Icons.nightlight_round,
          currentPrayer: currentPrayer,
          timings: prayerTimes,
          controller: prayerController,
        ),
        buildPrayerTimeCard(
          'Sunrise',
          prayerTimes.sunrise,
          Icons.wb_sunny_outlined,
          currentPrayer: currentPrayer,
          timings: prayerTimes,
          controller: prayerController,
        ),
        buildPrayerTimeCard(
          'Dhuhr',
          prayerTimes.dhuhr,
          Icons.wb_sunny,
          currentPrayer: currentPrayer,
          timings: prayerTimes,
          controller: prayerController,
        ),
        buildPrayerTimeCard(
          'Asr',
          prayerTimes.asr,
          Icons.wb_twilight,
          currentPrayer: currentPrayer,
          timings: prayerTimes,
          controller: prayerController,
        ),
        buildPrayerTimeCard(
          'Maghrib',
          prayerTimes.maghrib,
          Icons.nights_stay_outlined,
          currentPrayer: currentPrayer,
          timings: prayerTimes,
          controller: prayerController,
        ),
        buildPrayerTimeCard(
          'Isha',
          prayerTimes.isha,
          Icons.nightlight,
          currentPrayer: currentPrayer,
          timings: prayerTimes,
          controller: prayerController,
        ),
      ],
    );
  }
}