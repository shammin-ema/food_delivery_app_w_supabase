import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/service/auth_service.dart';
import 'package:food_delivery_app/core/provider/favourite_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final authService = AuthService();

  @override
  Widget build(BuildContext context) {
    // ✅ watch the correct provider name
    final favs = ref.watch(favoriteProvider).favoriteIds;

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 👤 user info
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
            const SizedBox(height: 16),
            Text("Welcome, User!", style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 30),

            // ✅ Now favs is used
            Text("Favourites: ${favs.length}"),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                authService.logout(context);

                // ✅ reset favouriteProvider after logout
                ref.invalidate(favoriteProvider);
              },
              child: const Text("Logout"),
            ),
          ],
        ),
      ),
    );
  }
}
