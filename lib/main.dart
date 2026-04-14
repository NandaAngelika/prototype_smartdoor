import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'provider/auth_provider.dart';
import 'screen/splash_screen.dart';
import 'screen/login_screen.dart';
import 'screen/register_screen.dart';
import 'screen/dashboard_screen.dart';
import 'screen/door_access_screen.dart';
import 'screen/tambah_pengguna.dart';
import 'wifi_setup.dart';

// ===== LOCAL NOTIFICATION SETUP =====
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> _showLocalNotification(RemoteMessage message) async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'smartdoor_channel',
    'SmartDoor Notifications',
    channelDescription: 'Notifikasi alarm SmartDoor',
    importance: Importance.max,
    priority: Priority.high,
  );
  const NotificationDetails platformDetails =
  NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    message.notification.hashCode,
    message.notification?.title,
    message.notification?.body,
    platformDetails,
  );
}

// ===== BACKGROUND HANDLER =====
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await _showLocalNotification(message);
  print("📩 Notif background: ${message.notification?.title}");
}

// 🔹 Controller untuk global Dark Mode
ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Local notification init
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? _token;

  @override
  void initState() {
    super.initState();
    _setupFirebaseMessaging();
  }

  void _setupFirebaseMessaging() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(alert: true, badge: true, sound: true);
    _token = await messaging.getToken();
    print("📱 FCM Token: $_token");

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("🔔 Notif tapped: ${message.notification?.title}");
      Navigator.pushNamed(context, '/dashboard');
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          title: 'SmartDoor',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.deepPurple,
            scaffoldBackgroundColor: Colors.grey.shade100,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.deepPurple,
            scaffoldBackgroundColor: Colors.grey.shade900,
            cardColor: Colors.grey.shade800,
          ),
          themeMode: mode,
          initialRoute: '/',
          routes: {
            '/wifi_setup': (_) => WifiSetupHybridPage(),
            '/': (_) => SplashScreen(),
            '/login': (_) => LoginScreen(),
            '/register': (_) => RegisterScreen(),
            '/dashboard': (_) => DashboardScreen(),
            '/door_access': (_) => DoorAccessScreen(),
            '/tambah_pengguna': (_) => TambahPenggunaPage(),
          },
        );
      },
    );
  }
}
