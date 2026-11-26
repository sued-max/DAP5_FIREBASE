import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAUmyiYdsDLqMuduDxcqrSe97Uu87A6gzo',
    appId: '1:972716078216:web:34e3123e182f85cf3b5b3d',
    messagingSenderId: '972716078216',
    projectId: 'labiblio-328a3',
    authDomain: 'labiblio-328a3.firebaseapp.com',
    storageBucket: 'labiblio-328a3.firebasestorage.app',
  );
}
