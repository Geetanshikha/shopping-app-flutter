import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/app_notification.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../../core/router/routes.dart';
import '../../../../shared/widgets/top_image_background.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authProvider.notifier).getCurrentUser());
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) return;
    AppNotification.show(context, message: 'Logged out successfully');
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final user = auth.profile ?? auth.session?.user;


    return TopImageBackground(
      child : Scaffold(
        backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: const Text('Profile'),),
      body: auth.isProfileLoading && user == null
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? Center(
                  child:
                      Text(auth.profileErrorMessage ?? 'Profile unavailable'),
                )
              : ListView(
                  key: const PageStorageKey<String>('profile-content'),
                  padding: const EdgeInsets.all(24),
                  children: [
                    const CircleAvatar(
                      radius: 42,
                      child: Icon(Icons.person, size: 46),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      user.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(user.email, textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    OutlinedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Log out'),
                    ),
                  ],
                ),
      ),
    );
  }
}
