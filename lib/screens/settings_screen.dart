import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/profile_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController nameController;
  late TextEditingController memberController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    nameController = TextEditingController(text: profile.displayName);
    memberController = TextEditingController(text: profile.memberId ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    memberController.dispose();
    super.dispose();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> saveName() async {
    await context.read<ProfileProvider>().saveDisplayName(nameController.text);
    if (mounted) showMessage('Name saved');
  }

  Future<void> saveMemberId() async {
    await context.read<ProfileProvider>().saveMemberId(memberController.text);
    if (mounted) showMessage('Member ID saved securely');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              subtitle: const Text('Saved to disk, restored on restart'),
              value: isDark,
              onChanged: (value) {
                context.read<ThemeProvider>().setDark(value);
              },
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: saveName,
                    child: const Text('Save name'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Loyalty card',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Encrypted with Keychain (iOS) / KeyStore (Android).',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: memberController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Member ID',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: saveMemberId,
                    child: const Text('Save securely'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
