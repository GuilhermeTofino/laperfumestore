import 'package:flutter/material.dart';
import '../features/catalog/presentation/pages/catalog_page.dart';

class AppWidget extends StatelessWidget {
  final String flavorName;

  const AppWidget({super.key, required this.flavorName});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: flavorName == 'dev',
      title: 'La Perfume Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD4AF37), // Gold
          brightness: Brightness.light,
          primary: const Color(0xFFD4AF37), // Gold
          secondary: const Color(0xFFC5A059), // Light Gold
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFFFF), // White background
        fontFamily: 'Inter', 
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFFD4AF37), // Gold for app bar content
        ),
      ),
      home: const CatalogPage(),
    );
  }
}
