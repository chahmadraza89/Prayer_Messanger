

import '../../../export/import.dart';
import 'package:prayer_message/api/model/namaz_model.dart';

class UserHome extends StatefulWidget {
  const UserHome({super.key});

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> with TickerProviderStateMixin {
  late TabController _tabController;
  final prayerController = Get.find<PrayerController>();
  final userController = Get.find<UserController>();
  final prayerHistoryController = Get.find<PrayerHistoryController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    prayerController.loadTodaysPrayerStates();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handlePrayerStatusChanged(String prayerName, bool isCompleted) {}

  Widget _buildCurrentPrayerCard(String currentPrayer, Timings timings) {
    String prayerTime = "";
    IconData prayerIcon = Icons.access_time;
    Color primaryColor = const Color(0xFF2E7D32);
    Color accentColor = const Color(0xFF4CAF50);

    switch (currentPrayer) {
      case "Fajr":
        prayerTime = timings.fajr;
        prayerIcon = Icons.nightlight_round;
        break;
      case "Sunrise":
        prayerTime = timings.sunrise;
        prayerIcon = Icons.wb_sunny_outlined;
        break;
      case "Dhuhr":
        prayerTime = timings.dhuhr;
        prayerIcon = Icons.wb_sunny;
        break;
      case "Asr":
        prayerTime = timings.asr;
        prayerIcon = Icons.wb_twilight;
        break;
      case "Maghrib":
        prayerTime = timings.maghrib;
        prayerIcon = Icons.nights_stay_outlined;
        break;
      case "Isha":
        prayerTime = timings.isha;
        prayerIcon = Icons.nightlight;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [accentColor, primaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "Current Prayer",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(prayerIcon, size: 40, color: Colors.white),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentPrayer,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      prayerTime,
                      style: const TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          "Prayer Times",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        elevation: 0,
        backgroundColor: const Color(0xFF2E7D32),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () => userController.signOut(),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(4),
              labelColor: const Color(0xFF2E7D32),
              unselectedLabelColor: Colors.white,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              tabs: const [
                Tab(text: 'Prayers'),
                Tab(text: 'History'),
                Tab(text: 'Dua'),
                Tab(text: 'Chat'),
              ],
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (prayerController.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (prayerController.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  prayerController.errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  // Pass latitude and longitude to fetchPrayerTimes
                  onPressed:
                      () => prayerController.fetchPrayerTimes(
                        prayerController.currentLocation?.latitude ??
                            prayerController.defaultLatitude,
                        prayerController.currentLocation?.longitude ??
                            prayerController.defaultLongitude,
                      ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final prayerTimes = prayerController.prayerTimeResponse;
        if (prayerTimes == null) {
          return const Center(child: Text('No prayer times available'));
        }

        return TabBarView(
          controller: _tabController,
          children: [
            // Prayers Tab (First tab content)
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Current Prayer Card
                  _buildCurrentPrayerCard(
                    TimeUtils.getCurrentPrayer(prayerTimes.data.timings),
                    prayerTimes.data.timings,
                  ),
                  // Use PrayerTracker to display all prayer cards
                  PrayerTracker(
                    prayerTimes: prayerTimes.data.timings,
                    onPrayerStatusChanged: _handlePrayerStatusChanged,
                  ),
                ],
              ),
            ),
            // History Tab
            const HistoryScreen(),
            // Dua Tab
            const DwaUserScreen(),
            // Chat Tab
            const UserChat(),
          ],
        );
      }),
    );
  }
}
