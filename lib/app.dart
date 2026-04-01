import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:la_perfume_store/features/auth/presentation/pages/auth_choice_page.dart';
import 'package:la_perfume_store/features/auth/presentation/providers/auth_provider.dart';
import 'package:la_perfume_store/features/catalog/presentation/pages/catalog_page.dart';

import 'flavors.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final isGuest = ref.watch(isGuestModeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: F.title,
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.grey,
        fontFamily: 'Roboto',
      ),
      home: authState.when(
        data: (user) {
          if (user != null || isGuest) {
            return _flavorBanner(child: const CatalogPage(), show: kDebugMode);
          }
          return _flavorBanner(child: const AuthChoicePage(), show: kDebugMode);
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

  Widget _flavorBanner({required Widget child, bool show = true}) => show
      ? Banner(
          location: BannerLocation.topStart,
          message: F.name,
          color: Colors.green.withAlpha(150),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12.0,
            letterSpacing: 1.0,
          ),
          textDirection: TextDirection.ltr,
          child: child,
        )
      : Container(child: child);
}
