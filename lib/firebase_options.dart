import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Вредностите се од Firebase Console > Project settings > Your apps > Web app
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError('Firebase е поставен само за web');
  }

    static const FirebaseOptions web = FirebaseOptions(
      apiKey: 'AIzaSyBDtjR5TiWZ6wy65BOV6S1BHTchrpEdRjg',
      authDomain: 'mis-recepti-d100b.firebaseapp.com',
      projectId: 'mis-recepti-d100b',
      storageBucket: 'mis-recepti-d100b.firebasestorage.app',
      messagingSenderId: '669839526133',
      appId: '1:669839526133:web:af8443c6509f17a1cc1dbc',
    );
}
