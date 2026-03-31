import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:la_perfume_store/flavors.dart';
import '../../firebase_options_dev.dart' as dev;
import '../../firebase_options_homolog.dart' as homolog;
import '../../firebase_options_prod.dart' as prod;

class FirebaseInitialization {
  static Future<void> setup() async {
    FirebaseOptions? options;
    
    switch (F.appFlavor) {
      case Flavor.dev:
        options = dev.DefaultFirebaseOptions.currentPlatform;
        break;
      case Flavor.homolog:
        options = homolog.DefaultFirebaseOptions.currentPlatform;
        break;
      case Flavor.prod:
        options = prod.DefaultFirebaseOptions.currentPlatform;
        break;
    }

    try {
      await Firebase.initializeApp(
        options: options,
      );
      if (kDebugMode) {
        print('CONECTADO: Firebase inicializado para o flavor ${F.appFlavor.name}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('ERRO FIREBASE: Falha ao inicializar para o flavor ${F.appFlavor.name}: $e');
      }
    }
  }
}
