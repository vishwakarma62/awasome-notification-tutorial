import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class NotificationService with WidgetsBindingObserver {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;
  Timer? _ttsTimer;
  int? _currentNotificationId;
  Timer? _checkTimer;

  Future<void> initialize() async {
    await _initializeLocalNotifications();
    await _initializeTts();
    await _initializeFirebaseMessaging();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<void> _initializeFirebaseMessaging() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
  }

  void _handleForegroundMessage(RemoteMessage message) {
    print('📱 Received notification: ${message.notification?.title}');
    _showNotification(message);
    _speakMessage(message.notification?.body ?? message.data['message'] ?? 'New notification');
  }

  Future<void> _showNotification(RemoteMessage message) async {
    _currentNotificationId = message.hashCode;
    print('🔔 Showing notification with ID: $_currentNotificationId');
    
    const androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Default Channel',
      channelDescription: 'Default notification channel',
      importance: Importance.high,
      priority: Priority.high,
      ongoing: false,
      autoCancel: true,
    );

    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _localNotifications.show(
      _currentNotificationId!,
      message.notification?.title ?? 'Notification',
      message.notification?.body ?? message.data['message'] ?? 'New message',
      details,
    );
  }

  Future<void> _speakMessage(String message) async {
    if (!_isSpeaking) {
      print('🔊 Starting TTS: $message');
      _isSpeaking = true;
      _flutterTts.speak(message);
      
      // Start checking for notification dismissal
      _startNotificationCheck();
      
      _flutterTts.setCompletionHandler(() {
        print('✅ TTS completed naturally');
        _isSpeaking = false;
        _stopNotificationCheck();
      });
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('👆 Notification tapped - stopping TTS');
    stopTts();
  }

  Future<void> stopTts() async {
    if (_isSpeaking) {
      print('🛑 Stopping TTS');
      await _flutterTts.stop();
      _isSpeaking = false;
      _stopNotificationCheck();
    }
  }

  void _startNotificationCheck() {
    print('⏰ Starting notification check timer');
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
      if (_currentNotificationId != null && _isSpeaking) {
        final activeNotifications = await _localNotifications.getActiveNotifications();
        final isActive = activeNotifications.any((n) => n.id == _currentNotificationId);
        print('🔍 Checking notification $_currentNotificationId - Active: $isActive (Total active: ${activeNotifications.length})');
        if (!isActive) {
          print('❌ Notification dismissed - stopping TTS');
          stopTts();
          _currentNotificationId = null;
        }
      }
    });
  }

  void _stopNotificationCheck() {
    print('⏹️ Stopping notification check timer');
    _checkTimer?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('📱 App lifecycle changed: $state');
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      print('📱 App paused/detached - stopping TTS');
      stopTts();
    }
  }

  Future<String?> getToken() async {
    return await FirebaseMessaging.instance.getToken();
  }
}

@pragma('vm:entry-point')
Future<void> _handleBackgroundMessage(RemoteMessage message) async {
  // Background message handling is limited, TTS won't work here
}