class AppUser {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;

  AppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  bool get isAdmin =>
      email == 'admin@laperfumestore.com' || email == 'gpulcino4@gmail.com';
}
