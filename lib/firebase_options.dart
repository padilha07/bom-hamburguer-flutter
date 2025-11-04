import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAxOFNxwjFsf9FJNNbbb7L1yIOjr2nZ-pM",
    authDomain: "bom-hamburguer-app1.firebaseapp.com",
    projectId: "bom-hamburguer-app1",
    storageBucket: "bom-hamburguer-app1.appspot.com",
    messagingSenderId: "285135181103",
    appId: "1:285135181103:web:7f61c31828f73177659223",
    measurementId: "G-FKE39SN1H6",
  );
}