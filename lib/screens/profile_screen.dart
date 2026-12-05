import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('No user is currently logged in.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _firestoreService.getUserProfileStream(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load your profile.'),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text(
                'Profile not found. Please register again or contact support.',
              ),
            );
          }

          final data = snapshot.data!.data()!;
          final name = data['name'] as String? ?? '';
          final email = data['email'] as String? ?? user.email ?? '';
          final photoUrl = data['photoUrl'] as String? ?? '';

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Column(
                  children: [
                    _buildAvatar(name, photoUrl),
                    const SizedBox(height: 20),
                    Text(
                      name.isEmpty ? 'No name available' : name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      email,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 30),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: const Text('Name'),
                        subtitle: Text(name),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(email),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.image_outlined),
                        title: const Text('Photo URL'),
                        subtitle: Text(
                          photoUrl.isEmpty ? 'Not provided' : photoUrl,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _editProfile(
                            context: context,
                            uid: user.uid,
                            currentName: name,
                            currentPhotoUrl: photoUrl,
                          );
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Profile'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Display profile image from the URL stored in Firestore.
  Widget _buildAvatar(String name, String photoUrl) {
    final url = photoUrl.trim();

    if (url.isEmpty ||
        (!url.startsWith('https://') &&
            !url.startsWith('http://'))) {
      return _initialsAvatar(name);
    }

    return ClipOval(
      child: Image(
        image: NetworkImage(url),
        width: 120,
        height: 120,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }

          return const SizedBox(
            width: 120,
            height: 120,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Profile image loading error: $error');

          return _initialsAvatar(name);
        },
      ),
    );
  }

  // Fallback when there is no valid profile image.
  Widget _initialsAvatar(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));

    String initials = '?';

    if (name.trim().isNotEmpty) {
      initials = parts.first[0].toUpperCase();

      if (parts.length > 1) {
        initials += parts.last[0].toUpperCase();
      }
    }

    return CircleAvatar(
      radius: 60,
      backgroundColor: const Color(0xFF172B4D),
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 36,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Edit profile information.
  Future<void> _editProfile({
    required BuildContext context,
    required String uid,
    required String currentName,
    required String currentPhotoUrl,
  }) async {
    final nameController = TextEditingController(
      text: currentName,
    );

    final photoController = TextEditingController(
      text: currentPhotoUrl,
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: photoController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Photo URL (Optional)',
                    border: OutlineInputBorder(),
                    hintText: 'https://example.com/photo.jpg',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                try {
                  await FirestoreService().updateUserProfile(
                    uid: uid,
                    name: nameController.text.trim(),
                    photoUrl: photoController.text.trim(),
                  );

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext, true);
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text('Update failed: $e'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    photoController.dispose();

    if (result == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully.'),
        ),
      );
    }
  }
}