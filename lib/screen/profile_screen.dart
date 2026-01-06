import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../model/account_model.dart';

class ProfileScreen extends StatefulWidget {
  final String sessionId;

  const ProfileScreen({super.key, required this.sessionId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Account> accountFuture;

  @override
  void initState() {
    super.initState();
    accountFuture = AuthService().getAccount(widget.sessionId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thông tin cá nhân")),
      body: FutureBuilder<Account>(
        future: accountFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Lỗi tải thông tin"));
          }

          final account = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundImage: account.avatarPath != null
                      ? NetworkImage(
                          "https://image.tmdb.org/t/p/w200${account.avatarPath}",
                        )
                      : null,
                  child: account.avatarPath == null
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(height: 20),
                Text(
                  account.username,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (account.name.isNotEmpty)
                  Text(account.name, style: const TextStyle(fontSize: 16)),
              ],
            ),
          );
        },
      ),
    );
  }
}
