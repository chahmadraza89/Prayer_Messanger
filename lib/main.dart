// lib/main.dart

import 'export/import.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // notification
  await Get.putAsync<NotificationService>(
    () => NotificationService().initializeNotification(),
  );
  // Initialize controllers
  Get.put(UserController());
  Get.put(PrayerController());
  Get.put(PrayerHistoryController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Prayer Message',
      theme: ThemeData(
        primaryColor: Colors.blue,
        colorScheme: const ColorScheme.dark(
          primary: Colors.blue,
          secondary: Colors.orange,
          primaryContainer: Colors.blueAccent,
        ),
      ),
      getPages: [
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/signup', page: () => const SignupScreen()),
        GetPage(name: '/user-home', page: () => const UserHome()),
        GetPage(name: '/admin', page: () => const AdminPanelScreen()),
        GetPage(name: '/chat', page: () => ChatScreen()),
      ],
      home: Obx(() {
        final userController = Get.find<UserController>();
        if (userController.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (userController.currentUser == null) {
          return const LoginScreen();
        }
        return userController.currentUserRole == 'admin'
            ? const AdminPanelScreen()
            : const UserHome();
      }),
    );
  }
}
