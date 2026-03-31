import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/app_widget.dart';
import 'flavors.dart';
import 'core/firebase/firebase_initialization.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  F.appFlavor = Flavor.homolog;
  await FirebaseInitialization.setup();
  runApp(
    const ProviderScope(
      child: AppWidget(flavorName: 'homolog'),
    ),
  );
}
