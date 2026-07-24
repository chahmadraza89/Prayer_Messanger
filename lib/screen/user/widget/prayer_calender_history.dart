import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:get/get.dart';

class PrayerCalendarHistory extends StatelessWidget {
  final Rx<DateTime> selectedDay;
  final Rx<DateTime> focusedDay;
  final Rx<CalendarFormat> calendarFormat;
  final Function(DateTime) onDaySelected;

  const PrayerCalendarHistory({
    super.key,
    required this.selectedDay,
    required this.focusedDay,
    required this.calendarFormat,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Obx(() => TableCalendar(
        firstDay: DateTime.utc(2024, 1, 1),
        lastDay: DateTime.utc(2025, 12, 31),
        focusedDay: focusedDay.value,
        calendarFormat: calendarFormat.value,
        selectedDayPredicate: (day) {
          return isSameDay(selectedDay.value, day);
        },
        onDaySelected: (selected, focused) {
          selectedDay.value = selected;
          focusedDay.value = focused;
          onDaySelected(selected);
        },
        onFormatChanged: (format) {
          calendarFormat.value = format;
        },
        calendarStyle: const CalendarStyle(
          todayDecoration: BoxDecoration(
            color: Color(0xFF4CAF50),
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: Color(0xFF2E7D32),
            shape: BoxShape.circle,
          ),
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: true,
          titleCentered: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            color: Color(0xFF4CAF50),
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          formatButtonTextStyle: TextStyle(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Color(0xFF2E7D32),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      )),
    );
  }
}
