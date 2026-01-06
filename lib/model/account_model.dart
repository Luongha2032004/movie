class Account {
  final int id;
  final String username;
  final String name;
  final String? avatarPath;

  Account({
    required this.id,
    required this.username,
    required this.name,
    this.avatarPath,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'],
      username: json['username'],
      name: json['name'] ?? '',
      avatarPath: json['avatar']['tmdb']['avatar_path'],
    );
  }
}
