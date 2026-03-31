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
          seedColor: const Color(0xFF1E1E1E), // Premium dark tone
          brightness: Brightness.light,
          primary: const Color(0xFF1E1E1E), // Deep dark grey almost black
          secondary: const Color(0xFFD4AF37), // Gold accent
        ),
        fontFamily: 'Inter', // Assuming Inter or system font
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black,
        ),
      ),
      home: const CatalogPage(),
    );
  }
}
