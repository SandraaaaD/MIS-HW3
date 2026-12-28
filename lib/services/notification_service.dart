import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

class NotificationService {
  // Firebase Console > Project settings > Cloud Messaging > Web Push certificates
  static const String vapidKey = 'BKijmaX5cyQRn3-l80OT7aw4JboXS4ZOI9Enw8-qDTf1u-EDTKH8M3Kx1eTYmvjYL6Roj9g2GSv5Fxj6oscG-NI';

  Future<void> start({required void Function(RemoteMessage message) onMessage}) async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();

      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        debugPrint('Нотификациите не се дозволени');
        return;
      }

      // пораки што пристигнуваат додека апликацијата е отворена
      FirebaseMessaging.onMessage.listen(onMessage);

      // конзолата на Firebase за тест порака бара token
      // ignore: deprecated_member_use
      final token = await messaging.getToken(
        vapidKey: vapidKey,
        serviceWorkerScriptPath: getServiceWorkerPath(),
      );
      debugPrint('FCM token: $token');
    } catch (e) {
      debugPrint('Грешка со нотификациите: $e');
    }
  }

  // web/firebase-messaging-sw.js ги добива Firebase податоците преку адресата
  String getServiceWorkerPath() {
    const options = DefaultFirebaseOptions.web;
    return Uri(
      path: 'firebase-messaging-sw.js',
      queryParameters: {
        'apiKey': options.apiKey,
        'projectId': options.projectId,
        'messagingSenderId': options.messagingSenderId,
        'appId': options.appId,
      },
    ).toString();
  }
}
