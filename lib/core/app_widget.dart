import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/pages/auth_choice_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';

class AppWidget extends ConsumerWidget {
  final String flavorName;

  const AppWidget({super.key, required this.flavorName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final isGuest = ref.watch(isGuestModeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: flavorName == 'dev',
      title: 'Le Perfume Store',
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
      home: authState.when(
        data: (user) {
          if (user != null || isGuest) {
            return const CatalogPage();
          }
          return const AuthChoicePage();
        },
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
          ),
        ),
        error: (err, stack) => Scaffold(
          body: Center(
            child: Text('Erro: $err'),
          ),
        ),
      ),
    );
  }
}
