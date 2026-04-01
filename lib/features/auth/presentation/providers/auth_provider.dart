import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/entities/app_user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

final authStateProvider = StreamProvider.autoDispose<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = Provider.autoDispose<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value;
});

class GuestModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void setGuestMode(bool value) => state = value;
}

final isGuestModeProvider = NotifierProvider.autoDispose<GuestModeNotifier, bool>(GuestModeNotifier.new);

final isAdminProvider = Provider.autoDispose<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.isAdmin ?? false;
});
